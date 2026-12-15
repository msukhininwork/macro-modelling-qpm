%% 2. The Georgia model: parameters, solve, check the steady state
% Same model as class 09; only the numbers below differ from Ukraine
cd(fileparts(mfilename('fullpath')));
if ~exist('results', 'dir'), mkdir('results'); end

m = Model.fromFile('models/ge_model.model', 'linear', true);

% 2.1 Long run of Georgia (Ukraine in brackets, class 09)
p = struct();
p.ss_dl_cpi_tar  = 3;    % (5) inflation target of the NBG
p.ss_dl_gdp_tnd  = 5;    % (4) potential growth, IMF Article IV 2026 (CR 26/133)
p.ss_i_w         = 3;    % (3) Fed rate in the long run
p.ss_dl_cpiw     = 2;    % (3) US inflation in the long run, Fed target; real foreign rate = 1
p.ss_dl_reer_tnd = 0;    % (-1) REER vs USD: +0.8% a year in 2010-2026 data, but 2015 and 2022 jumps drive it; no trend
p.ss_prem_uip    = 3;    % (5) risk premium: Damodaran spread in our data, 3.3 on average 2011-2026, 2.6 in 2026Q1
% Neutral real rate from real UIP: (3 - 2) + 3 + 0 = 4, so neutral nominal rate = 4 + 3 = 7, as the NBG says
p.ss_r_cb_ref_tnd = (p.ss_i_w - p.ss_dl_cpiw) + p.ss_prem_uip + p.ss_dl_reer_tnd;

% 2.2 Two coefficients changed for Georgia (the rest as in Ukraine)
p.rho_i  = 0.9;   % (0.8) slower rate changes: the NBG kept 8% from May 2024 to May 2026
p.b_reer = 0.3;   % (0.2) exchange rate matters more for prices: high dollarisation, NBG estimates pass-through around 50%

m = assign(m, p);
% 2.3 How easily potential can move: shocks to potential growth, the neutral rate and the REER trend
% are 0.35 of the gap shocks (all equal to 1 in the course). Part of the 2022-2025 boom raised potential
% (migrants, IT relocation, transit), but inflation of 5.5% in 2026 shows the economy is still above potential.
% With 1 the filter puts almost all the boom into potential (10% potential growth in 2022);
% with 0.25 almost all of it is a temporary boom and growth collapses to 1.7% in 2027
m = assign(m, 'std_res_dl_gdp_tnd', 0.35, 'std_res_r_cb_ref_tnd', 0.35, 'std_res_dl_reer_tnd', 0.35);
m = solve(m);
m = sstate(m);
checkSteady(m);

% 2.4 The steady state
ss = get(m, 'sstateLevel');
list = {'dl_cpi', 'dl_gdp_tnd', 'i_pol', 'r_cb_ref_tnd', 'prem_uip', 'i_w', 'dl_cpiw', 'dl_reer_tnd', 'dl_uah_usd', 'l_gdp_gap', 'l_reer_gap'};
disp(table(cellfun(@(v) ss.(v), list)', 'RowNames', list', 'VariableNames', {'SteadyState'}));
fprintf('Anchors: i_pol %.2f = r %.2f + target %.2f;  r %.2f = (i_w - cpiw) %.2f + prem %.2f + reer trend %.2f\n', ...
    ss.i_pol, ss.r_cb_ref_tnd, p.ss_dl_cpi_tar, ss.r_cb_ref_tnd, p.ss_i_w - p.ss_dl_cpiw, p.ss_prem_uip, p.ss_dl_reer_tnd);

save('results/model.mat', 'm', 'p');
