"""Extract NBG's official forecast (Monetary Policy Report Q4 2026, published 21.10.2026)
from the chart data file into simple CSVs for the comparison in Project 2.

Source: https://nbg.gov.ge/en/publications/monetary-policy-reports  ->  "Monetary Policy Report Figures" (XLSX)
Run from the repo root:  python3 georgia/scripts/extract_nbg_benchmark.py
"""
import csv
import openpyxl

SRC = "georgia/data/raw/nbg_mpr_2026q4_charts.xlsx"
wb = openpyxl.load_workbook(SRC, data_only=True, read_only=True)


def quarterly(sheet, cols):
    """Read a sheet laid out as (n, year, 'Qk', values...) -> {'2026Q3': {name: value in %}}."""
    out, year = {}, None
    for r in wb[sheet].iter_rows(min_row=2, values_only=True):
        if r[1] is not None:
            year = int(r[1])
        if r[2] is None or year is None:
            continue
        key = f"{year}{r[2]}"
        out[key] = {name: (None if r[i] is None else round(100 * r[i], 2)) for name, i in cols.items()}
    return out


# Sheet 2.4.2: inflation (y-o-y, %) under 3 scenarios; 2.2.2 adds market expectations
infl = quarterly("2.4.2", {"cpi_yoy_high": 3, "cpi_yoy_central": 4, "cpi_yoy_low": 5})
infl_mkt = quarterly("2.2.2", {"cpi_yoy_market": 4})
# Sheet 2.4.3: policy rate (%) under 3 scenarios; 2.2.4 adds market expectations
rate = quarterly("2.4.3", {"i_pol_high": 3, "i_pol_central": 4, "i_pol_low": 5})
rate_mkt = quarterly("2.2.4", {"i_pol_market": 4})

cols = ["quarter", "cpi_yoy_central", "cpi_yoy_high", "cpi_yoy_low", "cpi_yoy_market",
        "i_pol_central", "i_pol_high", "i_pol_low", "i_pol_market", "inflation_target"]
with open("georgia/benchmark/nbg_mpr_2026q4_quarterly.csv", "w", newline="") as f:
    w = csv.writer(f)
    w.writerow(cols)
    for q in sorted(infl):
        row = {**infl[q], **infl_mkt.get(q, {}), **rate.get(q, {}), **rate_mkt.get(q, {}), "inflation_target": 3.0}
        w.writerow([q] + [row.get(c) for c in cols[1:]])

# Sheet 2.4.1: real GDP growth, annual, % (3 scenarios)
with open("georgia/benchmark/nbg_mpr_2026q4_gdp_annual.csv", "w", newline="") as f:
    w = csv.writer(f)
    w.writerow(["year", "gdp_growth_high", "gdp_growth_central", "gdp_growth_low"])
    for r in wb["2.4.1"].iter_rows(min_row=2, values_only=True):
        if r[0] is None:
            continue
        w.writerow([r[0].year] + [None if v is None else round(100 * v, 2) for v in r[1:4]])

print("done")
