%% 3. Data: Georgia, as the NBG saw it on 21 October 2026
% Input: data/ge_data.csv (column UAH_USD is GEL per USD, name kept for the course scripts)
cd(fileparts(mfilename('fullpath')));
if ~exist('results', 'dir'), mkdir('results'); end

raw = databank.fromCSV('data/ge_data.csv');

d = struct();
d.L_GDP     = 100*log(raw.GDP);       % real GDP, seasonally adjusted
d.L_CPI     = 100*log(raw.CPI);       % CPI, seasonally adjusted
d.L_UAH_USD = 100*log(raw.UAH_USD);   % GEL per USD
d.I_POL     = raw.I_POL;              % NBG policy rate
d.PREM_UIP  = raw.PREM_UIP;           % risk premium (Damodaran), ends 2026Q1
d.I_W       = raw.I_W;                % Fed funds rate
d.L_CPIW    = raw.L_CPIW;             % US CPI, already 100*log

firstHist = qq(2010,1);
lastHist  = qq(2026,3);

% Honest start: the NBG report of 21.10.2026 had GDP only to 2026Q2, so 2026Q3 is left to the filter
d.L_GDP(qq(2026,3)) = NaN;

rng = firstHist:lastHist;
figure('Name', 'Data check, Georgia');
subplot(2,3,1); plot(rng, d.L_GDP - d.L_GDP{-4}, 'LineWidth', 2); grid on; title('Real GDP, % y-o-y');
subplot(2,3,2); plot(rng, d.L_CPI - d.L_CPI{-4}, 'LineWidth', 2); grid on; title('Inflation, % y-o-y');
subplot(2,3,3); plot(rng, d.L_UAH_USD - d.L_UAH_USD{-4}, 'LineWidth', 2); grid on; title('GEL/USD, % y-o-y');
subplot(2,3,4); plot(rng, [d.I_POL, d.I_W], 'LineWidth', 2); grid on; title('Policy rates, %'); legend('NBG', 'Fed');
subplot(2,3,5); plot(rng, d.PREM_UIP, 'LineWidth', 2); grid on; title('Risk premium, pp');
subplot(2,3,6); plot(rng, d.L_CPIW - d.L_CPIW{-4}, 'LineWidth', 2); grid on; title('US inflation, % y-o-y');

for n = fieldnames(d)'
    fprintf('%-10s  missing in %s-%s: %d\n', n{1}, dat2char(firstHist), dat2char(lastHist), sum(isnan(d.(n{1})(rng))));
end

save('results/data.mat', 'd', 'firstHist', 'lastHist');
