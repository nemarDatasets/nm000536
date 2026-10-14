% Instructions
% 1) Run the section "Path Information" first, as it specifies the locations
%    the data and the parameters needed for feature extraction.
% 
% 2) Read through the headings of each section of the code
% 
% 3) Execute the code in the specific section you would like features for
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
%%
% Path Information
% Please run this section first to set up your directories.
clear all;clc;
dataPath = '..\Data';
paramPath = '..\Parameters';
addpath(dataPath)
addpath(paramPath)
%%
%
%
%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
% Simulation Data
%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
%
%
%%
%%%%%%%%%
% Onset %
%%%%%%%%%
clear all; clc;
load('onsetAll_noise_SteveStyle.mat')
load('SAW_sim_onset.mat')
load('peakfindParameters_Sim.mat')
features = [];
for i = 1:240
    temp = featureExtraction(waveforms{i}', fs(i), SAW(i,:), params(i,:), 'onset', 1, 'sim');
    features = [features; temp];
end
save('features_sim_onset.mat', 'features')
%%
%%%%%%%%%%
% Offset %
%%%%%%%%%%
clear all; clc;
load('offsetAll_noise_SteveStyle.mat')
load('SAW_sim_offset.mat')
load('peakfindParameters_Sim.mat')
features = [];
for i = 1:240
    temp = featureExtraction(waveforms{i}', fs(i), [0 0 SAW(i,:)], params(i,:), 'offset', 1, 'sim');
    features = [features; temp];
end
save('features_sim_offset.mat', 'features')
%%
%
%
%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
% No DC
%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
%
%
%%
% Load Data
clear all; clc;
load('noDC_All_SteveStyle.mat') 
load('SAW_times_noDC.mat') 
load('peakfindParameters_noDC.mat') 
%%
%%%%%%%%%
% Onset %
%%%%%%%%%
features = [];
for i = 1:69
    temp = featureExtraction(waveforms{i}, fs(i), SAW(i,:), params(i,:), 'onset', 0, 'real');
    features = [features; temp];
end
save('features_noDC_onset.mat', 'features')
%%
%%%%%%%%%%
% Offset %
%%%%%%%%%%
features = [];
for i = 1:69
    temp = featureExtraction(waveforms{i}, fs(i), SAW(i,:), params(i,:), 'offset', 0, 'real');
    features = [features; temp];
end
save('features_noDC_offset.mat', 'features')
%%
%
%
%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
% DC
%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
%
%
%%
%%%%%%%%%
% Onset %
%%%%%%%%%
clear all; clc;
load('DC_Coupled_onsetAll_SteveStyle.mat')
load('SAW_times_DC.mat') 
load('peakfindParameters_DC.mat') 
features = [];
for i = 1:51
    temp = featureExtraction(waveforms{i}, fs(i), SAW(i,:), params(i,:), 'onset', 1, 'real');
    features = [features; temp];
end
save('features_DC_onset.mat', 'features')
%%
%%%%%%%%%%
% Offset %
%%%%%%%%%%
clear all; clc;
load('DC_Coupled_offsetAll_SteveStyle.mat') 
load('SAW_times_DC.mat') 
load('peakfindParameters_DC.mat') 
features = [];
for i = 1:51
    temp = featureExtraction(waveforms{i}, fs(i), SAW(i,:), params(i,:), 'offset', 1, 'real');
    features = [features; temp];
end
save('features_DC_offset.mat', 'features')

