%% Role A, step 3: sensitivity of the base and the scenario to key parameters
% One parameter at a time: re-solve the model, keep the filtered history h fixed
% (simplification: we do not re-filter), rerun base and scenario as in a05/a06.
% Needs results/filter.mat, forecast_base.mat. Edit the list to add runs.
cd(fullfile(fileparts(mfilename('fullpath')), '..'));
load('results/forecast_base.mat', 'm', 'p', 'h', 'S', 'firstFore', 'lastFore');
rngF = firstFore:lastFore;

runs = { ...   % parameter, value, why
    'base',          NaN,  'as in a01';
    'a1',            0.7,  'NBU QPM value (ours 0.55)';
    'c1',            0.6,  'NBU QPM value (ours 0.8)';
    'c2',            2,    'NBU QPM value (ours 2.5)';
    'NBU_all',       NaN,  'a1 = 0.7, c1 = 0.6, c2 = 2 together';
    'c2',            1.5,  'weaker reaction to inflation';
    'c2',            3.5,  'stronger reaction to inflation';
    'a2',            0.20, 'monetary policy works twice as strongly';
    'ss_prem_uip',   4,    'pre-war premium (NBU)';
    'ss_dl_gdp_tnd', 3,    'lower potential growth';
    'f1',            0.44, 'more inertia in food prices (f1+f2 must stay < 1)';
    'b2',            0.30, 'weaker forward-looking expectations (b1+b2 < 1 stays)'};

rows = {};
for k = 1:size(runs, 1)
    mk = m; pk = p;
    if strcmp(runs{k,1}, 'NBU_all')
        pk.a1 = 0.7; pk.c1 = 0.6; pk.c2 = 2;
    elseif ~isnan(runs{k,2})
        pk.(runs{k,1}) = runs{k,2};
    end
    if ~strcmp(runs{k,1}, 'base')
        mk = assign(mk, pk);
        [mk, flag] = solve(mk);
        if ~all(flag)                     % no unique stable solution: skip this run
            fprintf('SKIP %s = %g: model has no unique stable solution\n', runs{k,1}, runs{k,2});
            continue
        end
        mk = sstate(mk);
    end
    sh   = blockade_shocks(mk, h, rngF, S);
    base = run_shocks(mk, h, rngF, sh, {S.baseBlockade});
    scen = run_shocks(mk, h, rngF, sh, {S.baseBlockade, S.extraBlockade});
    gdp27 = mean(base.l_gdp(qq(2027,1):qq(2027,4))) - mean(base.l_gdp(qq(2026,1):qq(2026,4)));
    rows(end+1, :) = {sprintf('%s=%g', runs{k,1}, runs{k,2}), runs{k,3}, ...
        base.d4l_cpi(qq(2027,4)), base.d4l_cpi(qq(2028,4)), gdp27, base.i_pol(qq(2027,4)), ...
        scen.d4l_cpi(qq(2027,4)) - base.d4l_cpi(qq(2027,4)), ...
        mean(scen.l_gdp_gap(S.extraBlockade) - base.l_gdp_gap(S.extraBlockade)), ...
        max(scen.i_pol(rngF) - base.i_pol(rngF))}; %#ok<SAGROW>
end
T = cell2table(rows, 'VariableNames', {'Run', 'Why', 'Infl27_base', 'Infl28_base', 'GDP27_base', ...
    'Rate27Q4_base', 'Infl27_scen_minus_base', 'Gap_scen_minus_base', 'Rate_peak_diff'});
T{:, 3:end} = round(T{:, 3:end}, 2);
disp(T);
writetable(T, 'results/sensitivity.csv');

figure('Name', 'Sensitivity', 'Position', [50 50 1100 450]);
subplot(1,2,1); barh(T.Infl27_base); yticklabels(T.Run); grid on; title('Base: inflation Dec 2027, %');
subplot(1,2,2); barh(T.Infl27_scen_minus_base); yticklabels(T.Run); grid on; title('Scenario - base: inflation 2027Q4, pp');
exportgraphics(gcf, 'results/sensitivity.png');
