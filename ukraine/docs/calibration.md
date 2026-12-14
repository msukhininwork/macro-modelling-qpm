# Calibration: every number and why

The model is calibrated, not estimated: the sample is short and broken by two crises (2014–15, 2022) and two monetary regimes (peg until 2015, inflation targeting after; fixed rate again in 2022–23). This is also how the NBU builds its QPM (Grui & Vdovychenko 2019, section 4). Each value below has three things: what it means, where it comes from, and how we checked it.

Rule (teacher, 14.12.2026): course-model values can stay; anything changed or added must be backed by a paper or an official report.

Sources: **[C]** class model (ua_model_09, classes 08–09), **[N]** NBU QPM (Grui & Vdovychenko 2019, tables 1–6), **[IMF]** IMF Country Reports on Ukraine 22/74 and 22/323, **[D]** our data (`data/ua_data.csv`, computed with the numbers below), **[S]** Ukrstat, **[H]** KSE Macroeconomic Handbook.

## Steady state (long run, % a year)

| Parameter | Value | Meaning | Why this value | Check |
|---|---|---|---|---|
| ss_dl_cpi_tar | 5 | inflation target | NBU target 5% ± 1 [N] | base inflation converges to 5 by 2029 |
| ss_dl_gdp_tnd | 4 | potential growth after the war | [C] = [N] (table 6: below the 4.5% average of emerging Europe, above recent Ukrainian growth, because of reforms and convergence) = [IMF] 22/74 (March 2022): pre-war growth potential estimated at 4.0%. Our data give only 0.5% a year for 2004–2021 because of the 2008–09 and 2014–15 crises | sensitivity 3 vs 4 |
| ss_dl_reer_tnd | −1 | real appreciation (Balassa–Samuelson) | [C], [N]. Data [D]: −1.5% a year in 2016–2026, −0.4% in 2004–2021; −1 lies between | — |
| ss_prem_uip | 5 | risk premium after the war | [C]; [N] uses 4 pre-war. Data [D]: average 7.5 in 2010–2021 (incl. 2014–15 crisis); 5 assumes partial normalisation | — |
| ss_i_w | 3 | foreign (Fed) rate | [C]; Fed rate 3.3 in 2026 [D] | — |
| ss_dl_cpiw | 3 | foreign inflation in USD | [C]; data [D] average 2.3 in 2004–2026 (our proxy is noisy) | — |
| neutral real rate | 4 in steady state | not a parameter: each quarter r̄ moves towards (i_w − π_w) + **premium trend** + Δz̄{+1} (a temporary premium shock does not move it: NBU p. 27), smoothed with the course persistence 0.9 (NBU eq. 8, p. 17–18). With a constant 4 (first version) the real rate gap averaged +8 to +10 pp in 2016–2026: wartime premia of 7–30 pp were not in the neutral rate | a01: UIP check 3 + 5 + 1 = 9 |

## Short-run coefficients

| Parameter | Value | Meaning | Why this value | NBU QPM |
|---|---|---|---|---|
| a1 | 0.55 | output gap persistence | [C]; lower than the NBU value because Ukrainian GDP is more volatile | 0.7 |
| a2 | 0.10 | real monetary conditions in the IS curve | [C]; bottom of the 0.1–0.4 range (Laxton & Scott), weak transmission | 0.065 + 0.035 = 0.1 |
| a3 | 0.2 | fiscal impulse in the IS curve: 1 pp of GDP more deficit → output gap +0.2 pp | [N] table 1 (ρ1), calibrated on a SVAR for Ukraine (Vdovychenko 2018a) | 0.2 |
| b1, b2 | 0.35, 0.45 | core: inertia, expectations | [C]; backward share 0.35/(0.35+0.45) = 44% reflects imperfect credibility | 0.25, 0.7 |
| 1 − b1 − b2 | 0.2 | core: weight of the target | so that inflation = target in the steady state | — |
| b3, b4 | 0.2, 0.2 | core: output gap, REER gap | [C] | 0.18, 0.06 |

## Fiscal impulse (data)

NBU QPM eq. (1): the fiscal impulse is the change in the structural deficit, exogenous white noise (zero in the forecast = neutral fiscal stance). Our series (a03): `DEF_GDP` is the quarterly deficit, % of GDP, not seasonally adjusted, so we take its 4-quarter average (≈ annual deficit) and the quarterly change of that average. Simplification: total, not structural deficit (no tax elasticities for Ukraine). Size [D]: sd 1.65 pp in 2012–2026; largest +7.5 in 2022Q2; 2026Q1–Q3 negative (consolidation, −1.5 to −2 per quarter).

## Inflation components: why food and fuel are different

Data [D], 2016–2026, y-o-y: headline sd 5.5, food sd 7.5 (correlation with headline 0.91), transport sd 9.1 (correlation 0.64). Food moves with the economy but is hit by harvests; transport follows oil and the exchange rate. Relative trends 2007–2026: food +0.15% a year vs headline (≈ 0), transport +1.3% (tariff and fuel price liberalisation). Food has strong seasonality (Q3 q-o-q −1.7% on average vs +3 to +4% in other quarters), so food and transport are seasonally adjusted in a03 with stable seasonal factors (median q-o-q change of each quarter minus the yearly average; food: Q1 +1.9, Q2 +1.3, Q3 −4.0, Q4 +0.8 pp; transport has almost none). X13 cannot run in MATLAB Online, and a simple method gives the same result on every computer.

Food and fuel coefficients are **exactly** the NBU QPM values (table 2: raw food α3…δ3, petrol α4…θ4). Equations follow NBU eq. (3)–(4) with two simplifications: (1) NBU uses the FAO world food index for imported food prices; we have no FAO series, so imported prices are trade partners' inflation in hryvnias, as in the NBU core equation (2); (2) NBU expectations are a mix of past and model-consistent headline inflation; we use each component's own model-consistent expectation, as in the course model.

| Parameter | Food | Fuel (transport) | NBU symbol | Why they differ |
|---|---|---|---|---|
| inertia (f1 / o1) | 0.40 | 0.30 | α3 / α4 | food prices adjust with harvest cycles; fuel reprices fast |
| expectations (f2 / o2) | 0.55 | 0.40 | β3 / β4 | — |
| imported prices in UAH, 1 − inertia − expectations | 0.05 (π^W + Δs − Δz̄) | **0.30** (Δoil + Δs − Δz̄) | 1 − α − β | fuel is imported: direct pass-through of Brent and the hryvnia; food is mostly domestic |
| output gap (f3 / o3) | 0.10 | 0.04 | γ3 / γ4 | food demand is inelastic, fuel demand even less |
| REER gap, lagged (f4 / o4) | 0.05 | 0.18 | δ3 / δ4 | importers' real costs matter more for fuel |
| oil price gap, minus (o5) | — | 0.18 | θ4 | oil above trend is expected to fall back, so less is passed through |

Basket weights [S]: Ukrstat CPI weight structure for 2023, the current one (`docs/sources/ukrstat_cpi_weights_2023.xlsx`): food and non-alcoholic beverages (COICOP 01) 0.3998 → **0.40**; transport (COICOP 07) 0.0963 → **0.10**, of which fuels and lubricants (07.2.2) 0.0334. Core gets the rest, 1 − 0.40 − 0.10 = 0.50. The −dl_reer_tnd term makes fuel inflation equal the target in the steady state: 3 (world oil in USD) + 1 (hryvnia) + 1 (real appreciation) = 5.
| c1 | 0.8 | rate smoothing | [C]; NBU 2019 value 0.6. Higher smoothing fits wartime: the NBU changed the rate in small steps (15 → 16.5 in Jul–Oct 2026) | 0.6 |
| c2 | 2.5 | reaction to inflation | [C]; > 1 (Taylor principle) | 2 |
| c3 | 0.4 | reaction to the output gap | [C] = [N] | 0.4 |

## Persistence of trends and exogenous variables

| Parameter | Value | Why |
|---|---|---|
| rho_gdp_tnd, rho_reer_tnd | 0.8 | [C]; [N] 0.85 and 0.75 |
| rho_r_tnd | 0.9 | [C]; the neutral rate moves slowly |
| rho_prem | 0.7 | [C], now on the premium gap. (Data AR(1) is 0.80–0.89, but no paper to back a change) |
| rho_prem_tnd | 0.8 | premium = trend + gap, as in [N] p. 19; trend persistence = the course value for trends (rho_gdp_tnd, rho_reer_tnd) |
| rho_i_w | 0.8 | [C] |
| rho_cpiw | 0.7 | [C]; data AR(1) only 0.27 (noisy proxy), so we keep the class value |
| rho_roil_gap, rho_roil_tnd | 0.8 | [C]: HW2 starter `ua_model_09_oil.model` (same equations and values) |
| ss_dl_roil_tnd | 0 | [C]: class 09 `starter/b02_model_oil.m`: no trend in the real oil price in the long run |

## Filter: shock standard deviations and tunes (a01, a04)

Only the ratios matter: they decide how the filter splits a move in the data. With IRIS defaults (1 for every shock) the neutral real rate absorbed the 2014–15 and 2022 rate decisions, and the real rate gap averaged +12.7 pp (first run, 14.12.2026).

| Shock | Std | Why |
|---|---|---|
| res_l_gdp_gap | 1 | demand shocks, the reference |
| res_dl_gdp_tnd | 0.5 | potential growth changes slowly |
| res_dl_cpi_core / food / fuel | 2 / 3 / 4 | Ukrainian inflation is mostly supply-driven; with 1 the filter read inflation swings as demand (gap 2021 +4.3, 2024 +2.7). Components are more volatile than headline [D] |
| res_i_pol | 1 | rule deviations under inflation targeting |
| res_r_cb_ref_tnd | 0.3 | the neutral real rate moves slowly |
| res_prem_uip (gap), res_l_uah_usd, res_dl_reer_tnd | 1 | |
| res_prem_tnd | 0.5 | the premium trend moves slowly |
| res_l_roil_gap / res_dl_roil_tnd | 10 / 1 | Brent swings are mostly cyclical |
| res_l_gdp_tnd_brk | — | not a random shock: observed exactly, set in a04 (below) |

**War breaks in the level of potential GDP** (a04, variable `l_gdp_tnd_brk`, observed exactly). A growth shock would spread the break over many quarters and let the smoother start it before the event (first version: potential already falling in 2021, output gap 2021Q4 +5.3 vs IMF −1.2). NBU practice: "a drop in potential GDP in early 2015" [N, p. 23].

| Quarters | Break, 100·log | Why this size |
|---|---|---|
| 2014Q3, Q4, 2015Q1 | −3.5, −3.5, −3 (−10) | occupied Donbas ≈ 10% of GDP (Aslund, Atlantic Council 2015); Crimea is excluded from Ukrstat data on a comparable basis (NBU: no direct effect on 2014 growth) |
| 2022Q1, Q2 | −15, −15 (−30) | GDP fell about equally in both quarters; total chosen so that the filtered gap matches outside estimates: [IMF] 22/323: 2021 −1.2, 2022 −8.2; NBU: gap ≈ 0 in 2024; [H]: 2026 −2.6. a04 prints all of them |

No tune for the REER trend in 2014–15: the NBU reads that devaluation as a return to trend after overvaluation under the fixed rate (negative REER gaps 2010–2014) [N, p. 23–24]. An earlier version let the trend jump; removed.

Tunes (larger std only in these quarters, a04):

| Shock | Quarters | Std | Why |
|---|---|---|---|
| res_l_gdp_gap | 2020Q2–Q3 | 5 | COVID-19 lockdown is temporary: without it the filter cut potential in 2020 and showed a gap of +4.7 in 2021 (IMF 22/323: −1.2) |
| res_i_pol | 2010Q1–2015Q4 / 2022Q1–2023Q2 | 5 | no inflation targeting yet (IT from 2016); war freeze at 25% |
| res_l_uah_usd | 2010Q1–2013Q4 / 2022Q1–2023Q3 | 5 | fixed exchange rate: UIP does not hold |

## How we check the calibration (lecture 7)

1. Steady state solves; anchors consistent (a01 table and UIP check).
2. IRFs have the right signs and return to zero within 12–20 quarters (a02).
3. Filtered gaps average about zero; 2026 output gap close to −2.6 [H] (a04).
4. Base forecast close to the NBU (October 2026): inflation 12.5 / 7.3 / 5.0, GDP −0.4 / +0.4 / +2.2 for 2026–28 (a05; differences explained by role A).
5. Robustness: scenario re-run with NBU values (a1 = 0.7, c1 = 0.6, c2 = 2) — conclusions must not change.
