# Model: `ua_model.model`

Class 09 base model (five blocks) with every coefficient as a named parameter, inflation split into core, food and fuel (transport) as in the NBU QPM, the world oil price block (class 09), and a judgmental level break in potential GDP for the war. Values are set in `a01_model.m`, each one explained in `../docs/calibration.md`. 39 variables, 39 equations, 16 shocks, 12 observables (11 data series + the break).

## Equations

| Block | Equation | Variable | Shock | Parameters |
|---|---|---|---|---|
| 1 Output | IS: `l_gdp_gap = a1*gap{-1} + a2*(l_reer_gap - r_cb_ref_gap) + a3*fimp` | `l_gdp_gap` | `res_l_gdp_gap` | a1, a2, a3 |
| 1 | Fiscal impulse, white noise, observed (`FIMP`, built in a03 from `DEF_GDP`) | `fimp` | `res_fimp` | — |
| 1 | Potential growth, AR to `ss_dl_gdp_tnd` | `dl_gdp_tnd` | `res_dl_gdp_tnd` | rho_gdp_tnd, ss_dl_gdp_tnd |
| 1 | GDP = trend + gap; `l_gdp_tnd = l_gdp_tnd{-1} + dl_gdp_tnd/4 + l_gdp_tnd_brk` (war break, set in a04) | `l_gdp`, `l_gdp_tnd`, `l_gdp_tnd_brk` | `res_l_gdp_tnd_brk` | — |
| 2 Inflation | Headline = `w_food*food + w_fuel*fuel + (1-w_food-w_fuel)*core` | `dl_cpi`, `l_cpi`, `d4l_cpi` | — | w_food, w_fuel |
| 2 | Core: `b1*core{-1} + b2*core{+1} + (1-b1-b2)*target + b3*l_gdp_gap + b4*l_reer_gap` | `dl_cpi_core`, `l_cpi_core` | `res_dl_cpi_core` | b1–b4 |
| 2 | Food (NBU eq. 3): `f1*food{-1} + f2*food{+1} + (1-f1-f2)*(dl_cpiw + dl_uah_usd - dl_reer_tnd) + f3*l_gdp_gap + f4*l_reer_gap{-1}` | `dl_cpi_food`, `l_cpi_food`, `d4l_cpi_food` | `res_dl_cpi_food` | f1–f4 |
| 2 | Fuel (NBU eq. 4): `o1*fuel{-1} + o2*fuel{+1} + (1-o1-o2)*(dl_poil + dl_uah_usd - dl_reer_tnd) + o3*l_gdp_gap + o4*l_reer_gap{-1} - o5*l_roil_gap` | `dl_cpi_fuel`, `l_cpi_fuel`, `d4l_cpi_fuel` | `res_dl_cpi_fuel` | o1–o5 |
| 3 Policy | Rule: `i_pol = c1*i_pol{-1} + (1-c1)*(neutral + c2*(d4l_cpi - target) + c3*gap)` | `i_pol` | `res_i_pol` | c1, c2, c3 |
| 3 | Real rate `i_pol - d4l_cpi{+3}`; neutral `r_tnd + d4l_cpi{+3}`; real = trend + gap | `r_cb_ref`, `i_pol_neutral`, `r_cb_ref_gap` | — | — |
| 3 | Neutral real rate: `rho*r_tnd{-1} + (1-rho)*((ss_i_w - ss_dl_cpiw) + prem_uip + dl_reer_tnd{+1})` (NBU eq. 8) | `r_cb_ref_tnd` | `res_r_cb_ref_tnd` | rho_r_tnd |
| 4 Exchange rate | UIP: `l_uah_usd = l_uah_usd{+1} + (i_w - i_pol + prem_uip)/4` | `l_uah_usd` | `res_l_uah_usd` | — |
| 4 | Risk premium, foreign rate, foreign inflation: AR to steady state | `prem_uip`, `i_w`, `dl_cpiw` | `res_prem_uip`, `res_i_w`, `res_dl_cpiw` | rho_prem, rho_i_w, rho_cpiw |
| 4 | Growth rates from levels | `dl_uah_usd`, `l_cpiw` | — | — |
| 5 REER | `l_reer = l_uah_usd + l_cpiw - l_cpi`; trend growth AR (Balassa–Samuelson); REER = trend + gap | `l_reer`, `dl_reer`, `l_reer_tnd`, `dl_reer_tnd`, `l_reer_gap` | `res_dl_reer_tnd` | rho_reer_tnd, ss_dl_reer_tnd |
| 6 Oil | USD price → real price (`l_poil - l_cpiw`) → trend + gap; gap AR(1), trend growth AR to `ss_dl_roil_tnd` | `l_poil`, `dl_poil`, `l_roil`, `l_roil_tnd`, `dl_roil_tnd`, `l_roil_gap` | `res_l_roil_gap`, `res_dl_roil_tnd` | rho_roil_gap, rho_roil_tnd, ss_dl_roil_tnd |

## Calibration

Every value, what it means and why it was chosen: `../docs/calibration.md`.

Steady state: inflation 5, potential 4, neutral real rate 4, neutral policy rate 9, UAH/USD depreciation 1 a year; UIP: 3 + 5 + 1 = 9.

## Blockade shocks (`blockade_settings.m`)

Base: 2027Q1–Q2 (ports blocked until mid-2027, as in the NBU base; 2026Q4 is in the data). Scenario: also 2027Q3–Q4. Same shocks every quarter of the blockade: `res_l_gdp_gap` (calibrated to −1.8 pp of output gap), `res_prem_uip` (+1.5 pp), `res_dl_cpi_food` (+1.8, cost shock; sizes and sources in `docs/scenario.md`, role C), optional `res_l_roil_gap`.
