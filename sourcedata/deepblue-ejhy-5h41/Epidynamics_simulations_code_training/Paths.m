% for each class it gives a possible path

function [A,B]=Paths(class)

load('curves');
%% codimension 2 and 3 classes with two conditions on the path 
% (c0, c2s, c3s, c10s, c2b, c4b, c14b, c16b)

% path

switch class
    case 'c2s'
        onset_curve=SNr_LCs;
        offset_curve=SHl;
        
    case 'c3s'
        onset_curve=SNr_LCs;
        offset_curve=SNl_ActiveRest;
        
    case 'c10s'
        onset_curve=SNr_ActiveRest;
        offset_curve=SHl;
        
    case 'c2b'
         onset_curve=SNr_LCb;
         offset_curve=SHb;
         
    case 'c4b'
         onset_curve=SNr_LCb;
         offset_curve=FLC(:,60:end);
         
    case 'c14b'
         onset_curve=subH;
         offset_curve=SHb;
         
    case 'c16b'
         onset_curve=subH_all;
         offset_curve=FLC;
end

onset_curve_length=length(onset_curve);
offset_curve_length=length(offset_curve);

random_onset_index=randsample(onset_curve_length,1);
random_offset_index=randsample(offset_curve_length,1);

A=offset_curve(:,random_offset_index);
B=onset_curve(:,random_onset_index);

% % general settings
% R=0.4; % radius of the unfolding
% z=0:0.01:(2*pi); % full great circle (2 pi)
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
% openfig('0_COD3MODEL/FOCUS_r0p4/Unfolding_r0p4.fig')
% hold on
% plot3(mu2,-mu1,nu,'r')
% hold off

end
        

%% codimension 3 classes with more conditions on the path

% (c11s)


