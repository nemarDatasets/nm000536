
All scripts were written using MATLAB R2018a, unless otherwise specified.

***************************************************************************************************************************

Citation:
Crisp, D.N., Saggio, M.L., Scott, J., Stacey, W.C., Nakatani, M., Gliske, S.F., Lin, J. (2019). 
Epidynamics: Navigating the map of seizure dynamics - Code & Data [Data set]. University of Michigan Deep Blue Data Repository. https://doi.org/10.7302/ejhy-5h41

***************************************************************************************************************************

Description on how each of these folders are related to each other:

1) Simulated seizures were generated using "Epidynamics_simulations_code_training"
-These seizures have different onset bifurcations and are used to understand 
 how well reviewers can differentiate these bifurcation by visual classification
 in a perfect world. 

2) "Visual Classification" allows for reviewers to mark simulated & real seizures, and 
   tests their agreement with other reviewers.
-The subfolder "Reviewer Widgets" allows for reviewers label de-labeled, randomized data.
-The subfolder "Reviewer Marking & Analysis" allows for reviewers to test their agreement
 with other reviewers and also with themselves. 
-Note: Included in this folder is a script called "fleiss.mat".  We do not own this script and fully credit
Cardillo G. for it use. This script was included for proper code use, but it not included in our license.
Citation Below:
% Cardillo G. (2007) Fleisses kappa: compute the Fleiss'es kappa for multiple raters.   
% http://www.mathworks.com/matlabcentral/fileexchange/15426

3) "Data Analysis" shows how different seizure dynamics can be differentiated using feature analysis
-The subfolder "Parameters" includes hand-picked & verified parameters to allow data processing
-The subfolder "Data" includes all seizure waveforms used in the analysis
-The subfolder "Code" includes scripts for analysis, computed features, and statistics
-Seizure bifurcation labels for this analysis were taken as the majority vote winners from the 
 "Visual Classification" section of this code base. 

4) "Metadata Statistics" investigates how bifurcation classifications relates to patient metadata
-Labels were taken from the majority vote winners from the "Visual Classification" section of the code base.
-Perucca Classifications (doi:10.1093/brain/awt299) were performed separately by a trained epileptologist, with answers recorded in the excel file.

***************************************************************************************************************************

Below are brief descriptions for each folder in this zip.

Visual Classification:
Seizures were delabeled and their orders randomized, then presented to reviewers
for visual classification. Inside this folder contains "Reviewer Widgets" and 
"Reviewer Marking & Analysis".
"Reviewever Widgets" contains multiple versions of our portable
seizure reviewer with associated data.
"Reviewer Marking & Analysis" contains marking data from reviewers 1, 2, & 3, and
computes Fleiss Kappa statistics for each experimental condition. Also compares reviewer
markings to the ground truth labels of simulated seizures.

Metadata Statistics:
Majority vote labels from reviewers 1, 2, & 3 were used as true labels for different
seizures, and was compared to the corresponding patients metadata. This
folder includes "Metadata.xlsx" which contains the deidentified metadata. It also
contains two scripts. "metadataStatsDriver.m" provides statistical tests, using
"ageCategory.m" as a function.

Data Analysis:
This folder has 3 segments:
"Code" contains all the scripts and output datafiles for the analysis
-Inside, "featureExtractionDriver.m" is a script that computes the features for all data
-Inside, "boostrapDriver." is a script that computes P-values for our features and labels
"Data" contains all the raw seizure data for the analysis
-Data is segmented by DC coupled, non-DC coupled, and simulated data
"Parameters" contains hand-selected parameters to assist the data analysis

Epidynamics_simulations_code_training
This folder contains code that can be used to generate seizures of different 
onset and offset bifurcations. There is an internal README written by Marisa Saggio
(the author of this folder) that goes into better detail. For questions and greater details
about the contents of this folder, please ask "marisa.saggio@gmail.com".

***************************************************************************************************************************

README Locations throughout this dataset

1) "...\Epidynamics Code Repository" 
	-This one! Basic overview and direction of the code repository

2) "...\Epidynamics Code Repository\Visual Classification" 
	-Overview of visual classificaiton. 
	-No other READMEs are included in the "Reviewer Marking & Analysis" Branch, as the code is sufficiently commented.

3) "...\Epidynamics Code Repository\Visual Classification\Reviewer Widgets\..."
	-Throughout these files, there are several READMEs with instructions on how to use the widgets. A lot of these READMEs
	 duplicate information, as these widgets were meant to be portable and easily sharable.

4) "...\Epidynamics Code Repository\Visual Classification\Reviewer Marking & Analysis\..."
    -A helpful "where to start" section, and general structure of the files in this folder. 

5) "...\Epidynamics Code Repository\Metadata Statistics\"
	-Describes the metadata file variables, code, and relationships

6) "...\Epidynamics Code Repository\Data Analysis\"
	-Provides basic descriptions for the contents of the constituent folders. 

7) "...\Epidynamics Code Repository\Data Analysis\Parameters\"
	-Provides variable information, file structure, and file uses

8) "...\Epidynamics Code Repository\Data Analysis\Data\"
	-Provides brief info and structure of data files

9) "...\Epidynamics Code Repository\Data Analysis\Code\"
	-Provides brief info on the scripts, their relationship to each other, and their operations
	-More detail for each script is located within the comments of that script.

10) "...\Epidynamics Code Repository\Epidynamics_simulations_code_training\..."
	-Under 0_COD3MODEL and COD3_BIFURCATIONS, there are READMEs written by the author of this folder, Marisa Saggio.

