"""Replace the course rows 2024Q1+ of ukraine/data/ua_data.csv with actual data up to 2026Q3.

The course file (copy: data/raw/ua_data_course.csv) has real data up to 2023Q4 and an old forecast after it.
This script keeps 2004Q1-2023Q4 as they are, rebuilds 2024Q1-2026Q3 from official data in the same units,
and drops everything after 2026Q3 (that is forecast, not history).

Run from the repo root:  python3 ukraine/scripts/update_ua_data.py

Units of the course file (checked against NBU data for 2019-2023):
  GDP       real GDP, seasonally adjusted level           -> from 2022Q1: Ukrstat GDP at 2021 prices, own seasonal adjustment
  CPI       CPI at the END of the quarter, seasonally adj. -> Ukrstat monthly CPI (m/m), last month of quarter, course seasonal factors
  UAH_USD   official rate, quarterly average               -> NBU daily official rate
  I_POL     key policy rate, quarterly average of days     -> NBU key rate change dates
  PREM_UIP  risk premium, %                                -> no free source after 2023: left empty (the filter skips NaN)
  L_CPIW    100*log foreign prices in USD                  -> proxy: weights on US CPI and euro area HICP in USD, fitted on 2011-2023
  I_W       Fed funds rate, quarterly average              -> Federal Reserve H.15 (via DBnomics)
"""
import numpy as np
import pandas as pd

RAW = "ukraine/data/raw/"
OUT = "ukraine/data/ua_data.csv"
LAST_REAL, LAST_HIST = pd.Period("2023Q4"), pd.Period("2026Q4")
# 2026Q4 is incomplete (data to 14.12.2026): CPI-type columns use November instead of December, GDP and DEF_GDP are empty.
PARTIAL = pd.Period("2026Q4")
NEW = pd.period_range(LAST_REAL + 1, LAST_HIST, freq="Q")

course = pd.read_csv(RAW + "ua_data_course.csv", index_col=0)
course.index = pd.PeriodIndex(course.index, freq="Q")
d = course.loc[:LAST_REAL].copy()
d = d.reindex(pd.period_range(d.index[0], LAST_HIST, freq="Q"))


def end_of_quarter(idx):
    """Monthly index -> value in the last month of each quarter; an incomplete last quarter takes its latest month."""
    e = idx[idx.index.month % 3 == 0]
    e.index = e.index.asfreq("Q")
    last = idx.index[-1]
    if last.month % 3 != 0:
        e[last.asfreq("Q")] = idx.iloc[-1]
    return e


def quarter_avg_daily(s):
    """Daily step series -> quarterly average over calendar days."""
    s = s.sort_index()
    days = pd.date_range(s.index[0], f"{LAST_HIST.end_time:%Y-%m-%d}", freq="D")
    s = s.reindex(days).ffill()
    return s.groupby(s.index.to_period("Q")).mean()


# GDP: Ukrstat quarterly GDP in constant 2021 prices (not seasonally adjusted), latest vintage.
# 2026Q3 is not in the table yet: 2025Q3 * flash y/y index (Ukrstat, 04.11.2026).
g = pd.read_csv(RAW + "ukrstat_gdp_const2021_quarterly.csv")
g = pd.Series(g.gdp_mln_uah_2021_prices.values, index=pd.PeriodIndex(g.quarter, freq="Q")).astype(float)
flash = pd.read_csv(RAW + "ukrstat_gdp_flash_2026q3.csv")
for q, v in zip(pd.PeriodIndex(flash.quarter, freq="Q"), flash.gdp_volume_index_yoy):
    if q not in g.index:
        g[q] = g[q - 4] * v / 100
g = g.sort_index()
# Seasonal adjustment (ratio to centred 2x4 moving average); factors from 2023Q1 on, as the war changed the pattern.
# The new quarters continue the course level from 2023Q4 with these seasonally adjusted q/q changes.
lg = np.log(g)
ratio = (lg - lg.rolling(4).mean().rolling(2).mean().shift(-2)).loc["2023Q1":]
sf = ratio.groupby(ratio.index.quarter).mean()
sf -= sf.mean()
g_sa = np.exp(lg - lg.index.quarter.map(sf).values)
# The course file's 2022-2023 GDP keeps a seasonal pattern (a fall in Q3-Q4 2023 that is not in y/y data),
# so GDP is rebuilt from 2022Q1: the pre-war level of 2021Q4 is kept and moved with these s.a. q/q changes.
GDP_FROM = pd.Period("2022Q1")
for q in pd.period_range(GDP_FROM, PARTIAL - 1, freq="Q"):
    d.loc[q, "GDP"] = d.loc[q - 1, "GDP"] * g_sa[q] / g_sa[q - 1]

# CPI: end-of-quarter index from monthly m/m changes, plus the course file's seasonal factors (fitted 2019-2023)
c = pd.read_csv(RAW + "ukrstat_cpi_monthly.csv")
c.index = pd.PeriodIndex(c.month, freq="M")
idx = (1 + c.cpi_mom_pct / 100).cumprod()
end_q = end_of_quarter(idx)
gap = (np.log(course.CPI) - np.log(end_q)).loc["2019Q1":"2023Q4"]
factor = gap.groupby(gap.index.quarter).mean()                     # level + seasonal factor by quarter
fit = np.exp(np.log(end_q) + end_q.index.quarter.map(factor).values)
print(f"CPI: fit on 2019-2023, mean abs error {100 * (fit / course.CPI - 1).loc['2019Q1':'2023Q4'].abs().mean():.2f}%")
for q in NEW:
    d.loc[q, "CPI"] = fit[q]

# UAH/USD and the key rate: quarterly averages over days
fx = pd.read_csv(RAW + "nbu_uah_usd_daily.csv")
fx = pd.Series(fx.rate.values, index=pd.to_datetime(fx.exchangedate, format="%d.%m.%Y"))
key = pd.read_csv(RAW + "nbu_key_rate_changes.csv")
key = pd.Series(key.key_rate.values, index=pd.to_datetime(key.date_from))
d.loc[NEW, "UAH_USD"] = quarter_avg_daily(fx)[NEW].values
d.loc[NEW, "I_POL"] = quarter_avg_daily(key)[NEW].values

# Fed funds
ff = pd.read_csv(RAW + "fed_funds_monthly.csv")
ff = pd.Series(ff.value.values, index=pd.PeriodIndex(pd.to_datetime(ff.period), freq="M"))
d.loc[NEW, "I_W"] = ff.groupby(ff.index.asfreq("Q")).mean()[NEW].values

# Foreign prices in USD: proxy from US CPI and euro area HICP x USD/EUR (quarterly averages, 100*log)
us = pd.read_csv(RAW + "bls_us_cpi_sa_monthly.csv")
us = pd.Series(pd.to_numeric(us.value, errors="coerce").values, index=pd.PeriodIndex(us.period, freq="M"))
us = np.exp(np.log(us.reindex(pd.period_range(us.index[0], us.index[-1], freq="M"))).interpolate(limit_area="inside"))
h = pd.read_csv(RAW + "euro_area_hicp_monthly.csv", index_col=0)
h.index = pd.PeriodIndex(h.index, freq="M")
k = (h.hicp_2015_100_ecb / h.hicp_2025_100_eurostat).dropna().mean()     # splice the 2026 rebasing
hicp = h.hicp_2015_100_ecb.fillna(h.hicp_2025_100_eurostat * k)
e = pd.read_csv(RAW + "ecb_usd_per_eur_monthly.csv")
eurusd = pd.Series(e.OBS_VALUE.values, index=pd.PeriodIndex(e.TIME_PERIOD, freq="M"))
q_avg = lambda s: s.groupby(s.index.asfreq("Q")).mean()
X = pd.DataFrame({"us": 100 * np.log(q_avg(us)), "ea_usd": 100 * np.log(q_avg(hicp * eurusd))})
D = pd.concat([course.L_CPIW.diff(4).rename("y"), X.diff(4)], axis=1).loc["2011Q1":"2023Q4"].dropna()
w, *_ = np.linalg.lstsq(D[["us", "ea_usd"]].values, D.y.values, rcond=None)
r2 = 1 - (D.y - D[["us", "ea_usd"]].values @ w).var() / D.y.var()
print(f"L_CPIW proxy weights: US {w[0]:.3f}, euro area in USD {w[1]:.3f}, R2 (y/y, 2011-2023) {r2:.2f}")
step = X.diff() @ w
for q in NEW:
    d.loc[q, "L_CPIW"] = d.loc[q - 1, "L_CPIW"] + step[q]

# Risk premium: no consistent free series after 2023 -> empty
d.loc[NEW, "PREM_UIP"] = np.nan
d.loc[PARTIAL, "GDP"] = np.nan

d.index = [str(p) for p in d.index]
d.index.name = "Variables ->"
d.round(4).to_csv(OUT)
chk = d.copy()
chk.index = pd.PeriodIndex(chk.index, freq="Q")
chk["gdp_yoy"] = 100 * (chk.GDP / chk.GDP.shift(4) - 1)
chk["cpi_yoy"] = 100 * (chk.CPI / chk.CPI.shift(4) - 1)
print("saved", OUT)
print(chk.loc["2023Q3":].round(2).to_string())

# --- Food and fuel blocks (added 14.12.2026) --------------------------------------------------------------
# CPI_FOOD  CPI food and non-alcoholic beverages (COICOP 01), end of quarter, not seasonally adjusted
# CPI_FUEL  CPI transport (COICOP 07) as fuel proxy: the API has no separate fuel index, and fuel is the bulk of 07
# BRENT     Brent, USD per barrel, quarterly average (FRED POILBREUSDM)
# Both CPI indices start at 2007Q1 = CPI of that quarter in this file (so levels are comparable); empty before 2007.
ft = pd.read_csv(RAW + "ukrstat_cpi_food_transport_monthly.csv")
ft.index = pd.PeriodIndex(ft.month, freq="M")
out = pd.read_csv(OUT, index_col=0)
out.index = pd.PeriodIndex(out.index, freq="Q")
for col, src in [("CPI_FOOD", "food_mom_pct"), ("CPI_FUEL", "transport_mom_pct")]:
    i = (1 + ft[src] / 100).cumprod()
    e = end_of_quarter(i)
    out[col] = (e / e[pd.Period("2007Q1")] * out.loc["2007Q1", "CPI"]).reindex(out.index)
b = pd.read_csv(RAW + "fred_brent_monthly.csv")
b = pd.Series(b.POILBREUSDM.values, index=pd.PeriodIndex(pd.to_datetime(b.observation_date), freq="M"))
out["BRENT"] = b.groupby(b.index.asfreq("Q")).mean().reindex(out.index)
out.index = [str(p) for p in out.index]
out.index.name = "Variables ->"
out.round(4).to_csv(OUT)
o = out.copy(); o.index = pd.PeriodIndex(o.index, freq="Q")
print((100 * (o[["CPI", "CPI_FOOD", "CPI_FUEL"]] / o[["CPI", "CPI_FOOD", "CPI_FUEL"]].shift(4) - 1)).join(o.BRENT).loc["2025Q1":].round(1).to_string())

# --- Fiscal block (added 14.12.2026) ----------------------------------------------------------------------
# DEF_GDP  consolidated budget deficit, % of nominal GDP, quarterly flow, not seasonally adjusted ("+" = deficit)
#          NBU statdirectory/budget (year-to-date, deficit "+") / NBU nominal GDP (statdirectory/economicactivity).
#          From 2011Q1. 2026Q3 nominal GDP is not out yet: 2025Q3 x (2026Q2 / 2025Q2).
# fimpulse in the model = change in the structural deficit; the structural part is for the model file to define.
bd = pd.read_csv(RAW + "nbu_budget_deficit_ytd_monthly.csv")
bd.index = pd.PeriodIndex(bd.month, freq="M")
ytd = bd.consolidated_deficit_ytd_mln_uah
ytd = ytd[ytd.index.month % 3 == 0]
ytd.index = ytd.index.asfreq("Q")   # a quarter without its last month stays empty
flow = ytd - ytd.shift(1).where(ytd.index.quarter != 1, 0)
ng = pd.read_csv(RAW + "nbu_nominal_gdp_quarterly.csv")
ng = pd.Series(ng.gdp_nominal_mln_uah.values, index=pd.PeriodIndex(ng.quarter, freq="Q"))
for q in pd.period_range(ng.index[-1] + 1, LAST_HIST, freq="Q"):
    ng[q] = ng[q - 4] * ng[q - 1] / ng[q - 5]
out = pd.read_csv(OUT, index_col=0)
out.index = pd.PeriodIndex(out.index, freq="Q")
out["DEF_GDP"] = (100 * flow / ng).reindex(out.index)
o = out.copy()
out.index = [str(p) for p in out.index]
out.index.name = "Variables ->"
out.round(4).to_csv(OUT)
a = (flow.groupby(flow.index.year).sum() / ng.groupby(ng.index.year).sum() * 100).round(1)
print("Deficit, % GDP, annual:", a.loc[2019:].to_dict())
print(o.DEF_GDP.loc["2025Q1":].round(1).to_string())
