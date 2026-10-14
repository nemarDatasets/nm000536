


function xdot = Cod3_Bifurcations(~,x,~,~,c,R,E,F)

    % for a given value of z (x(3)), gives position along the path
    [mu2, mu1, nu]=Parametrization_GreatCircle(E,F,R,x(3));

    % System
    x1dot = - x(2);
    x2dot = -( -x(1)^3 +mu2*x(1) +mu1 + x(2)*( nu + x(1) + x(1)^2));
    zdot =  c;
    
xdot = [x1dot;x2dot;zdot];
