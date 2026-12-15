%% Project 1, Ukraine: run everything from scratch
% Data -> model -> filter -> base forecast -> blockade scenario.
% Results (figures, csv, mat) are written to ukraine/results/.
root = fileparts(mfilename('fullpath'));
ukr  = fullfile(root, 'ukraine');

run(fullfile(ukr, 'a00_setup.m'));      % IRIS on the path
run(fullfile(ukr, 'a01_model.m'));      % calibration, steady state, checks
run(fullfile(ukr, 'a02_irf.m'));        % impulse responses
run(fullfile(ukr, 'a03_data.m'));       % observables 2010Q1-2026Q4 (2026Q4 partial)
run(fullfile(ukr, 'a04_filter.m'));     % trends and gaps
run(fullfile(ukr, 'a05_forecast.m'));   % base forecast 2027Q1-2029Q4, blockade to mid-2027
run(fullfile(ukr, 'a06_scenario.m'));   % blockade continues in 2027Q3-Q4 vs base
if exist(fullfile(ukr, 'a07_graphs.m'), 'file')
    run(fullfile(ukr, 'a07_graphs.m')); % inflation by CPI component (role C)
end
cd(root);
disp('Done: see ukraine/results/');
