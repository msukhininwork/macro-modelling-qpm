%% 6. Scenario: the Odesa ports stay blocked until the end of 2027
% Base = a05_forecast.m. Scenario = the same base plus unanticipated shocks in 2027Q3-Q4.
% Shock sizes are set here, at the top, so that roles A and C can change them.
% Output: results/scenario.mat, scenario.csv, scenario_*.png
cd(fileparts(mfilename('fullpath')));
load('results/forecast_base.mat');

% ================== SCENARIO SETTINGS ===========================================
shockRange = qq(2027,3):qq(2027,4);   % second half of 2027
mode = 'shocks';                      % 'shocks' = plan of the team (separate shocks)
                                      % 'export' = one export shock through x_gap (model extension)

% mode 'shocks'
gapTarget  = -1.8;    % average output gap vs base in 2027Q3-Q4, pp (NBU: -0.9% of 2026 GDP)
gdpShock   = -1.0;    % starting value; rescaled below to hit gapTarget
premShock  = 1.5;     % risk premium, pp a year, each quarter of the blockade
foodShock  = 0;       % food inflation, pp a year (0: grain stayed home, but energy and logistics outweighed)
calibrate  = true;    % rescale gdpShock so that the output gap hits gapTarget
oilShock   = 0;       % optional: real oil price gap, % (attacks on refineries, world prices)

% mode 'export'
exportShock = -2.5;   % pp of GDP, annualised: about $2.5bn per half-year lost (NBU, 30.07.2026)
% ================================================================================

rngF = firstFore:lastFore;
base = runScenario(m, h, rngF, struct());

switch mode
    case 'shocks'
        sh = struct('res_l_gdp_gap', gdpShock, 'res_prem_uip', premShock, 'res_dl_cpi_food', foodShock);
        if oilShock ~= 0, sh.res_l_roil_gap = oilShock; end
        if calibrate
            % Linear model: response to the GDP shock alone, then solve for its size
            one  = runScenario(m, h, rngF, struct('res_l_gdp_gap', 1), shockRange);
            rest = runScenario(m, h, rngF, rmfield(sh, 'res_l_gdp_gap'), shockRange);
            g1   = mean(one.l_gdp_gap(shockRange)  - base.l_gdp_gap(shockRange));
            gR   = mean(rest.l_gdp_gap(shockRange) - base.l_gdp_gap(shockRange));
            sh.res_l_gdp_gap = (gapTarget - gR) / g1;
            fprintf('Calibrated res_l_gdp_gap = %.3f per quarter\n', sh.res_l_gdp_gap);
        end
    case 'export'
        sh = struct('res_x_gap', exportShock);
end
scen = runScenario(m, h, rngF, sh, shockRange);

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
    highlight(shockRange, 'Color', 0.9);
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
    one = runScenario(m, h, rngF, struct(f{k}, sh.(f{k})), shockRange);
    contrib(:,k) = one.d4l_cpi(rngF) - base.d4l_cpi(rngF);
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

function out = runScenario(m, h, rngF, shocks, shockRange)
    % Simulate from the filtered history: all future shocks 0, then add the scenario shocks.
    % Shocks are unanticipated: agents learn about the blockade when it happens.
    inp = h;
    z = zerodb(m, rngF);
    for n = fieldnames(z)'
        if startsWith(n{1}, 'res_'), inp.(n{1})(rngF) = 0; end
    end
    for n = fieldnames(shocks)'
        inp.(n{1})(shockRange) = shocks.(n{1});
    end
    s = simulate(m, inp, rngF, 'anticipate', false);
    out = dbextend(h, s);
end

function out = shockLabel(names)
    % Plain-language names of the scenario shocks for chart legends
    lab = struct('res_l_gdp_gap', 'lost output (demand)', 'res_prem_uip', 'risk premium', ...
                 'res_dl_cpi_food', 'food prices', 'res_l_roil_gap', 'oil price', 'res_x_gap', 'lost exports');
    out = names;
    for k = 1:numel(names)
        if isfield(lab, names{k}), out{k} = lab.(names{k}); end
    end
end
