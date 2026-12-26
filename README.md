# Epidynamics: Navigating the map of seizure dynamics - Code & Data

The original source files (sourcedata/) are not part of this NEMAR copy: they were removed on 2026-12-25. Statements below about sourcedata/ describe earlier versions.

## What this dataset is

BIDS (raw) iEEG dataset: A taxonomy of seizure dynamotypes - Code & Data. This deposit contains 120 participant(s); 171 iEEG recording(s); task(s): seizure. Source record: https://deepblue.lib.umich.edu/data/concern/data_sets/6q182k142.
120 seizures, one per patient, from seven epilepsy centres (University of Michigan, Mayo Clinic, Hospital of the University
of Pennsylvania, Children's Hospital of Philadelphia, University of Melbourne, University of Freiburg, Kyoto University
Hospital), released by Crisp, Saggio, Scott, Stacey, Nakatani, Gliske and Lin on University of Michigan Deep Blue Data under
CC BY-NC 4.0 for the study of seizure onset/offset bifurcations ("dynamotypes"; Saggio et al. 2020). Deposit methodology: all
data are from grid or depth intracranial electrodes, recorded with each centre's clinical equipment; only Kyoto and Michigan
amplifiers were DC-coupled.

## Content (171 recordings, 13.72 h; single-channel subset from REVISED_Epidynamics_Code_Repository.zip)
- `sub-NNN/ieeg/sub-NNN_task-seizure_acq-<dconset|dcoffset|nodc>_ieeg.*`: the single-channel trace of the seizure as released
  (`waveforms`, sampling rate `fs` = 100-125 Hz after the authors' downsampling), one channel named `iEEG` (type MISC because the
  release does not state whether it is a grid or depth contact). DC-coupled patients have two files, the versions used for the
  onset review (`acq-dconset`, release `DC_Coupled_onsetAll`) and the offset review (`acq-dcoffset`, `DC_Coupled_offsetAll`), which are
  mostly identical; AC-coupled patients have `acq-nodc` (`noDC_All`). Unit microvolts assumed (not stated in the release).
- Amplitude scale (added 1.0.1, 2026-10-16): values are exactly the released ones (all 171 recordings compared with the release
  MAT files, largest difference 0.0039, float32 rounding). Five AC-coupled clips carry a large DC offset (with slow drift), so
  their raw values are 250-950x the dataset's median |value|: sub-021 (I001_P013_D01-1, -73982), sub-022 (I001_P015_D01-1, -47900), sub-023 (I001_P034_D01-1, +31739), sub-042 (NVC1001_24_002-1, -123522), sub-044 (NVC1001_24_005-1, +48148) (median value in brackets).
  Without the offset they are on the same scale as the other centres (robust SD after a 1 Hz high-pass 0.6-2.1x the dataset
  median of 74), and the other 4 I001 and 7 NeuroVista clips have no offset, so this is not a per-centre unit difference.
  One clip is the exception the other way: sub-019 (I001_P005_D01-1) is about 117x below the dataset median and
  31x below the next-smallest recording (robust SD after high-pass 0.63); the release does not say whether it uses another unit. These recordings
  say so in their channels.tsv description. Subtract the mean or high-pass before comparing amplitudes across recordings.
- `events.tsv`: seizure start and stop marked by the authors (`times`).
- `participants.tsv`: Metadata.xlsx (age at admission, sex, Perucca onset class, onset lobes,
  pathology, reviewer-agreement flags), matched on the numeric id stored with each waveform. 23 waveform ids
  have no Metadata.xlsx row (or a row with id 0); their metadata are n/a (list in code/conversion_report.json, key unmatched).
  Each (recording group, id) is one patient with one seizure; subjects are numbered AC-coupled first, then DC-coupled, by id.
- Not converted: simulated seizures (`*_noise_SteveStyle.mat`), reviewer markings, features and statistics; all are in
  `the upstream DeepBlue deposit (ejhy-5h41)/` (release zip contents, MAT text-header dates reduced to day 01; manifest with sha-256).

## events.tsv column renamed (18 Oct 2026)

The free-text column `description` of the 171 events.tsv files is now `event_description` . MNE-BIDS reserves the name `description` for the annotation text, so `read_raw_bids` (and EEGDash) stopped with "Key 'description' is reserved and cannot be used in extras". Values and all other columns are unchanged.

## Duplicates and overlaps (Oct 2026)

- `acq-dcoffset` and `acq-dconset`: for 50 of the 51 DC-coupled patients the two recordings are byte-identical (same
  git-annex key of the `.eeg` file); only sub-104 differs. The release ships both versions (`DC_Coupled_onsetAll`,
  `DC_Coupled_offsetAll`); they are kept, but count each of these 50 seizures once (use `acq-dconset`).
- Same patients in the NEMAR copies of the IEEG Portal (ieeg.org) cohorts, from overlapping contributing epilepsy centers (not compared on the signals; each trace here is one downsampled single channel of one
  seizure, so a sample-level match was not attempted):
  Count these participants once in cross-dataset totals.
- Channel type: the single channel stays `MISC` (the deposit says grid or depth, not which, per patient). The
  `description` column of events.tsv was already renamed to `event_description` (Oct 2026, section above), so events.tsv
  no longer has both `trial_type` and a reserved `description` column.

## Identifier Screen Audit (`Metadata.xlsx` and `.fig` files)

The prior `image-or-document-file` finding corresponded to `Metadata Statistics/Metadata.xlsx` (now omitted from this public deposit; released by the original authors under CC BY-NC 4.0 on University of Michigan Deep Blue Data, `doi:10.7302/ejhy-5h41`). All strings and document properties of `Metadata.xlsx` were inspected (143 unique strings across 2 sheets): the `Name` column contains only anonymized centre/IEEG.org study codes (`HUP*`, `I001*`, `I003*`, `Study*`, `NVC1001*`, `FR-*`, `J*`, `UM-*`), seizure onset/offset annotations, broad anatomical lobe/pathology codes, age at admission, and sex; `docProps/core.xml` lists only dataset author Dakota Crisp. No direct participant identifiers are present. The five `.fig` files under `upstream Epidynamics_simulations_code_training/` are MATLAB simulation parameter figures (`Amplitude_globe.fig`, `Frequency_globe.fig`, `Unfolding_r0p4.fig`, `Ampl_Equazim.fig`, `Freq_Equazim.fig`) containing no participant data.

## Recording specifications
- **Modality / datatype:** intracranial EEG (`ieeg`, BrainVision `.vhdr`/`.eeg`/`.vmrk` float32).
- **Subjects & recordings:** 120 participants (`sub-001`..`sub-120`), 171 recordings (`13.72` hours total; 1 channel per recording typed `MISC`, sampling rates 100–125 Hz, primarily 102.4 Hz).
- **Task & events:** `task-seizure`, with per-recording `*_events.tsv` marking seizure onset and offset times.

## Directory layout
- `dataset_description.json`, `README.md`, `CHANGES`, `LICENSE`, `participants.tsv`, `participants.json`: BIDS root metadata and official CC-BY-NC-4.0 license text.
- `sub-001/`..`sub-120/ieeg/`: 120 subject directories containing 171 BrainVision iEEG recordings (sampled at 100, 102.4, 124.98, and 128 Hz) and per-file `*_ieeg.json`, `*_channels.tsv`, and `*_events.tsv` sidecars.
- `the upstream DeepBlue deposit (ejhy-5h41)/`: 124 upstream source files (supporting release files, simulation code and figures, and checksums; `Metadata.xlsx` omitted).
- `code/`: BIDS conversion scripts (`code/convert_epidynamics.py` and helpers) and `code/conversion_report.json`.
- `derivatives/neuralreport/`: 4-file automated signal-quality report (`report.html`, `summary.json`, `dataset_description.json`, `README.md`).

## Ethics and licence
- **Licence:** `CC-BY-NC-4.0` (matching University of Michigan Deep Blue Data `doi:10.7302/ejhy-5h41`; full legal text in `LICENSE`).
- **Ethics:** Data from the seven epilepsy centers were all collected with each institution's clinical EEG equipment and deidentified locally prior to data sharing. All patients consented to have their data saved, deidentified, and shared, as approved by each local institution's review board policy (Saggio et al., 2020, *eLife*, https://doi.org/10.7554/eLife.55632).

## Citation
Cite Crisp DN, Saggio ML, Scott J, Stacey WC, Nakatani M, Gliske SV, Lin J (2019), *Epidynamics: Navigating the map of seizure dynamics - Code & Data*, University of Michigan Deep Blue Data (https://doi.org/10.7302/ejhy-5h41), and Saggio ML et al. (2020), *A taxonomy of seizure dynamotypes*, *eLife* 9:e55632 (https://doi.org/10.7554/eLife.55632).
