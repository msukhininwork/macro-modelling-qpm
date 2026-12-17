%% 4. Forecast 2026Q4-2029Q3 with the food block, against the base forecast without food
% Output: results/forecast_food.mat (fc = base with food, fc_b = NBG Fed assumption with food)
cd(fileparts(mfilename('fullpath')));
load('results/data_food.mat');           
load('results/model_food.mat');          
b = load('results/forecast_base.mat');    % forecast without food

firstFore = lastHist + 1;
lastFore  = qq(2029,3);                   % same horizon as the NBG charts
rngF = firstFore:lastFore;

% Filter on the same history: 2010Q1-2026Q3, GDP 2026Q3 = NaN as in the base
[~, f] = filter(m_food, d, firstHist:lastHist);
h = f.mean;

% (a) base with food: no future shocks
fc = simulate(m_food, h, rngF, 'prependInput', true);

% (b) the Fed rate as assumed by the NBG 
rngX = firstFore:qq(2027,4);
hb = h; hb.i_w(rngX) = 4;    % NBG report: Fed at 4% (Sept 2026)
pl = Plan.forModel(m_food, rngF);
pl = exogenize(pl, rngX, 'i_w');
pl = endogenize(pl, rngX, 'res_i_w');
fc_b = simulate(m_food, hb, rngF, 'plan', pl, 'prependInput', true);

fprintf('Real food price gap at the start of the forecast (2026Q3): %.1f%%; in 2027Q4: %.1f%%\n', h.l_rfood_gap(qq(2026,3)), fc.l_rfood_gap(qq(2027,4)));

% Annual numbers as the NBG counts them : averages over the year, GDP growth from summed levels
years = 2026:2028;
runs  = {b.fc, fc, b.fc_b, fc_b};  names = {'a_nofood', 'a_food', 'b_nofood', 'b_food'};
T = table(years', 'VariableNames', {'year'});
for r = 1:numel(runs)
    x = runs{r}; cpi = zeros(3,1); gdp = cpi; rate = cpi;
    lev = exp(x.l_gdp/100);
    for k = 1:3
        q = qq(years(k),1):qq(years(k),4); q0 = qq(years(k)-1,1):qq(years(k)-1,4);
        cpi(k)  = mean(100*(exp(x.d4l_cpi(q)/100) - 1));
        rate(k) = mean(x.i_pol(q));
        gdp(k)  = 100*(sum(lev(q))/sum(lev(q0)) - 1);
    end
    T.(['cpi_' names{r}]) = round(cpi, 2); T.(['gdp_' names{r}]) = round(gdp, 2); T.(['rate_' names{r}]) = round(rate, 2);
end
T.cpi_nbg = [5.4; 3.5; 2.5]; T.gdp_nbg = [7.2; 5.5; 5.0]; T.rate_nbg = [8.3; 8.3; 7.1];  
T.cpi_food_effect = round(T.cpi_a_food - T.cpi_a_nofood, 2);                               
disp(T(:, {'year', 'cpi_a_nofood', 'cpi_a_food', 'cpi_food_effect', 'cpi_nbg', 'gdp_a_nofood', 'gdp_a_food', 'gdp_nbg', 'rate_a_nofood', 'rate_a_food', 'rate_nbg'}));
writetable(T, 'results/forecast_food_annual.csv');

% Chart: without food (dashed) against with food (solid)
rngPlot = qq(2018,1):lastFore;
list = {'d4l_cpi', 'i_pol', 'l_gdp_gap', 'dl_uah_usd'};
ttl  = {'Inflation, % y-o-y', 'Policy rate, %', 'Output gap, %', 'GEL/USD, % q-o-q annualised'};
figure('Name', 'Forecast with and without food, Georgia', 'Position', [50 50 1100 650]);
for i = 1:numel(list)
    subplot(2,2,i); hold on;
    plot(rngPlot, fc.(list{i}), 'LineWidth', 2);
    plot(rngPlot, b.fc.(list{i}), 'LineWidth', 2, 'LineStyle', '--');
    grid on; highlight(rngF, 'Color', 0.92); title(ttl{i});
end
subplot(2,2,1); yline(p_food.ss_dl_cpi_tar, ':');      
legend('with food', 'without food (role 1)', 'Location', 'best');

save('results/forecast_food.mat', 'fc', 'fc_b', 'firstFore', 'lastFore');
databank.toCSV(fc, 'results/forecast_food.csv', qq(2023,1):lastFore, 'decimals', 3);
