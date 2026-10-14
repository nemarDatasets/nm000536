%For a given waveform, extract the absolute peak to trough differences.
%This requires a predefined selection of top or bottom peaks as reference
%for window sizing.  The size of the window is defined as half the distance
%between two peaks (this may be different for left and right portion of the
%window)
%@Param: (all_tvec/all_avec) Does not mean the entire waveform but just the
%waveform containing all of the peaks of interest
%@Param: (peak_loc/peaks) Predefined upper or lower peaks found within the
%waveform you passed in
%@Return: (abs_tvec) Vector of cumulative window sizes as a pseudo time
%vector
%@Return: (abs_avec) Vector of peak to trough differences
function [abs_tvec,abs_avec] = absAmplitudeFinder(all_tvec,all_avec, peak_loc,peaks)

MINLOC = [];
MINP = [];
all_tvec = all_tvec-all_tvec(1);

spacer = (peak_loc(2,1)-peak_loc(1,1))/2;
startTime = peak_loc(1,1)-spacer;
if(startTime < 0); startTime = 0; end
endTime = peak_loc(1,1)+ spacer;
peakPoint = peaks(1,1);
minPoint = min(all_avec(find(all_tvec >= startTime & all_tvec <= endTime)));
%%%
mlocs = all_tvec(all_avec == minPoint);
mlocs = mlocs(mlocs>= startTime & mlocs<= endTime);
mlocs = mlocs(1);
MINLOC(end+1,1) = mlocs;
MINP(end+1,1) = minPoint;
%%%

amp = abs(peakPoint-minPoint);

abs_tvec = [0; startTime];
abs_avec = [amp];

for idx = 2:(length(peaks)-1)
    startTime = endTime;
    spacer = (peak_loc(idx+1,1)-peak_loc(idx,1))/2;
    endTime = peak_loc(idx,1) + spacer;
    minPoint = min(all_avec(find(all_tvec >= startTime & all_tvec <= endTime)));
    %%%
    mlocs = all_tvec(all_avec == minPoint);
    mlocs = mlocs(mlocs>= startTime & mlocs<= endTime);
    mlocs = mlocs(1);
    MINLOC(end+1,1) = mlocs;
    MINP(end+1,1) = minPoint;
    %%%
    peakPoint = peaks(idx,1);
    amp = abs(peakPoint-minPoint);
    abs_tvec(end+1,1) = startTime;
    abs_avec(end+1,1) = amp;
end

startTime = endTime;
endTime = peak_loc(end,1) + spacer;
minPoint = min(all_avec(find(all_tvec>= startTime & all_tvec <= endTime)));
peakPoint = peaks(end,1);
amp = abs(peakPoint-minPoint);
abs_avec(end+1,1) = amp;
%%%
mlocs = all_tvec(all_avec == minPoint);
mlocs = mlocs(mlocs>= startTime & mlocs<= endTime);
mlocs = mlocs(1);
MINLOC(end+1,1) = mlocs;
MINP(end+1,1) = minPoint;
%%%

% figure(3)
% plot(all_tvec,all_avec,MINLOC,MINP,'x',peak_loc,peaks,'d');
% figure(4)
% plot(abs_tvec,abs_avec,'x');
% pause;
