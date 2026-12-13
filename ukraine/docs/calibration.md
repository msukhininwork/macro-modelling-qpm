# Calibration: every number and why

The model is calibrated, not estimated: the sample is short and broken by two crises (2014–15, 2022) and two monetary regimes (peg until 2015, inflation targeting after; fixed rate again in 2022–23). This is also how the NBU builds its QPM (Grui & Vdovychenko 2019, section 4). Each value below has three things: what it means, where it comes from, and how we checked it.

Sources: **[C]** class model (ua_model_09, classes 08–09), **[N]** NBU QPM (Grui & Vdovychenko 2019, tables 1–6), **[D]** our data (`data/ua_data.csv`, computed with the numbers below), **[S]** Ukrstat, **[H]** KSE Macroeconomic Handbook.

## Steady state (long run, % a year)

| Parameter | Value | Meaning | Why this value | Check |
|---|---|---|---|---|
| ss_dl_cpi_tar | 5 | inflation target | NBU target 5% ± 1 [N] | base inflation converges to 5 by 2029 |
| ss_dl_gdp_tnd | 4 | potential growth after the war | [C], [N] (4 in 2019). Our data give only 0.5% a year for 2004–2021 because of the 2008–09 and 2014–15 crises, so 4 is a post-war assumption (reconstruction, EU accession). **Open: compare with [H]** | sensitivity 3 vs 4 |
| ss_dl_reer_tnd | −1 | real appreciation (Balassa–Samuelson) | [C], [N]. Data [D]: −1.5% a year in 2016–2026, −0.4% in 2004–2021; −1 lies between | — |
| ss_prem_uip | 5 | risk premium after the war | [C]; [N] uses 4 pre-war. Data [D]: average 7.5 in 2010–2021 (incl. 2014–15 crisis); 5 assumes partial normalisation | — |
| ss_i_w | 3 | foreign (Fed) rate | [C]; Fed rate 3.3 in 2026 [D] | — |
| ss_dl_cpiw | 3 | foreign inflation in USD | [C]; data [D] average 2.3 in 2004–2026 (our proxy is noisy) | — |
| ss_r_cb_ref_tnd | 4 | neutral real rate | **derived**, not chosen: r̄ = (i_w − π_w) + prem + Δz̄ = 0 + 5 − 1 | a01: UIP check 3 + 5 + 1 = 9 |

## Short-run coefficients

| Parameter | Value | Meaning | Why this value | NBU QPM |
|---|---|---|---|---|
| a1 | 0.55 | output gap persistence | [C]; lower than the NBU value because Ukrainian GDP is more volatile | 0.7 |
| a2 | 0.10 | real monetary conditions in the IS curve | [C]; bottom of the 0.1–0.4 range (Laxton & Scott), weak transmission | 0.065 + 0.035 = 0.1 |
| a3 | 0.5 | share of lost exports that hits value added | ours: part of export revenue is imported inputs, part goes to storage | — |
| b1, b2 | 0.35, 0.45 | inertia, expectations | [C]; backward share 0.35/(0.35+0.45) = 44% reflects imperfect credibility | adaptive weight 0.25 |
| 1 − b1 − b2 | 0.2 | weight of the target | so that inflation = target in the steady state | — |
| b3 | 0.2 | output gap in the Phillips curve | [C] | 0.18 |
| b4 | 0.2 | REER gap (import costs) | [C]; strong pass-through in an open economy | 0.06 + direct term |
| c_food | 0.10 | world food price gap | homework 2: food is ~42% of the CPI basket [S], pass-through partial | food block |
| c_oil | 0.05 | world oil price gap | [C]: fuel ~4.4% of the basket [S] plus transport costs | 0.3 in fuel CPI |
| c1 | 0.8 | rate smoothing | [C]; NBU 2019 value 0.6. Higher smoothing fits wartime: the NBU changed the rate in small steps (15 → 16.5 in Jul–Oct 2026) | 0.6 |
| c2 | 2.5 | reaction to inflation | [C]; > 1 (Taylor principle) | 2 |
| c3 | 0.4 | reaction to the output gap | [C] = [N] | 0.4 |

## Persistence of trends and exogenous variables

| Parameter | Value | Why |
|---|---|---|
| rho_gdp_tnd, rho_reer_tnd | 0.8 | [C]; [N] 0.85 and 0.75 |
| rho_r_tnd | 0.9 | [C]; the neutral rate moves slowly |
| rho_prem | **0.85** (class: 0.7) | data [D]: AR(1) of PREM_UIP 0.80 (2010–21) and 0.89 (2004–23). With 0.7 the premium would fall too fast in the forecast and pull the policy rate down unrealistically early |
| rho_i_w | **0.9** (class: 0.8) | data [D]: AR(1) of the Fed rate 0.98; 0.9 keeps it persistent but mean-reverting |
| rho_cpiw | 0.7 | [C]; data AR(1) only 0.27 (noisy proxy), so we keep the class value |
| rho_rfood_gap, rho_roil_gap, rho_*_tnd | 0.8 | homework 2 / [C] |
| rho_x | 0.5 | export gap fades in about three quarters after the ports reopen |
| e_x | 0.2 | 1 pp of GDP less exports → 0.2% weaker hryvnia per quarter; NBU interventions absorbed most of the pressure in 2026 |

## How we check the calibration (lecture 7)

1. Steady state solves; anchors consistent (a01 table and UIP check).
2. IRFs have the right signs and return to zero within 12–20 quarters (a02).
3. Filtered gaps average about zero; 2026 output gap close to −2.6 [H] (a04).
4. Base forecast close to the NBU (October 2026): inflation 12.5 / 7.3 / 5.0, GDP −0.4 / +0.4 / +2.2 for 2026–28 (a05; differences explained by role A).
5. Robustness: scenario re-run with NBU values (a1 = 0.7, c1 = 0.6, c2 = 2) — conclusions must not change.
