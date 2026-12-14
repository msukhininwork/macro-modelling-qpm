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
| b1, b2 | 0.35, 0.45 | core: inertia, expectations | [C]; backward share 0.35/(0.35+0.45) = 44% reflects imperfect credibility | 0.25, 0.7 |
| 1 − b1 − b2 | 0.2 | core: weight of the target | so that inflation = target in the steady state | — |
| b3, b4 | 0.2, 0.2 | core: output gap, REER gap | [C] | 0.18, 0.06 |

## Inflation components: why food and fuel are different

Data [D], 2016–2026, y-o-y: headline sd 5.5, food sd 7.5 (correlation with headline 0.91), transport sd 9.1 (correlation 0.64). Food moves with the economy but is hit by harvests; transport follows oil and the exchange rate. Relative trends 2007–2026: food +0.15% a year vs headline (≈ 0), transport +1.3% (tariff and fuel price liberalisation). Food has strong seasonality (Q3 q-o-q −1.7% on average vs +3 to +4% in other quarters), so food and transport are seasonally adjusted in a03 with stable seasonal factors (median q-o-q change of each quarter minus the yearly average; food: Q1 +1.9, Q2 +1.3, Q3 −4.0, Q4 +0.8 pp; transport has almost none). X13 cannot run in MATLAB Online, and a simple method gives the same result on every computer.

| Parameter | Food | Fuel (transport) | Why they differ | NBU QPM (food / petrol) |
|---|---|---|---|---|
| inertia (f1 / o1) | 0.40 | 0.30 | food prices adjust with harvest cycles; fuel reprices fast | 0.4 / 0.3 |
| expectations (f2 / o2) | 0.45 | 0.40 | — | 0.55 / 0.4 |
| anchor | target, 0.15 | oil in UAH (dl_poil + dl_uah_usd − dl_reer_tnd), **0.30** | fuel is imported: direct pass-through of Brent and the hryvnia; food is mostly domestic | 0.05 / 0.3 |
| output gap (f3 / o3) | 0.10 | 0.04 | food demand is inelastic, fuel demand even less | 0.1 / 0.04 |
| REER gap (f4) | 0.10 | — (already in the oil term) | food is partly tradable (grain, oil, sugar) | 0.05 / — |
| basket weight (w_food / w_fuel) | 0.42 | 0.10 | Ukrstat 2024: food and non-alcoholic beverages ~42%; transport ~10% **(to confirm, role A)** | — |

Core gets the rest of the basket, 1 − 0.42 − 0.10 = 0.48. The −dl_reer_tnd term makes fuel inflation equal the target in the steady state: 3 (world oil in USD) + 1 (hryvnia) + 1 (real appreciation) = 5.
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
| rho_roil_gap, rho_roil_tnd | 0.8 | [C] |
| rho_x | 0.5 | export gap fades in about three quarters after the ports reopen |
| e_x | 0.2 | 1 pp of GDP less exports → 0.2% weaker hryvnia per quarter; NBU interventions absorbed most of the pressure in 2026 |

## Filter: shock standard deviations and tunes (a01, a04)

Only the ratios matter: they decide how the filter splits a move in the data. With IRIS defaults (1 for every shock) the neutral real rate absorbed the 2014–15 and 2022 rate decisions, and the real rate gap averaged +12.7 pp (first run, 14.12.2026).

| Shock | Std | Why |
|---|---|---|
| res_l_gdp_gap | 1 | demand shocks, the reference |
| res_dl_gdp_tnd | 0.5 | potential growth changes slowly |
| res_dl_cpi_core / food / fuel | 1 / 2 / 3 | components are more volatile than headline [D] |
| res_i_pol | 1 | rule deviations under inflation targeting |
| res_r_cb_ref_tnd | 0.3 | the neutral real rate moves slowly |
| res_prem_uip, res_l_uah_usd, res_dl_reer_tnd | 1 | |
| res_l_roil_gap / res_dl_roil_tnd | 10 / 1 | Brent swings are mostly cyclical |
| res_x_gap | 0 | scenario-only variable |

Tunes (larger std only in these quarters, a04):

| Shock | Quarters | Std | Why |
|---|---|---|---|
| res_dl_gdp_tnd | 2014Q3–2015Q1 / 2022Q1–Q2 | 15 / 40 | loss of capacity: Crimea and Donbas; full-scale invasion |
| res_dl_reer_tnd | 2014Q4–2015Q2 | 10 | part of the 2014–15 real depreciation is a new equilibrium (lost industry and exports) |
| res_i_pol | 2010Q1–2015Q4 / 2022Q1–2023Q2 | 5 | no inflation targeting yet (IT from 2016); war freeze at 25% |
| res_l_uah_usd | 2010Q1–2013Q4 / 2022Q1–2023Q3 | 5 | fixed exchange rate: UIP does not hold |

## How we check the calibration (lecture 7)

1. Steady state solves; anchors consistent (a01 table and UIP check).
2. IRFs have the right signs and return to zero within 12–20 quarters (a02).
3. Filtered gaps average about zero; 2026 output gap close to −2.6 [H] (a04).
4. Base forecast close to the NBU (October 2026): inflation 12.5 / 7.3 / 5.0, GDP −0.4 / +0.4 / +2.2 for 2026–28 (a05; differences explained by role A).
5. Robustness: scenario re-run with NBU values (a1 = 0.7, c1 = 0.6, c2 = 2) — conclusions must not change.
