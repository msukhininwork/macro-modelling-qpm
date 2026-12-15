%% Role A, step 2: our base forecast vs the NBU (Inflation Report, October 2026)
% Needs results/forecast_base.mat (a05). NBU numbers: update if a newer report appears.
cd(fullfile(fileparts(mfilename('fullpath')), '..'));
load('results/forecast_base.mat', 'annual');
years = [2026 2027 2028];
nbu_infl = [12.5 7.3 5.0];   % CPI, Dec y-o-y
nbu_gdp  = [-0.4 0.4 2.2];   % real GDP growth, %
% CHECK in the report and fill if you want the rate and FX too (NaN = not compared)
nbu_rate = [NaN NaN NaN];

ours = annual(cellstr(string(years)), :);
cmp = table(years', ours.Inflation_Dec_yoy, nbu_infl', ours.Inflation_Dec_yoy - nbu_infl', ...
    ours.GDP_growth, nbu_gdp', ours.GDP_growth - nbu_gdp', ours.Policy_rate_Q4, nbu_rate', ...
    'VariableNames', {'Year', 'Infl_ours', 'Infl_NBU', 'Infl_diff', 'GDP_ours', 'GDP_NBU', 'GDP_diff', 'Rate_ours', 'Rate_NBU'});
disp(cmp);
writetable(cmp, 'results/compare_nbu.csv');

figure('Name', 'Ours vs NBU', 'Position', [50 50 1000 400]);
subplot(1,2,1); bar(years, [cmp.Infl_ours cmp.Infl_NBU]); grid on; title('Inflation, Dec y-o-y, %'); legend('our base', 'NBU', 'Location', 'best');
subplot(1,2,2); bar(years, [cmp.GDP_ours cmp.GDP_NBU]); grid on; title('Real GDP growth, %');
exportgraphics(gcf, 'results/compare_nbu.png');
fprintf('Largest gap: inflation %.1f pp, GDP %.1f pp. Explain each > 1 pp in checks.md.\n', ...
    max(abs(cmp.Infl_diff)), max(abs(cmp.GDP_diff)));
