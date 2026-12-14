%% 4. Filtering: from the data to the model's view of history
% Model: ua_model_verysmall.model (four core equations plus trends and gaps)
cd(fileparts(mfilename('fullpath')));
if ~exist('results', 'dir'), mkdir('results'); end

m = Model.fromFile('models/ua_model_verysmall.model', 'linear', true);
m = solve(m);
m = sstate(m);

% Load the data and take logs of the levels (100*log, as in the model)
db = databank.fromCSV('data/ua_data.csv');
db.L_GDP     = 100*log(db.GDP);
db.L_CPI     = 100*log(db.CPI);
db.L_UAH_USD = 100*log(db.UAH_USD);

% Ranges used in this and the next script
firstHist = qq(2010,1);
lastHist  = qq(2026,4);   % last quarter of history (2026Q4 partial: CPI to Nov, GDP empty; see ukraine/data/README.md)
firstFore = lastHist + 1;
lastFore  = qq(2029,4);   % 13 quarters ahead, to the end of 2029

% Kalman filter: estimates the unobserved variables (trends, gaps, shocks) from the observed data
[~, filtdb] = filter(m, db, firstHist:lastHist, 'std', get(m, 'std'), 'relative', false);
h = filtdb.mean;

figure('Name', 'Filtered history');
subplot(2,2,1); plot([h.l_gdp, h.l_gdp_tnd], 'LineWidth', 2); grid on;
title('Real GDP and its trend, 100*log'); legend('l\_gdp', 'l\_gdp\_tnd');
subplot(2,2,2); plot(h.l_gdp_gap, 'LineWidth', 2); grid on; title('Output gap, %');
subplot(2,2,3); plot(h.d4l_cpi, 'LineWidth', 2); grid on; title('Inflation, y-o-y, %');
subplot(2,2,4); plot(h.i_pol, 'LineWidth', 2); grid on; title('Policy rate, %');

save('results/filter.mat', 'm', 'h', 'firstHist', 'lastHist', 'firstFore', 'lastFore');
