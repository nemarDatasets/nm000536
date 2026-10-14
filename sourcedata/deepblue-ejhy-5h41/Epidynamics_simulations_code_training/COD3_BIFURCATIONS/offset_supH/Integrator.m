addpath(genpath('../../../Epidynamics_simulations_code_training'))
clear all;

%% General Settings
%------- SETTINGS - INTEGRATION
dt=1;
options = odeset('MaxStep', dt);   % maximal time integration step
x0=[-0.5;0;0];                         % initial conditions (must be a column)

%------- SETTINGS - MODEL
b = 1.0;                            % focus
R = 0.4;                            % radius in unfolding
dstar =0.1;                        % threshold for slow variable inversion
N=1;                                % with N=1 the upper branch of equilibria is the resting state

%% Path Settings

bifurcation='offset_supH'; c=0.00005; tspan =[0:dt:11000 ];                          % velocity of slow variable            % time span to integrate over

Nrep=20;

tic
for i=1:Nrep
    
    [A,B]=Paths_bifurcation(bifurcation);
    
    %% Compute path and integrate
    
    [E,F]=Parametrization_VectorsGreatCircle(A,B,R); % computes paths
    
    [t,x]=ode45('Cod3_Bifurcations',tspan, x0, options, b, c, R,E,F); % evaluation of ODE
    
    %% ------- PLOTS
    
    % plot path followed in parameter space in red
    openfig('../../0_COD3MODEL/FOCUS_r0p4/Unfolding_r0p4.fig')
    hold on
    [mu2, mu1, nu]=Parametrization_GreatCircle(E,F,R,x(:,3));
    plot3(mu2,-mu1,nu,'r','LineWidth',1.5)
    hold off
    title=sprintf('sim_%d_path_in_unfolding', i);
    savefig(title)
    
    % plot timeseries
    FigHandle = figure('Position', [100, 100, 850, 200]);
    %str=sprintf('A = %.4f,%.4f,%.4f;  B = %.4f,%.4f,%.4f, c = %.5f, dstar = %.2f', A(1), A(2), A(3), B(1), B(2), B(3), c, dstar);
    %title(str)
    subplot(1,3,2:3)
    newblue=[0, 113/255, 188/255];
    newred=[216/255, 82/255, 24/255];
    plot(tspan, x(:,1),'Color',newblue);
    hold on
    plot(tspan, x(:,3),'Color',newred);
    hold off
    %title(str)
    xlabel('time [s]')
    legend('x','z')
    
    % plot state space
    subplot(1,3,1)
    plot3(x(:,1),x(:,2),x(:,3),'Color',newblue)
    xlabel('x')
    ylabel('y')
    zlabel('z')
    set(gcf, 'Color', 'w')
     title=sprintf('sim_%d_timeseries', i);
    savefig(title)
    
     close all
    
    title=sprintf('sim_%d', i);
    save(title)
    
end
toc
