%% 2. Impulse responses: do the signs make sense and do the gaps return to zero?
% Run a01_model.m first. Output: results/irf.csv, results/irf.png
cd(fileparts(mfilename('fullpath')));
load('results/model.mat');

T = 1:20;
shocks = { ...
    'res_i_pol',     1,  'Policy rate +1 pp'; ...
    'res_dl_cpi_core', 1, 'Core cost-push +1 pp'; ...
    'res_dl_cpi_food', 1, 'Food prices +1 pp'; ...
    'res_l_gdp_gap', 1,  'Demand +1 pp'; ...
    'res_fimp',      1,  'Fiscal impulse +1 pp of GDP'; ...
    'res_prem_uip',  1,  'Risk premium +1 pp'; ...
    'res_l_roil_gap',  10, 'Oil price +10%'};
show  = {'l_gdp_gap', 'd4l_cpi', 'd4l_cpi_food', 'd4l_cpi_fuel', 'i_pol', 'dl_uah_usd'};
label = {'Output gap, %', 'Inflation y-o-y, pp', 'Food infl. y-o-y, pp', 'Fuel infl. y-o-y, pp', ...
         'Policy rate, pp', 'UAH/USD q-o-q ann., pp'};

figure('Name', 'Impulse responses', 'Position', [50 50 1400 1100]);
out = struct();
for k = 1:size(shocks, 1)
    s0 = zerodb(m, T);
    s0.(shocks{k,1})(1) = shocks{k,2};
    s = simulate(m, s0, T, 'deviation', true);
    for j = 1:numel(show)
        subplot(size(shocks,1), numel(show), (k-1)*numel(show) + j);
        plot(T, s.(show{j})(T), 'LineWidth', 1.8); grid on; hold on; yline(0, 'k:');
        if k == 1, title(label{j}); end
        if j == 1, ylabel(shocks{k,3}); end
        out.([shocks{k,1}(5:end) '__' show{j}]) = s.(show{j});
    end
    % Lecture 7 check: after 20 quarters the gaps are close to zero
    fprintf('%-22s  quarter 20: gap %+.3f, inflation %+.3f, rate %+.3f\n', shocks{k,3}, ...
        s.l_gdp_gap(T(end)), s.d4l_cpi(T(end)), s.i_pol(T(end)));
end
exportgraphics(gcf, 'results/irf.png');
databank.toCSV(out, 'results/irf.csv', T, 'decimals', 4);
