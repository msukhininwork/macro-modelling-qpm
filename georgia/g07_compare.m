%% 7. Comparison: our forecast against the NBG (MPR Oct 2026) and the IMF (WEO Oct 2026)
% Role 3. Run main_georgia.m and main_food.m first (needs results/forecast_base.mat and forecast_food.mat)
% Output: results/compare_annual.csv, results/compare_2026q4.csv, output/compare_*.png
cd(fileparts(mfilename('fullpath')));
if ~exist('output', 'dir'), mkdir('output'); end

base = load('results/forecast_base.mat');   % fc = (a) base, fc_b = (b) NBG Fed assumption, fc_n8 = neutral rate 8%
food = load('results/forecast_food.mat');   % fc = base with the food block
lastHist = base.firstFore - 1;
lastFore = base.lastFore;

% Model y-o-y inflation is 100*log; NBG, IMF and Geostat report simple % changes
pct = @(x) 100*(exp(x/100) - 1);

%% Other forecasts
% NBG, central scenario and the high/low corridor, quarterly (benchmark/ from the MPR charts XLSX)
nbg = readtable('benchmark/nbg_mpr_2026q4_quarterly.csv', 'TextType', 'string');
nbgStart = qq(double(extractBefore(nbg.quarter(1), "Q")), double(extractAfter(nbg.quarter(1), "Q")));
nbgCpi   = Series(nbgStart, nbg.cpi_yoy_central);
nbgCpiH  = Series(nbgStart, nbg.cpi_yoy_high);
nbgCpiL  = Series(nbgStart, nbg.cpi_yoy_low);
nbgRate  = Series(nbgStart, nbg.i_pol_central);
nbgRateH = Series(nbgStart, nbg.i_pol_high);
nbgRateL = Series(nbgStart, nbg.i_pol_low);
nbgGdp   = readtable('benchmark/nbg_mpr_2026q4_gdp_annual.csv');   % NBG gives GDP only by year

% IMF WEO October 2026 (imf.org/external/datamapper, PCPIPCH and NGDP_RPCH, downloaded 17.12.2026)
imf = readtable('benchmark/imf_weo_2026oct.csv');

% Facts after 21 Oct 2026: Geostat CPI, same month of previous year = 100, read 17.12.2026
% (geostat.ge/media/84610/consumer-price-index-to-the-same-month-of-previous-year.xlsx)
% Oct 2026 = 105.8512, Nov 2026 = 105.8525. December is published in January, so 2026Q4 is 2 of 3 months
cpiFact = mean([5.8512, 5.8525]);

%% Annual numbers, counted the way the NBG counts them (same method as g05_forecast.m)
years = (2026:2028)';
[cpiA,  gdpA,  rateA ] = annual(base.fc,    years);
[cpiB,  gdpB,  rateB ] = annual(base.fc_b,  years);
[cpiN8, gdpN8, rateN8] = annual(base.fc_n8, years);
[cpiF,  gdpF,  rateF ] = annual(food.fc,    years);

cpiNbg = zeros(numel(years), 1); rateNbg = cpiNbg;
for k = 1:numel(years)
    q = qq(years(k),1):qq(years(k),4);
    cpiNbg(k)  = mean(nbgCpi(q));    % NBG annual numbers are averages of the quarters
    rateNbg(k) = mean(nbgRate(q));
end
gdpNbg = nbgGdp.gdp_growth_central(ismember(nbgGdp.year, years));
cpiImf = imf.cpi_avg(ismember(imf.year, years));
gdpImf = imf.gdp_growth(ismember(imf.year, years));

T = table(years, cpiA, cpiB, cpiN8, cpiF, cpiNbg, cpiImf, ...
                 gdpA, gdpB, gdpN8, gdpF, gdpNbg, gdpImf, ...
                 rateA, rateB, rateN8, rateF, rateNbg, ...
    'VariableNames', {'year', 'cpi_a', 'cpi_b', 'cpi_n8', 'cpi_food', 'cpi_nbg', 'cpi_imf', ...
                              'gdp_a', 'gdp_b', 'gdp_n8', 'gdp_food', 'gdp_nbg', 'gdp_imf', ...
                              'rate_a', 'rate_b', 'rate_n8', 'rate_food', 'rate_nbg'});
T{:, 2:end} = round(T{:, 2:end}, 2);
disp(T);
writetable(T, 'results/compare_annual.csv');

%% Who guessed better: inflation in 2026Q4 against the Geostat fact
q4 = qq(2026,4);
fcName = ["our model (a)"; "our model with food"; "NBG central"];
fcVal  = [pct(base.fc.d4l_cpi(q4)); pct(food.fc.d4l_cpi(q4)); nbgCpi(q4)];
W = table(fcName, round(fcVal, 2), repmat(round(cpiFact, 2), 3, 1), round(fcVal - cpiFact, 2), ...
    'VariableNames', {'forecast', 'cpi_2026q4', 'fact_oct_nov', 'error'});
disp(W);
writetable(W, 'results/compare_2026q4.csv');

% Check: the last history quarter should match the NBG history (both are data)
fprintf('2026Q3 inflation: model history %.2f%%, NBG %.2f%%\n', pct(base.fc.d4l_cpi(lastHist)), nbgCpi(lastHist));

%% Charts: data grey, our forecast solid, (b) dashed, NBG dots, target 3% horizontal line
grey = [0.6 0.6 0.6]; blue = [0 0.45 0.74]; red = [0.85 0.33 0.1];
% Plain MATLAB plots on a numeric x-axis (decimal years), so IRIS cannot rescale the axis;
% clip() leaves NaN outside the part of each line we want to show
rngAll = qq(2023,1):lastFore;
t = 2023 + (0:numel(rngAll)-1)'/4;          % 2023Q1 = 2023.00, 2023Q2 = 2023.25, ...
v    = @(x) x(rngAll);                        % Series -> numbers on rngAll (NaN where empty)
hst  = @(x) v(clip(x, qq(2023,1), lastHist));
fore = @(x) v(clip(x, lastHist, lastFore));   % start at the last data point so the lines join
nbgF = @(x) v(clip(x, q4, lastFore));

% 1. Inflation by quarter
figure('Name', 'Inflation: our forecast vs NBG', 'Position', [50 50 900 500]); hold on;
h1 = plot(t, hst(pct(base.fc.d4l_cpi)), 'Color', grey, 'LineWidth', 2);
h2 = plot(t, fore(pct(base.fc.d4l_cpi)), 'Color', blue, 'LineWidth', 2);
h3 = plot(t, fore(pct(base.fc_b.d4l_cpi)), 'Color', blue, 'LineWidth', 1.5, 'LineStyle', '--');
h4 = plot(t, nbgF(nbgCpi), 'LineStyle', 'none', 'Marker', 'o', 'Color', red, 'MarkerFaceColor', red);
h5 = plot(t, [nbgF(nbgCpiH), nbgF(nbgCpiL)], 'LineStyle', ':', 'Color', red, 'LineWidth', 1);
h6 = plot(t, v(Series(q4, cpiFact)), 'LineStyle', 'none', 'Marker', 'p', 'MarkerSize', 14, ...
          'Color', 'k', 'MarkerFaceColor', 'k');
yline(3, ':', 'target 3%');
xline(t(numel(qq(2023,1):lastHist)), ':', 'last data 2026Q3');
xlim([t(1) t(end)]); xticks(2023:2030);
grid on; ylabel('Inflation, % y-o-y');
title('Inflation: our forecast vs NBG (MPR Oct 2026)');
legend([h1 h2 h3 h4 h5(1) h6], {'data', 'our forecast (a)', '(b) NBG Fed assumption', ...
       'NBG central', 'NBG high/low scenarios', 'fact Oct-Nov 2026 (Geostat)'}, 'Location', 'northeast');
exportgraphics(gcf, 'output/compare_inflation.png');

% 2. Policy rate by quarter
figure('Name', 'Policy rate: our forecast vs NBG', 'Position', [80 80 900 500]); hold on;
h1 = plot(t, hst(base.fc.i_pol), 'Color', grey, 'LineWidth', 2);
h2 = plot(t, fore(base.fc.i_pol), 'Color', blue, 'LineWidth', 2);
h3 = plot(t, fore(base.fc_b.i_pol), 'Color', blue, 'LineWidth', 1.5, 'LineStyle', '--');
h7 = plot(t, fore(base.fc_n8.i_pol), 'Color', blue, 'LineWidth', 1, 'LineStyle', '-.');
h4 = plot(t, nbgF(nbgRate), 'LineStyle', 'none', 'Marker', 'o', 'Color', red, 'MarkerFaceColor', red);
h5 = plot(t, [nbgF(nbgRateH), nbgF(nbgRateL)], 'LineStyle', ':', 'Color', red, 'LineWidth', 1);
yline(7, ':', 'NBG neutral rate 7%');
xline(t(numel(qq(2023,1):lastHist)), ':', 'last data 2026Q3');
xlim([t(1) t(end)]); xticks(2023:2030);
grid on; ylabel('Policy rate, % per year');
title('Policy rate: our forecast vs NBG (MPR Oct 2026)');
legend([h1 h2 h3 h7 h4 h5(1)], {'data', 'our forecast (a)', '(b) NBG Fed assumption', ...
       'sensitivity: neutral rate 8%', 'NBG central', 'NBG high/low scenarios'}, 'Location', 'northeast');
exportgraphics(gcf, 'output/compare_rate.png');

% 3. Annual GDP growth and inflation: us, NBG, IMF
figure('Name', 'Annual: us vs NBG vs IMF', 'Position', [110 110 1100 450]);
subplot(1,2,1);
bar(years, [T.gdp_a, T.gdp_food, T.gdp_nbg, T.gdp_imf]); grid on;
ylabel('Real GDP growth, % per year'); title('Real GDP growth');
legend('our forecast (a)', 'our forecast with food', 'NBG', 'IMF WEO', 'Location', 'northeast');
subplot(1,2,2);
bar(years, [T.cpi_a, T.cpi_food, T.cpi_nbg, T.cpi_imf]); grid on; yline(3, ':');
ylabel('Inflation, annual average, %'); title('Inflation (annual average)');
legend('our forecast (a)', 'our forecast with food', 'NBG', 'IMF WEO', 'Location', 'northeast');
exportgraphics(gcf, 'output/compare_annual.png');

%% Local function
function [cpi, gdp, rate] = annual(x, years)
% Same method as g05_forecast.m: annual averages, GDP growth from summed levels
n = numel(years); cpi = zeros(n,1); gdp = cpi; rate = cpi;
lev = exp(x.l_gdp/100);
for k = 1:n
    q = qq(years(k),1):qq(years(k),4); q0 = qq(years(k)-1,1):qq(years(k)-1,4);
    cpi(k)  = mean(100*(exp(x.d4l_cpi(q)/100) - 1));
    rate(k) = mean(x.i_pol(q));
    gdp(k)  = 100*(sum(lev(q))/sum(lev(q0)) - 1);
end
end
