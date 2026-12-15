%% Role A: expert cost-push shock in 2027 (as the NBU does: energy tariffs, wages)
% Our base gives inflation Dec 2027 well below the NBU (7.3). The model has no new cost
% shocks after 2026, so inflation falls fast to target. Here we add a core cost-push shock
% res_dl_cpi_core in 2027Q1-Q4 (same size each quarter), sized so that Dec-2027 inflation
% hits TARGET. Linear model: base + size * (response to a unit shock).
% Run from ukraine/:  cd('/MATLAB Drive/macro-modelling-qpm/ukraine'); addpath role_a; a_cost_shock
load('results/forecast_base.mat', 'm', 'h', 'fc', 'S', 'sh', 'firstFore', 'lastFore');
rngF  = firstFore:lastFore;
TARGET = 7.3;                          % NBU, Dec 2027 y-o-y. Try also 6 (half the gap)
costRange = qq(2027,1):qq(2027,4);

none = run_shocks(m, h, rngF, struct(), {});
one  = run_shocks(m, h, rngF, struct('res_dl_cpi_core', 1), {costRange});
eff  = one.d4l_cpi(qq(2027,4)) - none.d4l_cpi(qq(2027,4));   % effect of +1 per quarter
size_ = (TARGET - fc.d4l_cpi(qq(2027,4))) / eff;

fc2 = fc;                                 % base + cost shock (linear)
for n = fieldnames(fc)'
    if isa(fc.(n{1}), 'Series') || isa(fc.(n{1}), 'tseries')
        fc2.(n{1}) = fc.(n{1}) + size_*(one.(n{1}) - none.(n{1}));
    end
end
fprintf('Cost shock: %+.2f pp (q-o-q annualised core) each quarter of 2027\n', size_);
fprintf('%-6s %10s %10s %10s %10s\n', 'Year', 'Infl_base', 'Infl_cost', 'Rate_base', 'Rate_cost');
for y = 2026:2029
    fprintf('%-6d %10.2f %10.2f %10.2f %10.2f\n', y, fc.d4l_cpi(qq(y,4)), fc2.d4l_cpi(qq(y,4)), ...
        fc.i_pol(qq(y,4)), fc2.i_pol(qq(y,4)));
end

rngPlot = qq(2024,1):lastFore;
figure('Name', 'Base with a 2027 cost shock', 'Position', [50 50 1100 400]);
subplot(1,2,1); plot(rngPlot, [fc.d4l_cpi, fc2.d4l_cpi], 'LineWidth', 2); grid on; hold on;
highlight(costRange, 'Color', 0.9); title('Inflation, % y-o-y'); legend('base', 'base + cost shock 2027', 'Location', 'best');
subplot(1,2,2); plot(rngPlot, [fc.i_pol, fc2.i_pol], 'LineWidth', 2); grid on; title('Policy rate, %');
exportgraphics(gcf, 'results/forecast_cost_shock.png');
save('results/forecast_cost_shock.mat', 'fc2', 'size_', 'TARGET', 'costRange');
