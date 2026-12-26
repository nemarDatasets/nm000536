"""convert_20261014 slice 3: src-literature-156 (Deep Blue Data doi:10.7302/ejhy-5h41, Crisp, Saggio, Scott, Stacey, Nakatani,
Gliske, Lin (2019) "Epidynamics: Navigating the map of seizure dynamics - Code & Data"; Rights License CC BY-NC 4.0) -> iEEG-BIDS.
Source (REVISED zip): Data Analysis/Data/{DC_Coupled_onsetAll,DC_Coupled_offsetAll,noDC_All}_SteveStyle.mat (fs, names = patient id,
times = [seizure start s, seizure stop s, id], waveforms = one single-channel trace per seizure, ~100 Hz) and
Metadata Statistics/Metadata.xlsx (per patient: Name (de-identified source code), Perucca class, seizure-onset locations,
pathology, age at admission, sex, id, No DC / DC flags). Deposit methodology: grid or depth intracranial electrodes from
seven centres. Simulated seizures (*_noise_*) are not converted. Usage: python convert_epidynamics.py EXTRACTED_DIRECTORY NEW_OUTPUT_DIRECTORY.
Each conversion assigns fresh labels. Do not combine labels across conversions."""
import json, os, shutil, sys
import numpy as np, scipy.io as sio, openpyxl
sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
from conversion_helpers import *  # noqa

import secrets
from pathlib import Path

B, OUT = sys.argv[1:]
os.makedirs(OUT, exist_ok=False)
wb = openpyxl.load_workbook(os.path.join(B, "Metadata Statistics", "Metadata.xlsx"), data_only=True)
ws = wb.worksheets[0]
hdr = [str(h).strip() if h else "" for h in next(ws.iter_rows(values_only=True))]
meta = [dict(zip(hdr, r)) for r in list(ws.iter_rows(values_only=True))[1:] if r[0]]
bykey = {}
for m in meta:
    if m.get("id"):
        grp = "dc" if m.get("DC") == 1 else ("nodc" if m.get("No DC") == 1 else None)
        if grp:
            bykey[(grp, int(m["id"]))] = m
recordings = unmatched = 0
D_ = os.path.join(B, "Data Analysis", "Data")
SETS = [("dc", "dconset", "DC_Coupled_onsetAll_SteveStyle.mat"), ("dc", "dcoffset", "DC_Coupled_offsetAll_SteveStyle.mat"), ("nodc", "nodc", "noDC_All_SteveStyle.mat")]
# every (group, id) present in the data files is one patient (one seizure per patient); ids without a Metadata.xlsx row
# (or whose row has id 0) get metadata n/a
present = set()
for grp, acq, fn in SETS:
    for nm in sio.loadmat(os.path.join(D_, fn), squeeze_me=True)["names"]:
        present.add((grp, int(str(nm).strip())))
for k in sorted(present):
    if k not in bykey:
        unmatched += 1
        bykey[k] = {"id": k[1], "DC": 1 if k[0] == "dc" else 0, "No DC": 1 if k[0] == "nodc" else 0, "Name": None, "good onset": "n/a", "good offset": "n/a"}
subs = {}
order = list(present)
secrets.SystemRandom().shuffle(order)
for i, k in enumerate(order, 1):
    subs[k] = f"sub-{i:03d}"
part = {}
for grp, acq, fn in SETS:
    m = sio.loadmat(os.path.join(D_, fn), squeeze_me=True)
    for j, (nm, fs, tm, wf) in enumerate(zip(m["names"], m["fs"], m["times"], m["waveforms"])):
        pid = int(str(nm).strip())
        key = (grp, pid)
        sub = subs[key]; mm = bykey[key]
        x = np.asarray(wf, dtype=np.float64).ravel()[:, None]
        stem = f"{sub}_task-seizure_acq-{acq}"
        D = os.path.join(OUT, sub, "ieeg")
        start, stop = float(tm[0]), float(tm[1])
        ev = [[round(start, 6), round(stop - start, 6), int(round(start * fs)), "seizure", "seizure start/stop marked by the authors (times columns 1-2)"]]
        sc = {"TaskName": "seizure", "TaskDescription": "Single-channel segment containing one spontaneous seizure with pre- and post-ictal baseline, selected by the authors for visual classification of onset/offset bifurcation dynamotypes.",
              "Instructions": "n/a", "PowerLineFrequency": "n/a", "SoftwareFilters": {"AuthorsProcessing": {"Description": "Released at 100–128 Hz after acquisition above 200 Hz. The source does not specify processing filters per trace."}},
              "HardwareFilters": {"HighpassFilter": {"CutoffFrequency": 0.016}} if grp == "dc" else "n/a",
              "Manufacturer": "n/a",
              "iEEGReference": "n/a", "iEEGPlacementScheme": "grid or depth intracranial electrodes (deposit methodology); the channel and electrode type of each trace are not stated",
              "ElectricalStimulation": False}
        ch_extra = [{"group": "n/a", "description": "the single intracranial channel released for this seizure (grid or depth electrode; type and contact not stated in the release)"}]
        r = write_run(D, stem, x, float(fs), ["iEEG"], ["uV"], ["MISC"], sc, ch_extra=ch_extra,
                      markers=[("Comment", "seizure_start", int(round(start * fs)), max(1, int(round((stop - start) * fs))))],
                      comment="Single-channel seizure segment")
        wtsv(os.path.join(D, stem + "_events.tsv"), ["onset", "duration", "sample", "trial_type", "event_description"], ev)
        recordings += 1
        part[sub] = mm
for sub in sorted(part):
    files_ = sorted(os.path.basename(p) for p in glob.glob(os.path.join(OUT, sub, "ieeg", "*_ieeg.vhdr")))
    wtsv(os.path.join(OUT, sub, f"{sub}_scans.tsv"), ["filename", "acq_time"], [[f"ieeg/{f}", "n/a"] for f in files_])
    wjson(os.path.join(OUT, sub, "ieeg", f"{sub}_task-seizure_events.json"), {"trial_type": {"Levels": {"seizure": "seizure from start to stop as marked by the authors"}}})
add_electrodes_na(OUT, "No electrode positions are released; each recording holds one intracranial channel of unstated location. x, y, z = n/a.", types=("MISC",), spatial_ref="n/a (no electrode coordinates or images are released)")
def nz(v):
    return "n/a" if v in (None, "", 0) else (str(v).strip() if isinstance(v, str) else v)
rows = []
for sub in sorted(part):
    mm = part[sub]
    rows.append([sub, nz(mm.get("Age at admission")), {"m": "M", "f": "F"}.get(str(mm.get("Sex")).strip().lower(), "n/a"),
                 "DC" if mm.get("DC") == 1 else "noDC", nz(mm.get("Perucca")) if mm.get("Perucca") not in (None, "") else "n/a", nz(mm.get("SZ Location 1")), nz(mm.get("SZ Location 2")),
                 nz(mm.get("Pathology 1")), nz(mm.get("Pathology 2")), mm.get("good onset", "n/a"), mm.get("good offset", "n/a")])
wtsv(os.path.join(OUT, "participants.tsv"), ["participant_id", "age", "sex", "recording_group", "perucca", "sz_location_1", "sz_location_2", "pathology_1", "pathology_2", "good_onset", "good_offset"], rows)
wjson(os.path.join(OUT, "participants.json"), {
    "age": {"Description": "Age at admission (Metadata.xlsx; 0 = no information -> n/a)", "Units": "year"},
    "sex": {"Description": "Biological sex (Metadata.xlsx)", "Levels": {"M": "male", "F": "female"}},
    "participant_id": {"Description": "Local BIDS participant label shared by the recordings from one patient."},
    "recording_group": {"Description": "DC = DC-coupled amplifier data (Kyoto, Michigan; release DC_Coupled_* files); noDC = AC-coupled data (release noDC_All file)"},
    "perucca": {"Description": "Seizure-onset pattern (Perucca et al. 2014) by a trained epileptologist: 0 unclassifiable, 1 low-voltage fast activity, 2 low-frequency high-amplitude spiking, 3 sharp activity <= 13 Hz, 4 spike-and-wave, 5 burst of high-amplitude polyspikes, 6 burst suppression, 7 delta brush"},
    "sz_location_1": {"Description": "Seizure-onset lobe (front, temp, par, oc)"}, "sz_location_2": {"Description": "Second seizure-onset lobe"},
    "pathology_1": {"Description": "Pathology: tumor; gas = gliosis and sclerosis; cd = cortical dysplasia; o = other"}, "pathology_2": {"Description": "Second pathology"},
    "good_onset": {"Description": "1 = at least 2 of 3 reviewers agreed on the onset class"}, "good_offset": {"Description": "1 = at least 2 of 3 reviewers agreed on the offset class"}})
# Reuse the curated citation and licence, excluding the original clinical workbook.
root = Path(__file__).resolve().parents[1]
for filename in ("dataset_description.json", "LICENSE"):
    shutil.copyfile(root / filename, Path(OUT) / filename)
copy_code(OUT, [__file__])
print(json.dumps({"subjects": len(part), "recordings": recordings, "unmatched": unmatched}))
