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
fprintf('Estimated risk premium 2026Q3: %.1f pp\n', h.prem_uip(lastHist));

save('results/filter.mat', 'm', 'p', 'h', 'firstHist', 'lastHist', 'firstFore', 'lastFore');
databank.toCSV(h, 'results/filter.csv', firstHist:lastHist, 'decimals', 3);
