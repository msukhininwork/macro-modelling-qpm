%% 4. Filter: trends, gaps and shocks in 2010Q1-2026Q4 (2026Q4 partial)
% Run a01_model.m and a03_data.m first. Output: results/filter.mat, filter.csv, filter_*.png
cd(fileparts(mfilename('fullpath')));
load('results/data.mat'); load('results/model.mat');

% --- Expert judgment 1: war breaks in the LEVEL of potential GDP --------------------
% A potential-growth shock spreads a break over many quarters and lets the smoother start
% it before the event (potential falling already in 2021). War is a one-off loss of
% territory, capital and labour, so we cut the level of potential in the quarter it
% happened, as the NBU does ("a drop in potential GDP in early 2015", Grui & Vdovychenko
% 2019, p. 23). Sizes, 100*log points (about % of potential):
%   2014Q3-2015Q1: -10 in total. Occupied Donbas produced about 10% of GDP (Aslund,
%                  Atlantic Council 2015); Crimea (3.7%) is not in the data, Ukrstat
%                  excludes it from 2014 on a comparable basis. Spread over the quarters
%                  of fighting, from summer 2014 to Debaltseve (February 2015).
%   2022Q1-Q2:     -30 in total, half in each quarter (GDP fell about equally in both).
%                  Checked below against outside estimates of the output gap.
brk = Series(firstHist:lastHist, 0);
brk(qq(2014,3):qq(2015,1)) = [-3.5; -3.5; -3];
brk(qq(2022,1):qq(2022,2)) = [-15; -15];
d.BRK_L_GDP_TND = brk;

% --- Expert judgment 2: other structural breaks and regimes ------------------------
useTunes = true;      % false = no tunes below (the level break above always stays)
ovr = struct();
% No break in the REER trend in 2014-15: the NBU reads the 2014-15 devaluation as a return
% to trend after years of overvaluation under the fixed rate (negative REER gaps in
% 2010-2014), Grui & Vdovychenko 2019, p. 23-24
% COVID-19 lockdown (2020Q2-Q3): a temporary fall, not a loss of potential. Without this
% the filter cut potential growth in 2020 and saw a large positive gap in 2021
ovr.std_res_l_gdp_gap = Series(qq(2020,2):qq(2020,3), 5);
% --- Monetary regimes ------------------------------------------------------------
% The rule in the model is inflation targeting: formally adopted in 2015 with a float from
% mid-2015 (Grui & Vdovychenko 2019), so it describes policy from 2016. Before it (fixed
% exchange rate to 2014, crisis 2014-15) and in the war freeze (rate 25% from June 2022 to July 2023)
% the rate did not follow the rule: allow large rule deviations there, so that the
% filter does not move the neutral rate instead.
ovr.std_res_i_pol = Series(qq(2010,1):qq(2015,4), 5);
ovr.std_res_i_pol(qq(2022,1):qq(2023,2)) = 5;
% Fixed exchange rate (to 2014Q1; February 2022 - October 2023): UIP does not hold
ovr.std_res_l_uah_usd = Series(qq(2010,1):qq(2013,4), 5);
ovr.std_res_l_uah_usd(qq(2022,1):qq(2023,3)) = 5;

if useTunes
    try
        [~, f] = filter(m, d, firstHist:lastHist, 'relative', false, 'override', ovr);
    catch err
        warning('Tunes not applied (%s). Filtering without them.', err.message);
        [~, f] = filter(m, d, firstHist:lastHist, 'relative', false);
    end
else
    [~, f] = filter(m, d, firstHist:lastHist, 'relative', false);
end
h = f.mean;

figure('Name', 'Filtered history', 'Position', [50 50 1300 700]);
subplot(2,3,1); plot([h.l_gdp, h.l_gdp_tnd], 'LineWidth', 2); grid on; title('Real GDP and potential, 100*log'); legend('actual', 'potential', 'Location', 'best');
subplot(2,3,2); plot(h.l_gdp_gap, 'LineWidth', 2); grid on; title('Output gap, %');
subplot(2,3,3); plot([h.d4l_cpi, h.i_pol], 'LineWidth', 2); grid on; title('Inflation y-o-y and policy rate, %'); legend('inflation', 'policy rate', 'Location', 'best');
subplot(2,3,4); plot([h.l_reer, h.l_reer_tnd], 'LineWidth', 2); grid on; title('REER and its trend, 100*log'); legend('REER', 'trend', 'Location', 'best');
subplot(2,3,5); plot(h.l_reer_gap, 'LineWidth', 2); grid on; title('REER gap, % (+ = real depreciation)');
subplot(2,3,6); plot([h.r_cb_ref_gap, h.prem_uip], 'LineWidth', 2); grid on; title('Real rate gap and risk premium, pp'); legend('real rate gap', 'premium', 'Location', 'best');
exportgraphics(gcf, 'results/filter_main.png');

% Checks (lecture 7) and outside estimates of the output gap, annual averages:
% IMF Country Report 22/323 (Oct 2022): 2020 -3.0, 2021 -1.2, 2022 -8.2 (a projection made
% with GDP -35% for 2022; actual -29.1%, so the true gap was smaller); NBU Inflation Report:
% in 2024 GDP close to potential (gap about 0); KSE Macro Handbook Q4 2026: 2026 -2.6
yr = @(y) mean(h.l_gdp_gap(qq(y,1):qq(y,4)));
fprintf('Output gap, annual average:  2020 %+.1f (IMF -3.0)  2021 %+.1f (IMF -1.2)  2022 %+.1f (IMF -8.2)  2024 %+.1f (NBU ~0)\n', ...
    yr(2020), yr(2021), yr(2022), yr(2024));
fprintf('Output gap 2021Q4 %+.1f, 2022Q2 %+.1f, 2026 average %+.1f (Handbook KSE 2026: about -2.6)\n', ...
    h.l_gdp_gap(qq(2021,4)), h.l_gdp_gap(qq(2022,2)), yr(2026));
fprintf('Average gaps 2010-2026: output %+.2f, REER %+.2f, real rate %+.2f (should be near 0)\n', ...
    mean(h.l_gdp_gap(firstHist:lastHist)), mean(h.l_reer_gap(firstHist:lastHist)), ...
    mean(h.r_cb_ref_gap(firstHist:lastHist)));
rIT = qq(2016,1):lastHist;   % inflation-targeting period
fprintf('Average gaps 2016-2026 (inflation targeting): output %+.2f, REER %+.2f, real rate %+.2f\n', ...
    mean(h.l_gdp_gap(rIT)), mean(h.l_reer_gap(rIT)), mean(h.r_cb_ref_gap(rIT)));
fprintf('2026Q4: risk premium %.1f pp (trend %.1f), neutral real rate %.1f%%, potential growth %.1f%%\n', ...
    h.prem_uip(lastHist), h.prem_tnd(lastHist), h.r_cb_ref_tnd(lastHist), h.dl_gdp_tnd(lastHist));

save('results/filter.mat', 'm', 'p', 'h', 'firstHist', 'lastHist', 'firstFore', 'lastFore');
databank.toCSV(h, 'results/filter.csv', firstHist:lastHist, 'decimals', 3);
