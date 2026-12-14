%% 1. Model: read, calibrate, solve, check the steady state
% Model file: models/ua_model.model. Parameter table with sources: models/README.md
% Output: results/model.mat (m, p)
cd(fileparts(mfilename('fullpath')));
if ~exist('results', 'dir'), mkdir('results'); end

m = Model.fromFile('models/ua_model.model', 'linear', true);

p = struct();
% --- Steady state (long run), % a year --------------------------------------
p.ss_dl_cpi_tar  = 5;     % NBU inflation target
p.ss_dl_gdp_tnd  = 4;     % potential growth after the war (class 09; NBU QPM 2019: 4)
p.ss_dl_reer_tnd = -1;    % real appreciation, Balassa-Samuelson (class 08; NBU QPM: -1)
p.ss_prem_uip    = 5;     % sovereign risk premium (class 09; NBU QPM pre-war: 4)
p.ss_i_w         = 3;     % foreign (US) policy rate
p.ss_dl_cpiw     = 3;     % foreign inflation in USD
% Neutral real rate from real UIP: r = r_w + prem + dz,  r_w = i_w - pi_w
p.ss_r_cb_ref_tnd = (p.ss_i_w - p.ss_dl_cpiw) + p.ss_prem_uip + p.ss_dl_reer_tnd;

% --- IS curve -----------------------------------------------------------------
p.a1 = 0.55;   % persistence of the output gap
p.a2 = 0.10;   % real monetary conditions (REER gap minus real rate gap)
p.a3 = 0.50;   % export gap: half of lost export revenue hits value added

% --- Inflation: core, food, fuel (transport) ------------------------------------
% Basket weights (Ukrstat CPI weights): food and non-alcoholic beverages ~42% (2024),
% transport ~10% (OPEN: role A to confirm from the Ukrstat 2024 weight table)
p.w_food = 0.42;
p.w_fuel = 0.10;
% Core: demand-driven (class model values)
p.b1 = 0.35;   % inertia (backward-looking expectations)
p.b2 = 0.45;   % forward-looking expectations; anchor weight = 1 - b1 - b2 = 0.2
p.b3 = 0.20;   % output gap
p.b4 = 0.20;   % REER gap (import costs)
% Food: supply-driven, more inertia, weak demand effect (NBU QPM table 2: 0.4 / 0.55 / 0.1 / 0.05)
p.f1 = 0.40;   % inertia
p.f2 = 0.45;   % expectations; anchor = 0.15
p.f3 = 0.10;   % output gap: half of core, food demand is inelastic
p.f4 = 0.10;   % REER gap: food is partly tradable (exports and imports of grain, oil, sugar)
% Fuel (transport CPI): imported, fast pass-through (NBU QPM table 2: 0.3 / 0.4 / import 0.3 / 0.04)
p.o1 = 0.30;   % inertia
p.o2 = 0.40;   % expectations; weight of oil in hryvnias = 1 - o1 - o2 = 0.3
p.o3 = 0.04;   % output gap: almost no demand effect

% --- Policy rule ------------------------------------------------------------------
p.c1 = 0.8;    % smoothing
p.c2 = 2.5;    % reaction to inflation (> 1: Taylor principle)
p.c3 = 0.4;    % reaction to the output gap

% --- Persistence ----------------------------------------------------------------
p.rho_gdp_tnd  = 0.8;
p.rho_r_tnd    = 0.9;
p.rho_prem     = 0.85;  % AR(1) of PREM_UIP in the data: 0.80 (2010-21), 0.89 (2004-23); course: 0.7
p.rho_i_w      = 0.9;   % AR(1) of the Fed rate in the data: 0.98; 0.9 keeps it mean-reverting
p.rho_cpiw     = 0.7;
p.rho_reer_tnd = 0.8;
p.rho_x        = 0.5;  % export gap fades in about 3 quarters once ports reopen

% --- Export channel in UIP ---------------------------------------------------
p.e_x = 0.2;   % 1 pp of GDP less exports -> 0.2% weaker hryvnia per quarter

% --- World oil price (class 09 block) -----------------------------------------
p.ss_dl_roil_tnd = 0;     % no long-run change in the real oil price
p.rho_roil_gap   = 0.8;
p.rho_roil_tnd   = 0.8;

% --- Shock standard deviations for the filter (a04) -----------------------------
% Only the ratios matter: they decide how the filter splits a move in the data between
% a trend and a gap, or between a deviation from the rule and a change in the neutral rate.
% Without them IRIS uses 1 for every shock, and the neutral real rate absorbed the 2014-15
% and 2022 rate decisions (real rate gap averaged +12.7 pp). Regime breaks: tunes in a04.
p.std_res_l_gdp_gap    = 1;     % demand shocks
p.std_res_dl_gdp_tnd   = 0.5;   % potential growth changes slowly
p.std_res_dl_cpi_core  = 1;
p.std_res_dl_cpi_food  = 2;     % components are more volatile than headline
p.std_res_dl_cpi_fuel  = 3;     % (y-o-y sd 2016-26: headline 5.5, food 7.5, transport 9.1)
p.std_res_i_pol        = 1;     % deviations from the rule under inflation targeting
p.std_res_r_cb_ref_tnd = 0.3;   % the neutral real rate moves slowly
p.std_res_prem_uip     = 1;
p.std_res_l_uah_usd    = 1;
p.std_res_dl_reer_tnd  = 1;
p.std_res_l_roil_gap   = 10;    % Brent swings are mostly cyclical (2014-15, 2020, 2022)
p.std_res_dl_roil_tnd  = 1;
p.std_res_x_gap        = 0;     % export gap: scenario-only variable, the filter must not use it

m = assign(m, p);
m = solve(m);
m = sstate(m);
checkSteady(m);

% --- Check the steady state against the numbers we expect (lecture 7) -------
ss = get(m, 'sstateLevel');
pw = p.ss_i_w - p.ss_dl_cpiw;                                   % foreign real rate
expect = struct( ...
    'dl_cpi',       p.ss_dl_cpi_tar, ...
    'd4l_cpi',      p.ss_dl_cpi_tar, ...
    'dl_gdp_tnd',   p.ss_dl_gdp_tnd, ...
    'r_cb_ref_tnd', pw + p.ss_prem_uip + p.ss_dl_reer_tnd, ...
    'i_pol',        p.ss_r_cb_ref_tnd + p.ss_dl_cpi_tar, ...
    'dl_uah_usd',   p.ss_dl_cpi_tar - p.ss_dl_cpiw + p.ss_dl_reer_tnd, ...
    'prem_uip',     p.ss_prem_uip, ...
    'l_gdp_gap',    0, ...
    'l_reer_gap',   0, ...
    'r_cb_ref_gap', 0, ...
    'x_gap',        0, ...
    'dl_cpi_core',  p.ss_dl_cpi_tar, ...
    'dl_cpi_food',  p.ss_dl_cpi_tar, ...
    'dl_cpi_fuel',  p.ss_dl_cpi_tar, ...
    'l_roil_gap',   0, ...
    'dl_poil',      p.ss_dl_roil_tnd + p.ss_dl_cpiw);
names = fieldnames(expect);
expected = cellfun(@(v) expect.(v), names);
model    = cellfun(@(v) real(ss.(v)), names);
disp(table(expected, model, abs(model - expected) < 1e-8, ...
    'RowNames', names, 'VariableNames', {'Expected', 'Model', 'OK'}));
% UIP in the steady state: i = i_w + prem + ds
fprintf('UIP check: i_pol = %.2f,  i_w + prem + dl_uah_usd = %.2f\n', ...
    real(ss.i_pol), real(ss.i_w + ss.prem_uip + ss.dl_uah_usd));

save('results/model.mat', 'm', 'p');
