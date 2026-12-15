# Model checks, comparison with the NBU, sensitivity (role A)

Commit: `_______`  ·  run: `main_ukraine` + `role_a/a_checks`, `a_compare_nbu`, `a_sensitivity`

## 1. Stability and steady state
- Stationary: PASS / FAIL. Largest stable root: ___
- Steady state: inflation ___ (target 5), i_pol ___, potential growth ___, premium ___

## 2. Impulse responses (results/checks_irf.png)
| Shock | Variable | Sign OK | Returns | Comment |
|---|---|---|---|---|
| policy +1 | gap, inflation, UAH | | | |
| demand +1 | inflation, rate | | | |
| food +1 | inflation, rate | | | |
| premium +1 | UAH, inflation | | | |
| oil +10% | fuel inflation | | | |
| fiscal +1 | gap | | | |

## 3. Filter
- Residuals: which ones are large and when (2014-15, 2022?) ___
- Output gap 2022Q2: ___, last quarter: ___ - plausible because ___

## 4. Anchors
- 2029Q4: inflation ___, gap ___, rate ___ -> back to target? ___

## 5. Our base vs NBU (results/compare_nbu.csv)
| Year | Inflation ours | NBU | GDP ours | NBU |
|---|---|---|---|---|
| 2026 | | 12.5 | | -0.4 |
| 2027 | | 7.3 | | 0.4 |
| 2028 | | 5.0 | | 2.2 |

Why we differ: ___

## 6. Sensitivity (results/sensitivity.csv)
- Most important parameter for the base: ___
- Most important for the scenario effect: ___
- Conclusion: the scenario result (+___ pp inflation) is / is not robust.
