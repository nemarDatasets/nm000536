This folder only holds three (3) items:
********************************************************************************************************
1) Metadata.xlsx
-This is the deidentified patient metadata

Sheet 1: Metadata by Subject

Definition of Headers:

"Name": Deidentified patient name from various, international data centers
-Perucca: Seizure onset classification with respect to the Perucca Classification. 
-Perucca classifications were performed by a trained epileptologist. 
-Classifications are defined fully in the following citation:
Perucca et al., "Intracranial electroencephalographic seizure-onset patterns: effect of underlying pathology", Brain 2014: 137; 183-196
doi:10.1093/brain/awt299
-A summary of the classifications is included below:
--0: Trained epileptologist was unable to classify this seizure (not part of Perucca classification)
--1: Low-voltage fact activity
--2: Low-frequency high-amplitude spiking at 0.5-2Hz
--3: Sharp activity at <= 13Hz
--4: Spike-and-wave activity
--5: Burst of high-amplitude polyspikes
--6: Burst suppression 
--7: Delta brush

"SZ Location 1" & "SZ Location 2"
-Clinicians determined that seizures were originating from these locations in the brain.
-If patient had only a single location, it was listed in SZ Location 1
-If patient had two locations, one was listed in SZ Location 1 and the other in SZ Location 2. 
-Differentiation between SZ Location 1 & 2 is only for algorithmic reasons. 
-Patients were not found to have more than two locations, as this dataset focused on focal epilepsy.
-Variable names & meanings:
--front = Frontal lobe
--temp  = Temporal lobe
--par   = Parietal lobe
--oc    = Occipital lobe

"Pathology 1" & "Pathology 2"
-Similar to SZ Location, except this is concerning pathology (i.e. reason for seizures)
-Variables names & meanings:
--tumor = Tumor
--gas   = Gliosis And Sclerosis
--cd    = Cortical Dysplasia
--o     = Other* 
* "Other" includes the following categories: genetic risk, subacute leptomeningitis, perinatal stroke, and subcortical cystic encephalomalacia.

"Age at admission"
-Age of the patient when admitted to the hospital for seizures
-Age = 0 means that no information was provided

"Sex"
-Biological sex
-empty cells specify that no information was given.
-m = male
=f = female

"id"
-Refers to an internal naming convention used to sync seizure classification and metadata

"No DC"
-Binary value indicating the absence of DC coupling. 
-1 means there was no DC coupling.

"DC"
-Binary value indicating the presence of DC coupling.
-1 means there was DC coupling.

"good onset"++
-Binary value indicating that 2 out of 3 reviewers could agree on a seizure onset classification
-"1" indicates 2 out of 3 reviewers agreed, and this metadata was used in the onset analysis

"good offset"++
-Binary value indicating that 2 out of 3 reviewers could agree on a seizure offset classification
-"1" indicates 2 out of 3 reviewrs agreed, and this metadata was used in the offset analysis

++ Reviewers could not find majority agreement on all seizures. If seizures did not have good onset or offset features, then their bifurcation
classes were not used in the statistics. However, statistics were computed on the remaining metadata and Perucca classification.

Sheet 2: No Majority Vote
This table indicates the idx and subseqent names for the onset/offset seizures that at least 2 out of 3 reviewers could not agree upon.

**********************************************************************************************************************
2) metadataStatsDriver.m
This script reads data from "Metadata.xlsx" as well as reviewer marking information, and performs the statistics.
-A table of contents is located a the beginning of the script to showcase the statistics ran throughout the script
-26 comparisons are tested in this script. Therefore, the goal P-value is 0.05/26 = 0.0019.
-Seizure dynamics marking information is located "...\Epidynamics Code Repository\Visual Classification\Reviewer Marking & Analysis\..."
-This script calls the function "ageCategory.m", which is used to segment patient age into 1 of 3 categories (1-20, 21-40, or 41-60).

**********************************************************************************************************************
3) ageCategory.m
-Function is used to segment patient age into 1 of 3 categories (1-20, 21-40, or 41-60).
-Is called by metadataStatsDriver.m

