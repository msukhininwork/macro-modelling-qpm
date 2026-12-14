%% a07_graphs.m -- графіки «база проти сценарію» і декомпозиція інфляції (роль C)
% Запуск: одразу після a06_scenario.m (у робочому просторі є m, sBase, sScen).
% Результат: results/scen_panels.png, scen_decomp_shocks.png, scen_decomp_components.png

rngPlot = qq(2024,1):qq(2029,4);
rngDec  = qq(2027,1):qq(2029,4);
labels  = dat2str(rngDec);
xx      = 1:numel(rngDec);
if ~exist('results', 'dir'), mkdir('results'); end   % папка для картинок

%% 1. П'ять панелей «база проти сценарію» і панель різниць
vars   = {'l_gdp_gap', 'd4l_cpi', 'rs', 'prem_uip'};
titles = {'Розрив ВВП, % від потенціалу', 'Інфляція, % р/р', ...
          'Облікова ставка, % річних', 'Премія за ризик, % річних'};
fig = figure('Position', [100 100 1200 700]);
for k = 1:numel(vars)
    subplot(2, 3, k);
    plot(rngPlot, [sBase.(vars{k}), sScen.(vars{k})]); grid on;
    title(titles{k});
end
subplot(2, 3, 5);
plot(rngPlot, [exp(sBase.l_uah_usd/100), exp(sScen.l_uah_usd/100)]); grid on;
title('Курс, грн за долар');
legend('База', 'Сценарій', 'Location', 'best');
subplot(2, 3, 6);
plot(rngPlot, [sScen.l_gdp_gap - sBase.l_gdp_gap, ...
               sScen.d4l_cpi   - sBase.d4l_cpi, ...
               sScen.rs        - sBase.rs]); grid on;
title('Сценарій − база, п.п.');
legend('Розрив ВВП', 'Інфляція р/р', 'Ставка', 'Location', 'best');
exportgraphics(fig, fullfile('results', 'scen_panels.png'), 'Resolution', 200);

%% 2. Декомпозиція за шоками: кожен шок окремо
clear shockGap shockPrem
shockPrem = 0;  a06_scenario;  cGap  = sScen.d4l_cpi - sBase.d4l_cpi;  clear shockPrem
shockGap  = 0;  a06_scenario;  cPrem = sScen.d4l_cpi - sBase.d4l_cpi;  clear shockGap
a06_scenario;                  cAll  = sScen.d4l_cpi - sBase.d4l_cpi;  % обидва шоки

fig = figure('Position', [100 100 1000 450]);
bar(xx, [cGap(rngDec), cPrem(rngDec)], 'stacked'); hold on;
plot(xx, cAll(rngDec), 'k-o', 'LineWidth', 1.5); hold off; grid on;
set(gca, 'XTick', xx, 'XTickLabel', labels); xtickangle(45);
title('Інфляція р/р: сценарій − база за шоками, п.п.');
legend('Шок 1: втрата експорту', 'Шок 2: премія за ризик', 'Разом', 'Location', 'best');
exportgraphics(fig, fullfile('results', 'scen_decomp_shocks.png'), 'Resolution', 200);

%% 3. Декомпозиція за компонентами ІСЦ: їжа, пальне, core
wF = m.w_food;  wE = m.w_fuel;  wC = 1 - wF - wE;
kFood = wF * (sScen.d4l_cpi_food - sBase.d4l_cpi_food);
kFuel = wE * (sScen.d4l_cpi_fuel - sBase.d4l_cpi_fuel);
kCore = wC * (sScen.d4l_cpi_core - sBase.d4l_cpi_core);
fprintf('Перевірка суми компонентів: %.4f (має бути близько 0)\n', ...
    max(abs(kFood(rngDec) + kFuel(rngDec) + kCore(rngDec) - cAll(rngDec))));

fig = figure('Position', [100 100 1000 450]);
bar(xx, [kFood(rngDec), kFuel(rngDec), kCore(rngDec)], 'stacked'); hold on;
plot(xx, cAll(rngDec), 'k-o', 'LineWidth', 1.5); hold off; grid on;
set(gca, 'XTick', xx, 'XTickLabel', labels); xtickangle(45);
title('Інфляція р/р: сценарій − база за компонентами, п.п.');
legend('Їжа', 'Пальне', 'Core', 'Разом', 'Location', 'best');
exportgraphics(fig, fullfile('results', 'scen_decomp_components.png'), 'Resolution', 200);
