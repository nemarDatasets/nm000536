"""BIDS conversion shared helpers, run in Python 3. Thin layer over dataset_helpers (write_epochs,
write_run, finalize_common, copy_sourcedata, ...): repository metadata fetchers (Zenodo / OSF APIs) and output paths
work/<src-id>/{bids,reports}."""
import json, os, shutil, sys, urllib.request
sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
from dataset_helpers import *  # noqa: F401,F403
from dataset_helpers import write_epochs, events_json, h5str, h5cellstr, wtsv, wjson, finalize_common, copy_sourcedata, sha256_file, write_run, mat_strings, flag_strings, CH_COLS, R, OPEN500  # noqa: F401

H = os.path.dirname(os.path.abspath(__file__))


def paths(sid):
    base = os.path.join(R, "work", sid)
    out, rep = os.path.join(base, "bids"), os.path.join(base, "reports")
    os.makedirs(rep, exist_ok=True)
    return os.path.join(OPEN500, sid), out, rep


def fresh(out):
    if os.path.exists(os.path.join(out, ".nemar", "config.json")):
        raise SystemExit(f"REFUSE: {out} already has .nemar (uploaded tree)")
    if os.path.isdir(out):
        shutil.rmtree(out)
    os.makedirs(out)
    return out


def fetch_json(url, timeout=60):
    req = urllib.request.Request(url, headers={"User-Agent": "ieeg-nemar-conversion/1.0 (research data curation)"})
    return json.load(urllib.request.urlopen(req, timeout=timeout))


def zenodo_meta(recid):
    try:
        r = fetch_json(f"https://zenodo.org/api/records/{recid}")
    except Exception as e:
        return {"error": repr(e)}
    m = r.get("metadata", {})
    lic = m.get("license") or {}
    return {"raw": r, "title": m.get("title"), "authors": [c.get("name") for c in m.get("creators", [])],
            "license_id": lic.get("id"), "license_title": lic.get("title"), "doi": r.get("doi") or m.get("doi"),
            "version": m.get("version"), "publication_date": m.get("publication_date"), "description": m.get("description"),
            "related": [x.get("identifier") for x in m.get("related_identifiers", [])]}


def osf_meta(node):
    out = {}
    try:
        n = fetch_json(f"https://api.osf.io/v2/nodes/{node}/")
        a = n["data"]["attributes"]
        out.update(title=a.get("title"), description=a.get("description"), date_created=a.get("date_created"), license=n["data"].get("relationships", {}).get("license", {}).get("data"))
        out["raw"] = n
    except Exception as e:
        out["error"] = repr(e)
    try:
        c = fetch_json(f"https://api.osf.io/v2/nodes/{node}/contributors/?embed=users&page[size]=100")
        names = []
        for d in c.get("data", []):
            if not d["attributes"].get("bibliographic", True):
                continue
            u = d.get("embeds", {}).get("users", {}).get("data", {})
            names.append(u.get("attributes", {}).get("full_name"))
        out["authors"] = [x for x in names if x]
    except Exception as e:
        out["contrib_error"] = repr(e)
    return out


LIC_MAP = {"cc-by": "CC-BY (Zenodo licence id 'cc-by', version not stated in the record)", "cc-by-4.0": "CC-BY-4.0", "cc-by-3.0-us": "CC-BY-3.0-US", "cc0-1.0": "CC0-1.0", "cc-by-nc-4.0": "CC-BY-NC-4.0"}


def licence(lid, title=None):
    if not lid:
        return None
    return LIC_MAP.get(lid.lower(), f"{lid}" + (f" ({title})" if title else ""))


def copy_code(OUT, files):
    os.makedirs(os.path.join(OUT, "code"), exist_ok=True)
    for fn in files + ["conversion_helpers.py", "dataset_helpers.py", "bids_io_helpers.py", "brainvision_helpers.py"]:
        shutil.copy(os.path.join(H, os.path.basename(fn)), os.path.join(OUT, "code", os.path.basename(fn)))


def dump(p, obj):
    os.makedirs(os.path.dirname(p), exist_ok=True)
    json.dump(obj, open(p, "w"), indent=1, default=str)
