%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
% This script loads all relevant metadata information and seizure dynamics
% classification, and compares them using contingency tables. 
%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
%Table of Contents
%%%
%- Age vs DC onset
%- Age vs DC offset
%- Age vs No DC onset
%- Age vs No DC offset
%- Age vs Perucca classification
%%%
%- Pathology vs DC onset
%- Pathology vs DC offset
%- Pathology vs No DC onset
%- Pathology vs No DC offset
%- Pathology vs Perucca classification
%%%
%- Location vs DC onset
%- Location vs DC offset
%- Location vs No DC onset
%- Location vs No DC offset
%- Location vs Perucca classification
%%%
%- Sex vs DC onset
%- Sex vs DC offset
%- Sex vs No DC onset
%- Sex vs No DC offset
%- Sex vs Perucca classification
%%%
%- Perucca classification vs DC onset
%- Perucca classification vs DC offset
%- Perucca classification vs No DC onset
%- Perucca classification vs No DC offset
%%%
%- DC onset vs DC offset
%- No DC onset vs No DC offset
%%%
%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
clear all; clc;

% Path Information
dcMarkingsPath = '..\Visual Classification\Reviewer Marking & Analysis\DC Markings';
nodcMarkingsPath = '..\Visual Classification\Reviewer Marking & Analysis\No DC Markings';
codepath = '..\Data Analysis\Code';
dataPath = '..\Data Analysis\Data';
addpath(dcMarkingsPath)
addpath(nodcMarkingsPath)
addpath(codepath)
addpath(dataPath)

% Load Data

%%% Metadata
[a,b,c] = xlsread('Metadata.xlsx');
perucca = a(:,1);
age = a(:,6);
id = a(:,8);
dc = a(:,10);
nodc = a(:,9);
goodonset = a(:,11);
goodoffset = a(:,12);

%%% Labels
r1 = load('onsetResults_DC.Reviewer1.mat');
r2 = load('onsetResults_DC.Reviewer2.mat');
r3 = load('onsetResults_DC.Reviewer3.mat');
markings = [r1.label', r2.label', r3.label'];
[MV_Labels, I_Agreement, I_remove] = computeMV(markings);
DC_onsetLabels = MV_Labels;
DC_onsetBad = I_remove;
temp = load('DC_Coupled_onsetAll_SteveStyle.mat')
DC_onsetNames = temp.names;

r1 = load('offsetResults_DC.Reviewer1.mat');
r2 = load('offsetResults_DC.Reviewer2.mat');
r3 = load('offsetResults_DC.Reviewer3.mat');
markings = [r1.label', r2.label', r3.label'];
[MV_Labels, I_Agreement, I_remove] = computeMV(markings);
DC_offsetLabels = MV_Labels;
DC_offsetBad = I_remove;
temp = load('DC_Coupled_offsetAll_SteveStyle.mat');
DC_offsetNames = temp.names;

r1 = load('onsetResults_noDC.Reviewer1.mat');
r2 = load('onsetResults_noDC.Reviewer2.mat');
r3 = load('onsetResults_noDC.Reviewer3.mat');
% Combine SubH with SN, due to no DC differentiation
r1.label(r1.label == 4) = 1;
r2.label(r2.label == 4) = 1;
r3.label(r3.label == 4) = 1;
markings = [r1.label', r2.label', r3.label'];
[MV_Labels, I_Agreement, I_remove] = computeMV(markings);
noDC_onsetLabels = MV_Labels;
noDC_onsetBad = I_remove;
temp = load('noDC_All_SteveStyle.mat');
noDC_names = temp.names;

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
[MV_Labels, I_Agreement, I_remove] = computeMV(markings);
noDC_offsetLabels = MV_Labels;
noDC_offsetBad = I_remove;


%%
%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
% Age
%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%

%%%%%%%%%
%  DC   %
%%%%%%%%%

% Onset %
clc
data = [];
use = find(dc == 1 & goodonset == 1);
available = [DC_onsetNames{:}]';
available(DC_onsetBad) = []; % Remove non-majority votes
labels = DC_onsetLabels;

for i = 1:length(use)
    idx = find(available == id(use(i)));
    if ~isempty(idx)
        data = [data; age(use(i)), labels(idx)]; 
    end
end
X1 = ageCategory(data);
X1(X1(:,1) == 0,:) = [];
onsetAge = X1;
onsetAge(onsetAge(:,2) == 4,2) = 1; % if SubH, then make SN
[tbl,~,p] = crosstab(X1(:,2), X1(:,1))

% Offset %
data = [];
use = find(dc == 1 & goodoffset == 1);
available = [DC_offsetNames{:}]';
available(DC_offsetBad) = []; % Remove non-majority votes
labels = DC_offsetLabels;

for i = 1:length(use)
    idx = find(available == id(use(i)));
    if ~isempty(idx)
        data = [data; age(use(i)), labels(idx)]; 
    end
end
X2 = ageCategory(data);
X2(X2(:,1) == 0,:) = [];
offsetAge = X2;
offsetAge(offsetAge(:,2) == 2,2) = 1; % if SNIC, then SH
offsetAge(offsetAge(:,2) == 3,2) = 2; 
offsetAge(offsetAge(:,2) == 4,2) = 3; 
[tbl,~,p] = crosstab(X2(:,2), X2(:,1)) 
%%
%%%%%%%%%%%%
%  No DC   %
%%%%%%%%%%%%

% Onset %
clc
data = [];
use = find(nodc == 1 & goodonset == 1);
available = [noDC_names{:}]';
available(noDC_onsetBad) = []; % Remove non-majority votes
labels = noDC_onsetLabels;

for i = 1:length(use)
    idx = find(available == id(use(i)));
    if ~isempty(idx)
        data = [data; age(use(i)), labels(idx)]; 
    end
end
X1 = ageCategory(data);
X1(X1(:,1) == 0,:) = [];
X1 = [X1; onsetAge];
[tbl,~,p] = crosstab(X1(:,2), X1(:,1))

% Offset %
data = [];
use = find(nodc == 1 & goodoffset == 1);
available = [noDC_names{:}]';
available(noDC_offsetBad) = []; % Remove non-majority votes
labels = noDC_offsetLabels;

for i = 1:length(use)
    idx = find(available == id(use(i)));
    if ~isempty(idx)
        data = [data; age(use(i)), labels(idx)]; 
    end
end
X2 = ageCategory(data);
X2(X2(:,1) == 0,:) = [];
X2 = [X2; offsetAge];
[tbl,~,p] = crosstab(X2(:,2), X2(:,1))
%%
%%%%%%%%%%%%
% Perucca %
%%%%%%%%%%%%
clc
data = [];
perucca2 = perucca;%
for i = 1:length(id)
    if age(i) ~= 0
        data = [data; age(i), perucca2(i)];
    end
end
X = ageCategory(data);
[tbl,~,p] = crosstab(X(:,2), X(:,1)) 

%%
%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
% Pathology
%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%

%cd = 1, gas = 2, tumor = 3, o = 4
path = [];
b2 = b;
b2(1,:) = [];

perucca2 = perucca;%
for i = 1:length(b2)
    temp1 = b2{i,5}; %path 1
    temp2 = b2{i,6}; %path 2
    if length(temp1) ~= 0
        path = [path; length(temp1) id(i) nodc(i) dc(i) perucca2(i)];
        if length(temp2) ~= 0
            path = [path; length(temp2) id(i) nodc(i) dc(i) perucca2(i)];
        end
    end
end
path(path(:,1) == 1,1) = 104;
path(path(:,1) == 2, 1) = 101;
path(path(:,1) == 3, 1) = 102;
path(path(:,1) == 5, 1) = 103;
path(:,1) = path(:,1) - 100;
path(find(isnan(path(:,2))),:) = [];

%%

%%%%%%%%%
%  DC   %
%%%%%%%%%

path2 = path;
path2(path(:,4) ~= 1,:) = [];

% Onset %
clc
data = [];
available = [DC_onsetNames{:}]';
available(DC_onsetBad) = []; % Remove non-majority votes
labels = DC_onsetLabels;
for i = 1:size(path2,1)
    idx = find(available == path2(i,2));
    if ~isempty(idx)
        data = [data; path2(i,1), labels(idx)]; 
    end
end
onsetTemp = data;
onsetTemp(onsetTemp(:,2) == 4,2) = 1; % if SubH, then make SN
[tbl,~,p] = crosstab(data(:,2), data(:,1))  

% Offset %
data = [];
available = [DC_offsetNames{:}]';
available(DC_offsetBad) = []; %no majority vote
labels = DC_offsetLabels;
for i = 1:size(path2,1)
    idx = find(available == path2(i,2));
    if ~isempty(idx)
        data = [data; path2(i,1), labels(idx)]; 
    end
end
offsetTemp = data;
offsetTemp(offsetTemp(:,2) == 2,2) = 1; % if SNIC, then SH
offsetTemp(offsetTemp(:,2) == 3,2) = 2; 
offsetTemp(offsetTemp(:,2) == 4,2) = 3;
[tbl,~,p] = crosstab(data(:,2), data(:,1))
%%

%%%%%%%%%%%%
%  No DC   %
%%%%%%%%%%%%

path2 = path;
path2(path(:,3) ~= 1,:) = [];

% Onset %
clc
data = [];
available = [noDC_names{:}]';
available(noDC_onsetBad) = []; % Remove non-majority votes
labels = noDC_onsetLabels;
for i = 1:size(path2,1)
    idx = find(available == path2(i,2));
    if ~isempty(idx)
        data = [data; path2(i,1), labels(idx)]; 
    end
end
data = [data; onsetTemp];
[tbl,~,p] = crosstab(data(:,2), data(:,1)) 

% Offset %
data = [];
available = [noDC_names{:}]';
available(noDC_offsetBad) = []; % Remove non-majority votes
labels = noDC_offsetLabels;
for i = 1:size(path2,1)
    idx = find(available == path2(i,2));
    if ~isempty(idx)
        data = [data; path2(i,1), labels(idx)]; 
    end
end
data = [data; offsetTemp];
[tbl,~,p] = crosstab(data(:,2), data(:,1))
    

%%
%%%%%%%%%%%%
% perucca %
%%%%%%%%%%%%

data = [path(:,1) path(:,5)];
[tbl,~,p] = crosstab(data(:,2), data(:,1))

%%
%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
% Location
%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%

% Location

%cd = 1, gas = 2, tumor = 3, o = 4
loc = [];
b2 = b;
b2(1,:) = [];

perucca2 = perucca;
for i = 1:length(b2)
    temp1 = b2{i,3}; %loc 1
    temp2 = b2{i,4}; %loc 2
    if length(temp1) ~= 0
        loc = [loc; length(temp1) id(i) nodc(i) dc(i) perucca2(i)];
        if length(temp2) ~= 0
            loc = [loc; length(temp2) id(i) nodc(i) dc(i) perucca2(i)];
        end
    end
end
% temporal = 1, frontal = 2, occipital = 3, parietal = 4 
loc(loc(:,1) == 4) = 101;
loc(loc(:,1) == 5) = 102;
loc(loc(:,1) == 2) = 103;
loc(loc(:,1) == 3) = 104;
loc(:,1) = loc(:,1) - 100;
loc(find(isnan(loc(:,2))),:) = [];


%%

%%%%%%%%%
%  DC   %
%%%%%%%%%
path = loc;
path2 = path;
path2(path(:,4) ~= 1,:) = [];

% Onset %
clc
data = [];
available = [DC_onsetNames{:}]';
available(DC_onsetBad) = []; % Remove non-majority votes
labels = DC_onsetLabels;
for i = 1:size(path2,1)
    idx = find(available == path2(i,2));
    if ~isempty(idx)
        data = [data; path2(i,1), labels(idx)]; 
    end
end
onsetTemp = data;
onsetTemp(onsetTemp(:,2) == 4,2) = 1; % if SubH, then make SN
[tbl,~,p] = crosstab(data(:,2), data(:,1))  

% Offset %
data = [];
available = [DC_offsetNames{:}]';
available(DC_offsetBad) = []; % Remove non-majority votes
labels = DC_offsetLabels;
for i = 1:size(path2,1)
    idx = find(available == path2(i,2));
    if ~isempty(idx)
        data = [data; path2(i,1), labels(idx)]; 
    end
end
offsetTemp = data;
offsetTemp(offsetTemp(:,2) == 2,2) = 1; % if SNIC, then SH
offsetTemp(offsetTemp(:,2) == 3,2) = 2; 
offsetTemp(offsetTemp(:,2) == 4,2) = 3; 
[tbl,~,p] = crosstab(data(:,2), data(:,1)) 
%%

%%%%%%%%%%%%
%  No DC   %
%%%%%%%%%%%%

path2 = path;
path2(path(:,3) ~= 1,:) = [];

% Onset %
clc
data = [];
available = [noDC_names{:}]';
available(noDC_onsetBad) = []; % Remove non-majority votes
labels = noDC_onsetLabels;
for i = 1:size(path2,1)
    idx = find(available == path2(i,2));
    if ~isempty(idx)
        data = [data; path2(i,1), labels(idx)]; 
    end
end
data(data(:,2) == 2,:) = [];
data = [data; onsetTemp];
[tbl,~,p] = crosstab(data(:,2), data(:,1)) 

% Offset %
data = [];
available = [noDC_names{:}]';
available(noDC_offsetBad) = []; % Remove non-majority votes
labels = noDC_offsetLabels;
for i = 1:size(path2,1)
    idx = find(available == path2(i,2));
    if ~isempty(idx)
        data = [data; path2(i,1), labels(idx)]; 
    end
end
data = [data; offsetTemp];
[tbl,~,p] = crosstab(data(:,2), data(:,1))
    

%%
%%%%%%%%%%%%
% perucca %
%%%%%%%%%%%%

data = [path(:,1) path(:,5)];
[tbl,~,p] = crosstab(data(:,2), data(:,1)) 

%%
%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
% Sex
%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
%m = 1, f = 2
sex = [];
b2 = b;
b2(1,:) = [];

perucca2 = perucca;%
for i = 1:length(b2)
    temp = b2{i,8}; 
    if length(temp) ~= 0
        if temp == 'm'
            temp2 = 1;
        end
        if temp == 'f'
            temp2 = 2;
        end
        sex = [sex; temp2 id(i) nodc(i) dc(i) perucca2(i)];     
    end
end
%%
%%%%%%%%%
%  DC   %
%%%%%%%%%
path = sex;
path2 = path;
path2(path(:,4) ~= 1,:) = [];

% Onset %
clc
data = [];
available = [DC_onsetNames{:}]';
available(DC_onsetBad) = []; % Remove non-majority votes
labels = DC_onsetLabels;
for i = 1:size(path2,1)
    idx = find(available == path2(i,2));
    if ~isempty(idx)
        data = [data; path2(i,1), labels(idx)]; 
    end
end
onsetTemp = data;
onsetTemp(onsetTemp(:,2) == 4,2) = 1; % if SubH, then make SN
[tbl,~,p] = crosstab(data(:,2), data(:,1))  

% Offset %
data = [];
available = [DC_offsetNames{:}]';
available(DC_offsetBad) = []; %no majority vote
labels = DC_offsetLabels;
for i = 1:size(path2,1)
    idx = find(available == path2(i,2));
    if ~isempty(idx)
        data = [data; path2(i,1), labels(idx)]; 
    end
end
offsetTemp = data;
offsetTemp(offsetTemp(:,2) == 2,2) = 1; % if SNIC, then SH
offsetTemp(offsetTemp(:,2) == 3,2) = 2; 
offsetTemp(offsetTemp(:,2) == 4,2) = 3; 
[tbl,~,p] = crosstab(data(:,2), data(:,1)) 
%%

%%%%%%%%%%%%
%  No DC   %
%%%%%%%%%%%%

path2 = path;
path2(path(:,3) ~= 1,:) = [];

% Onset %
clc
data = [];
available = [noDC_names{:}]';
available(noDC_onsetBad) = []; % Remove non-majority votes
labels = noDC_onsetLabels;
for i = 1:size(path2,1)
    idx = find(available == path2(i,2));
    if ~isempty(idx)
        data = [data; path2(i,1), labels(idx)]; 
    end
end
data = [data; onsetTemp];
[tbl,~,p] = crosstab(data(:,2), data(:,1)) 


% Offset %
data = [];
available = [noDC_names{:}]';
available(noDC_offsetBad) = []; % Remove non-majority votes
labels = noDC_offsetLabels;
for i = 1:size(path2,1)
    idx = find(available == path2(i,2));
    if ~isempty(idx)
        data = [data; path2(i,1), labels(idx)]; 
    end
end
data = [data; offsetTemp];
[tbl,~,p] = crosstab(data(:,2), data(:,1)) 
    

%%
%%%%%%%%%%%%
% perucca %
%%%%%%%%%%%%

data = [path(:,1) path(:,5)];
[tbl,~,p] = crosstab(data(:,2), data(:,1))

%%
%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
% perucca Schemes
%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%

ref = [perucca, id, nodc, dc];

%%%%%%
% DC %
%%%%%%
clc
ref2 = ref;
ref2(ref(:,4) == 0,:) = [];

% Onset vs perucca %
data = [];
available = [DC_onsetNames{:}]';
available(DC_onsetBad) = []; % Remove non-majority votes
labels = DC_onsetLabels;
for i = 1:size(ref2,1)
    idx = find(available == ref2(i,2));
    if ~isempty(idx)
        data = [data; ref2(i,1), labels(idx)]; 
    end
end

onsetTemp = data;
onsetTemp(onsetTemp(:,2) == 4,2) = 1; % if SubH, then make SN
%data(data(:,1) == 0,:) = []; % Remove Unknowns Perucca classifications
[tbl,~,p] = crosstab(data(:,2), data(:,1))  

% Offset vs perucca %
data = [];
available = [DC_offsetNames{:}]';
available(DC_offsetBad) = []; % Remove non-majority votes
labels = DC_offsetLabels;
for i = 1:size(ref2,1)
    idx = find(available == ref2(i,2));
    if ~isempty(idx)
        data = [data; ref2(i,1), labels(idx)]; 
    end
end

offsetTemp = data;
offsetTemp(offsetTemp(:,2) == 2,2) = 1; % if SNIC, then SH
offsetTemp(offsetTemp(:,2) == 3,2) = 2; 
offsetTemp(offsetTemp(:,2) == 4,2) = 3; 
%data(data(:,1) == 0,:) = []; % Remove Unknowns Perucca classifications
[tbl,~,p] = crosstab(data(:,2), data(:,1))  

%%
%%%%%%%%%
% No DC %
%%%%%%%%%
clc
ref2 = ref;
ref2(ref(:,3) == 0,:) = [];

% Onset vs perucca %
data = [];
available = [noDC_names{:}]';
available(noDC_onsetBad) = []; % Remove non-majority votes
labels = noDC_onsetLabels;
for i = 1:size(ref2,1)
    idx = find(available == ref2(i,2));
    if ~isempty(idx)
        data = [data; ref2(i,1), labels(idx)]; 
    end
end
%data(data(:,1) == 0,:) = []; % Remove Unknowns Perucca classifications
data = [data; onsetTemp];
[tbl,~,p] = crosstab(data(:,2), data(:,1))

% Offset vs perucca %
data = [];
available = [noDC_names{:}]';
available(noDC_offsetBad) = []; % Remove non-majority votes
labels = noDC_offsetLabels;
for i = 1:size(ref2,1)
    idx = find(available == ref2(i,2));
    if ~isempty(idx)
        data = [data; ref2(i,1), labels(idx)]; 
    end
end
data = [data; offsetTemp];
%data(data(:,1) == 0,:) = []; % Remove Unknowns Perucca classifications
[tbl,~,p] = crosstab(data(:,2), data(:,1)) 


%%
%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
% Jirsa
%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%

%%%%%%
% DC %
%%%%%%

% Notes
% Due to lack of majority vote on all onset/offset bifurcations, we cannot
% equally pair all seizure. Since #25 was missing from the offset seizures,
% #25 was also removed from the onset seizures. Similarly, #45 was missing
% from onset, so #45 needed to be removed from offset. However, since
% something was already misssing from offset (<45), this changed the
% indexing, so 45-1 was removed.
%

clc
a = DC_onsetLabels;
a(DC_offsetBad) = [];
b = DC_offsetLabels;
b(DC_onsetBad-1) = [];
data = [a b];
temp = data;
temp(temp(:,1) == 4,1) = 1; % if SubH, then make SN
temp(temp(:,2) == 2,2) = 1; % if SNIC, then SH
temp(temp(:,2) == 3,2) = 2;
temp(temp(:,2) == 4,2) = 3; 
[tbl,~,p] = crosstab(data(:,1), data(:,2)) 

%%%%%%%%%
% No DC %
%%%%%%%%%

a = noDC_onsetLabels;
a(noDC_offsetBad-1) = [];
b = noDC_offsetLabels;
b(noDC_onsetBad) = [];
data = [a b];
data = [data; temp];
[tbl,~,p] = crosstab(data(:,1), data(:,2)) 



















