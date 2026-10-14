% creates onset and offset curves from unfolding bifurcation curves

load('bifcurves_all')
% destabilization of resting state ----------------------------------------

% SNr between Cs and P2 (c0, c10s, c11s) - i consider only part of the
% curve close to P2

Cs=267;
P2=164;

SNr_ActiveRest=[fold{1,2}(3:5,P2:223)];
SNr_ActiveRest=[fold{1,2}(3:5,P2:174)];


% SNr between P2 and SNLsr (c2s, c3s)

P2=163;
SNLsr=143;
SNr_LCs=[fold{1,2}(3:5,(SNLsr+3):P2)];

% SNr between SNLbr and TBr (c2b, c4b)

%SNr_LCb=[fold{1,2}(3:5,2:96)];
SNr_LCb=[fold{1,2}(3:5,2:80)];



% subH between TBr and B (c14b, c16b)

subH_all=[hopf_curve{1,2}(3:5,1:416)];
subH_all=[hopf_curve{1,2}(3:5,1:380)];
subH=[hopf_curve{1,2}(3:5,1:146)];

% supH 

supH=[hopf_curve{1,2}(3:5,838:(end-10))];

% SNIC

SNIC=[fold{1,2}(3:5,100:SNLsr)];

% back to resting state ---------------------------------------------------

% SNl between TBl and Cs (c0, c3s, c11s) - i consider only part of the
% curve close to TBl

SNl_ActiveRest=[fold{1,2}(3:5,320:383)];


% SHl (c2s, c10s)

nmax=120;
SHl=[HomTB1{1,2}(3:5,1:117)];

% SHb between DL and SNLsr (c2b, c14b)

%SHb=[HomMiddle{1,2}(3:5,1:106)];
SHb=[HomMiddle{1,2}(3:5,1:80)];

% FLC (c4b, c16b)

FLC=[fold_cycle{1,2,1}(3:5,40:(end-10))];


%% plot

figure
hold on
plot3(SNr_LCb(1,:),SNr_LCb(2,:),SNr_LCb(3,:))
plot3(SNr_LCs(1,:),SNr_LCs(2,:),SNr_LCs(3,:))
plot3(subH(1,:),subH(2,:),subH(3,:))
plot3(SNr_ActiveRest(1,:),SNr_ActiveRest(2,:),SNr_ActiveRest(3,:))
plot3(SNl_ActiveRest(1,:),SNl_ActiveRest(2,:),SNl_ActiveRest(3,:))
plot3(SHl(1,:),SHl(2,:),SHl(3,:))
plot3(SHb(1,:),SHb(2,:),SHb(3,:))
plot3(FLC(1,:),FLC(2,:),FLC(3,:))

