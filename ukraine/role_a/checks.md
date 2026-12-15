# Model checks, comparison with the NBU, sensitivity (role A)

Run: `main_ukraine` + `role_a/a_checks`, `a_compare_nbu`, `a_cost_shock`, `a_sensitivity` (15.12.2026, IRIS 20220720)

## 1. Stability and steady state
- Unique stable solution: yes. Largest stable root 0.90 (neutral rate persistence, rho_r_tnd), so trends converge slowly. Levels have unit roots by design.
- Steady state matches lecture 7 numbers exactly: inflation 5 (target), i_pol 9, potential growth 4, premium 5, neutral real rate 4, UAH/USD depreciation 1% a year; UIP holds: 9 = 3 + 5 + 1.

## 2. Impulse responses (results/checks_irf.png)
| Shock | Response | Sign | Back to s.s. in 20 q |
|---|---|---|---|
| policy rate +1 | gap −, inflation −, UAH appreciates | OK | OK |
| demand +1 | inflation +, rate + | OK | OK |
| food +1 | inflation +, rate + | OK | OK |
| risk premium +1 | UAH depreciates, inflation + | OK | OK |
| fiscal impulse +1 | gap + | OK | OK |
| oil price gap +10% | fuel inflation: +2 on impact, then y-o-y negative | expected (see below) | OK |

Oil: the script flags the sign because the largest response is negative, but this follows the NBU QPM (Grui & Vdovychenko 2019, p. 15, eq. 4: minus before the oil price gap). The oil shock is temporary (persistence 0.8): fuel prices rise first (+2), then the price falls back from the peak, so y-o-y fuel inflation turns negative a year later. The negative part is stronger in our model because fuel expectations are fuel inflation itself (as in the class model), while the NBU uses expectations of headline inflation. Equation kept as is: it matches the NBU, the scenario does not use oil shocks (`oilShock = 0`). Known limitation, recorded in `docs/issues.md`.

## 3. Filter (2010–2026)
- Output gap: 2020Q2 −5.6, 2021 +2.4 (IMF −1.2), 2022Q2 −16.5, 2026Q4 −1.8; 2026 average −2.3 (KSE Handbook ≈ −2.6). War and COVID episodes are plausible; 2021 is too positive.
- Residuals are large in crisis quarters (2014–15, 2022): core max 70, fuel 49, food 44, premium 17. Core and premium residuals have positive means (3.7 and 1.6): the model under-explains inflation and the premium, which fits a war economy.
- Average real rate gap 2016–2026 +7.2 (should be ≈ 0): the neutral rate is too low for the inflation-targeting period, or the NBU kept policy tight on purpose.

## 4. Anchors
- 2029Q4: inflation 4.64 (target 5), gap 0.15, rate 8.87 (s.s. 9.00): back to target. PASS.

## 5. Our base vs NBU (Inflation Report, October 2026)
| Year | Inflation ours | NBU | GDP ours | NBU |
|---|---|---|---|---|
| 2026 | 10.0 | 12.5 | 0.0 | −0.4 |
| 2027 | 4.2 | 7.3 | 2.1 | 0.4 |
| 2028 | 3.9 | 5.0 | 6.2 | 2.2 |

Why we differ:
- **Inflation lower.** 2026: our data end in November (10.5% y-o-y) while the NBU forecast was made in October. 2027: the model has no new cost shocks (energy tariffs, wages), and the policy rate is high, so inflation falls fast. With an expert core cost-push shock of +5.4 pp per quarter in 2027 (`a_cost_shock`), inflation in 2027 = 7.3, as the NBU, but the rate goes to 17.4.
- **GDP 2028 much higher (6.2 vs 2.2).** The negative gap closes quickly and potential grows 4% a year after the war: a fast rebound. The NBU assumes slower recovery (war risks, labour shortage). With potential growth 3% (sensitivity) GDP 2027 falls to 1.9.

## 6. Sensitivity (results/sensitivity.csv)
| Run | Infl 2027 base | Scenario − base, infl 2027Q4 | Rate peak diff |
|---|---|---|---|
| our calibration | 4.22 | +0.59 | +0.69 |
| a1 = 0.7 (NBU) | 4.16 | +0.61 | +0.59 |
| c1 = 0.6 (NBU) | 5.20 | +0.57 | +1.03 |
| c2 = 2 (NBU) | 4.22 | +0.62 | +0.60 |
| **all three NBU** | **5.30** | **+0.63** | **+0.77** |
| other 7 runs | 3.83–4.46 | +0.55…+0.66 | +0.50…+0.88 |

- Most important for the base: rate smoothing c1 (less smoothing → inflation 2027 +1 pp).
- Scenario effect: +0.55…+0.66 pp inflation in every run; output gap −1.8 by construction (calibrated).
- Conclusion: **the scenario result is robust**: with the NBU coefficients the blockade adds +0.63 pp to inflation vs +0.59 in our calibration.
