% for each bifurcation it gives a possible path

function   [A,B]=Paths_bifurcation(bifurcation)

load('../curves_close_to_bifurcations');
load('../../curves');

switch bifurcation
    
    case 'SN'
        onset_curve=SNr_LCs;
        offset_curve=close_to_SN;
        
    case 'SN_nojump'
        onset_curve=SNr_LCb;
        offset_curve=close_to_SN_nojump;
        
    case 'onset_SNIC'
        onset_curve=SNIC;
        offset_curve=close_to_SNIC_onset;
        
    case 'onset_supH'
        onset_curve=supH;
        offset_curve=close_to_supH_onset;
        
    case 'subH'
        onset_curve=subH;
        offset_curve=close_to_subH;
        
    case 'offset_SNIC'
        onset_curve=SNIC;
        offset_curve=close_to_SNIC_offset;
        
    case 'SH'
        onset_curve=SHl;
        offset_curve=close_to_SH;
        
    case 'offset_supH'
        onset_curve=supH;
        offset_curve=close_to_supH_offset;
        
    case 'FLC'
        onset_curve=FLC;
        offset_curve=close_to_FLC;
end

onset_curve_length=length(onset_curve);
offset_curve_length=length(offset_curve);

random_onset_index=randsample(onset_curve_length,1);
random_offset_index=randsample(offset_curve_length,1);

A=offset_curve(:,random_offset_index);
B=onset_curve(:,random_onset_index);

% % general settings
% R=0.4; % radius of the unfolding
% z=0:0.01:(pi); % full great circle (2 pi)
%
% % compute path's vectors
% E=A/R;
% F=cross(cross(A,B),A);
% F=F/norm(F);
%
% % compute path in cartesian coordinates
% mu2=R*(E(1)*cos(z)+F(1)*sin(z));
% mu1=-R*(E(2)*cos(z)+F(2)*sin(z));
% nu=R*(E(3)*cos(z)+F(3)*sin(z));
%
% % plot curve followed in parameter space
% openfig('../0_COD3MODEL/FOCUS_r0p4/Unfolding_r0p4.fig')
% hold on
% plot3(mu2,-mu1,nu,'r')
% hold off

end


%% codimension 3 classes with more conditions on the path

% (c11s)


