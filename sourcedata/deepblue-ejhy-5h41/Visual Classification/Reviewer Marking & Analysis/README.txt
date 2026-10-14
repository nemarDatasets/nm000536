This README will help orient you to this analysis. 
***************************************************************************

Where to start?
Open 'reviewerMarkingsKappaTestDriver.m' and follow the instructions.

***************************************************************************

Organization:

1. Code
'reviewerMarkingsKappaTestDriver.m'
-This script is used for all the analysis in this folder.
-This script calls the two other functions in this folder:
----'fleissFormat.m' which converts data into the proper format for 'fleiss.m'
----'fleiss.m' compute the Fleiss Kappa Statistic
-This script loads reviewer marking data and computes the Fleiss Kappa Statistic.

2. Data
-Data is separated into 3 folders
----'DC Markings' includes reviewer data for DC coupled seizures:
--------Marking data for Reviewer 1
--------Marking data for Reviewer 2
--------Marking data for Reviewer 3
--------Marking data for Reviewer 1, but collected at a later time (2nd)

----'No DC Markings' includes reviewer data for non-DC coupled seizures:
--------Marking data for Reviewer 1
--------Marking data for Reviewer 2
--------Marking data for Reviewer 3
--------Marking data for Reviewer 1, but collected at a later time (2nd)

----'Simulation Markings' includes reviewer data for simulated seizures:
--------Marking data for Reviewer 1
--------Marking data for Reviewer 2
--------Marking data for Reviewer 3
--------The ground truth labels. This ground truth is known, as these seizure were generated manually. 


