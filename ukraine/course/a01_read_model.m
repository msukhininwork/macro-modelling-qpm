%% 1. Read a model, solve it and check its steady state
% Model: ua_model_ar.model, two equations (inflation and the policy rate)
cd(fileparts(mfilename('fullpath')));

% Read the .model file and create a model object
m = Model.fromFile('models/ua_model_ar.model', 'linear', true);

% Solve the model: find its reduced form (Blanchard-Kahn algorithm)
m = solve(m);

% Calculate the steady state: where the model settles when all shocks are zero
m = sstate(m);

% Show the steady state of every variable: its level and its growth per quarter
disp('Steady state, levels:');
disp(get(m, 'sstateLevel'));
disp('Steady state, growth per quarter:');
disp(get(m, 'sstateGrowth'));

% Check: inflation should settle at the target (5), the policy rate at the neutral rate (8)
% Why does l_cpi grow by 1.25 every quarter? (Hint: dl_cpi = 4*(l_cpi - l_cpi{-1}))
