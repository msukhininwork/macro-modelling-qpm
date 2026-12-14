%% 4. Filter: trends, gaps and shocks in 2010Q1-2026Q3
% Run a01_model.m and a03_data.m first. Output: results/filter.mat, filter.csv, filter_*.png
cd(fileparts(mfilename('fullpath')));
load('results/data.mat'); load('results/model.mat');

% --- Expert judgment: structural breaks in potential GDP ---------------------------
% The full-scale invasion destroyed capital and labour: most of the 2022 fall is a loss
% of potential, not a negative gap (same idea as the NBU tune for 2015). We let the
% potential-growth shock be much larger in these quarters. Set useTunes = false to compare.
useTunes = true;
ovr = struct();
ovr.std_res_dl_gdp_tnd = Series(qq(2022,1):qq(2022,2), 40);   % 2022: invasion
ovr.std_res_dl_gdp_tnd(qq(2014,3):qq(2015,1)) = 15;            % 2014-15: Crimea and Donbas
% The same 2014-15 break in the equilibrium real exchange rate (lost industry and exports):
% part of the real depreciation is permanent, not a gap
ovr.std_res_dl_reer_tnd = Series(qq(2014,4):qq(2015,2), 10);
% --- Monetary regimes ------------------------------------------------------------
% The rule in the model is inflation targeting (from 2016). Before it (fixed exchange rate
% to 2014, crisis 2014-15) and in the war freeze (rate 25% from June 2022 to July 2023)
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

% Checks (lecture 7 and the Handbook KSE benchmark)
fprintf('Output gap 2021Q4 %+.1f, 2022Q2 %+.1f, 2026Q3 %+.1f (Handbook KSE 2026: about -2.6)\n', ...
    h.l_gdp_gap(qq(2021,4)), h.l_gdp_gap(qq(2022,2)), h.l_gdp_gap(lastHist));
fprintf('Average gaps 2010-2026: output %+.2f, REER %+.2f, real rate %+.2f (should be near 0)\n', ...
    mean(h.l_gdp_gap(firstHist:lastHist)), mean(h.l_reer_gap(firstHist:lastHist)), ...
    mean(h.r_cb_ref_gap(firstHist:lastHist)));
rIT = qq(2016,1):lastHist;   % inflation-targeting period
fprintf('Average gaps 2016-2026 (inflation targeting): output %+.2f, REER %+.2f, real rate %+.2f\n', ...
    mean(h.l_gdp_gap(rIT)), mean(h.l_reer_gap(rIT)), mean(h.r_cb_ref_gap(rIT)));
fprintf('2026Q3: risk premium %.1f pp, neutral real rate %.1f%%, potential growth %.1f%%\n', ...
    h.prem_uip(lastHist), h.r_cb_ref_tnd(lastHist), h.dl_gdp_tnd(lastHist));

save('results/filter.mat', 'm', 'p', 'h', 'firstHist', 'lastHist', 'firstFore', 'lastFore');
databank.toCSV(h, 'results/filter.csv', firstHist:lastHist, 'decimals', 3);
