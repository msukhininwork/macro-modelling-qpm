%% 5. A first forecast: no judgment, the model alone
% Run a04_filter.m first
cd(fileparts(mfilename('fullpath')));
load('results/filter.mat');

% Forecast: start from the filtered history and let the model run, with all future shocks at zero
f = jforecast(m, h, firstFore:lastFore);
fc = dbextend(h, f.mean);   % history followed by the forecast

rngPlot = qq(2018,1):lastFore;
list  = {'d4l_cpi', 'i_pol', 'l_gdp_gap', 'dl_uah_usd'};
names = {'Inflation, y-o-y, %', 'Policy rate, %', 'Output gap, %', 'UAH/USD, q-o-q annualised, %'};
figure('Name', 'First forecast');
for i = 1:numel(list)
    subplot(2,2,i);
    x = fc.(list{i});
    hist = x; hist(firstFore:lastFore) = NaN;          % history only
    fcst = x; fcst(rngPlot(1):lastHist-1) = NaN;       % forecast only, joined to the last historical quarter
    plot(rngPlot, [hist, fcst], 'LineWidth', 2);
    highlight(firstFore:lastFore, 'Color', 0.9);       % grey area = forecast period
    grid on; title(names{i});
end
legend('History', 'Forecast');

databank.toCSV(fc, 'results/forecast.csv', rngPlot, 'decimals', 4);

% Questions: where does every line go in the long run? Why?
% Is this a realistic forecast for Ukraine? What is missing?
