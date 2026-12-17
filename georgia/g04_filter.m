%% 4. Filter: where is the Georgian economy now?
% Run g02_model.m and g03_data.m first
cd(fileparts(mfilename('fullpath')));
load('results/data.mat'); load('results/model.mat');

[~, f] = filter(m, d, firstHist:lastHist);
h = f.mean;

figure('Name', 'Filtered history, Georgia');
subplot(2,3,1); plot([h.l_gdp, h.l_gdp_tnd], 'LineWidth', 2); grid on; title('Real GDP and potential, 100*log'); legend('actual', 'potential');
subplot(2,3,2); plot(h.l_gdp_gap, 'LineWidth', 2); grid on; title('Output gap, %');
subplot(2,3,3); plot([h.d4l_cpi, h.i_pol], 'LineWidth', 2); grid on; title('Inflation and policy rate, %'); legend('inflation y-o-y', 'policy rate');
subplot(2,3,4); plot([h.l_reer, h.l_reer_tnd], 'LineWidth', 2); grid on; title('REER and its trend, 100*log'); legend('REER', 'trend');
subplot(2,3,5); plot(h.l_reer_gap, 'LineWidth', 2); grid on; title('REER gap, % (+ = weaker lari)');
subplot(2,3,6); plot(h.prem_uip, 'LineWidth', 2); grid on; title('Risk premium, pp');

% Big shocks the filter has to explain: lari devaluation 2015, Covid 2020, migrants and strong lari from 2022
fprintf('Output gap: 2015Q4 %5.1f | 2020Q2 %5.1f | 2022Q4 %5.1f | 2025Q4 %5.1f | 2026Q3 %5.1f\n', ...
    h.l_gdp_gap(qq(2015,4)), h.l_gdp_gap(qq(2020,2)), h.l_gdp_gap(qq(2022,4)), h.l_gdp_gap(qq(2025,4)), h.l_gdp_gap(qq(2026,3)));
fprintf('GDP growth 2026Q3 estimated by the filter: %.1f%% y-o-y\n', h.l_gdp(qq(2026,3)) - h.l_gdp(qq(2025,3)));

save('results/filter.mat', 'h', 'm', 'firstHist', 'lastHist');
databank.toCSV(h, 'results/filter.csv', firstHist:lastHist, 'decimals', 3);
