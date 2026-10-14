function [MV_Labels, I_Agreement, I_remove] = computeMV(markings)
% Description
% Take in markings from multiple reviewers, find the majority vote answers
%
%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
% Input %
%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
% markings - nx3 matrix. N = number of seizure markings, 3 is the number of
% reviewers
%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
% Output %
%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
% MV_Labels - Majority vote labels (i.e. new labels based on majority vote
% agreement
% I_Agreement - Index of seizures were MV agreement was found
% I_remove - Index of seizures that a MV agreement was not found
%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%

% Find majority-wins agreement between reviewers
MV_Labels = [];
for i = 1:size(markings,1)
    [tmp,~,idx] = unique(markings(i,:));
    MV_Labels(i,1) = tmp(mode(idx));
end

% Find where there is no agreement, make index to remove it
for i = 1:size(markings,1)
    u(i) = length(unique(markings(i,:)));
end
bad = find(u == 3);
I_remove = bad;
I_Agreement = 1:length(u);
I_Agreement(bad) = [];
MV_Labels(bad) = [];