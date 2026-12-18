#!/usr/bin/env python3
"""
Refinement series for the cylinder O-grid (Gmsh).
- h0 (first radial cell) is fixed on every level -> y+ stays the same.
- All other cell counts scale with f = RF**level.
- Growth ratios are adjusted so that r**cells (total expansion) is preserved.
"""

import math
from scipy.optimize import brentq

# ------------------------------------------------------------------ inputs
RF = 1.3  # refinement factor per level
LEVELS = [0, 1, 2, 3]  # 0 = baseline
WRITE = False  # write params_L<k>.geo files

D = 0.06
R = D / 2
Ro = 2 * D
L_ring = Ro - R

# old ring setup and the y+ you measured on it
Nr_old, Rprog_old = 54, 1.075
yp_old_min, yp_old_max = 88.0, 580.0
YP_SCALE = 0.5  # target: y+ 45..290
Rprog_target = 1.075  # growth ratio wanted on the baseline

# baseline cell counts (points, as in your .geo)
base = dict(
    Nth=44,
    Nl=32,
    pL=1.03,
    Nv=15,
    pV=1.08,
    Nw=100,
    pW=1.02,
    Nbl=25,
    pBl=1.15,
    Nbh=8,
    pBh=1.0,
)

dt0 = 5e-6  # baseline time step (Co ~ 0.6)


# ------------------------------------------------------------------ helpers
def first_cell(L, n, r):
    return L / n if abs(r - 1) < 1e-12 else L * (r - 1) / (r**n - 1)


def solve_ratio(L, n, h0):
    if h0 * n >= L:
        raise ValueError(f"h0={h0:.2e} too large for {n} cells over {L} m")
    return brentq(lambda r: first_cell(L, n, r) - h0, 1 + 1e-9, 3.0)


def cells_for_ratio(L, h0, r):
    return math.log(1 + L * (r - 1) / h0) / math.log(r)


def scale_block(N0, p0, f):
    c0 = N0 - 1
    c = max(2, round(c0 * f))
    return c + 1, p0 ** (c0 / c)  # points, ratio with same r**cells


# ------------------------------------------------------------------ baseline h0 and ring
h0_old = first_cell(L_ring, Nr_old - 1, Rprog_old)
h0 = YP_SCALE * h0_old
n_ring0 = round(cells_for_ratio(L_ring, h0, Rprog_target))  # cells
print(f"old first cell : {h0_old:.3e} m  (y+ {yp_old_min:.0f}..{yp_old_max:.0f})")
print(
    f"new first cell : {h0:.3e} m  (y+ ~ {yp_old_min * YP_SCALE:.0f}..{yp_old_max * YP_SCALE:.0f})"
)
print(f"baseline ring  : {n_ring0} cells -> Nr = {n_ring0 + 1}\n")


# ------------------------------------------------------------------ levels
def n_cells(P):
    th, r_, l, v, w, bl, bh = (
        P["Nth"] - 1,
        P["Nr"] - 1,
        P["Nl"] - 1,
        P["Nv"] - 1,
        P["Nw"] - 1,
        P["Nbl"] - 1,
        P["Nbh"] - 1,
    )
    ring = 4 * th * r_
    outer = th * (l + v + w + v)  # surfaces 9..12
    corner = l * v + l * v + w * v + w * v  # 13..16
    wallbl = (
        bh * bl
        + l * bl
        + w * bl
        + bh * bl
        + v * bh
        + bh * v
        + bh * bl
        + w * bl
        + l * bl
        + bl * bh
        + v * bh
        + v * bh
    )  # 20..31
    wall = th * (bh + bl + bh + bl)  # 5..8
    return ring + outer + corner + wallbl + wall


print(
    f"{'lvl':>3} {'f':>5} {'cells':>8} {'Nth':>4} {'Nr':>4} {'Rprog':>7} "
    f"{'h_end[mm]':>9} {'AR_wall':>8} {'dt[s]':>9}"
)
out = {}
for k in LEVELS:
    f = RF**k
    P = {}
    P["Nth"] = round((base["Nth"] - 1) * f) + 1
    n_r = round(n_ring0 * f)
    P["Nr"] = n_r + 1
    P["Rprog"] = solve_ratio(L_ring, n_r, h0)
    for N, p in (
        ("Nl", "pL"),
        ("Nv", "pV"),
        ("Nw", "pW"),
        ("Nbl", "pBl"),
        ("Nbh", "pBh"),
    ):
        P[N], P[p] = scale_block(base[N], base[p], f)

    h_end = h0 * P["Rprog"] ** (n_r - 1)
    s_wall = (math.pi / 2) * R / (P["Nth"] - 1)  # tangential size at cylinder
    s_outer = (math.pi / 2) * Ro / (P["Nth"] - 1)  # tangential size at Ro
    AR_wall = s_wall / h0
    dt = dt0 / f
    out[k] = (P, dt)
    print(
        f"{k:>3} {f:5.2f} {n_cells(P):8d} {P['Nth']:4d} {P['Nr']:4d} {P['Rprog']:7.4f} "
        f"{h_end * 1e3:9.2f} {AR_wall:8.1f} {dt:9.2e}   (outer tang. {s_outer * 1e3:.2f} mm)"
    )

# ------------------------------------------------------------------ parameter blocks
for k, (P, dt) in out.items():
    block = f"""// level {k}: refinement factor {RF**k:.3f}, first cell h0 = {h0:.3e} m
Nth = {P["Nth"]};
Nr  = {P["Nr"]};   Rprog = {P["Rprog"]:.6f};
Nl  = {P["Nl"]};  pL = {P["pL"]:.6f};
Nv  = {P["Nv"]};  pV = {P["pV"]:.6f};
Nw  = {P["Nw"]}; pW = {P["pW"]:.6f};
Nbl = {P["Nbl"]};  pBl = {P["pBl"]:.6f};
Nbh = {P["Nbh"]};  pBh = {P["pBh"]:.6f};
// controlDict: deltaT {dt:.3e}
"""
    print("\n" + block)
    if WRITE:
        with open(f"params_L{k}.geo", "w") as fh:
            fh.write(block)
