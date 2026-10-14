Variable definitions:

*****************************************************************************************
"peakfindParameters_XXX.mat"

Column 1 - seizure identifier

Columns 2-9 represent parameters for the MATLAB function "findpeaks"

Column 2 - Onset upper spike MinPeakProminence
Column 3 - Onset upper spike MinPeakDistance
Column 4 - Onset lower spike MinPeakProminence
Column 5 - Onset lower spike MinPeakDistance

Columns 6-9 are the same as Columns 2-5, except they related to Offset

Note: upper/lower relate to the direction of the sieuzre spikes in the waveform.

*****************************************************************************************
"SAW_XXX.mat"
-Seizure Analysis Window

"SAW_sim_XXX.mat"
All relates to simulated data.
Simulated seizures were generated with an emphasis on the transition (onset/offset). 
Therefore, only basic onset/offset timing was needed for analysis
-Column 1 - onset time
-Column 2 - offst time
-Each row refers to a different seizure


"SAW_times_XXX"
Onset and offset times for the same seizure.
Given that these seizures were not generated, a trained epileptologist marked with window of analysis for each onset and offset. 
-Column 1 - Onset time start
-Column 2 - Onset time stop
-Column 3 - Offset time start
-Column 4 - Offset time stop

