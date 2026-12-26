# Epidynamics: Navigating the map of seizure dynamics - Single-channel intracranial EEG recordings of spontaneous seizures in patients with epilepsy

This BIDS derivative contains downsampled, single-channel intracranial EEG from seven epilepsy centres. Each of the 120 patients contributed one seizure. The 171 BrainVision recordings span 13.7232 hours when both review versions of DC-coupled seizures are counted.

## Source

Crisp, Saggio, Scott, Stacey, Nakatani, Gliske and Lin (2019), University of Michigan Deep Blue Data, [doi:10.7302/ejhy-5h41](https://doi.org/10.7302/ejhy-5h41). The [source record](https://deepblue.lib.umich.edu/data/concern/data_sets/6q182k142) was published on 16 April 2019 and revised on 31 May and 15 July 2019. The conversion used `REVISED_Epidynamics_Code_Repository.zip`. The data are licensed under CC BY-NC 4.0 (CC-BY-NC-4.0). See `LICENSE` for the terms.

The conversion covers three human waveform arrays under `Data Analysis/Data` and selected clinical fields from the metadata workbook. The current tree excludes the source archive, workbook, simulated seizures, reviewer widgets, individual reviewer markings, feature analyses and simulation code. The five MATLAB figures in the earlier simulation directory show model parameters for amplitude, frequency and unfolding. They are separate from the human recordings.

## Recording specifications

The centres acquired grid or depth recordings above 200 Hz using XLTek, Nicolet, Natus, Nihon Kohden or NeuroVista equipment. Kyoto and Michigan contributed the DC-coupled recordings. The release gives neither a manufacturer nor a reference for each individual trace. Those fields are marked `n/a`. The single channel is labelled `iEEG` and typed `MISC` because the contact type is unspecified. Electrode coordinates are unavailable.

The conversion writes the released samples as BrainVision float32 at the supplied rates of 100–128 Hz. Rounded to two decimal places, these rates are 100, 100.48, 102.4, 124.98 and 128 Hz. The microvolt label in the headers is a conversion assumption. The source does not establish absolute units. Five traces have large offsets and one has unusually low amplitude, as documented in the channel tables. Check the baseline and scale before comparing amplitudes.

## Task and events

`task-seizure` denotes a spontaneous seizure. Each events table gives the authors’ onset and duration from the start and stop times in the source. The acquisition labels distinguish the source arrays.

- `acq-nodc` covers 69 AC-coupled recordings from `noDC_All_SteveStyle.mat`.
- `acq-dconset` covers 51 onset reviews from `DC_Coupled_onsetAll_SteveStyle.mat`.
- `acq-dcoffset` covers the same 51 patients for offset review from `DC_Coupled_offsetAll_SteveStyle.mat`.

Fifty paired recordings have identical sample files. One pair differs. For one trace per patient, use the AC-coupled recordings and the DC onset versions. Keep both versions of a seizure in the same analysis split.

## Directory layout

The participant table and dictionary describe the recording group, age at admission, sex, seizure onset class, lobes, pathology and reviewer agreement. Clinical fields unavailable for 23 patients without a matching workbook entry are marked `n/a`. Subject folders contain scan lists and an `ieeg/` directory with BrainVision files, channel and event tables, and sidecars. The conversion script is in `code/convert_epidynamics.py`. The quality report is in `derivatives/neuralreport/report.html`.

## Privacy

The link between BIDS labels and source study codes has been removed and is not part of the current dataset. The current files exclude the conversion report and clinical workbook. The participant table omits source identifiers, and the BrainVision headers omit source row numbers and patient codes.

Earlier revisions contained study codes that could link records to age, sex and pathology. Even without names, rare combinations of clinical attributes or matching waveforms could identify corresponding records in other collections. Treat the data as coded clinical information and do not attempt re-identification. Historical copies require separate removal by the archive administrators before publication.

## Ethics and citation

Saggio et al. (2020), [A taxonomy of seizure dynamotypes](https://doi.org/10.7554/eLife.55632), eLife 9:e55632, state in the human subjects section

> All patients consented to have their data saved, deidentified, and shared, as approved by each local institution's review board policy.

Please cite both the Deep Blue dataset and the eLife article.
