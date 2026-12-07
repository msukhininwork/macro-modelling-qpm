"""Step 1 of 2: download raw data for Georgia into georgia/data/raw/.

Run from the repo root:   python3 georgia/scripts/fetch_ge_data.py
Then build the model file: python3 georgia/scripts/build_ge_data.py

Sources (all public, no keys needed):
  Geostat  real GDP, constant 2019 prices, quarterly (NSA)       geostat.ge
  Geostat  CPI, 2010 = 100, monthly                                geostat.ge
  BIS      GEL per USD, monthly average                            stats.bis.org (WS_XRU)
  IMF IFS  NBG monetary policy rate, monthly (to 2025-02)          via DBnomics
  Fed      federal funds rate, monthly                             via DBnomics (FED/H15)
  BLS      US CPI-U, all items, SA, monthly                        api.bls.gov
  Damodaran  rating-based sovereign default spread for Georgia     pages.stern.nyu.edu/~adamodar
The NBG policy rate after 2025-02 comes from NBG decisions (see raw/nbg_policy_rate_manual.csv).
"""
import csv
import io
import json
import os
import urllib.request
import warnings

import pandas as pd

RAW = "georgia/data/raw"
UA = {"User-Agent": "Mozilla/5.0"}
os.makedirs(RAW, exist_ok=True)


def get(url, data=None, headers=None):
    req = urllib.request.Request(url, data=data, headers={**UA, **(headers or {})})
    with urllib.request.urlopen(req, timeout=60) as r:
        return r.read()


def save(name, content):
    with open(os.path.join(RAW, name), "wb") as f:
        f.write(content)
    print("saved", name)


# 1. Geostat: GDP at constant prices (quarterly) and CPI (monthly).
# Geostat changes the /media/<id>/ numbers when it updates a file: if a link breaks,
# take the new one from https://www.geostat.ge/en/modules/categories/23 (GDP) and /26 (CPI).
save("geostat_gdp_constant_prices.xlsx", get("https://geostat.ge/media/84080/04_GDP-at-constant-prices.xlsx"))
save("geostat_cpi_2010_100.xlsx", get("https://geostat.ge/media/84609/consumer-price-index-2010%3D100.xlsx"))

# 2. BIS: GEL per USD, monthly average
save("bis_gel_usd_monthly.csv",
     get("https://stats.bis.org/api/v2/data/dataflow/BIS/WS_XRU/1.0/M.GE.GEL.A?format=csv"))


# 3. DBnomics: NBG policy rate (IMF IFS) and the US federal funds rate
def dbnomics(series, name):
    d = json.loads(get(f"https://api.db.nomics.world/v22/series/{series}?observations=1&format=json"))
    s = d["series"]["docs"][0]
    with open(os.path.join(RAW, name), "w", newline="") as f:
        w = csv.writer(f)
        w.writerow(["period", "value"])
        w.writerows(zip(s["period"], s["value"]))
    print("saved", name, "|", s["series_name"], "|", s["period"][0], "-", s["period"][-1])


dbnomics("IMF/IFS/M.GE.FPOLM_PA", "imf_ifs_nbg_policy_rate_monthly.csv")
dbnomics("FED/H15/RIFSPFF_N.M", "fed_funds_monthly.csv")

# 4. BLS: US CPI-U, all items, seasonally adjusted (series CUSR0000SA0); max 10 years per request
rows = []
for start, end in [(2000, 2009), (2010, 2019), (2020, 2029)]:
    body = json.dumps({"seriesid": ["CUSR0000SA0"], "startyear": str(start), "endyear": str(end)}).encode()
    d = json.loads(get("https://api.bls.gov/publicAPI/v2/timeseries/data/", body, {"Content-Type": "application/json"}))
    rows += [(f"{x['year']}-{x['period'][1:]}", x["value"]) for x in d["Results"]["series"][0]["data"]
             if x["period"].startswith("M") and x["period"] != "M13"]
with open(os.path.join(RAW, "bls_us_cpi_sa_monthly.csv"), "w", newline="") as f:
    w = csv.writer(f)
    w.writerow(["period", "value"])
    w.writerows(sorted(rows))
print("saved bls_us_cpi_sa_monthly.csv")

# 5. Damodaran: keep only Georgia's rating-based default spread from each yearly file.
# File 'ctrypremYY' holds data as of January of year YY+1; 'datasets/ctryprem.xlsx' is the latest (January 2026).
warnings.filterwarnings("ignore")
files = [(f"archives/ctryprem{y:02d}.xls", f"{2000 + y + 1}-01") for y in range(10, 25)]
files.append(("datasets/ctryprem.xlsx", "2026-01"))
out = []
for path, date in files:
    xl = None
    for p in (path, path.replace(".xls", ".xlsx")):  # some years exist only as .xlsx
        try:
            xl = pd.ExcelFile(io.BytesIO(get("https://pages.stern.nyu.edu/~adamodar/pc/" + p)))
            path = p
            break
        except Exception:
            continue
    if xl is None:  # a missing year is skipped
        print("skip", path)
        continue
    sheet = "ERPs by country" if "ERPs by country" in xl.sheet_names else "Country premiums"
    df = xl.parse(sheet, header=None)
    g = df[df[0].astype(str).str.strip() == "Georgia"].iloc[0]
    spread = float(g[3])
    spread = spread / 100 if spread > 1 else spread * 100  # old files: basis points; new files: decimals
    out.append((date, g[2], round(spread, 3), path))
with open(os.path.join(RAW, "damodaran_georgia_default_spread.csv"), "w", newline="") as f:
    w = csv.writer(f)
    w.writerow(["date", "moodys_rating", "default_spread_pct", "source_file"])
    w.writerows(out)
print("saved damodaran_georgia_default_spread.csv")
