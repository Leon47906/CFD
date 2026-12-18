"""
Extract numbers from the RAW OpenFOAM postProcessing files of one case and write
    <case>/results/metrics.json   (scalars: Cd mean, Cl rms, St, y+, ...)
    <case>/results/forces.csv     (Cd/Cl time series inside the analysis window)

Usage:  python extract_metrics.py cylinder_cases/52k_ke [more cases ...]
        python extract_metrics.py cylinder_cases/*          (all cases)

Needs a case.yaml in each case (see case.yaml.example). Pictures are never parsed;
everything comes from forceCoeffs / yPlus .dat files, so it is re-runnable at any time.
"""

import json
import sys
from pathlib import Path

import numpy as np
import pandas as pd
import yaml


def read_dat(files):
    """Read OpenFOAM .dat files (header line '# Time ...'), concatenate restarts."""
    frames = []
    # sort by the start-time directory name (postProcessing/<fo>/<startTime>/file.dat)
    for f in sorted(files, key=lambda p: float(p.parent.name)):
        header = None
        with open(f) as fh:
            for line in fh:
                if line.startswith("#"):
                    if "Time" in line:
                        header = line.lstrip("# \t").split()
                else:
                    break
        if header is None:
            continue
        df = pd.read_csv(f, comment="#", sep=r"\s+", header=None)
        df.columns = header[: df.shape[1]]
        frames.append(df)
    if not frames:
        return None
    df = pd.concat(frames, ignore_index=True)
    # a restarted run re-writes times: keep the LAST occurrence
    df = (
        df.drop_duplicates("Time", keep="last")
        .sort_values("Time")
        .reset_index(drop=True)
    )
    return df


def strouhal(t, cl, D, U):
    tu = np.linspace(t[0], t[-1], len(t))
    clu = np.interp(tu, t, cl)
    clu = clu - clu.mean()
    spec = np.abs(np.fft.rfft(clu * np.hanning(len(tu))))
    f = np.fft.rfftfreq(len(tu), tu[1] - tu[0])
    k = spec[1:].argmax() + 1
    n_periods = f[k] * (tu[-1] - tu[0])
    return f[k] * D / U, n_periods


def process(case: Path):
    meta = yaml.safe_load((case / "case.yaml").read_text())
    D, U = meta["D"], meta["U"]
    pp = case / "postProcessing"

    fc = read_dat(list(pp.glob("forceCoeffs*/*/coefficient*.dat")))
    if fc is None:
        print(f"[skip] {case.name}: no forceCoeffs data")
        return
    t_start = meta.get("t_start", 0.0)
    t_end = meta.get("t_end") or fc["Time"].iloc[-1]
    w = fc[(fc["Time"] >= t_start) & (fc["Time"] <= t_end)]
    if len(w) < 100:
        print(
            f"[skip] {case.name}: only {len(w)} samples in window [{t_start}, {t_end}]"
        )
        return

    t, cd, cl = w["Time"].values, w["Cd"].values, w["Cl"].values
    St, n_per = strouhal(t, cl, D, U)

    m = {
        "case": case.name,
        "t_last": float(fc["Time"].iloc[-1]),
        "window": [float(t[0]), float(t[-1])],
        "n_samples": len(w),
        "Cd_mean": float(cd.mean()),
        "Cd_std": float(cd.std()),
        "Cl_mean": float(cl.mean()),
        "Cl_rms": float(cl.std()),
        "Cl_amp": float(0.5 * (np.percentile(cl, 99) - np.percentile(cl, 1))),
        "St": float(St),
        "n_periods": float(n_per),  # < ~5-10 means St / averages are not converged
    }

    yp = read_dat(list(pp.glob("yPlus*/*/yPlus*.dat")))
    if yp is not None and "patch" in yp.columns:
        yp = yp[
            (yp["patch"] == meta.get("yplus_patch", "cylinder"))
            & (yp["Time"] >= t_start)
        ]
        if len(yp):
            m.update(
                yplus_min=float(yp["min"].mean()),
                yplus_max=float(yp["max"].mean()),
                yplus_avg=float(yp["average"].mean()),
            )

    m["meta"] = meta  # keep the setup next to the numbers
    out = case / "results"
    out.mkdir(exist_ok=True)
    (out / "metrics.json").write_text(json.dumps(m, indent=2))
    stride = max(1, len(w) // 20000)
    w[["Time", "Cd", "Cl"]].iloc[::stride].to_csv(out / "forces.csv", index=False)
    print(
        f"[ok]   {case.name}: Cd={m['Cd_mean']:.3f}  Clrms={m['Cl_rms']:.3f}  "
        f"St={m['St']:.3f}  periods={m['n_periods']:.1f}"
    )


if __name__ == "__main__":
    for c in map(Path, sys.argv[1:]):
        if (c / "case.yaml").exists():
            process(c)
        else:
            print(f"[skip] {c.name}: no case.yaml")
