%% 6. Scenario: the Odesa ports stay blocked until the end of 2027
% Base = a05_forecast.m: blockade until mid-2027, as in the NBU base.
% Scenario = the same base + the blockade continues in 2027Q3-Q4 (same shocks per quarter).
% Dates and shock sizes: blockade_settings.m (one place for a05 and a06).
% Output: results/scenario.mat, scenario_diff.csv, scenario_*.png
cd(fileparts(mfilename('fullpath')));
load('results/forecast_base.mat');            % fc (base), S (settings), sh (shocks per quarter)

rngF = firstFore:lastFore;
shockRange = S.extraBlockade;
mode = 'shocks';
fprintf('Shocks per quarter of the blockade: demand %.3f, premium %+.1f, food %+.1f\n', ...
    sh.res_l_gdp_gap, sh.res_prem_uip, sh.res_dl_cpi_food);
base = fc;
scen = run_shocks(m, h, rngF, sh, {S.baseBlockade, S.extraBlockade});
none = run_shocks(m, h, rngF, struct(), {});

% --- Differences scenario - base ------------------------------------------------
list  = {'l_gdp_gap', 'd4l_cpi', 'i_pol', 'dl_uah_usd', 'd4l_cpi_food', 'd4l_cpi_fuel'};
names = {'Output gap, % of potential', 'Inflation, % y-o-y', 'Policy rate, %', ...
         'UAH/USD, % q-o-q annualised', 'Food inflation, % y-o-y', 'Fuel (transport) inflation, % y-o-y'};
diffdb = struct();
for i = 1:numel(list), diffdb.(list{i}) = scen.(list{i}) - base.(list{i}); end
diffdb.uah_usd_pct = 100*(exp((scen.l_uah_usd - base.l_uah_usd)/100) - 1);   % level, %

fprintf('\nScenario - base, average of 2027Q3-Q4 and in 2029Q4:\n');
for i = 1:numel(list)
    fprintf('  %-28s %+6.2f   %+6.2f\n', names{i}, mean(diffdb.(list{i})(shockRange)), diffdb.(list{i})(lastFore));
end
fprintf('  %-28s %+6.2f   %+6.2f\n', 'UAH/USD level, %', mean(diffdb.uah_usd_pct(shockRange)), diffdb.uah_usd_pct(lastFore));

% --- Chart 1: base vs scenario -----------------------------------------------------
rngPlot = qq(2024,1):lastFore;
figure('Name', 'Base vs scenario', 'Position', [50 50 1300 700]);
for i = 1:numel(list)
    subplot(2,3,i);
    plot(rngPlot, [base.(list{i}), scen.(list{i})], 'LineWidth', 2); grid on; hold on;
    highlight(S.baseBlockade, 'Color', 0.93);
    highlight(shockRange, 'Color', 0.8);
    title(names{i});
    if i == 1, legend('base', 'blockade to end-2027', 'Location', 'best'); end
end
exportgraphics(gcf, 'results/scenario_levels.png');

% --- Chart 2: differences --------------------------------------------------------
figure('Name', 'Scenario minus base, pp', 'Position', [50 50 1300 700]);
sgtitle('Scenario minus base (blockade in 2027Q3-Q4)');
for i = 1:numel(list)
    subplot(2,3,i);
    bar(1:numel(rngF), diffdb.(list{i})(rngF)); grid on;
    xticks(1:4:numel(rngF)); xticklabels(dat2str(rngF(1:4:end)));
    title(names{i});
end
exportgraphics(gcf, 'results/scenario_diff.png');

% --- Chart 3: what drove inflation (each shock alone, linear model) ----------------
f = fieldnames(sh);
contrib = zeros(numel(rngF), numel(f));
for k = 1:numel(f)
    one = run_shocks(m, h, rngF, struct(f{k}, sh.(f{k})), {shockRange});
    contrib(:,k) = one.d4l_cpi(rngF) - none.d4l_cpi(rngF);
end
figure('Name', 'Inflation decomposition');
bar(1:numel(rngF), contrib, 'stacked'); grid on; hold on;
plot(1:numel(rngF), diffdb.d4l_cpi(rngF), 'k', 'LineWidth', 2);
xticks(1:2:numel(rngF)); xticklabels(dat2str(rngF(1:2:end)));
legend([shockLabel(f); {'total'}], 'Location', 'best');
title('Inflation y-o-y, scenario - base, pp, by shock');
exportgraphics(gcf, 'results/scenario_decomposition.png');

save('results/scenario.mat', 'base', 'scen', 'diffdb', 'sh', 'mode', 'shockRange', 'contrib');
databank.toCSV(diffdb, 'results/scenario_diff.csv', rngF, 'decimals', 4);

function out = shockLabel(names)
    % Plain-language names of the scenario shocks for chart legends
    lab = struct('res_l_gdp_gap', 'lost output (demand)', 'res_prem_uip', 'risk premium', ...
                 'res_dl_cpi_food', 'food prices', 'res_l_roil_gap', 'oil price');
    out = names;
    for k = 1:numel(names)
        if isfield(lab, names{k}), out{k} = lab.(names{k}); end
    end
end
