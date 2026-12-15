%% Role A, step 1: model checks (lecture 7)
% Needs results/model.mat, filter.mat, forecast_base.mat (run main_ukraine first).
cd(fullfile(fileparts(mfilename('fullpath')), '..'));
load('results/model.mat', 'm', 'p');
load('results/filter.mat', 'h', 'firstHist', 'lastHist');
load('results/forecast_base.mat', 'fc', 'firstFore', 'lastFore');
diary('results/checks.txt'); diary on;
pf = {'FAIL', 'PASS'};

%% 1. Stability: a unique stable solution
% Levels (l_gdp, l_cpi, ...) have unit roots by design, so isstationary(m) is false.
% What matters: a unique stable solution, and gaps return to zero (checked in step 3).
[~, flag] = solve(m);
fprintf('1. Unique stable solution: %s (unit roots in levels are expected)\n', pf{1 + double(all(flag))});
eigs = abs(eig(m));
fprintf('   largest stable root: %.3f (closer to 1 = slower return)\n', max(eigs(eigs < 1 - 1e-6)));

%% 2. Steady state (also printed in a01): key numbers
ss = get(m, 'sstateLevel');
fprintf('2. Steady state: inflation %.2f, i_pol %.2f, GDP trend growth %.2f, premium %.2f\n', ...
    real(ss.d4l_cpi), real(ss.i_pol), real(ss.dl_gdp_tnd), real(ss.prem_uip));
fprintf('   inflation = target: %s\n', pf{1 + (abs(real(ss.d4l_cpi) - p.ss_dl_cpi_tar) < 1e-6)});

%% 3. IRFs: expected signs on impact/peak and return to steady state after 20 quarters
T = 1:40;
tests = { ...  % shock, size, variable, expected sign of the peak response
    'res_i_pol',       1,  'l_gdp_gap', -1;   % tightening lowers output
    'res_i_pol',       1,  'd4l_cpi',   -1;   % and inflation
    'res_i_pol',       1,  'dl_uah_usd',-1;   % hryvnia appreciates
    'res_l_gdp_gap',   1,  'd4l_cpi',   +1;   % demand raises inflation
    'res_l_gdp_gap',   1,  'i_pol',     +1;   % and the rate
    'res_dl_cpi_food', 1,  'd4l_cpi',   +1;
    'res_dl_cpi_food', 1,  'i_pol',     +1;
    'res_prem_uip',    1,  'dl_uah_usd',+1;   % premium up -> depreciation
    'res_prem_uip',    1,  'd4l_cpi',   +1;
    'res_l_roil_gap',  10, 'd4l_cpi_fuel', +1;
    'res_fimp',        1,  'l_gdp_gap', +1};
figure('Name', 'IRF checks', 'Position', [50 50 1300 700]);
fprintf('3. IRF checks (sign of the largest response; back to s.s. after 20 q):\n');
for k = 1:size(tests, 1)
    d = zerodb(m, T); d.(tests{k,1})(1) = tests{k,2};
    s = simulate(m, d, T, 'deviation', true);
    x = s.(tests{k,3})(T);
    [~, i] = max(abs(x)); sgn = sign(x(i));
    back = max(abs(x(21:end))) < 0.1*max(abs(x));
    fprintf('   %-16s -> %-12s sign %+d (expect %+d) %s, returns %s\n', tests{k,1}, tests{k,3}, ...
        sgn, tests{k,4}, pf{1 + (sgn == tests{k,4})}, pf{1 + back});
    subplot(3,4,k); plot(T, x, 'LineWidth', 2); grid on; title(strrep([tests{k,1} ' -> ' tests{k,3}], '_', '\_'));
end
exportgraphics(gcf, 'results/checks_irf.png');

%% 4. Filter: residuals should look like noise (mean near 0, no huge outliers)
rng = firstHist:lastHist;
fprintf('4. Filter residuals 2010-2026 (mean, sd, max |x|, share of |x|>2sd):\n');
for n = {'res_l_gdp_gap', 'res_dl_cpi_core', 'res_dl_cpi_food', 'res_dl_cpi_fuel', 'res_i_pol', 'res_prem_uip', 'res_l_uah_usd'}
    x = h.(n{1})(rng); x = x(~isnan(x));
    fprintf('   %-16s %6.2f %6.2f %6.2f %5.0f%%\n', n{1}, mean(x), std(x), max(abs(x)), 100*mean(abs(x) > 2*std(x)));
end
fprintf('   output gap: 2020Q2 %.1f, 2022Q2 %.1f, %s %.1f (war = deep negative in 2022?)\n', ...
    h.l_gdp_gap(qq(2020,2)), h.l_gdp_gap(qq(2022,2)), dat2char(lastHist), h.l_gdp_gap(lastHist));

%% 5. Forecast anchors: back to target by the end of 2029
fprintf('5. Anchors in %s: inflation %.2f (target %g), gap %.2f, i_pol %.2f (s.s. %.2f)\n', ...
    dat2char(lastFore), fc.d4l_cpi(lastFore), p.ss_dl_cpi_tar, fc.l_gdp_gap(lastFore), ...
    fc.i_pol(lastFore), real(ss.i_pol));
fprintf('   inflation within 1 pp of target: %s\n', pf{1 + (abs(fc.d4l_cpi(lastFore) - p.ss_dl_cpi_tar) < 1)});
diary off;
disp('Saved: results/checks.txt, results/checks_irf.png');
