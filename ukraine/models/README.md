# Model: `ua_model.model`

Class 09 base model (five blocks) with every coefficient as a named parameter, the world food price block (homework 2) and the oil price block (class 09), plus one extension: the export gap `x_gap`. Values are set in `a01_model.m`, each one explained in `../docs/calibration.md`. 36 variables, 36 equations, 15 shocks, 9 observables.

## Equations

| Block | Equation | Variable | Shock | Parameters |
|---|---|---|---|---|
| 1 Output | IS: `l_gdp_gap = a1*gap{-1} + a2*(l_reer_gap - r_cb_ref_gap) + a3*x_gap` | `l_gdp_gap` | `res_l_gdp_gap` | a1, a2, a3 |
| 1 | Potential growth, AR to `ss_dl_gdp_tnd` | `dl_gdp_tnd` | `res_dl_gdp_tnd` | rho_gdp_tnd, ss_dl_gdp_tnd |
| 1 | GDP = trend + gap; trend growth from its level | `l_gdp`, `l_gdp_tnd` | — | — |
| 2 Inflation | Phillips: `dl_cpi = b1*dl_cpi{-1} + b2*dl_cpi{+1} + (1-b1-b2)*target + b3*l_gdp_gap + b4*l_reer_gap + c_food*l_rfood_gap + c_oil*l_roil_gap` | `dl_cpi` | `res_dl_cpi` | b1–b4, c_food, c_oil, ss_dl_cpi_tar |
| 2 | q-o-q and y-o-y inflation from the CPI level | `l_cpi`, `d4l_cpi` | — | — |
| 3 Policy | Rule: `i_pol = c1*i_pol{-1} + (1-c1)*(neutral + c2*(d4l_cpi - target) + c3*gap)` | `i_pol` | `res_i_pol` | c1, c2, c3 |
| 3 | Real rate `i_pol - d4l_cpi{+3}`; neutral `r_tnd + d4l_cpi{+3}`; real = trend + gap | `r_cb_ref`, `i_pol_neutral`, `r_cb_ref_gap` | — | — |
| 3 | Neutral real rate, AR to `ss_r_cb_ref_tnd` | `r_cb_ref_tnd` | `res_r_cb_ref_tnd` | rho_r_tnd |
| 4 Exchange rate | UIP: `l_uah_usd = l_uah_usd{+1} + (i_w - i_pol + prem_uip)/4 - e_x*x_gap` | `l_uah_usd` | `res_l_uah_usd` | e_x |
| 4 | Risk premium, foreign rate, foreign inflation: AR to steady state | `prem_uip`, `i_w`, `dl_cpiw` | `res_prem_uip`, `res_i_w`, `res_dl_cpiw` | rho_prem, rho_i_w, rho_cpiw |
| 4 | Growth rates from levels | `dl_uah_usd`, `l_cpiw` | — | — |
| 5 REER | `l_reer = l_uah_usd + l_cpiw - l_cpi`; trend growth AR (Balassa–Samuelson); REER = trend + gap | `l_reer`, `dl_reer`, `l_reer_tnd`, `dl_reer_tnd`, `l_reer_gap` | `res_dl_reer_tnd` | rho_reer_tnd, ss_dl_reer_tnd |
| Extension | Export gap, AR(1), zero in history (its std is 0 in the filter) | `x_gap` | `res_x_gap` | rho_x |
| 6 Food | USD price → real price (`l_pfood - l_cpiw`) → trend + gap; gap AR(1), trend growth AR to `ss_dl_rfood_tnd` | `l_pfood`, `dl_pfood`, `l_rfood`, `l_rfood_tnd`, `dl_rfood_tnd`, `l_rfood_gap` | `res_l_rfood_gap`, `res_dl_rfood_tnd` | rho_rfood_gap, rho_rfood_tnd, ss_dl_rfood_tnd |
| 7 Oil | same structure for Brent | `l_poil`, `dl_poil`, `l_roil`, `l_roil_tnd`, `dl_roil_tnd`, `l_roil_gap` | `res_l_roil_gap`, `res_dl_roil_tnd` | rho_roil_gap, rho_roil_tnd, ss_dl_roil_tnd |

## Calibration

Every value, what it means and why it was chosen: `../docs/calibration.md`.

Steady state: inflation 5, potential 4, neutral real rate 4, neutral policy rate 9, UAH/USD depreciation 1 a year; UIP: 3 + 5 + 1 = 9.

## Shocks used in the scenario (`a06_scenario.m`)

- `mode = 'shocks'` (team plan): `res_l_gdp_gap` (calibrated to −1.8 pp of output gap), `res_prem_uip` (+1.5 pp), `res_dl_cpi` (0).
- `mode = 'export'` (extension): one shock `res_x_gap` = −2.5 pp of GDP; demand and the hryvnia react together.
