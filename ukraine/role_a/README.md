# Role A (Sukhinin): checks, comparison with the NBU, sensitivity

Run in MATLAB Online, in this order. First run the whole model once from the repo root:

    main_ukraine      % creates ukraine/results/*.mat

Then, from `ukraine` (call the scripts by name, not with Run Section):

    cd ukraine; addpath role_a

| Step | Script | What it does | Output (ukraine/results/) |
|---|---|---|---|
| 1 | `a_checks.m` | lecture 7 checks: stability, steady state, IRF signs and return to zero, filter residuals, forecast anchors | `checks.txt`, `checks_irf.png` |
| 2 | `a_compare_nbu.m` | base forecast vs NBU Inflation Report (Oct 2026), annual table and chart | `compare_nbu.csv`, `compare_nbu.png` |
| 3 | `a_cost_shock.m` | base + expert core cost-push shock in 2027, sized so that Dec-2027 inflation = NBU 7.3 | `forecast_cost_shock.png`, `.mat` |
| 4 | `a_sensitivity.m` | change one parameter at a time, rerun base and scenario | `sensitivity.csv`, `sensitivity.png` |

After running, fill `checks.md` (template here) with the numbers from the output and
copy it to `ukraine/docs/checks.md`. Each script prints `PASS`/`FAIL` lines: a FAIL is not
an error in the code, it is something to explain or report to B (docs/issues.md).
