"""convert_20261014 slice 3: src-literature-156 (Deep Blue Data doi:10.7302/ejhy-5h41, Crisp, Saggio, Scott, Stacey, Nakatani,
Gliske, Lin (2019) "Epidynamics: Navigating the map of seizure dynamics - Code & Data"; Rights License CC BY-NC 4.0) -> iEEG-BIDS.
Source (REVISED zip): Data Analysis/Data/{DC_Coupled_onsetAll,DC_Coupled_offsetAll,noDC_All}_SteveStyle.mat (fs, names = patient id,
times = [seizure start s, seizure stop s, id], waveforms = one single-channel trace per seizure, ~100 Hz) and
Metadata Statistics/Metadata.xlsx (per patient: Name (de-identified source code), Perucca class, seizure-onset locations,
pathology, age at admission, sex, id, No DC / DC flags). Deposit methodology: grid or depth intracranial electrodes from
seven centres. Simulated seizures (*_noise_*) are not converted. Usage: python convert_epidynamics.py"""
import glob, json, os, re, sys
import numpy as np, scipy.io as sio, openpyxl
sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
from conversion_helpers import *  # noqa

SID = "src-literature-156"; DOI = "10.7302/ejhy-5h41"; URL = "https://deepblue.lib.umich.edu/data/concern/data_sets/6q182k142"
SRC, OUT, REP = paths(SID); fresh(OUT)
B = os.path.join(SRC, "_x", "REVISED_Epidynamics_Code_Repository.zip.d", "REVISED_Epidynamics_Code_Repository")
mr = open(os.path.join(SRC, "files", "metadata_report.txt"), encoding="utf-8", errors="replace").read()
assert "creativecommons.org/licenses/by-nc/4.0" in mr
LIC = "CC-BY-NC-4.0"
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
report = {"sid": SID, "licence_basis": "files/metadata_report.txt Rights License http://creativecommons.org/licenses/by-nc/4.0/", "recordings": [], "unmatched": []}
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
        report["unmatched"].append(list(k))
        bykey[k] = {"id": k[1], "DC": 1 if k[0] == "dc" else 0, "No DC": 1 if k[0] == "nodc" else 0, "Name": None, "good onset": "n/a", "good offset": "n/a"}
subs = {}
order = sorted(present, key=lambda k: (k[0] != "nodc", k[1]))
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
              "Instructions": "n/a", "PowerLineFrequency": "n/a", "SoftwareFilters": {"AuthorsProcessing": {"Description": "Downsampled by the authors to about 100 Hz before release (fs per seizure as released); otherwise as recorded per the deposit ('raw waveform' in the reviewer widgets). Values written unchanged."}},
              "HardwareFilters": {"HighpassFilter": {"CutoffFrequency": 0.016}} if grp == "dc" else "n/a",
              "Manufacturer": "n/a (centre-specific: XLTek, Nicolet, Natus, Nihon Kohden, NeuroVista)",
              "iEEGReference": "n/a (not stated in the release)", "iEEGPlacementScheme": "grid or depth intracranial electrodes (deposit methodology); the channel and electrode type of each trace are not stated",
              "ElectricalStimulation": False}
        ch_extra = [{"group": "n/a", "description": "the single intracranial channel released for this seizure (grid or depth electrode; type and contact not stated in the release)"}]
        r = write_run(D, stem, x, float(fs), ["iEEG"], ["uV"], ["MISC"], sc, ch_extra=ch_extra,
                      markers=[("Comment", "seizure_start", int(round(start * fs)), max(1, int(round((stop - start) * fs))))],
                      comment=f"convert_epidynamics.py: {fn} entry {j + 1} (id {pid})")
        wtsv(os.path.join(D, stem + "_events.tsv"), ["onset", "duration", "sample", "trial_type", "description"], ev)
        r.update(sub=sub, acq=acq, id=pid, source_id=str(mm.get("Name") or "n/a").strip(), fs=float(fs))
        report["recordings"].append(r)
        part[sub] = mm
        print(stem, json.dumps({k_: r[k_] for k_ in ("n_samples", "sfreq", "roundtrip_ok", "duration_s")}), flush=True)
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
    rows.append([sub, nz(mm.get("Age at admission")), {"m": "M", "f": "F"}.get(str(mm.get("Sex")).strip().lower(), "n/a"), (str(mm.get("Name")).strip() if mm.get("Name") else "n/a"), int(mm["id"]),
                 "DC" if mm.get("DC") == 1 else "noDC", nz(mm.get("Perucca")) if mm.get("Perucca") not in (None, "") else "n/a", nz(mm.get("SZ Location 1")), nz(mm.get("SZ Location 2")),
                 nz(mm.get("Pathology 1")), nz(mm.get("Pathology 2")), mm.get("good onset", "n/a"), mm.get("good offset", "n/a")])
wtsv(os.path.join(OUT, "participants.tsv"), ["participant_id", "age", "sex", "source_id", "source_numeric_id", "recording_group", "perucca", "sz_location_1", "sz_location_2", "pathology_1", "pathology_2", "good_onset", "good_offset"], rows)
wjson(os.path.join(OUT, "participants.json"), {
    "age": {"Description": "Age at admission (Metadata.xlsx; 0 = no information -> n/a)", "Units": "year"},
    "sex": {"Description": "Biological sex (Metadata.xlsx)", "Levels": {"M": "male", "F": "female"}},
    "source_id": {"Description": "De-identified patient/recording code from the contributing centre (Metadata.xlsx 'Name'; e.g. HUP = Hospital of the University of Pennsylvania, I001/I003 and 'Study' = other centres' codes, NVC = NeuroVista (Melbourne), FR = Freiburg, J = Kyoto, UM = University of Michigan)"},
    "source_numeric_id": {"Description": "Metadata.xlsx 'id' = the 'names' entry in the release .mat files"},
    "recording_group": {"Description": "DC = DC-coupled amplifier data (Kyoto, Michigan; release DC_Coupled_* files); noDC = AC-coupled data (release noDC_All file)"},
    "perucca": {"Description": "Seizure-onset pattern (Perucca et al. 2014) by a trained epileptologist: 0 unclassifiable, 1 low-voltage fast activity, 2 low-frequency high-amplitude spiking, 3 sharp activity <= 13 Hz, 4 spike-and-wave, 5 burst of high-amplitude polyspikes, 6 burst suppression, 7 delta brush"},
    "sz_location_1": {"Description": "Seizure-onset lobe (front, temp, par, oc)"}, "sz_location_2": {"Description": "Second seizure-onset lobe"},
    "pathology_1": {"Description": "Pathology: tumor; gas = gliosis and sclerosis; cd = cortical dysplasia; o = other"}, "pathology_2": {"Description": "Second pathology"},
    "good_onset": {"Description": "1 = at least 2 of 3 reviewers agreed on the onset class"}, "good_offset": {"Description": "1 = at least 2 of 3 reviewers agreed on the offset class"}})
sd = []
for q in sorted(glob.glob(os.path.join(B, "**", "*"), recursive=True)):
    if os.path.isfile(q):
        sd.append((q, os.path.relpath(q, B)))
for q in sorted(glob.glob(os.path.join(SRC, "files", "*.txt"))):
    sd.append((q, os.path.basename(q)))
copy_sourcedata(sd, os.path.join(OUT, "sourcedata", "deepblue-ejhy-5h41"), scrub=True)
copy_code(OUT, [__file__])
Rr = report["recordings"]; hrs = sum(r["duration_s"] for r in Rr) / 3600
authors = ["Dakota N. Crisp", "Maria L. Saggio", "Jared Scott", "William C. Stacey", "Mitsuyoshi Nakatani", "Stephen V. Gliske", "Jack Lin"]
finalize_common(OUT,
    name="Epidynamics: single-channel intracranial seizure recordings from 7 centres with onset/offset dynamotype metadata (Crisp et al., Deep Blue Data)",
    dtype="raw", license_=LIC, authors=authors, refs=[f"https://doi.org/{DOI}", URL, "https://doi.org/10.1101/2020.02.08.940072"],
    howto=f"Cite Crisp DN, Saggio ML, Scott J, Stacey WC, Nakatani M, Gliske SV, Lin J (2019) Epidynamics: Navigating the map of seizure dynamics - Code & Data, University of Michigan Deep Blue Data, https://doi.org/{DOI}; and Saggio et al. (2020) Epidynamics characterize and navigate the map of seizure dynamics, doi:10.1101/2020.02.08.940072.",
    keywords=["intracranial EEG", "epilepsy", "seizure dynamics", "bifurcation", "dynamotypes", "DC shift"],
    source=[{"DOI": f"doi:{DOI}", "URL": URL, "Version": "Deep Blue Data record published 2019-04-16, revised 2019-05-31 / 2019-07-15 (REVISED_Epidynamics_Code_Repository.zip)"}],
    generated_by=[{"Name": "convert_epidynamics.py", "Description": "Released seizure waveforms written as single-channel BrainVision float32 with the authors' seizure start/stop as events and Metadata.xlsx as participants.tsv. Code in code/."}],
    funding=["National Institutes of Health (NIH) AWD002118"],
    ethics=["All patients consented to share their data according to the local institution's review board policy (deposit methodology)."],
    readme=f"""# Epidynamics: single-channel intracranial seizure recordings (Crisp et al., Deep Blue Data doi:{DOI})

{len(part)} seizures, one per patient, from seven epilepsy centres (University of Michigan, Mayo Clinic, Hospital of the University
of Pennsylvania, Children's Hospital of Philadelphia, University of Melbourne, University of Freiburg, Kyoto University
Hospital), released by Crisp, Saggio, Scott, Stacey, Nakatani, Gliske and Lin on University of Michigan Deep Blue Data under
CC BY-NC 4.0 for the study of seizure onset/offset bifurcations ("dynamotypes"; Saggio et al. 2020). Deposit methodology: all
data are from grid or depth intracranial electrodes, recorded with each centre's clinical equipment; only Kyoto and Michigan
amplifiers were DC-coupled.

## Content ({len(Rr)} recordings, {hrs:.2f} h)
- `sub-NNN/ieeg/sub-NNN_task-seizure_acq-<dconset|dcoffset|nodc>_ieeg.*`: the single-channel trace of the seizure as released
  (`waveforms`, sampling rate `fs` = 100-125 Hz after the authors' downsampling), one channel named `iEEG` (type MISC because the
  release does not state whether it is a grid or depth contact). DC-coupled patients have two files, the versions used for the
  onset review (`acq-dconset`, release `DC_Coupled_onsetAll`) and the offset review (`acq-dcoffset`, `DC_Coupled_offsetAll`), which are
  mostly identical; AC-coupled patients have `acq-nodc` (`noDC_All`). Unit microvolts assumed (not stated in the release).
- `events.tsv`: seizure start and stop marked by the authors (`times`).
- `participants.tsv`: Metadata.xlsx (de-identified source code, age at admission, sex, Perucca onset class, onset lobes,
  pathology, reviewer-agreement flags), matched on the numeric id stored with each waveform. {len(report["unmatched"])} waveform ids
  have no Metadata.xlsx row (or a row with id 0); their metadata are n/a (list in code/conversion_report.json, key unmatched).
  Each (recording group, id) is one patient with one seizure; subjects are numbered AC-coupled first, then DC-coupled, by id.
- Not converted: simulated seizures (`*_noise_SteveStyle.mat`), reviewer markings, features and statistics; all are in
  `sourcedata/deepblue-ejhy-5h41/` (release zip contents, MAT text-header dates reduced to day 01; manifest with sha-256).
""",
    changes_note="BIDS repackaging of Deep Blue Data doi:10.7302/ejhy-5h41 for NEMAR (convert_20261014 slice 3).")
open(os.path.join(OUT, ".bidsignore"), "w").write("code/\nsourcedata/\n")
dump(os.path.join(OUT, "code", "conversion_report.json"), report)
dump(os.path.join(REP, "conversion_report.json"), report)
print(json.dumps({"recordings": len(Rr), "subjects": len(part), "hours": hrs, "rt_all": all(r["roundtrip_ok"] for r in Rr), "unmatched": report["unmatched"]}, indent=1))
assert all(r["roundtrip_ok"] for r in Rr)
print("CONVERT_DONE")
