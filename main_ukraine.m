%% Project 1, Ukraine: run everything from scratch
% Data -> model -> filter -> base forecast -> blockade scenario.
% Results (figures, csv, mat) are written to ukraine/results/.
root = fileparts(mfilename('fullpath'));
ukr  = fullfile(root, 'ukraine');

run(fullfile(ukr, 'a00_setup.m'));      % IRIS on the path
run(fullfile(ukr, 'a01_model.m'));      % calibration, steady state, checks
run(fullfile(ukr, 'a02_irf.m'));        % impulse responses
run(fullfile(ukr, 'a03_data.m'));       % observables 2010Q1-2026Q3
run(fullfile(ukr, 'a04_filter.m'));     % trends and gaps
run(fullfile(ukr, 'a05_forecast.m'));   % base forecast to 2029Q4
run(fullfile(ukr, 'a06_scenario.m'));   % blockade to end-2027 vs base
cd(root);
disp('Done: see ukraine/results/');
