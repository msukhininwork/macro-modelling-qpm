%% 5. Forecast 2026Q4-2029Q3 and the annual numbers for the NBG comparison
% Run g04_filter.m first
% (a) base: the model alone, no future shocks
% (b) NBG assumption for the Fed rate (4% to end-2027) put in with a Plan
% (n8) sensitivity: neutral nominal rate 8% instead of 7% (IMF estimates 7.5-8.25)
cd(fileparts(mfilename('fullpath')));
load('results/filter.mat'); load('results/data.mat'); load('results/model.mat');
firstFore = lastHist + 1;
lastFore  = qq(2029,3);            % same horizon as the NBG charts
rngF = firstFore:lastFore;

% (a) base
fc = simulate(m, h, rngF, 'prependInput', true);

% (b) Fed rate as assumed by the NBG
rngX = firstFore:qq(2028,4);
hb = h; hb.i_w(rngX) = 4;          % NBG report: Fed at 4% (Sept 2026); update when role 3 has the NBG path
pl = Plan.forModel(m, rngF);
pl = exogenize(pl, rngX, 'i_w');
pl = endogenize(pl, rngX, 'res_i_w');
fc_b = simulate(m, hb, rngF, 'plan', pl, 'prependInput', true);

% (n8) neutral rate 8%: premium 4 instead of 3 keeps the anchors (1 + 4 + 0 = 5, 5 + 3 = 8)
p8 = p; p8.ss_prem_uip = 4; p8.ss_r_cb_ref_tnd = (p8.ss_i_w - p8.ss_dl_cpiw) + p8.ss_prem_uip + p8.ss_dl_reer_tnd;
m8 = sstate(solve(assign(m, p8)));
[~, f8] = filter(m8, d, firstHist:lastHist);
fc_n8 = simulate(m8, f8.mean, rngF, 'prependInput', true);

% Annual numbers as the NBG counts them: averages over the year, GDP growth from summed levels
years = 2026:2028;
runs = {fc, fc_b, fc_n8}; names = {'a', 'b', 'n8'};
T = table(years', 'VariableNames', {'year'});
for r = 1:3
    x = runs{r}; cpi = zeros(3,1); gdp = cpi; rate = cpi;
    lev = exp(x.l_gdp/100);
    for k = 1:3
        q = qq(years(k),1):qq(years(k),4); q0 = qq(years(k)-1,1):qq(years(k)-1,4);
        cpi(k)  = mean(100*(exp(x.d4l_cpi(q)/100) - 1));   % model y-o-y is 100*log; the NBG reports simple % changes
        rate(k) = mean(x.i_pol(q));
        gdp(k)  = 100*(sum(lev(q))/sum(lev(q0)) - 1);
    end
    T.(['cpi_' names{r}]) = round(cpi, 2); T.(['gdp_' names{r}]) = round(gdp, 2); T.(['rate_' names{r}]) = round(rate, 2);
end
T.cpi_nbg = [5.4; 3.5; 2.5]; T.gdp_nbg = [7.2; 5.5; 5.0]; T.rate_nbg = [8.3; 8.3; 7.1];   % NBG MPR Oct 2026, table 4.1
disp(T);
writetable(T, 'results/forecast_annual.csv');

% Chart: history and the base forecast
rngPlot = qq(2018,1):lastFore;
list  = {'d4l_cpi', 'i_pol', 'l_gdp_gap', 'dl_uah_usd'};
ttl   = {'Inflation, % y-o-y', 'Policy rate, %', 'Output gap, %', 'GEL/USD, % q-o-q annualised'};
figure('Name', 'Base forecast, Georgia', 'Position', [50 50 1100 650]);
for i = 1:numel(list)
    subplot(2,2,i);
    plot(rngPlot, [fc.(list{i}), fc_b.(list{i})], 'LineWidth', 2); grid on;
    highlight(rngF, 'Color', 0.92);
    title(ttl{i});
end
legend('(a) base', '(b) NBG Fed assumption', 'Location', 'best');

save('results/forecast_base.mat', 'fc', 'fc_b', 'fc_n8', 'firstFore', 'lastFore');
databank.toCSV(fc, 'results/forecast_base.csv', qq(2023,1):lastFore, 'decimals', 3);
