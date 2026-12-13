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
% CPI components (Ukrstat, not seasonally adjusted in the file): seasonally adjust with X13,
% because food prices fall every summer after the harvest (Q3 q-o-q on average -1.7% vs +3 to +4%).
d.L_CPI_FOOD = 100*log(seasonallyAdjust(raw.CPI_FOOD));   % food and non-alcoholic beverages, from 2007
d.L_CPI_FUEL = 100*log(seasonallyAdjust(raw.CPI_FUEL));   % transport (COICOP 07), proxy for fuel
d.L_POIL     = 100*log(raw.BRENT);                        % Brent, USD per barrel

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
subplot(2,2,2); plot(rng, [d.L_CPI - d.L_CPI{-4}, d.L_CPI_FOOD - d.L_CPI_FOOD{-4}, d.L_CPI_FUEL - d.L_CPI_FUEL{-4}], 'LineWidth', 2); grid on;
title('CPI, % y-o-y'); legend('headline', 'food', 'transport', 'Location', 'best');
subplot(2,2,3); plot(rng, [d.I_POL, d.PREM_UIP], 'LineWidth', 2); grid on;
title('Policy rate and risk premium, %'); legend('policy rate', 'premium');
subplot(2,2,4); plot(rng, raw.UAH_USD, 'LineWidth', 2); grid on; title('UAH per USD');
exportgraphics(gcf, 'results/data.png');

save('results/data.mat', 'd', 'firstHist', 'lastHist', 'firstFore', 'lastFore');

function x = seasonallyAdjust(x)
    % X13-ARIMA-SEATS from IRIS; if it fails, keep the raw series and say so
    try
        x = x13(x);
    catch err
        warning('X13 failed (%s): using the unadjusted series.', err.message);
    end
end
