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
% (not a parameter: the model computes it each quarter, NBU QPM eq. 8)
r_ss = (p.ss_i_w - p.ss_dl_cpiw) + p.ss_prem_uip + p.ss_dl_reer_tnd;   % = 4

% --- IS curve -----------------------------------------------------------------
p.a1 = 0.55;   % persistence of the output gap
p.a2 = 0.10;   % real monetary conditions (REER gap minus real rate gap)
p.a3 = 0.20;   % fiscal impulse: NBU QPM table 1 (rho1), calibrated on a SVAR (Vdovychenko 2018a)

% --- Inflation: core, food, fuel (transport) ------------------------------------
% Basket weights: Ukrstat CPI weight structure for 2023 (current), docs/sources/
% ukrstat_cpi_weights_2023.xlsx: COICOP 01 food and non-alcoholic beverages 0.3998,
% COICOP 07 transport 0.0963 (of it fuels and lubricants 07.2.2: 0.0334)
p.w_food = 0.40;
p.w_fuel = 0.10;
% Core: demand-driven (class model values)
p.b1 = 0.35;   % inertia (backward-looking expectations)
p.b2 = 0.45;   % forward-looking expectations; anchor weight = 1 - b1 - b2 = 0.2
p.b3 = 0.20;   % output gap
p.b4 = 0.20;   % REER gap (import costs)
% Food and fuel: NBU QPM, Grui & Vdovychenko (2019), table 2 (raw food: alpha3..delta3;
% petrol: alpha4..theta4). Same numbers, only the names differ.
p.f1 = 0.40;   % inertia                                  (alpha3)
p.f2 = 0.55;   % expectations                             (beta3); imported prices 1-f1-f2 = 0.05
p.f3 = 0.10;   % output gap: food demand is inelastic     (gamma3)
p.f4 = 0.05;   % REER gap                                 (delta3)
p.o1 = 0.30;   % inertia                                  (alpha4)
p.o2 = 0.40;   % expectations                             (beta4); oil in hryvnias 1-o1-o2 = 0.3
p.o3 = 0.04;   % output gap: almost no demand effect      (gamma4)
p.o4 = 0.18;   % REER gap                                 (delta4)
p.o5 = 0.18;   % oil price gap, with a minus              (theta4)

% --- Policy rule ------------------------------------------------------------------
p.c1 = 0.8;    % smoothing
p.c2 = 2.5;    % reaction to inflation (> 1: Taylor principle)
p.c3 = 0.4;    % reaction to the output gap

% --- Persistence ----------------------------------------------------------------
p.rho_gdp_tnd  = 0.8;
p.rho_r_tnd    = 0.9;
p.rho_prem     = 0.7;   % course model (now on the premium gap)
p.rho_prem_tnd = 0.8;   % premium trend: course persistence of trends (rho_gdp_tnd, rho_reer_tnd)
p.rho_i_w      = 0.8;   % course model
p.rho_cpiw     = 0.7;
p.rho_reer_tnd = 0.8;

% --- World oil price (class 09 block) -----------------------------------------
p.ss_dl_roil_tnd = 0;     % no long-run change in the real oil price (course: starter/b02_model_oil.m)
p.rho_roil_gap   = 0.8;
p.rho_roil_tnd   = 0.8;

% --- Shock standard deviations for the filter (a04) -----------------------------
% Only the ratios matter: they decide how the filter splits a move in the data between
% a trend and a gap, or between a deviation from the rule and a change in the neutral rate.
% Without them IRIS uses 1 for every shock, and the neutral real rate absorbed the 2014-15
% and 2022 rate decisions (real rate gap averaged +12.7 pp). Regime breaks: tunes in a04.
p.std_res_l_gdp_gap    = 1;     % demand shocks
p.std_res_dl_gdp_tnd   = 0.5;   % potential growth changes slowly
p.std_res_dl_cpi_core  = 2;     % Ukrainian inflation is driven mostly by supply shocks; with 1 the
p.std_res_dl_cpi_food  = 3;     % filter read every inflation swing as demand (gap 2021 +4.3, 2024 +2.7)
p.std_res_dl_cpi_fuel  = 4;     % (y-o-y sd 2016-26: headline 5.5, food 7.5, transport 9.1)
p.std_res_i_pol        = 1;     % deviations from the rule under inflation targeting
p.std_res_r_cb_ref_tnd = 0.3;   % the neutral real rate moves slowly
p.std_res_prem_uip     = 1;     % temporary premium shocks
p.std_res_prem_tnd     = 0.5;   % the premium trend moves slowly
p.std_res_l_uah_usd    = 1;
p.std_res_dl_reer_tnd  = 1;
p.std_res_l_roil_gap   = 10;    % Brent swings are mostly cyclical (2014-15, 2020, 2022)
p.std_res_dl_roil_tnd  = 1;
p.std_res_l_gdp_tnd_brk = 1;
p.std_res_fimp          = 1;    % observed (FIMP), std is irrelevant    % the break is observed exactly (set in a04), std is irrelevant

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
    'i_pol',        r_ss + p.ss_dl_cpi_tar, ...
    'dl_uah_usd',   p.ss_dl_cpi_tar - p.ss_dl_cpiw + p.ss_dl_reer_tnd, ...
    'prem_uip',     p.ss_prem_uip, ...
    'l_gdp_gap',    0, ...
    'l_reer_gap',   0, ...
    'r_cb_ref_gap', 0, ...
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
