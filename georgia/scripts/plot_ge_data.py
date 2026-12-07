"""Quick look at georgia/data/ge_data.csv (lecture 8: plot every series before you model it).
Needs matplotlib. Run from the repo root: python3 georgia/scripts/plot_ge_data.py
Output: georgia/output/ge_data_check.png
"""
import os

import matplotlib
matplotlib.use("Agg")
import matplotlib.pyplot as plt
import pandas as pd

d = pd.read_csv("georgia/data/ge_data.csv", index_col=0).loc["2008Q1":]
x = pd.PeriodIndex(d.index, freq="Q").to_timestamp()
yoy = lambda s: 100 * (s / s.shift(4) - 1)

fig, ax = plt.subplots(3, 2, figsize=(11, 9))
ax[0, 0].plot(x, d.GDP_NSA, color="0.7", label="not seasonally adjusted")
ax[0, 0].plot(x, d.GDP, label="seasonally adjusted")
ax[0, 0].set_title("Real GDP, mil. GEL, 2019 prices")
ax[0, 0].legend()
ax[0, 1].plot(x, yoy(d.GDP_NSA))
ax[0, 1].set_title("Real GDP, y-o-y, %")
ax[1, 0].plot(x, yoy(d.CPI_NSA), label="Georgia")
ax[1, 0].plot(x, d.L_CPIW - d.L_CPIW.shift(4), label="US")   # 100*log difference = % change
ax[1, 0].axhline(3, ls="--", color="0.5")
ax[1, 0].set_title("CPI inflation, y-o-y, % (NBG target 3)")
ax[1, 0].legend()
ax[1, 1].plot(x, d.UAH_USD)
ax[1, 1].set_title("GEL per USD, quarterly average")
ax[2, 0].plot(x, d.I_POL, label="NBG policy rate")
ax[2, 0].plot(x, d.I_W, label="Fed funds")
ax[2, 0].set_title("Interest rates, %")
ax[2, 0].legend()
ax[2, 1].plot(x, d.PREM_UIP, marker=".")
ax[2, 1].set_title("Risk premium (Damodaran default spread), %")
for a in ax.flat:
    a.grid(alpha=0.3)
fig.suptitle("Georgia: data for the QPM (ge_data.csv)")
fig.tight_layout()
os.makedirs("georgia/output", exist_ok=True)
fig.savefig("georgia/output/ge_data_check.png", dpi=110)
print("saved georgia/output/ge_data_check.png")
