function [pval, devTrue, devPerm] = bootstrap(X,L,iter)
%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
% Inputs %
%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
% X - Normalized Features
% L - Labels
% iter - # of permuations tests
%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
% Outputs %
%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
% pval - P-value
% devTrue - deviance measurement of the model given the true labels
% devPerm - deviance measurements of the model given randomize labels
%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%

% Compute True Deviance based on True Labels
[B,devTrue,stats] = mnrfit(X, L); 
devPerm = [];

% Compute "Random Chance" Deviance based on Permutated Labels
for i = 1:iter
    [B,temp,stats] = mnrfit(X,L(randperm(length(L))));
    devPerm(i) = temp;
end

% Percentage of instances the True Deviance was higher than Random Chance
pval = sum(devTrue >= devPerm)/length(devPerm);

