% Marisa Saggio for Bill Stacey, November 2018

% This code is written for Matlab. 

% This folder contains:

% Folders containining simulations for the four onset and four offset 
% bifurcation (onset_SN and offset_SH are possible both with and without 
% baseline jump). Simulations are performed using additive uncorrelated
% gaussian noise (matlab 'randn' function) to the fast variables (x,y)
% with standard deviation set to 0.0003 for all classes. 
% Integration algorithm is Euler-Meruyama method.

% Inside each folder there are 20 simulations. For each simulation the 
% relevant timeseries is in x(:,1) in the sim_number.mat file. For each
% simulation I added figures for the timeseries
% ('sim_number_timeseries.fig') and the path followed by the fast subsystem
% is shown in red in the unfolding on the sphere in the figure
% 'sim_number_path_in_unfolding.fig'.

% If you want to have other 20 (different) simulations for the class, you
% can copy the Integrator.m file in a new folder and run it. For the supH
% classes, around 5% of times the simulation gives a bad results, so these
% simulations should be checked to be sure the right class is obtained.


% The other scripts and variables are needed by the Integrator.m file. 
% You don't need to open them, but anyway they are:  
%
% 'Cod3_Bifurcation' contains the model used (the model in Saggio et al 
% 2017, JMN but with dz/dt=const)
%
% Paths_bifurcation.m creates a path for a given bifurcation with initial 
% and final points chosen randomly: the former on a curve close to the
% bifurcation curve, the latter on the bifurcation curve.
%
% 'Create_curves_close_to_bif.m' uses 'Curves_close_to_bif_curve.m' to
% create the curves on which the initial point of the path lies. These
% curves are stored in 'curves_close_to_bifurcations.mat'.
