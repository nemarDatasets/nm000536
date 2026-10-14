
This folder contains two (2) sections: scripts and output

*********************************************************************************************************

Where to start?

1) Open "featureExtractionDriver.m". This takes the seizure waveforms and
   computes features from them. This script saves files titled 
   "features_XXXX.mat". For more information on these files, see the section 
   "Outputs" in this README.

2) Open "boostrapDriver.m". This takes the previously computed features
   and bootstraps a p-value. This p-value indicates if these features can adequately
   separate seizures based on their onset/offset bifurcation classification.
   This script saves the statistical information in files titled "stats_XXXX.mat".
   For more information on these files, see the section "Outputs" in this README.

*********************************************************************************************************
Scripts:

"featureExtractionDriver.m"
-Loads data from "Data" folder
-Loads parameters from "Parameters" folder
-Calls "featureExtraction.m" function to compute features
-Aggregated features are saved as "features_XX_XXXX.mat"

"featureExtraction.m"
-Computes dynamic features from seizure data
-Inputs and Outputs are described in the comments of the function
-Calls upon "absAmplitudeFinder." function to help determine proper waveform orientation

"absAmplitudeFinder.m"
-Please see comments at beginning of script

"bootstrapDriver.m"
-Computes the statistic of how well the features can differentiate seizure dynamics
-Loads features
-Loads labels
-If simulated seizures, then it loads GroundTruth labels
-If real seizures, then it loads markings from all 3 reviewers
-The majority vote of the reviewer markings are used as the true labels (calls "computeMV.m")
-Calls "bootstrap.m" to compute p-value
-Saves statics

"bootstrap.m"
-See inputs/outputs in function comments
-Uses the computed features and labels to create a multinomial logistic regression model
-Compares true labels to X random permutations of the labels
-Compares the distribution of deviance between the two groups to generate a p-value.

"computeMV.m"
-Finds the majority vote answers from 3 different reviewer markings.
-See inputs/outputs in code comments.
-Used in "boostrapDriver.m"

*********************************************************************************************************

Outputs:

"features_XXXXXX.mat"
-These files are separated into simulated data (sim), DC, and no DC. And then also further segmented into onset or offset.
-This is a nx5 matrix, with n being the number of seizures analyzed. 
-Variable names
--Column 1 - seizure identifier
--Column 2 - Normalized upper peak median
--Column 3 - Normalized lower peak median
--Column 4 - Amplitude trend
--Column 5 - Inter-spike interval trend

"stats_XXXX.mat"
-These files are segmented similarily to "features_XXXXX.mat"
-These mat files contain 3 variables each
-Variables
--devTrue - the deviance measurement from the multinomial logistic regression model.
-----------Created using the features and majority vote labels
--devPerm - same as devTrue, except the majority vote labels were randomly permuted
-----------10,000 random permutations were performed and recorded
--pval - The sum of the number of instances that devTrue >= any devPerm 
values, divided by the number of permutations (10,000)
-Columns 2

