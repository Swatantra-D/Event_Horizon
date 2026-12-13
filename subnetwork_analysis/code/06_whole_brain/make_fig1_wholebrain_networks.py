"""Abstract Figure 1 (grayscale, <= 1000 px): whole-brain vdFC distributions by age group (top)
and per-network median vdFC by age group (bottom), Medium windows.

Reads: results/whole_brain/distributions_<task>_Medium.npz      (whole_brain_vdfc.py)
       results/summary/subject_median_vdfc_all_bins.csv          (network medians, Medium = MATLAB thesis run)
       results/summary/subnetwork_age_effects.csv                (rank-sum + BH-FDR, = thesis fdr_stats_median_Medium)
       results/network_comparison/network_age_rho_bootstrap.csv  (network order = Figure 2)
Writes: results/whole_brain/fig1_wholebrain_and_networks.png
Run with the natem311 env:  python -I make_fig1_wholebrain_networks.py
"""
from pathlib import Path

import matplotlib
matplotlib.use("Agg")
import matplotlib.pyplot as plt
import numpy as np
import pandas as pd
from matplotlib.lines import Line2D
from matplotlib.patches import Patch
from scipy.stats import gaussian_kde

ROOT = Path(__file__).resolve().parents[2]
WB = ROOT / "results" / "whole_brain"
BIN = "Medium"
TASKS = ["rest", "movie", "smt"]
TASK_LABEL = {"rest": "Rest", "movie": "Movie", "smt": "SMT"}
GROUPS = ["Young", "Middle", "Old"]
NET_LABEL = {"DMN": "DMN", "VN": "Visual", "Limbic": "Limbic", "Subcort": "Subcort.",
             "FPN": "FPN", "SMN": "SMN", "Cerebellum": "Cereb."}
INK, INK2, GRID, AXIS = "#191919", "#666666", "#e7e7e7", "#c2c2c2"
# colours as in the user's thesis figures (Young blue, Middle orange/yellow, Old red/pink);
# line style kept as a second cue for the age groups
LINE = {"Young": dict(ls="-", color="#2f6fd0", lw=1.5), "Middle": dict(ls=(0, (4, 2)), color="#f0960e", lw=1.5),
        "Old": dict(ls=(0, (1, 1.2)), color="#d43a2f", lw=2.0)}
FILL = {"Young": "#8fadd2", "Middle": "#f0d197", "Old": "#cf93b2"}
TICK = {"Young": INK, "Middle": INK, "Old": INK}

allb = pd.read_csv(ROOT / "results/summary/subject_median_vdfc_all_bins.csv")
eff = pd.read_csv(ROOT / "results/summary/subnetwork_age_effects.csv")
rho = pd.read_csv(ROOT / "results/network_comparison/network_age_rho_bootstrap.csv")
x = rho[rho.window_bin == BIN]
ORDER = list(x.assign(r=x.groupby("task").rho.rank()).groupby("network").r.mean().sort_values().index)
first = allb[(allb.task == "rest") & (allb.window_bin == "Short") & (allb.network == "DMN")]
AGE = {g: f"{first[first.group == g].age.min():.0f}–{first[first.group == g].age.max():.0f}" for g in GROUPS}


def style(ax, grid_axis="y"):
    for sp in ["top", "right"]:
        ax.spines[sp].set_visible(False)
    for sp in ["left", "bottom"]:
        ax.spines[sp].set_color(AXIS)
    ax.tick_params(colors=INK2, labelcolor=INK, length=3)
    ax.grid(axis=grid_axis, color=GRID, lw=0.7)
    ax.set_axisbelow(True)


def stars(p):
    return "***" if p < 0.001 else "**" if p < 0.01 else "*" if p < 0.05 else ""


plt.rcParams.update({"font.family": "DejaVu Sans", "font.size": 7.5, "axes.titlesize": 8.5,
                     "axes.labelcolor": INK, "text.color": INK})
fig = plt.figure(figsize=(6.66, 6.5), dpi=150)
gs_top = fig.add_gridspec(1, 3, wspace=0.28, left=0.11, right=0.985, top=0.925, bottom=0.735)
gs_bot = fig.add_gridspec(3, 1, hspace=0.42, left=0.11, right=0.985, top=0.625, bottom=0.04)

# ---- A: whole-brain distributions
for i, t in enumerate(TASKS):
    ax = fig.add_subplot(gs_top[0, i])
    d = np.load(WB / f"distributions_{t}_{BIN}.npz")
    c = (d["edges"][:-1] + d["edges"][1:]) / 2
    for g in GROUPS:
        ax.plot(c, d[g], label=f"{g} ({AGE[g]})", **LINE[g])
    ax.set_title(TASK_LABEL[t], fontsize=8.5)
    ax.set_xlim(0, d["edges"][-1])
    ax.set_xlabel("whole-brain vdFC")
    if i == 0:
        ax.set_ylabel("density")
    style(ax, "x")
fig.axes[0].legend(frameon=False, fontsize=6.5, handlelength=2.6, loc="upper right")
fig.text(0.012, 0.975, "A  Whole brain", fontsize=9, fontweight="bold", va="top")
fig.text(0.012, 0.675, "B  Networks", fontsize=9, fontweight="bold", va="top")

# ---- B: network violins
for r_i, t in enumerate(TASKS):
    ax = fig.add_subplot(gs_bot[r_i, 0])
    vals_all = []
    rowv = allb[(allb.task == t) & (allb.window_bin == BIN)].median_vdfc.to_numpy()
    step = 0.16 * np.ptp(rowv)            # one bracket level, fixed for the whole row
    highest = rowv.max()
    for k, net in enumerate(ORDER):
        sub = allb[(allb.task == t) & (allb.window_bin == BIN) & (allb.network == net)]
        base = k * 4
        for j, g in enumerate(GROUPS):
            v = sub[sub.group == g].median_vdfc.to_numpy()
            vals_all.append(v)
            kde = gaussian_kde(v)
            yy = np.linspace(v.min(), v.max(), 120)
            dd = kde(yy)
            dd = 0.42 * dd / dd.max()
            xc = base + j + 1
            ax.fill_betweenx(yy, xc - dd, xc + dd, facecolor=FILL[g], edgecolor=INK, lw=0.6, zorder=2)
            m = np.median(v)
            ax.plot([xc - 0.22, xc + 0.22], [m, m], color=TICK[g], lw=1.3, zorder=3)
        e = eff[(eff.task == t) & (eff.window_bin == BIN) & (eff.network == net)].iloc[0]
        top = np.max(sub.median_vdfc)
        level = 0
        # short brackets first (Y-M, M-O sit side by side on level 0), the long Y-O bracket above them
        placed = {}
        for a, b_, col in [(1, 2, "pFDR_Young_vs_Middle"), (2, 3, "pFDR_Middle_vs_Old"), (1, 3, "pFDR_Young_vs_Old")]:
            s = stars(e[col])
            if not s:
                continue
            if (a, b_) == (1, 3):
                lv = max(placed.values(), default=-1) + 1
            elif (a, b_) == (2, 3) and (1, 2) in placed:
                lv = placed[(1, 2)] + 1          # adjacent brackets share x=2, so stack them
            else:
                lv = 0
            placed[(a, b_)] = lv
            yb = top + step * (0.45 + lv)
            x0, x1 = base + a + 0.08, base + b_ - 0.08
            ax.plot([x0, x0, x1, x1], [yb - step * 0.18, yb, yb, yb - step * 0.18], color=INK, lw=0.6, zorder=4)
            ax.text((x0 + x1) / 2, yb + step * 0.02, s, ha="center", va="bottom", fontsize=6, zorder=4)
            highest = max(highest, yb + step * 0.55)
    allv = np.concatenate(vals_all)
    ax.set_ylim(allv.min() - 0.03 * np.ptp(allv), highest + 0.02 * np.ptp(allv))
    ax.set_xticks([k * 4 + 2 for k in range(len(ORDER))], [NET_LABEL[n] for n in ORDER])
    ax.set_xlim(0.3, len(ORDER) * 4 - 0.3)
    ax.set_ylabel(f"{TASK_LABEL[t]}\nmedian vdFC")
    style(ax, "y")
    if r_i == 0:
        ax.legend(handles=[Patch(facecolor=FILL[g], edgecolor=INK, lw=0.6, label=f"{g} ({AGE[g]})") for g in GROUPS],
                  frameon=False, fontsize=6.5, ncol=3, loc="lower right", bbox_to_anchor=(1.0, 1.02))
out = WB / "fig1_wholebrain_and_networks.png"
fig.savefig(out, dpi=150, facecolor="white")
plt.close(fig)
print(out)
