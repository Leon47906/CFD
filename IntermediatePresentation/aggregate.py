"""
Collect all <case>/results/metrics.json  ->  report/generated/{summary.csv, table_summary.tex, *.pdf}

Usage:  python aggregate.py cylinder_cases report/generated
Everything in report/generated is overwritten on each run: never edit it by hand.
"""

import json
import sys
from pathlib import Path

import matplotlib

matplotlib.use("Agg")
import matplotlib.pyplot as plt
import pandas as pd

root, outdir = Path(sys.argv[1]), Path(sys.argv[2])
outdir.mkdir(parents=True, exist_ok=True)

rows = []
for f in sorted(root.glob("*/results/metrics.json")):
    m = json.loads(f.read_text())
    meta = m.pop("meta")
    rows.append({**meta, **m})
df = pd.DataFrame(rows)
df.to_csv(outdir / "summary.csv", index=False)

# ---- table for the slides (pick/rename columns here, once) -------------------
cols = {
    "case": "Case",
    "n_cells": "Cells",
    "model": "Model",
    "Cd_mean": r"$\bar C_d$",
    "Cl_rms": r"$C_l'$",
    "St": "St",
    "yplus_avg": r"$\overline{y^+}$",
    "n_periods": "Periods",
}
tab = df[[c for c in cols if c in df.columns]].rename(columns=cols)
tab["Case"] = tab["Case"].str.replace("_", r"\_", regex=False)
if "Model" in tab:
    tab["Model"] = tab["Model"].str.replace("_", r"\_", regex=False)
(outdir / "table_summary.tex").write_text(
    tab.to_latex(
        index=False,
        escape=False,
        float_format="%.3f",
        na_rep="--",
        column_format="l" * len(tab.columns),
    ).replace("\\toprule", "\\toprule")
)

# ---- combined plots ----------------------------------------------------------
fig, ax = plt.subplots(figsize=(6, 3.2))
for _, r in df.iterrows():
    fr = pd.read_csv(root / r["case"] / "results" / "forces.csv")
    ax.plot(fr["Time"] - fr["Time"].iloc[0], fr["Cl"], lw=0.8, label=r["case"])
ax.set(xlabel="t - t_start [s]", ylabel="$C_l$")
ax.legend(fontsize=6, ncol=2)
fig.tight_layout()
fig.savefig(outdir / "cl_overlay.pdf")
plt.close(fig)

fig, axs = plt.subplots(1, 2, figsize=(7, 3), sharex=True)
d = df.sort_values("n_cells") if "n_cells" in df else df
for ax, k, lab in zip(axs, ["Cd_mean", "St"], [r"$\bar C_d$", "St"]):
    for model, g in d.groupby("model"):
        ax.plot(g["n_cells"], g[k], "o-", label=model)
    ax.set(xlabel="cells", ylabel=lab)
axs[0].legend(fontsize=7)
fig.tight_layout()
fig.savefig(outdir / "mesh_sensitivity.pdf")
plt.close(fig)
print(f"wrote {len(df)} cases to {outdir}")
