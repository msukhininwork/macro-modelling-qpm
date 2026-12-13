%% 3. Data: from the raw CSV to what the model observes
% Data: data/ua_data.csv (updated to 2026Q3, see data/README.md)
% Output: results/data.mat (d and the ranges used by all later scripts)
cd(fileparts(mfilename('fullpath')));
if ~exist('results', 'dir'), mkdir('results'); end

raw = databank.fromCSV('data/ua_data.csv');

% Field names must match !measurement_variables in models/ua_model.model
d = struct();
d.L_GDP     = 100*log(raw.GDP);
d.L_CPI     = 100*log(raw.CPI);
d.L_UAH_USD = 100*log(raw.UAH_USD);
d.PREM_UIP  = raw.PREM_UIP;     % empty from 2024Q1: the filter estimates it from UIP
d.I_POL     = raw.I_POL;
d.L_CPIW    = raw.L_CPIW;       % already 100*log in the file
d.I_W       = raw.I_W;
% World food (FAO food price index) and oil (Brent) prices in USD, quarterly averages.
% Columns FOOD_USD and OIL_USD are added by role A; until then the filter treats them as missing.
if isfield(raw, 'FOOD_USD'), d.L_PFOOD = 100*log(raw.FOOD_USD); else, d.L_PFOOD = Series(qq(2004,1):qq(2026,3), NaN); end
if isfield(raw, 'OIL_USD'),  d.L_POIL  = 100*log(raw.OIL_USD);  else, d.L_POIL  = Series(qq(2004,1):qq(2026,3), NaN); end

% Ranges used in this and all later scripts
firstHist = qq(2010,1);
lastHist  = qq(2026,3);         % last quarter of history
firstFore = lastHist + 1;
lastFore  = qq(2029,4);         % forecast to the end of 2029
rng = firstHist:lastHist;

for n = fieldnames(d)'
    fprintf('%-10s  missing in history: %d\n', n{1}, sum(isnan(d.(n{1})(rng))));
end

figure('Name', 'Data, y-o-y');
subplot(2,2,1); plot(rng, d.L_GDP - d.L_GDP{-4}, 'LineWidth', 2); grid on; title('Real GDP, % y-o-y');
subplot(2,2,2); plot(rng, d.L_CPI - d.L_CPI{-4}, 'LineWidth', 2); grid on; title('CPI, % y-o-y');
subplot(2,2,3); plot(rng, [d.I_POL, d.PREM_UIP], 'LineWidth', 2); grid on;
title('Policy rate and risk premium, %'); legend('policy rate', 'premium');
subplot(2,2,4); plot(rng, raw.UAH_USD, 'LineWidth', 2); grid on; title('UAH per USD');
exportgraphics(gcf, 'results/data.png');

save('results/data.mat', 'd', 'firstHist', 'lastHist', 'firstFore', 'lastFore');
