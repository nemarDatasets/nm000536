% Instructions
% 1) Run the section "Path Information" first, as it specifies the locations
%    the data and the parameters needed for feature extraction.
% 
% 2) Read through the headings of each section of the code
% 
% 3) Execute the code in the specific section you want to see the statistics for
%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
% Contents:
% 1) Simulation vs Ground Truth Markings
% 1a) Onset
% 1b) Offset
% 
% 2) Simulation vs Reviewer Majority Vote Markings
% 2a) Onset
% 2b) Offset
% 
% 3) DC - Real Data
% 3a) Onset
% 3b) Offset
% 
% 4) No DC - Real Data
% 4a) Onset
% 4b) Offset
%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
%%
% Path Information
% Please run this section first to set up your directories.
dcpath = '..\..\Visual Classification\Reviewer Marking & Analysis\DC Markings';
nodcpath = '..\..\Visual Classification\Reviewer Marking & Analysis\No DC Markings';
simpath = '..\..\Visual Classification\Reviewer Marking & Analysis\Simulation Markings';
addpath(dcpath)
addpath(nodcpath)
addpath(simpath)

%%
%
%
%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
% Simulation - Ground Truth
%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
%
%
%%
%%%%%%%%%%
% Onset %
%%%%%%%%%%
clear all; clc;

% Labels
tmp = load('onsetAll_GroundTruth.mat');
labels = tmp.GroundTruth';

% Features
load('features_sim_onset.mat')
X = features(:,2:end); %Removes identifier
Xn = (X - mean(X))./std(X);

% Bootstrap
[pval, devTrue, devPerm] = bootstrap(Xn,labels,10000); pval
save('stats_sim_onset_gt.mat', 'pval', 'devTrue', 'devPerm')
%%
%%%%%%%%%%
% Offset %
%%%%%%%%%%
clear all; clc;

% Labels
tmp = load('offsetAll_GroundTruth.mat');
labels = tmp.GroundTruth';

% Features
load('features_sim_offset.mat')
X = features(:,2:end); %Removes identifier
Xn = (X - mean(X))./std(X);

% Bootstrap
[pval, devTrue, devPerm] = bootstrap(Xn,labels,10000); pval
save('stats_sim_offset_gt.mat', 'pval', 'devTrue', 'devPerm')
%%
%
% 
%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
% Simulation - Reviewer Majority Vote Markings
%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
%
%
%%
%%%%%%%%%
% Onset %
%%%%%%%%%
clear all; clc;

% Labels
r1 = load('onsetResults_sim.Reviewer1.mat');
r2 = load('onsetResults_sim.Reviewer2.mat');
r3 = load('onsetResults_sim.Reviewer3.mat');
markings = [r1.label', r2.label', r3.label'];
[MV_Labels, I_Agreement] = computeMV(markings);
labels = MV_Labels;

% Features
load('features_sim_onset.mat')
X = features(I_Agreement,2:end); 
Xn = (X - mean(X))./std(X);

% Bootstrap
[pval, devTrue, devPerm] = bootstrap(Xn,labels,10000); pval
save('stats_sim_onset_mv.mat', 'pval', 'devTrue', 'devPerm')
%%
%%%%%%%%%
% Offset %
%%%%%%%%%
clear all; clc;

% Labels
r1 = load('offsetResults_sim.Reviewer1.mat');
r2 = load('offsetResults_sim.Reviewer2.mat');
r3 = load('offsetResults_sim.Reviewer3.mat');
markings = [r1.label', r2.label', r3.label'];
[MV_Labels, I_Agreement] = computeMV(markings);
labels = MV_Labels;

% Features
load('features_sim_offset.mat')
X = features(I_Agreement,2:end); 
Xn = (X - mean(X))./std(X);

% Bootstrap
[pval, devTrue, devPerm] = bootstrap(Xn,labels,10000); pval
save('stats_sim_offset_mv.mat', 'pval', 'devTrue', 'devPerm')
%%
%
%
%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
% DC - Real Data
%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
%
%
%%
%%%%%%%%%
% Onset %
%%%%%%%%%
clear all; clc;

% Labels
r1 = load('onsetResults_DC.Reviewer1.mat');
r2 = load('onsetResults_DC.Reviewer2.mat');
r3 = load('onsetResults_DC.Reviewer3.mat');
markings = [r1.label', r2.label', r3.label'];
[MV_Labels, I_Agreement] = computeMV(markings);
labels = MV_Labels;

% Features
load('features_DC_onset.mat')
X = features(I_Agreement,2:end); 
Xn = (X - mean(X))./std(X);

% Bootstrap
[pval, devTrue, devPerm] = bootstrap(Xn,labels,10000); pval
save('stats_dc_onset.mat', 'pval', 'devTrue', 'devPerm')
%%
%%%%%%%%%
% Offset %
%%%%%%%%%
clear all; clc;

% Labels
r1 = load('offsetResults_DC.Reviewer1.mat');
r2 = load('offsetResults_DC.Reviewer2.mat');
r3 = load('offsetResults_DC.Reviewer3.mat');
markings = [r1.label', r2.label', r3.label'];
[MV_Labels, I_Agreement] = computeMV(markings);
labels = MV_Labels;

% Features
load('features_DC_offset.mat')
X = features(I_Agreement,2:end); 
Xn = (X - mean(X))./std(X);

% Bootstrap
[pval, devTrue, devPerm] = bootstrap(Xn,labels,10000); pval
save('stats_dc_offset.mat', 'pval', 'devTrue', 'devPerm')
%%
%
%
%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
% NO DC - Real Data
%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
%
%
%%
%%%%%%%%%
% Onset %
%%%%%%%%%
%clear all; clc;

% Labels
r1 = load('onsetResults_noDC.Reviewer1.mat');
r2 = load('onsetResults_noDC.Reviewer2.mat');
r3 = load('onsetResults_noDC.Reviewer3.mat');
% Combine SubH with SN, due to no DC differentiation
r1.label(r1.label == 4) = 1;
r2.label(r2.label == 4) = 1;
r3.label(r3.label == 4) = 1;
markings = [r1.label', r2.label', r3.label'];
[MV_Labels, I_Agreement, I_bad] = computeMV(markings);
labels = MV_Labels;

% Features
load('features_noDC_onset.mat')
X = features(I_Agreement,2:end); 
Xn = (X - mean(X))./std(X);

% Bootstrap
[pval, devTrue, devPerm] = bootstrap(Xn,labels,10000); pval
save('stats_noDC_onset.mat', 'pval', 'devTrue', 'devPerm')

%%
%%%%%%%%%%
% Offset %
%%%%%%%%%%
clear all; clc;

% Labels
r1 = load('offsetResults_noDC.Reviewer1.mat');
r2 = load('offsetResults_noDC.Reviewer2.mat');
r3 = load('offsetResults_noDC.Reviewer3.mat');
% Combine SNIC with SH, since no DC differentiation
r1.label(r1.label == 2) = 1;
r1.label(r1.label == 3) = 2;
r1.label(r1.label == 4) = 3;
r2.label(r2.label == 2) = 1;
r2.label(r2.label == 3) = 2;
r2.label(r2.label == 4) = 3;
r3.label(r3.label == 2) = 1;
r3.label(r3.label == 3) = 2;
r3.label(r3.label == 4) = 3;
markings = [r1.label', r2.label', r3.label'];
[MV_Labels, I_Agreement] = computeMV(markings);
labels = MV_Labels;

% Features
load('features_noDC_offset.mat')
X = features(I_Agreement,2:end); 
Xn = (X - mean(X))./std(X);

% Bootstrap
[pval, devTrue, devPerm] = bootstrap(Xn,labels,10000); pval
save('stats_noDC_offset.mat', 'pval', 'devTrue', 'devPerm')