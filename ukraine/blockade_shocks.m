function sh = blockade_shocks(m, h, rngF, S)
% Blockade shocks per quarter from the settings S (blockade_settings.m). If S.calibrate,
% the demand shock is rescaled so that a half-year blockade lowers the output gap by
% S.gapTarget on average (linear model: response to a unit shock, then solve).
sh = struct('res_l_gdp_gap', S.gdpShock, 'res_prem_uip', S.premShock, 'res_dl_cpi_food', S.foodShock);
if S.oilShock ~= 0, sh.res_l_roil_gap = S.oilShock; end
if S.calibrate
    r    = S.extraBlockade;                                   % a half-year episode
    none = run_shocks(m, h, rngF, struct(), {});
    one  = run_shocks(m, h, rngF, struct('res_l_gdp_gap', 1), {r});
    rest = run_shocks(m, h, rngF, rmfield(sh, 'res_l_gdp_gap'), {r});
    g1   = mean(one.l_gdp_gap(r)  - none.l_gdp_gap(r));
    gR   = mean(rest.l_gdp_gap(r) - none.l_gdp_gap(r));
    sh.res_l_gdp_gap = (S.gapTarget - gR) / g1;
end
end
