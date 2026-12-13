# Ukraine: base forecast and blockade scenario

Run everything from scratch: `main_ukraine.m` in the repository root. Or one by one:

| Script | What it does | Output in `results/` |
|---|---|---|
| `a00_setup.m` | IRIS on the path, `iris.startup` | — |
| `a01_model.m` | calibration, steady state, checks (lecture 7) | `model.mat` |
| `a02_irf.m` | impulse responses of 5 shocks | `irf.png`, `irf.csv` |
| `a03_data.m` | observables from `data/ua_data.csv`, ranges | `data.mat`, `data.png` |
| `a04_filter.m` | Kalman filter 2010Q1–2026Q3, tunes for 2014–15 and 2022 | `filter.mat`, `filter_main.png` |
| `a05_forecast.m` | base forecast 2026Q4–2029Q4, annual table | `forecast_base.*` |
| `a06_scenario.m` | blockade to end-2027 vs base, decomposition | `scenario_*.png`, `scenario.mat` |

Model: `models/ua_model.model`, described in `models/README.md`.
Course scripts from class 03 (AR models, the very small model) are kept in `course/`.
