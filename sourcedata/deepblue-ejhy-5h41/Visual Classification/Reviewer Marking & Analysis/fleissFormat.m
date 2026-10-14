function matr = fleissFormat(markings, NumberReviewers, classN)
%This code takes classification data from multiple reviewers, formats them to
%work with the 'fleiss' function
% markings - vector of reviewer markings. Ex. [reviewer1, reviewer2, reviewer3]
% NumberReviewerrs - # of reviewers to correctly splice the markings vector
% classN - Number of bifurcation categories being tested

L = length(markings);
N = L/NumberReviewers;
if (N - floor(N)) > 0
    error('Markings per Reviewer are not the same')
end

I = 1:N;
I = repmat(I,[1,3]);

% Fleiss Input Formatting
matr = zeros(N,classN);
for i = 1:L
    matr(I(i),markings(i)) = matr(I(i),markings(i))+1;
end


