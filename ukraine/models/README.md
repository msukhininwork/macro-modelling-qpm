# Model: `ua_model.model`

Class 09 base model (five blocks) with every coefficient as a named parameter, plus one extension: the export gap `x_gap`. Values are set in `a01_model.m`. 24 variables, 24 equations, 11 shocks, 7 observables.

## Equations

| Block | Equation | Variable | Shock | Parameters |
|---|---|---|---|---|
| 1 Output | IS: `l_gdp_gap = a1*gap{-1} + a2*(l_reer_gap - r_cb_ref_gap) + a3*x_gap` | `l_gdp_gap` | `res_l_gdp_gap` | a1, a2, a3 |
| 1 | Potential growth, AR to `ss_dl_gdp_tnd` | `dl_gdp_tnd` | `res_dl_gdp_tnd` | rho_gdp_tnd, ss_dl_gdp_tnd |
| 1 | GDP = trend + gap; trend growth from its level | `l_gdp`, `l_gdp_tnd` | — | — |
| 2 Inflation | Phillips: `dl_cpi = b1*dl_cpi{-1} + b2*dl_cpi{+1} + (1-b1-b2)*target + b3*l_gdp_gap + b4*l_reer_gap` | `dl_cpi` | `res_dl_cpi` | b1–b4, ss_dl_cpi_tar |
| 2 | q-o-q and y-o-y inflation from the CPI level | `l_cpi`, `d4l_cpi` | — | — |
| 3 Policy | Rule: `i_pol = c1*i_pol{-1} + (1-c1)*(neutral + c2*(d4l_cpi - target) + c3*gap)` | `i_pol` | `res_i_pol` | c1, c2, c3 |
| 3 | Real rate `i_pol - d4l_cpi{+3}`; neutral `r_tnd + d4l_cpi{+3}`; real = trend + gap | `r_cb_ref`, `i_pol_neutral`, `r_cb_ref_gap` | — | — |
| 3 | Neutral real rate, AR to `ss_r_cb_ref_tnd` | `r_cb_ref_tnd` | `res_r_cb_ref_tnd` | rho_r_tnd |
| 4 Exchange rate | UIP: `l_uah_usd = l_uah_usd{+1} + (i_w - i_pol + prem_uip)/4 - e_x*x_gap` | `l_uah_usd` | `res_l_uah_usd` | e_x |
| 4 | Risk premium, foreign rate, foreign inflation: AR to steady state | `prem_uip`, `i_w`, `dl_cpiw` | `res_prem_uip`, `res_i_w`, `res_dl_cpiw` | rho_prem, rho_i_w, rho_cpiw |
| 4 | Growth rates from levels | `dl_uah_usd`, `l_cpiw` | — | — |
| 5 REER | `l_reer = l_uah_usd + l_cpiw - l_cpi`; trend growth AR (Balassa–Samuelson); REER = trend + gap | `l_reer`, `dl_reer`, `l_reer_tnd`, `dl_reer_tnd`, `l_reer_gap` | `res_dl_reer_tnd` | rho_reer_tnd, ss_dl_reer_tnd |
| Extension | Export gap, AR(1), zero in history (its std is 0 in the filter) | `x_gap` | `res_x_gap` | rho_x |

## Calibration

| Parameter | Value | Meaning | Source |
|---|---|---|---|
| ss_dl_cpi_tar | 5 | inflation target | NBU |
| ss_dl_gdp_tnd | 4 | potential growth | class 09; NBU QPM 2019 |
| ss_dl_reer_tnd | −1 | real appreciation per year | class 08; NBU QPM 2019 |
| ss_prem_uip | 5 | risk premium | class 09 (NBU QPM pre-war: 4) |
| ss_i_w, ss_dl_cpiw | 3, 3 | foreign rate and inflation | class 09 |
| ss_r_cb_ref_tnd | 4 = (3 − 3) + 5 − 1 | neutral real rate from real UIP | derived |
| a1, a2 | 0.55, 0.10 | gap persistence, monetary conditions | class model (NBU QPM: 0.7, 0.1) |
| a3 | 0.5 | share of lost exports that hits value added | team assumption |
| b1, b2, b3, b4 | 0.35, 0.45, 0.2, 0.2 | inertia, expectations, gap, REER gap | class model |
| c1, c2, c3 | 0.8, 2.5, 0.4 | smoothing, inflation, gap | class model (NBU QPM: 0.6, 2, 0.4) |
| rho_* | 0.7–0.9 | persistence of trends and foreign variables | class model |
| rho_x, e_x | 0.5, 0.2 | export gap persistence; its effect on the hryvnia | team assumption |

Steady state: inflation 5, potential 4, neutral real rate 4, neutral policy rate 9, UAH/USD depreciation 1 a year; UIP: 3 + 5 + 1 = 9.

## Shocks used in the scenario (`a06_scenario.m`)

- `mode = 'shocks'` (team plan): `res_l_gdp_gap` (calibrated to −1.8 pp of output gap), `res_prem_uip` (+1.5 pp), `res_dl_cpi` (0).
- `mode = 'export'` (extension): one shock `res_x_gap` = −2.5 pp of GDP; demand and the hryvnia react together.
