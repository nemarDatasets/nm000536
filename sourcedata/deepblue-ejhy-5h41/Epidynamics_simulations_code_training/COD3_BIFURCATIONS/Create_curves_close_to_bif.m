% creates curves to simulate bifurcations

%% ONSETS

% SN

P1=[0.3223,0.0583,0.2296]; % point on supH
P2=[0.3551,0.0702,0.1703]; % point on SHl

close_to_SN=Curve_close_to_bif_curve(P1,P2,'');

% SN without jump

P1=[0.3808,0.087,-0.086]; % point on SHb
P2=[0.1767,0.02647,-0.3579]; % point on SHr

close_to_SN_nojump=Curve_close_to_bif_curve(P1,P2,'');

% SNIC

P2=[0.3779,0.0849,-0.1001]; % point on SHb
P1=[0.3551,0.0702,0.1703]; % point on SHl

close_to_SNIC_onset=Curve_close_to_bif_curve(P1,P2,'');

% 'onset_supH'

P1=[0.2915,-0.0606,0.2671]; % point on SNl
P2=[0.3057,0.1361,0.2173]; % point on 

close_to_supH_onset=Curve_close_to_bif_curve(P1,P2,'');

% subH
    % enters in bistability zone at [0.1093,-0.01417,-0.3845]
P2=[0.3049,0.06479,-0.2507]; % point on SNr_LCb
P1=[-0.1811,-0.1008,-0.3421]; % point on FLC

close_to_subH=Curve_close_to_bif_curve(P1,P2,'subH');

%% OFFSETS

% SNIC

P1=[0.3467,0.1126,0.1623];
P2=[0.3774,0.1226,-0.0417];

close_to_SNIC_offset=Curve_close_to_bif_curve(P1,P2,'');

% SH

P1=[0.3128,-0.05893,0.2423];
P2=[0.3461,0.07838,0.1845];

close_to_SH=Curve_close_to_bif_curve(P1,P2,'');

% supH offset

P1=[0.3197,-0.0566,0.2337];
P2=[0.3291,0.0727,0.2155];

close_to_supH_offset=Curve_close_to_bif_curve(P1,P2,'');

% FLC

P1=[-0.2683,-0.0872,-0.2821];
P2=[0.2361,0.0157,-0.3225];

close_to_FLC=Curve_close_to_bif_curve(P1,P2,'FLC');


