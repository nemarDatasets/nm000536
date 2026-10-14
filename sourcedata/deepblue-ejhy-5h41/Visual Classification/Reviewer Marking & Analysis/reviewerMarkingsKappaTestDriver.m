% Instructions
% 1) Run the first section 'Path Information' to set up your data directories
% 
% 2) Read through the headings of each section of the code
% 
% 3) Execute the code in the specific section you want to see the statistics for
%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
% Contents:
% 1) Onset
% 1a) DC - real data
% 1b) No DC - real data
% 1c) Simulated data
%
% 2) Offset
% 2a) DC - real data
% 2b) No DC - real data
% 2c) Simulated data
%
% 3) Intra-reviewer variability (all real data)
% 3a) DC - onset
% 3b) DC - offset
% 3c) No DC - onset
% 3d) No DC - offset
%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
% Path Information
dcpath = '.\DC Markings';
nodcpath = '.\No DC Markings';
simpath = '.\Simulation Markings';
addpath(dcpath)
addpath(nodcpath)
addpath(simpath)

alpha = 0.05;
BC = 2+2+2+4; % Two tests DC, Two tests No DC, Two tests Sim, Four intravariablity tests
new_alpha = alpha/BC;
%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
%%

%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
% Onset
%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%


% DC - Real Data

clearvars -except new_alpha; clc;
r1 = load('onsetResults_DC.Reviewer1.mat');
r2 = load('onsetResults_DC.Reviewer2.mat');
r3 = load('onsetResults_DC.Reviewer3.mat');
markings = [r1.label, r2.label, r3.label];

classNumber = 4;
NumberOfReviewers = 3;

matr = fleissFormat(markings, NumberOfReviewers, classNumber);
p = fleiss(matr,new_alpha)

%%

% No DC - Real Data

clearvars -except new_alpha; clc;
r1 = load('onsetResults_noDC.Reviewer1.mat');
r2 = load('onsetResults_noDC.Reviewer2.mat');
r3 = load('onsetResults_noDC.Reviewer3.mat');

% Combine SubH with SN, due to no DC differentiation
r1.label(r1.label == 4) = 1;
r2.label(r2.label == 4) = 1;
r3.label(r3.label == 4) = 1;

markings = [r1.label, r2.label, r3.label];

classNumber = 3;
NumberOfReviewers = 3;

matr = fleissFormat(markings, NumberOfReviewers, classNumber);
p = fleiss(matr,new_alpha)


%%

% Sim

clearvars -except new_alpha; clc;
r1 = load('onsetResults_sim.Reviewer1.mat');
r2 = load('onsetResults_sim.Reviewer2.mat');
r3 = load('onsetResults_sim.Reviewer3.mat');
markings = [r1.label, r2.label, r3.label];

classNumber = 4;
NumberOfReviewers = 3;

matr = fleissFormat(markings, NumberOfReviewers, classNumber);
p = fleiss(matr,new_alpha)


%%
%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
% Offset
%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
%%

% DC - Real Data
clearvars -except new_alpha; clc;
r1 = load('offsetResults_DC.Reviewer1.mat');
r2 = load('offsetResults_DC.Reviewer2.mat');
r3 = load('offsetResults_DC.Reviewer3.mat');
markings = [r1.label, r2.label, r3.label];

classNumber = 4;
NumberOfReviewers = 3;

matr = fleissFormat(markings, NumberOfReviewers, classNumber);
p = fleiss(matr,new_alpha)

%%

% No DC - Real Data

clearvars -except new_alpha; clc;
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

markings = [r1.label, r2.label, r3.label];

classNumber = 3;
NumberOfReviewers = 3;

matr = fleissFormat(markings, NumberOfReviewers, classNumber);
p = fleiss(matr,new_alpha)


%%

% Sim

clearvars -except new_alpha; clc;
r1 = load('offsetResults_sim.Reviewer1.mat');
r2 = load('offsetResults_sim.Reviewer2.mat');
r3 = load('offsetResults_sim.Reviewer3.mat');
markings = [r1.label, r2.label, r3.label];

classNumber = 4;
NumberOfReviewers = 3;

matr = fleissFormat(markings, NumberOfReviewers, classNumber);
p = fleiss(matr,new_alpha)

%%

%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
% Intra-reviewer variability
%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%

%%

% DC - Onset
clearvars -except new_alpha; clc;
r1 = load('onsetResults_DC.Reviewer1.mat');
r2 = load('onsetResults_DC.Reviewer1_2nd.mat');
markings = [r1.label, r2.label];

classNumber = 4;
NumberOfReviewers = 2;

matr = fleissFormat(markings, NumberOfReviewers, classNumber);
p = fleiss(matr,new_alpha)
sum(r1.label == r2.label)/length(r1.label)*100 % Percent same 

%%

% DC - Offset
clearvars -except new_alpha; clc;
r1 = load('offsetResults_DC.Reviewer1.mat');
r2 = load('offsetResults_DC.Reviewer1_2nd.mat');
markings = [r1.label, r2.label];

classNumber = 4;
NumberOfReviewers = 2;

matr = fleissFormat(markings, NumberOfReviewers, classNumber);
p = fleiss(matr,new_alpha)
sum(r1.label == r2.label)/length(r1.label)*100 % Percent same 

%%

% No DC - Onset
clearvars -except new_alpha; clc;
r1 = load('onsetResults_noDC.Reviewer1.mat');
r2 = load('onsetResults_noDC.Reviewer1_2nd.mat');

% Combine SubH with SN, due to no DC differentiation
r1.label(r1.label == 4) = 1;
r2.label(r2.label == 4) = 1;
markings = [r1.label, r2.label];

classNumber = 3;
NumberOfReviewers = 2;

matr = fleissFormat(markings, NumberOfReviewers, classNumber);
p = fleiss(matr,new_alpha)
sum(r1.label == r2.label)/length(r1.label)*100 % Percent same 

%%

% No DC - Offset
clearvars -except new_alpha; clc;
r1 = load('offsetResults_noDC.Reviewer1.mat');
r2 = load('offsetResults_noDC.Reviewer1_2nd.mat');

% Combine SNIC with SH, since no DC differentiation
r1.label(r1.label == 2) = 1;
r1.label(r1.label == 3) = 2;
r1.label(r1.label == 4) = 3;
r2.label(r2.label == 2) = 1;
r2.label(r2.label == 3) = 2;
r2.label(r2.label == 4) = 3;
markings = [r1.label, r2.label];

classNumber = 3;
NumberOfReviewers = 2;

matr = fleissFormat(markings, NumberOfReviewers, classNumber);
p = fleiss(matr,new_alpha)
sum(r1.label == r2.label)/length(r1.label)*100 % Percent same 











