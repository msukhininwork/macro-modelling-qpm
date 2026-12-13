%% 5. Base forecast 2026Q4-2029Q4: the model alone, no future shocks
% Run a04_filter.m first. Output: results/forecast_base.mat, forecast_base.csv, forecast_base.png
cd(fileparts(mfilename('fullpath')));
load('results/filter.mat');
rngF = firstFore:lastFore;

% Initial conditions = filtered history; all future shocks = 0
inp = zeroFutureShocks(m, h, rngF);
s = simulate(m, inp, rngF, 'anticipate', true);
fc = dbextend(h, s);                       % history followed by the forecast

% --- Annual numbers for the comparison with the NBU (role A) ----------------------
years = 2026:2029;
tab = zeros(numel(years), 6);
for k = 1:numel(years)
    y = years(k);
    tab(k,1) = fc.d4l_cpi(qq(y,4));                                  % Dec y-o-y (CPI is end-of-quarter)
    tab(k,2) = mean(fc.l_gdp(qq(y,1):qq(y,4))) - mean(fc.l_gdp(qq(y-1,1):qq(y-1,4)));   % annual growth
    tab(k,3) = fc.i_pol(qq(y,4));                                    % policy rate, Q4 average
    tab(k,4) = exp(mean(fc.l_uah_usd(qq(y,1):qq(y,4)))/100);         % UAH/USD, annual average
    tab(k,5) = fc.d4l_cpi_food(qq(y,4));                             % food inflation, Dec
    tab(k,6) = fc.d4l_cpi_fuel(qq(y,4));                             % fuel (transport) inflation, Dec
end
annual = array2table(round(tab, 2), 'RowNames', cellstr(string(years)), ...
    'VariableNames', {'Inflation_Dec_yoy', 'GDP_growth', 'Policy_rate_Q4', 'UAH_USD_avg', 'Food_infl_Dec', 'Fuel_infl_Dec'});
disp(annual);
% NBU Inflation Report, October 2026: inflation 12.5 / 7.3 / 5.0, GDP -0.4 / +0.4 / +2.2 (2026-28)

% --- Chart ------------------------------------------------------------------------------
rngPlot = qq(2018,1):lastFore;
list  = {'d4l_cpi', 'i_pol', 'l_gdp_gap', 'dl_uah_usd', 'l_reer_gap', 'prem_uip'};
names = {'Inflation, % y-o-y', 'Policy rate, %', 'Output gap, % of potential', ...
         'UAH/USD, % q-o-q annualised', 'REER gap, % (+ = weaker UAH)', 'Risk premium, pp'};
figure('Name', 'Base forecast', 'Position', [50 50 1300 700]);
for i = 1:numel(list)
    subplot(2,3,i);
    plot(rngPlot, fc.(list{i}), 'LineWidth', 2); grid on; hold on;
    highlight(rngF, 'Color', 0.9);
    title(names{i});
end
exportgraphics(gcf, 'results/forecast_base.png');

save('results/forecast_base.mat', 'm', 'p', 'h', 'fc', 'annual', ...
    'firstHist', 'lastHist', 'firstFore', 'lastFore');
databank.toCSV(fc, 'results/forecast_base.csv', rngPlot, 'decimals', 4);
writetable(annual, 'results/forecast_base_annual.csv', 'WriteRowNames', true);

function inp = zeroFutureShocks(m, h, rngF)
    % Copy of the filtered database with every shock set to 0 over the forecast range
    inp = h;
    z = zerodb(m, rngF);
    for n = fieldnames(z)'
        if startsWith(n{1}, 'res_')
            inp.(n{1})(rngF) = 0;
        end
    end
end
