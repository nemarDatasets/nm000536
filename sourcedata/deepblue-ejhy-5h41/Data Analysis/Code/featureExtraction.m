function features = featureExtraction(raw_data, fs, SAW, params, bif, DC, type)
% This function takes in raw seizure data & data parameters and computes
% various feature inspired by invariant bifurcation features.
%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
% Inputs
%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
%
% raw_data: 1xp vector of a seizure waveform with samples 'p'.
%
% fs: Sampling Frequency
%
% SAW: Seizure Analysis Window - 1x4 vector - [onset time start, onset time stop, offset time, start, offset time stop]
%
% params: 1x9 vector of parameters. The 9 parameters are listed in order:
% -Seizure Identifier
% -Onset Upper spike MinPeakProminence
% -Onset Upper spike MinPeakDistance
% -Onset Lower spike MinPeakProminence
% -Onset Lower spike MinPeakDistance
% -Offset Upper spike MinPeakProminence
% -Offset Upper spike MinPeakDistance
% -Offset Lower spike MinPeakProminence
% -Offset Lower spike MinPeakDistance
%
% bif: String indicator for bifurcation direction - 'onset' vs 'offset'
%
% DC: Numerical indicator for DC coupling - 0 vs 1
%
% type: String indicator for simulation/real data - 'sim' vs 'real' 
%
%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
% Outputs
%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
% Seizure identifier
% Features 1 & 2 - normalized upper and lower peak median
% Features 3 - Amplitude trend
% Feature 4 - ISI trend
%
%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
%
%
%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
% Load & Partition Data
%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
dall = highpass(raw_data, 1, fs);
t = (0:(length(dall)-1))/fs;

% Gets time indices
for m = 1:size(SAW,2)
    timeI(m) = find(t > SAW(m),1);     
end


goodbif = 0;
if strcmp(bif, 'onset')
    dbif = dall(timeI(1):timeI(2));
    dBaseline = dall(1:timeI(1));        
    dBaseline_median = median(dBaseline);
    goodbif = 1;
    if DC == 1
        dbif_raw = raw_data(timeI(1):timeI(2));
        dBaseline_raw = raw_data(1:timeI(1));        
        dBaseline_median_raw = median(dBaseline_raw);
    end
end
if strcmp(bif, 'offset')
    dbif = dall(timeI(3):timeI(4));
    dBaseline = dall(timeI(4):end);      
    dBaseline_median = median(dBaseline);
    goodbif = 1;
    if DC == 1
        dbif_raw = raw_data(timeI(3):timeI(4));
        dBaseline_raw = raw_data(timeI(4):end);        
        dBaseline_median_raw = median(dBaseline_raw);
    end
end
if goodbif == 0
    error('Param: Bif - Use either "onset" or "offset"')
end


if strcmp(type, 'sim')
    dseizure = dbif;
    tseizure = t(timeI(1):timeI(2));
    if strcmp(bif, 'offset')
        tseizure = t(timeI(3):timeI(4));
    end
    
else
    dseizure = dall(timeI(1):timeI(4));      
    tseizure = t(timeI(1):timeI(4));
end


%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
% Data Orientation and Spike Information
%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%

% Determine Seizure Orientation
if strcmp(bif, 'onset')
    upper_prom = params(2);
    upper_dis  = params(3);
    lower_prom = params(4);
    lower_dis  = params(5);
end
if strcmp(bif, 'offset')
    upper_prom = params(6);
    upper_dis  = params(7);
    lower_prom = params(8);
    lower_dis  = params(9);
end


[u_peaks, u_peak_loc] = findpeaks(dbif,fs,'MinPeakProminence',upper_prom,'MinPeakDistance',upper_dis);
[l_peaks, l_peak_loc] = findpeaks(-dbif,fs,'MinPeakProminence',lower_prom,'MinPeakDistance',lower_dis);

if DC == 1    
    [u_peaks_raw, u_peak_loc_raw] = findpeaks(dbif_raw,fs,'MinPeakProminence',upper_prom,'MinPeakDistance',upper_dis);
    [l_peaks_raw, l_peak_loc_raw] = findpeaks(-dbif_raw,fs,'MinPeakProminence',lower_prom,'MinPeakDistance',lower_dis);
    upm_raw = median(u_peaks_raw);
    lpm_raw = -median(l_peaks_raw);
end

upm = median(u_peaks);
lpm = -median(l_peaks);
true_peaks = u_peaks;
true_peak_loc = u_peak_loc;
useTopPeaks = 1;
if (abs(lpm - dBaseline_median) > abs(upm - dBaseline_median))
    true_peaks = l_peaks;
    true_peak_loc = l_peak_loc;
    useTopPeaks = 0;
end


% Flip data for offset analysis
if strcmp(bif, 'offset')
    last_time = tseizure(end);  
    tseizure = abs(tseizure(end:-1:1)-last_time);
    dseizure = dseizure(end:-1:1);
    dbif = dbif(end:-1:1);
    last_peak_loc = true_peak_loc(end);
    true_peaks = true_peaks(end:-1:1);
    true_peak_loc = abs(true_peak_loc(end:-1:1) - last_peak_loc);
end

%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
% DC shift features
if DC == 0
    norm_upm = upm - dBaseline_median;
    norm_lpm = lpm - dBaseline_median;

    if (abs(norm_upm)>=abs(norm_lpm))
        norm_lpm = norm_lpm/norm_upm;
        norm_upm = 1;
    else
        norm_upm = -(norm_upm/norm_lpm);
        norm_lpm = -1;
    end
end
if DC == 1
    norm_upm = upm_raw - dBaseline_median_raw;
    norm_lpm = lpm_raw - dBaseline_median_raw;

    if (abs(norm_upm)>=abs(norm_lpm))
        norm_lpm = norm_lpm/norm_upm;
        norm_upm = 1;
    else
        norm_upm = -(norm_upm/norm_lpm);
        norm_lpm = -1;
    end
end

%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
% ISI Feature
isi = diff(true_peak_loc)';
ilincoeff = fit([1:length(isi)]',isi,'poly1');

%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
% Amplitude Feature
if(~useTopPeaks)
    [abs_tvec,abs_avec] = absAmplitudeFinder(tseizure',-dseizure',true_peak_loc',true_peaks');
else
    [abs_tvec,abs_avec] = absAmplitudeFinder(tseizure',dseizure',true_peak_loc',true_peaks');
end

%Flipping the data (this gives a better sqrt fit for the supH data)
reverse_abs_tvec = abs_tvec(end:-1:1);
reverse_abs_tvec = abs(reverse_abs_tvec-reverse_abs_tvec(1));
norm_abs_avec = abs_avec(end:-1:1);
norm_abs_avec = norm_abs_avec-min(norm_abs_avec);
norm_abs_avec = norm_abs_avec/(max(norm_abs_avec));

[alincoeff,alinstat] = fit(reverse_abs_tvec,norm_abs_avec,'poly1');

%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
% Output
name = params(1);
features = [name, norm_upm, norm_lpm, ilincoeff.p1, alincoeff.p1];



end
