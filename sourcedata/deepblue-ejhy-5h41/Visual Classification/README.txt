This folder has two Main Components:
*************************************************************************************************************************************
1) Reviewer Widgets
-This folder consists of code that allows for the classification of seizures
-Included in this folder are real and simulated data
-Simulated data is included to determine if reviewers can differentiate these dynamics visually with perfect conditions.
-Real data is included to determine if reviewers are consistent with real, non-perfect data.

-Within the Simulated data, Onset and Offset widgets are included.
-Each of these widgets relates to different datasets (onset vs offset).
-Each of these widgets relates to different scripts with different classification choices.

-Within the Real data, data is first segmented by DC and No DC.
-DC relates to onset and offset dynamics that were recorded with the appropriate DC coupling equipment
-Having equipment with DC coupling allows specific bifurcation features to be viewed.
-No DC relates to onset and offset dynamics recorded without DC coupling
-Without DC coupling, specific dynamic features cannot be seen, and some classes are indistinguishable (thus the distinction).
-Within each DC and No DC folders, the structure is similar to Simulated Data.

*************************************************************************************************************************************
2) Reviewer Marking & Analysis
-This folder consists of code and data that tests the agreement among reviewers for seizure bifurcation classification
-The folders "xxxxxx Markings" consist of markings from each of the three (3) reviewers.
-"DC Markings" and "No DC Markings" also include a second set of markings from Reviewer 1
-This second set of markings is used to test intra-rater variability.

"reviewerMarkingsKappaTestDriver.m"
-Script that tests the agreement among reveiwers and intra-reviewer variability
-All tests were performed using a Fleiss Kappa test, by calling the "fleiss.m" function.
-Fleiss Kappa test citation
% Cardillo G. (2007) Fleisses kappa: compute the Fleiss'es kappa for multiple raters.   
% http://www.mathworks.com/matlabcentral/fileexchange/15426
-"fleissFormat.m" function is called to take in the reviewer marking data and format them to work with "fleiss.m"
-Below is the script's structure in terms of what statistical tests are performed. 

Agreement between all three reviewers:
-Onset
--DC real data
--No DC real data
--Simulated data

-Offset
--DC real data
--No DC real data
--Simulated data

Intra-reviewer variability (all real data)**
-DC onset
-DC offset
-No DC onset
-No DC offset

**Simulated data was not included in this section as it was very easy to differentiate.




