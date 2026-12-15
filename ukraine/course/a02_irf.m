%% 2. Impulse response: what happens after an inflation shock?
% Same question as the hand-calculation exercise: inflation unexpectedly
% rises by 10 pp in the steady state. How do inflation and the policy rate move?
cd(fileparts(mfilename('fullpath')));

m = Model.fromFile('models/ua_model_ar.model', 'linear', true);
m = solve(m);
m = sstate(m);
ss = get(m, 'sstate');

horizon   = 1:24;     % quarters after the shock
shockSize = 1;       % size of the shock, pp
q = (0:numel(horizon)-1)';

% srf = shock response function: the model's response to one shock
d = srf(m, horizon, 'select', {'res_dl_cpi'}, 'size', shockSize);

% srf returns deviations from the steady state, so we add the steady state back
dl_cpi = ss.dl_cpi + d.dl_cpi(horizon);
i_pol  = ss.i_pol  + d.i_pol(horizon);

% Compare the first quarters with your hand calculation
disp(table(q, dl_cpi, i_pol, 'VariableNames', {'Quarter', 'dl_cpi', 'i_pol'}));

% Plot
figure('Name', 'IRF: inflation shock');
subplot(1,2,1); plot(q, dl_cpi, 'LineWidth', 2); grid on;
title('Inflation, q-o-q annualised, %'); xlabel('Quarters after the shock');
subplot(1,2,2); plot(q, i_pol, 'LineWidth', 2); grid on;
title('Policy rate, %'); xlabel('Quarters after the shock');

% Try it yourself: shock the policy rate instead ('res_i_pol')
