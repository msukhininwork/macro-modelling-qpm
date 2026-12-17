%% 3. Data: from the raw CSV to what the model observes
% Data: data/ua_data.csv (to 2026Q4, partial; see data/README.md)
% Output: results/data.mat (d and the ranges used by all later scripts)
cd(fileparts(mfilename('fullpath')));
if ~exist('results', 'dir'), mkdir('results'); end

raw = databank.fromCSV('data/ua_data.csv');

% Field names must match !measurement_variables in models/ua_model.model
d = struct();
d.L_GDP     = 100*log(raw.GDP);
d.L_CPI     = 100*log(raw.CPI);
d.L_UAH_USD = 100*log(raw.UAH_USD);
d.PREM_UIP  = raw.PREM_UIP;     % empty from 2024Q1: the filter estimates it from UIP
d.I_POL     = raw.I_POL;
d.L_CPIW    = raw.L_CPIW;       % already 100*log in the file
d.I_W       = raw.I_W;
% CPI components (Ukrstat, not seasonally adjusted in the file, while headline CPI is adjusted):
% remove stable seasonal factors, because food prices fall every summer after the harvest
% (median q-o-q: Q3 about -4 pp below the yearly average). Our own method, not X13: the X13
% program cannot run in MATLAB Online, and the result must be the same on every computer.
d.L_CPI_FOOD = 100*log(seasonallyAdjust(raw.CPI_FOOD));   % food and non-alcoholic beverages, from 2007
d.L_CPI_FUEL = 100*log(seasonallyAdjust(raw.CPI_FUEL));   % transport (COICOP 07), proxy for fuel
d.L_POIL     = 100*log(raw.BRENT);                        % Brent, USD per barrel
% Fiscal impulse (NBU QPM: change in the structural deficit, Vdovychenko 2018b). DEF_GDP is
% the quarterly deficit, % of GDP, not seasonally adjusted (Q4 spending is always high):
% a 4-quarter average gives the annual deficit; its change each quarter is the impulse.
% Simplification: total deficit, not cyclically adjusted (no tax elasticities for Ukraine)
def4   = (raw.DEF_GDP + raw.DEF_GDP{-1} + raw.DEF_GDP{-2} + raw.DEF_GDP{-3})/4;
d.FIMP = def4 - def4{-1};                                 % from 2011Q4

% Ranges used in this and all later scripts
firstHist = qq(2010,1);
lastHist  = qq(2026,4);         % last quarter of history. 2026Q4 is partial (CPI to November,
                                % rate, FX, Brent; GDP and deficit empty): the filter fills the gaps
firstFore = lastHist + 1;
lastFore  = qq(2029,4);         % forecast to the end of 2029
rng = firstHist:lastHist;

for n = fieldnames(d)'
    fprintf('%-10s  missing in history: %d\n', n{1}, sum(isnan(d.(n{1})(rng))));
end

figure('Name', 'Data, y-o-y');
subplot(2,2,1); plot(rng, d.L_GDP - d.L_GDP{-4}, 'LineWidth', 2); grid on; title('Real GDP, % y-o-y');
subplot(2,2,2); plot(rng, [d.L_CPI - d.L_CPI{-4}, d.L_CPI_FOOD - d.L_CPI_FOOD{-4}, d.L_CPI_FUEL - d.L_CPI_FUEL{-4}], 'LineWidth', 2); grid on;
title('CPI, % y-o-y'); legend('headline', 'food', 'transport', 'Location', 'best');
subplot(2,2,3); plot(rng, [d.I_POL, d.PREM_UIP], 'LineWidth', 2); grid on;
title('Policy rate and risk premium, %'); legend('policy rate', 'premium');
subplot(2,2,4); plot(rng, raw.UAH_USD, 'LineWidth', 2); grid on; title('UAH per USD');
exportgraphics(gcf, 'results/data.png');

save('results/data.mat', 'd', 'firstHist', 'lastHist', 'firstFore', 'lastFore');

function x = seasonallyAdjust(x)
    % Stable seasonal factors: median log q-o-q change of each quarter minus the yearly
    % average (so the four factors sum to zero), removed from every year, then cumulated back.
    v  = x.Data;
    ok = find(~isnan(v));
    v  = v(ok(1):ok(end));
    start = x.Start + ok(1) - 1;
    q  = mod(round(start - qq(2000,1)) + (0:numel(v)-1)', 4) + 1;   % 1 = Q1 ... 4 = Q4
    dl = [NaN; diff(log(v))];
    s  = zeros(4, 1);
    for k = 1:4
        s(k) = median(dl(q == k & ~isnan(dl)));
    end
    s   = s - mean(s);
    dla = dl - s(q);
    dla(1) = 0;
    x = Series(start, exp(log(v(1)) + cumsum(dla)));
    fprintf('Seasonal factors Q1-Q4, %%: %s\n', sprintf('%+.2f ', 100*s));
end
