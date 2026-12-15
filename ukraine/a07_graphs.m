%% 7. Inflation decomposition by CPI component: food, fuel, core (role C)
% Run after a06_scenario.m. Uses results/scenario.mat (base, scen, shockRange)
% and basket weights from results/model.mat (p.w_food, p.w_fuel).
% Output: results/scen_decomp_components.png, results/scen_decomp_components.csv
cd(fileparts(mfilename('fullpath')));
load('results/scenario.mat', 'base', 'scen', 'shockRange');
load('results/model.mat', 'p');

rngDec = qq(2027,1):qq(2029,4);
wFood = p.w_food;  wFuel = p.w_fuel;  wCore = 1 - wFood - wFuel;

% Contributions to "scenario - base" of headline inflation y-o-y, pp.
% The model has no y-o-y core inflation, so it is computed from the level l_cpi_core.
d4coreScen = scen.l_cpi_core - scen.l_cpi_core{-4};
d4coreBase = base.l_cpi_core - base.l_cpi_core{-4};
dec = struct();
dec.food  = wFood * (scen.d4l_cpi_food - base.d4l_cpi_food);
dec.fuel  = wFuel * (scen.d4l_cpi_fuel - base.d4l_cpi_fuel);
dec.core  = wCore * (d4coreScen - d4coreBase);
dec.total = scen.d4l_cpi - base.d4l_cpi;

% Check: the three contributions must add up to the total (headline = weighted sum)
sumCheck = max(abs(dec.food(rngDec) + dec.fuel(rngDec) + dec.core(rngDec) - dec.total(rngDec)));
fprintf('Sum check (should be ~0): %.6f\n', sumCheck);

% Table for analysis.md, section 6
q = dat2str(rngDec);
fprintf('\n%-8s %8s %8s %8s %8s\n', 'quarter', 'food', 'fuel', 'core', 'total');
for j = 1:numel(rngDec)
    fprintf('%-8s %+8.2f %+8.2f %+8.2f %+8.2f\n', q{j}, dec.food(rngDec(j)), ...
        dec.fuel(rngDec(j)), dec.core(rngDec(j)), dec.total(rngDec(j)));
end

% Chart
figure('Name', 'Inflation decomposition by component', 'Position', [50 50 1000 450]);
x = 1:numel(rngDec);
bar(x, [dec.food(rngDec), dec.fuel(rngDec), dec.core(rngDec)], 'stacked'); grid on; hold on;
plot(x, dec.total(rngDec), 'k-o', 'LineWidth', 2);
xticks(x); xticklabels(q); xtickangle(45);
legend('food', 'fuel (transport)', 'core', 'total', 'Location', 'best');
title('Inflation y-o-y, scenario - base, pp, by CPI component');
exportgraphics(gcf, 'results/scen_decomp_components.png');
databank.toCSV(dec, 'results/scen_decomp_components.csv', rngDec, 'decimals', 4);
