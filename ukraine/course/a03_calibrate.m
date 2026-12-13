%% 3. Calibration: what if the central bank reacts more weakly to inflation?
% Model: ua_model_ar_calib.model, the same model with named parameters
cd(fileparts(mfilename('fullpath')));

m = Model.fromFile('models/ua_model_ar_calib.model', 'linear', true);

% Calibration: assign a value to every parameter
m.rho_cpi      = 0.8;
m.c_gap        = 0.2;
m.rho_pol      = 0.8;
m.c_pi         = 2.5;
m.ss_cpi       = 5;
m.ss_i_neutral = 8;
m = solve(m);
m = sstate(m);

% Alternative calibration: a weaker reaction to inflation
m2 = m;
m2.c_pi = 1.5;
m2 = solve(m2);
m2 = sstate(m2);

horizon = 1:12;
q = (0:numel(horizon)-1)';
ss = get(m, 'sstate');
d1 = srf(m,  horizon, 'select', {'res_dl_cpi'}, 'size', 1);
d2 = srf(m2, horizon, 'select', {'res_dl_cpi'}, 'size', 1);

figure('Name', 'Calibration: c_pi = 2.5 vs 1.5');
subplot(1,2,1);
plot(q, ss.dl_cpi + [d1.dl_cpi(horizon), d2.dl_cpi(horizon)], 'LineWidth', 2); grid on;
title('Inflation, q-o-q annualised, %'); xlabel('Quarters after the shock');
legend('c\_pi = 2.5', 'c\_pi = 1.5');
subplot(1,2,2);
plot(q, ss.i_pol + [d1.i_pol(horizon), d2.i_pol(horizon)], 'LineWidth', 2); grid on;
title('Policy rate, %'); xlabel('Quarters after the shock');
legend('c\_pi = 2.5', 'c\_pi = 1.5');

% Questions: which central bank brings inflation back faster? At what cost?
% Try it yourself: change rho_cpi or c_gap and look again
