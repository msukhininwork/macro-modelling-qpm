"""Step 2 of 2: build georgia/data/ge_data.csv in the same format as ukraine/data/ua_data.csv.

Run from the repo root (after fetch_ge_data.py):  python3 georgia/scripts/build_ge_data.py

Columns (same names as ua_data.csv, so a04/a05 run unchanged):
  GDP       real GDP, mil. GEL at constant 2019 prices, seasonally adjusted (see note)
  CPI       CPI, 2010 = 100, quarterly average, seasonally adjusted (see note)
  UAH_USD   !! for Georgia this is GEL per USD, quarterly average (name kept for the scripts)
  PREM_UIP  risk premium, %: Damodaran rating-based default spread, January values, linear in between
  I_POL     NBG policy (refinancing) rate, %, quarterly average
  L_CPIW    100*log(US CPI, SA), quarterly average (foreign prices in USD, as GEL/USD is the rate)
  I_W       US federal funds rate, %, quarterly average
Extra columns, not used by the model: GDP_NSA, CPI_NSA.

Seasonal adjustment here is a simple multiplicative ratio-to-moving-average, good enough for a start.
For the final version redo it with x13 in IRIS (lecture 2) on GDP_NSA and CPI_NSA.
"""
import numpy as np
import pandas as pd

RAW = "georgia/data/raw/"
OUT = "georgia/data/ge_data.csv"
FIRST, LAST = pd.Period("2004Q1"), pd.Period("2026Q3")   # LAST = last quarter of history (NBG forecast starts 2026Q4)


def quarterly_mean(monthly):
    """Monthly series (PeriodIndex 'M') -> quarterly mean, only for quarters with all 3 months."""
    q = monthly.groupby(monthly.index.asfreq("Q"))
    return q.mean()[q.count() == 3]


def seasonal_adjust(x):
    """Multiplicative seasonal adjustment: log, centred 2x4 moving average, average ratio per quarter."""
    lx = np.log(x.dropna())
    trend = lx.rolling(4).mean().rolling(2).mean().shift(-2)   # centred 2x4 MA
    ratio = lx - trend
    factor = ratio.groupby(ratio.index.quarter).mean()
    factor -= factor.mean()                                    # factors sum to zero over a year
    return np.exp(lx - lx.index.quarter.map(factor).values).reindex(x.index)


# GDP: Geostat, constant 2019 prices, quarterly, row "GDP at market prices"
g = pd.read_excel(RAW + "geostat_gdp_constant_prices.xlsx", header=None)
hdr = g.iloc[1]
row = g[g[1].astype(str).str.contains("GDP at market prices", na=False)].iloc[0]
gdp = {}
for col, lab in hdr.items():
    if isinstance(lab, str) and lab.strip().rstrip("*").split()[0] in ("I", "II", "III", "IV"):
        roman, yy = lab.strip().rstrip("*").split()
        q = {"I": 1, "II": 2, "III": 3, "IV": 4}[roman]
        gdp[pd.Period(f"{2000 + int(yy)}Q{q}")] = float(row[col])
gdp_nsa = pd.Series(gdp).sort_index()

# 2026Q3 is not yet in the quarterly file: until Geostat publishes it, use the mean of its monthly
# rapid estimates (y-o-y) applied to 2025Q3. The official quarterly number replaces this automatically.
EST_Q = pd.Period("2026Q3")
if EST_Q not in gdp_nsa.index:
    rapid = pd.read_csv(RAW + "geostat_rapid_estimates_2026q3.csv")
    growth = rapid["gdp_growth_yoy_pct"].mean()
    gdp_nsa.loc[EST_Q] = gdp_nsa[EST_Q - 4] * (1 + growth / 100)
    print(f"GDP {EST_Q}: estimate from Geostat rapid estimates, y-o-y {growth:.2f}%")

# CPI: Geostat, 2010 = 100, monthly (first sheet = Georgia)
c = pd.read_excel(RAW + "geostat_cpi_2010_100.xlsx", header=None)
c = c[pd.to_numeric(c[0], errors="coerce").between(1990, 2100)]
cpi_m = {}
for _, r in c.iterrows():
    for m in range(1, 13):
        if pd.notna(r[m]):
            cpi_m[pd.Period(f"{int(r[0])}-{m:02d}", "M")] = float(r[m])
cpi_nsa = quarterly_mean(pd.Series(cpi_m).sort_index())


def monthly_csv(name, col="value", period="period"):
    d = pd.read_csv(RAW + name)
    s = pd.Series(d[col].values, index=pd.PeriodIndex(pd.to_datetime(d[period]), freq="M"))
    return pd.to_numeric(s, errors="coerce").dropna()


# GEL per USD: BIS monthly average
b = pd.read_csv(RAW + "bis_gel_usd_monthly.csv")
fx = quarterly_mean(pd.Series(b["OBS_VALUE"].values, index=pd.PeriodIndex(b["TIME_PERIOD"], freq="M")))

# Policy rate: IMF IFS (to 2025-02) + NBG decisions after that
pol_m = pd.concat([monthly_csv("imf_ifs_nbg_policy_rate_monthly.csv"), monthly_csv("nbg_policy_rate_manual.csv")])
pol = quarterly_mean(pol_m[~pol_m.index.duplicated(keep="first")].sort_index())

# Foreign: US CPI (SA) and the federal funds rate
# BLS did not publish October 2025 (US government shutdown): fill single missing months log-linearly
us_cpi = monthly_csv("bls_us_cpi_sa_monthly.csv")
us_cpi = np.exp(np.log(us_cpi.reindex(pd.period_range(us_cpi.index[0], us_cpi.index[-1], freq="M")))
                .interpolate(limit_area="inside"))
l_cpiw = 100 * np.log(quarterly_mean(us_cpi))
i_w = quarterly_mean(monthly_csv("fed_funds_monthly.csv"))

# Risk premium: Damodaran January values at Q1, linear interpolation between, nothing after the last value
d = pd.read_csv(RAW + "damodaran_georgia_default_spread.csv")
prem_pts = pd.Series(d["default_spread_pct"].values, index=pd.PeriodIndex(d["date"], freq="M").asfreq("Q"))
rng = pd.period_range(FIRST, LAST, freq="Q")
prem = prem_pts.reindex(rng).interpolate(limit_area="inside")

df = pd.DataFrame(index=rng)
df["GDP"] = seasonal_adjust(gdp_nsa).reindex(rng)
df["CPI"] = seasonal_adjust(cpi_nsa).reindex(rng)
df["UAH_USD"] = fx.reindex(rng)
df["PREM_UIP"] = prem
df["I_POL"] = pol.reindex(rng)
df["L_CPIW"] = l_cpiw.reindex(rng)
df["I_W"] = i_w.reindex(rng)
df["GDP_NSA"] = gdp_nsa.reindex(rng)
df["CPI_NSA"] = cpi_nsa.reindex(rng)

df.index = [str(p) for p in df.index]          # '2004Q1', as in ua_data.csv
df.index.name = "Variables ->"
df.round(4).to_csv(OUT)
print("saved", OUT, df.shape)
print(df.round(2).iloc[::8].to_string())
print(df.round(2).tail(4).to_string())
