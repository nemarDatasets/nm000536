
function curve=Curve_close_to_bif_curve(P1,P2,bifurcation)

% general settings
R=0.4; % radius of the unfolding
z=0:0.005:(2*pi); % full great circle (2 pi)

% compute path's vectors
E=P1/R;
F=cross(cross(P1,P2),P1);
F=F/norm(F);

% compute path in cartesian coordinates
mu2=R*(E(1)*cos(z)+F(1)*sin(z));
mu1=-R*(E(2)*cos(z)+F(2)*sin(z));
nu=R*(E(3)*cos(z)+F(3)*sin(z));

% stop at B

switch bifurcation
    
case 'subH'
    N=find((mu2>P2(1)))-1;
    case 'FLC'
    N=find((mu2>P2(1)))-1;
    otherwise  
    N=find((nu<P2(3)))-1;
end

mu2=mu2(1:N);
mu1=mu1(1:N);
nu=nu(1:N);

% plot curve followed in parameter space
openfig('../0_COD3MODEL/FOCUS_r0p4/Unfolding_r0p4.fig')
hold on
plot3(mu2,-mu1,nu,'r')
hold off

curve=[mu2; -mu1; nu];

end