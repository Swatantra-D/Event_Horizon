#!/usr/bin/env python
"""
make_module_figures.py - figures of camcan_mc_modules_age.py, drawn from its
saved outputs (no recomputation except group-mean MC unpacking).

python make_module_figures.py [--out F:\\connectivity_dsk\\modules_age] [--tasks rest movie]
"""

from __future__ import annotations

import argparse
import os
import sys
import warnings

import matplotlib
import numpy as np
import pandas as pd

matplotlib.use("Agg")
import matplotlib.pyplot as plt                              # noqa: E402
from matplotlib.colors import LinearSegmentedColormap       # noqa: E402
from matplotlib.lines import Line2D                          # noqa: E402
from matplotlib.patches import PathPatch, Rectangle          # noqa: E402
from matplotlib.path import Path                             # noqa: E402

sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
import dfcwalk as dw                                         # noqa: E402
import mc_modules as mm                                      # noqa: E402
from camcan_mc_modules_age import (AGE_GROUPS, DEFAULT_OUT, FRAGMENT, GROUPS, N_REGIONS,  # noqa: E402
                                   PAIRS, load_h5, unpack)

# chart chrome (reference palette, light surface), as make_readme_figures.py
SURF, INK, INK2, MUTED, GRID, AXIS = "#fcfcfb", "#0b0b0b", "#52514e", "#898781", "#e1e0d9", "#c3c2b7"
CAT = ["#2a78d6", "#eb6834", "#1baf7a", "#eda100", "#e87ba4", "#008300", "#6250d6", "#e34948"]
OTHER = "#a3a29b"                                            # modules beyond the 8 categorical slots
AGE_C = {"young": "#86b6ef", "middle": "#2a78d6", "old": "#104281"}   # ordinal blue ramp
NONGROUP = "#d9d8d2"
CURVE_ADJ = "#eb6834"                                        # covariate-adjusted age curve
DIV = LinearSegmentedColormap.from_list(
    "blue_gray_red", ["#0d366b", "#2a78d6", "#9ec5f4", "#f0efec", "#f3a9a8", "#e34948", "#8c1f1e"])
TASK_TITLE = {"rest": "Rest", "movie": "Movie watching", "smt": "Sensorimotor task"}

plt.rcParams.update({
    "font.family": ["Segoe UI", "DejaVu Sans"], "font.size": 9,
    "figure.facecolor": SURF, "axes.facecolor": SURF, "savefig.facecolor": SURF,
    "text.color": INK, "axes.labelcolor": INK2, "axes.titlecolor": INK,
    "axes.titlesize": 10, "axes.titleweight": "semibold", "axes.titlelocation": "left",
    "axes.edgecolor": AXIS, "axes.linewidth": 0.8,
    "xtick.color": MUTED, "ytick.color": MUTED, "xtick.labelcolor": INK2, "ytick.labelcolor": INK2,
    "axes.spines.top": False, "axes.spines.right": False,
    "axes.grid": False, "grid.color": GRID, "grid.linewidth": 0.6,
    "lines.linewidth": 1.4, "legend.frameon": False, "image.interpolation": "antialiased",
})

# Desikan-Killiany regions by lobe, for row order of region heatmaps
LOBES = [("frontal", ["SFG", "rMFG", "cMFG", "pOPER", "pTRI", "pORB", "lOFC", "mOFC", "FP", "preC", "PCL"]),
         ("cingulate", ["rACC", "cACC", "PCC", "ISTC", "CC"]),
         ("parietal", ["postC", "SPL", "IPL", "SMG", "PCUN"]),
         ("temporal", ["STG", "MTG", "ITG", "BSTS", "TTG", "FUS", "PHG", "ENT", "TP"]),
         ("occipital", ["LOC", "LING", "CUN", "PCAL"])]


def mcolor(k):
    return CAT[k] if k < len(CAT) else OTHER


def save(fig, path):
    fig.savefig(path, dpi=200, bbox_inches="tight")
    plt.close(fig)
    print("wrote", path)


def clean(ax):
    for s in ax.spines.values():
        s.set_visible(False)
    ax.set_xticks([])
    ax.set_yticks([])


def stars(q):
    return "***" if q < 0.001 else "**" if q < 0.01 else "*" if q < 0.05 else ""


def region_order(short):
    """Rows: lobes, regions, left then right."""
    idx = {n: i for i, n in enumerate(short)}
    order, bounds = [], []
    for lobe, regs in LOBES:
        start = len(order)
        for r in regs:
            order += [idx[f"L {r}"], idx[f"R {r}"]]
        bounds.append((lobe, start, len(order)))
    assert sorted(order) == list(range(len(short)))
    return np.array(order), bounds


def hub_label(ms_col, short, n=3):
    """'pORB · pTRI · pOPER': strongest meta-hubs, hemispheres merged."""
    out = []
    for i in np.argsort(-ms_col):
        r = short[i].split(" ", 1)[1]
        if r not in out:
            out.append(r)
        if len(out) == n:
            break
    return " · ".join(out)


class Task:
    """Everything the figures need for one task."""

    def __init__(self, out, task):
        self.task = task
        d = os.path.join(out, task)
        self.pre = os.path.join(d, f"{task}_W20s_")
        self.fig_dir = os.path.join(out, "figures")
        os.makedirs(self.fig_dir, exist_ok=True)
        self.mods = load_h5(self.pre + "modules.h5")
        self.names = list(self.mods["region_names"])
        self.short = list(self.mods["region_short"])
        self.xyz = self.mods["region_centroids_mni"]
        self.labels = {g: self.mods[f"{g}/labels"].astype(int) for g in ["pooled"] + GROUPS}
        self.K_ref = int(self.labels["pooled"].max()) + 1
        self.K = int(self.mods["attrs"]["K"])
        self.gamma = float(self.mods["attrs"]["gamma"])
        self.subjects = pd.read_csv(self.pre + "subjects.csv")
        self.links = dw.link_table(N_REGIONS)

    def path(self, name):
        return os.path.join(self.fig_dir, f"{self.task}_{name}.png")

    def means(self):
        g = load_h5(self.pre + "group_mc.h5")
        return {k: unpack(g[k]) for k in ["pooled"] + GROUPS}

    def module_title(self, k):
        n = int((self.labels["pooled"] == k).sum())
        if n == 0:
            return f"M{k + 1}"
        return f"M{k + 1}  {hub_label(self.mods['pooled/meta_strength'][:, k], self.short)}"


# ---------------------------------------------------------------------------
# 1. cohort
# ---------------------------------------------------------------------------
def fig_cohort(t):
    s = t.subjects
    fig, axes = plt.subplots(1, 2, figsize=(10, 3.2), gridspec_kw={"width_ratios": [2.3, 1]})
    ax = axes[0]
    ages = np.arange(s.age.min(), s.age.max() + 1)
    for age in ages:
        sel = s[s.age == age]
        if len(sel) == 0:
            continue
        g = sel.group.iloc[0] if isinstance(sel.group.iloc[0], str) and sel.group.iloc[0] else ""
        ax.bar(age, len(sel), width=0.8, color=AGE_C.get(g, NONGROUP), linewidth=0)
    top = s.age.value_counts().max()
    for g, (lo, hi) in AGE_GROUPS.items():
        sel = s[s.group == g]
        ax.text((lo + hi) / 2, top * 1.18, f"{g} {lo}-{hi} y", ha="center", color=INK, fontsize=9,
                fontweight="semibold")
        ax.text((lo + hi) / 2, top * 1.06, f"n = {len(sel)}  ({(sel.gender == 'FEMALE').sum()} F)",
                ha="center", color=INK2, fontsize=8)
    ax.set_ylim(0, top * 1.3)
    ax.yaxis.set_major_locator(matplotlib.ticker.MaxNLocator(integer=True))
    ax.set_xlabel("age (years)")
    ax.set_ylabel("subjects")
    ax.set_title(f"A  Age groups ({(s.group.isna() | (s.group == '')).sum()} subjects outside the groups, gray)")
    ax = axes[1]
    for k, g in enumerate(GROUPS):
        v = s.fd[s.group == g].values
        jit = np.random.default_rng(k).uniform(-0.18, 0.18, len(v))
        ax.scatter(k + jit, v, s=8, color=AGE_C[g], alpha=0.7, linewidths=0)
        q1, med, q3 = np.percentile(v, [25, 50, 75])
        ax.plot([k - 0.3, k + 0.3], [med, med], color=INK, lw=1.6)
        ax.plot([k, k], [q1, q3], color=INK, lw=0.8)
    ax.set_xticks(range(3), GROUPS)
    ax.set_ylabel("mean framewise displacement (mm)")
    ax.set_title(f"B  Head motion, {TASK_TITLE[t.task].lower()}")
    save(fig, t.path("fig1_cohort"))


# ---------------------------------------------------------------------------
# 2. gamma scan
# ---------------------------------------------------------------------------
def fig_gamma(t):
    scan = pd.read_csv(t.pre + "gamma_scan.csv")
    summ = pd.read_csv(t.pre + "gamma_summary.csv")
    fig, axes = plt.subplots(1, 2, figsize=(10, 3.2))
    ax = axes[0]
    cnt = scan.groupby(["gamma", "n_modules"]).size().reset_index(name="n")
    ax.scatter(cnt.gamma, cnt.n_modules, s=cnt.n * 6, color=CAT[0], alpha=0.55, linewidths=0)
    ax.plot(summ.gamma, summ.K_mean, color=INK2, lw=1)
    ax.axvline(t.gamma, color=MUTED, lw=0.8, ls="--")
    ax.text(t.gamma, ax.get_ylim()[1], f" γ = {t.gamma:g}", color=INK2, va="top", fontsize=8)
    ax.set_xlabel("resolution γ")
    ax.set_ylabel("modules in one Louvain run")
    ax.set_title("A  Number of modules (dot area = runs out of 24)")
    ax = axes[1]
    ax.plot(summ.gamma, summ.ari_between_runs, color=CAT[0], marker="o", ms=4)
    ax.axvline(t.gamma, color=MUTED, lw=0.8, ls="--")
    ax.set_ylim(0, 1)
    ax.set_xlabel("resolution γ")
    ax.set_ylabel("mean ARI between runs")
    ax.set_title("B  Agreement between single runs")
    save(fig, t.path("fig2_gamma_scan"))


# ---------------------------------------------------------------------------
# 3. MC matrices
# ---------------------------------------------------------------------------
def link_order(t, pooled_mc):
    """Links sorted by pooled module, then by within-module MC strength."""
    ref = t.labels["pooled"]
    P = np.eye(t.K_ref)[ref]
    strength = (pooled_mc @ P)[np.arange(len(ref)), ref]
    return np.lexsort((-strength, ref))


def block_avg(m, f):
    n = int(np.ceil(m.shape[0] / f)) * f
    p = np.full((n, n), np.nan)
    p[:m.shape[0], :m.shape[1]] = m
    with warnings.catch_warnings():
        warnings.simplefilter("ignore", RuntimeWarning)
        return np.nanmean(p.reshape(n // f, f, n // f, f), axis=(1, 3))


def fig_matrices(t, means):
    order = link_order(t, means["pooled"])
    ref = t.labels["pooled"][order]
    bounds = np.flatnonzero(np.diff(ref)) + 1
    L, f = len(order), 4
    panels = [(g, means[g]) for g in GROUPS] + [("old − young", means["old"] - means["young"])]
    fig = plt.figure(figsize=(16, 4.9))
    gs = fig.add_gridspec(1, 5, width_ratios=[1, 1, 1, 0.24, 1], wspace=0.08)
    v, vd = 0.1, 0.04
    for c, (name, m) in enumerate(panels):
        diff = c == 3
        ax = fig.add_subplot(gs[0, 4 if diff else c])
        im = ax.imshow(block_avg(m[np.ix_(order, order)], f), cmap=DIV, vmin=-(vd if diff else v),
                       vmax=(vd if diff else v), extent=(0, L, L, 0), interpolation="nearest")
        for b in bounds:
            ax.axhline(b, color=INK2, lw=0.35)
            ax.axvline(b, color=INK2, lw=0.35)
        clean(ax)
        if c == 0:
            for a, b in zip(np.r_[0, bounds], np.r_[bounds, L]):
                if b - a > 60:
                    ax.text(-25, (a + b) / 2, f"M{ref[a] + 1}", ha="right", va="center", fontsize=7, color=INK2)
        strip = ax.inset_axes([0, 1.012, 1, 0.045])
        own = ref if diff else t.labels[name][order]
        strip.imshow(np.array([[matplotlib.colors.to_rgb(mcolor(k)) for k in own]]), aspect="auto",
                     extent=(0, L, 1, 0), interpolation="nearest")
        clean(strip)
        strip.set_title(f"{name}" + ("  (strip: pooled modules)" if diff else
                                     f"  (n = {(t.subjects.group == name).sum()}; strip: own modules)"),
                        fontsize=8.5, pad=3)
        if c in (2, 3):                                  # colorbar the height of the matrix
            cb = fig.colorbar(im, cax=ax.inset_axes([1.03, 0, 0.045, 1]))
            cb.set_label("Δ MC, old − young (r)" if diff else "group-mean MC (r)", color=INK2)
            cb.outline.set_visible(False)
    fig.suptitle(f"{TASK_TITLE[t.task]}: group-mean meta-connectivity, links ordered by the pooled modules",
                 x=0.125, ha="left", fontsize=10, fontweight="semibold", y=0.9)
    fig.text(0.125, 0.12, "Strip above each matrix: the module each link belongs to in that group (colors = pooled "
             "module numbers). Lines: pooled module boundaries. 2278 links, drawn in 4 × 4 blocks.",
             color=MUTED, fontsize=8)
    save(fig, t.path("fig3_mc_matrices"))


# ---------------------------------------------------------------------------
# 4. modules on the brain
# ---------------------------------------------------------------------------
def glass_module(ax, t, labels, ms, k, color, vmax_size):
    """Nodes sized by meta-strength in module k; links of k incident on the
    three strongest meta-hubs (the 'stars' of the paper)."""
    from nilearn import plotting
    hubs = np.argsort(-ms[:, k])[:3]
    adj = np.zeros((N_REGIONS, N_REGIONS))
    for l in np.flatnonzero(labels == k):
        i, j = t.links[l]
        if i in hubs or j in hubs:
            adj[i, j] = adj[j, i] = 1.0
    size = 4 + 90 * np.clip(ms[:, k], 0, None) / vmax_size
    with warnings.catch_warnings():
        warnings.simplefilter("ignore")
        disp = plotting.plot_connectome(adj, t.xyz, node_color=[color] * N_REGIONS, node_size=size,
                                        edge_cmap=None, edge_kwargs={"color": color, "lw": 0.5, "alpha": 0.45},
                                        node_kwargs={"edgecolors": "none", "alpha": 0.9},
                                        display_mode="z", axes=ax, annotate=False, colorbar=False, alpha=0.25)
    return disp, hubs


def fig_brains(t):
    cols = ["pooled"] + GROUPS
    ks = [k for k in range(t.K) if any((t.labels[g] == k).sum() >= FRAGMENT for g in cols)]
    height = 2.05 * len(ks) + 0.7
    fig = plt.figure(figsize=(10.4, height))
    gs = fig.add_gridspec(len(ks), 5, width_ratios=[0.62, 1, 1, 1, 1], wspace=0.02, hspace=0.32,
                          top=1 - 0.75 / height, bottom=0.25 / height, left=0.01, right=0.99)
    for r, k in enumerate(ks):
        ax = fig.add_subplot(gs[r, 0])
        ax.set_axis_off()
        title = t.module_title(k) if (t.labels["pooled"] == k).any() else f"M{k + 1}  (not in pooled)"
        num, _, rest = title.partition("  ")
        ax.text(0.95, 0.55, num, ha="right", va="center", fontsize=11, fontweight="semibold", color=mcolor(k),
                transform=ax.transAxes)
        ax.text(0.95, 0.38, rest, ha="right", va="center", fontsize=7.5, color=INK2, transform=ax.transAxes)
    for c, g in enumerate(cols):
        ms = t.mods[f"{g}/meta_strength"]
        vmax = np.percentile(ms[:, :t.K_ref].max(0), 90)
        for r, k in enumerate(ks):
            ax = fig.add_subplot(gs[r, c + 1])
            ax.set_axis_off()
            if r == 0:
                ax.set_title(g if g != "pooled" else "pooled (reference)", loc="center", fontsize=10, pad=6)
            n = int((t.labels[g] == k).sum())
            if n == 0:
                ax.text(0.5, 0.5, "not found", ha="center", va="center", color=MUTED, transform=ax.transAxes)
                continue
            _, hubs = glass_module(ax, t, t.labels[g], ms, k, mcolor(k), vmax)
            ax.text(0.5, -0.04, f"{n} links · " + ", ".join(t.short[i] for i in hubs), ha="center", va="top",
                    fontsize=6.5, color=INK2, transform=ax.transAxes)
    fig.suptitle(f"{TASK_TITLE[t.task]}: dFC modules of each age group (axial glass brain, left = left).\n"
                 f"Node size = meta-strength in the module; lines = the module's links at its three strongest "
                 f"meta-hubs (listed under each brain)", x=0.02, y=1 - 0.08 / height, ha="left", va="top",
                 fontsize=9.5, fontweight="semibold")
    save(fig, t.path("fig4_modules_brain"))


# ---------------------------------------------------------------------------
# 5. meta-strength profiles
# ---------------------------------------------------------------------------
def fig_meta_strength(t):
    order, bounds = region_order(t.short)
    ks = list(range(t.K_ref))
    fig, ax = plt.subplots(figsize=(13, 9.5))
    cols, xt = [], []
    for k in ks:
        for g in GROUPS:
            ms = t.mods[f"{g}/meta_strength"][:, k]
            cols.append(ms / ms.max() if ms.max() > 0 else np.full(N_REGIONS, np.nan))
        xt.append(len(cols) - 2)
    M = np.array(cols).T[order]
    im = ax.imshow(M, cmap=LinearSegmentedColormap.from_list(
        "seq", ["#f4f3ef", "#b7d3f6", "#5598e7", "#1c5cab", "#0d366b"]), vmin=0, vmax=1, aspect="auto",
        interpolation="nearest")
    for k in range(1, len(ks)):
        ax.axvline(3 * k - 0.5, color=SURF, lw=3)
    for lobe, a, b in bounds[1:]:
        ax.axhline(a - 0.5, color=SURF, lw=2)
    ax.set_yticks(range(N_REGIONS), [t.short[i] for i in order], fontsize=6.5)
    ax.set_xticks(xt, [f"M{k + 1}" for k in ks])
    ax.tick_params(axis="x", top=True, labeltop=True, bottom=False, labelbottom=False, length=0)
    ax.xaxis.remove_overlapping_locs = False
    ax.set_xticks(np.arange(len(cols)), minor=True)
    ax.set_xticklabels(["Y", "M", "O"] * len(ks), minor=True, fontsize=6, color=MUTED)
    ax.tick_params(axis="x", which="minor", bottom=True, labelbottom=True, length=0)
    for lobe, a, b in bounds:
        ax.text(len(cols) + 0.4, (a + b - 1) / 2, lobe, va="center", fontsize=8, color=INK2, rotation=90)
    for s in ax.spines.values():
        s.set_visible(False)
    cb = fig.colorbar(im, ax=ax, fraction=0.025, pad=0.07)
    cb.set_label("meta-strength / module maximum", color=INK2)
    cb.outline.set_visible(False)
    ax.set_title(f"{TASK_TITLE[t.task]}: meta-hubs of each module in young (Y), middle (M) and old (O) "
                 f"group modules", pad=22)
    save(fig, t.path("fig5_meta_strength"))


# ---------------------------------------------------------------------------
# 6. alluvial
# ---------------------------------------------------------------------------
def fig_alluvial(t):
    cols = GROUPS
    L = len(t.links)
    gap = 18
    x = {g: i * 3.0 for i, g in enumerate(cols)}
    w = 0.42
    pos = {}
    for g in cols:
        lab = t.labels[g]
        y = 0.0
        for k in range(t.K):
            n = int((lab == k).sum())
            if n:
                pos[(g, k)] = [y, y + n]
                y += n + gap
    fig, ax = plt.subplots(figsize=(11, 7.5))
    for a, b in zip(cols[:-1], cols[1:]):
        la, lb = t.labels[a], t.labels[b]
        out_off = {k: pos[(a, k)][0] for k in range(t.K) if (a, k) in pos}
        flows = [(ka, kb, int(((la == ka) & (lb == kb)).sum())) for ka in range(t.K) for kb in range(t.K)]
        flows = [f for f in flows if f[2] > 0]
        for ka, kb, n in sorted(flows, key=lambda f: (f[0], f[1])):
            y0 = out_off[ka]                             # leaves source block in target order
            out_off[ka] += n
            y1 = pos[(b, kb)][0] + sum(m for a2, b2, m in flows if b2 == kb and a2 < ka)
            x0, x1 = x[a] + w / 2, x[b] - w / 2
            xm = (x0 + x1) / 2
            verts = [(x0, y0), (xm, y0), (xm, y1), (x1, y1), (x1, y1 + n), (xm, y1 + n), (xm, y0 + n),
                     (x0, y0 + n), (x0, y0)]
            codes = [Path.MOVETO, Path.CURVE4, Path.CURVE4, Path.CURVE4, Path.LINETO, Path.CURVE4,
                     Path.CURVE4, Path.CURVE4, Path.CLOSEPOLY]
            ax.add_patch(PathPatch(Path(verts, codes), facecolor=mcolor(ka), alpha=0.35 if ka == kb else 0.6,
                                   edgecolor="none"))
    for g in cols:
        for k in range(t.K):
            if (g, k) not in pos:
                continue
            y0, y1 = pos[(g, k)]
            ax.add_patch(Rectangle((x[g] - w / 2, y0), w, y1 - y0, facecolor=mcolor(k), edgecolor=SURF, lw=1))
            lab = f"M{k + 1}  {y1 - y0:.0f}"
            if g == cols[1]:                             # middle column: label inside the block
                if y1 - y0 >= 45:
                    ax.text(x[g], (y0 + y1) / 2, lab.replace("  ", "\n"), ha="center", va="center", fontsize=7,
                            color="white", fontweight="semibold", linespacing=1.1)
            else:
                ax.text(x[g] + (w / 2 + 0.06) * (-1 if g == cols[0] else 1), (y0 + y1) / 2, lab,
                        ha="right" if g == cols[0] else "left", va="center", fontsize=7.5, color=INK2)
        ax.text(x[g], -30, f"{g}", ha="center", va="bottom", fontsize=10, fontweight="semibold")
    ymax = max(v[1] for v in pos.values())
    ax.set_xlim(-1.1, x[cols[-1]] + 1.1)
    ax.set_ylim(ymax + 20, -95)
    clean(ax)
    ax.set_title(f"{TASK_TITLE[t.task]}: where the links of each module go between age groups\n"
                 f"(block height = links; pale ribbons = links that keep their module, strong = links that "
                 f"change module)", pad=4)
    save(fig, t.path("fig6_alluvial"))


# ---------------------------------------------------------------------------
# 7. similarity and permutation
# ---------------------------------------------------------------------------
def fig_similarity(t):
    sim = pd.read_csv(t.pre + "similarity.csv")
    perm = pd.read_csv(t.pre + "permutation.csv")
    null = load_h5(t.pre + "null.h5")
    names = ["pooled"] + GROUPS
    A = np.full((4, 4), np.nan)
    for _, r in sim.iterrows():
        if r.kind == "reproducibility":
            i = names.index(r.a)
            A[i, i] = r.ari
        else:
            i, j = names.index(r.a), names.index(r.b)
            A[i, j] = A[j, i] = r.ari
    fig = plt.figure(figsize=(14, 7.6))
    gs = fig.add_gridspec(2, 3, width_ratios=[1, 1.25, 1.25], hspace=0.45, wspace=0.32)
    ax = fig.add_subplot(gs[0, 0])
    ax.imshow(A, cmap=LinearSegmentedColormap.from_list("seq", ["#f4f3ef", "#86b6ef", "#1c5cab"]), vmin=0, vmax=1)
    for i in range(4):
        for j in range(4):
            ax.text(j, i, f"{A[i, j]:.2f}", ha="center", va="center", fontsize=9,
                    color=SURF if A[i, j] > 0.6 else INK)
    ax.set_xticks(range(4), names)
    ax.set_yticks(range(4), names)
    for s in ax.spines.values():
        s.set_visible(False)
    ax.set_title("A  ARI between consensus partitions\n(diagonal: two independent consensus runs)", fontsize=9.5)
    ax = fig.add_subplot(gs[1, 0])
    for i, (ga, gb) in enumerate(PAIRS):
        key = f"{ga}_vs_{gb}"
        n = null[f"{key}/ari/null"]
        o = np.mean(null[f"{key}/ari/observed"])
        jit = np.random.default_rng(i).uniform(-0.15, 0.15, len(n))
        ax.scatter(n, i + jit, s=7, color=AXIS, linewidths=0)
        ax.scatter([o], [i], s=60, color=CAT[1], zorder=3, marker="D")
        p = perm[(perm.pair == key) & (perm.stat == "ari")].p.iloc[0]
        ax.text(1.0, i, f"p = {p:.2g}", va="center", ha="right", fontsize=8, color=INK2)
    ax.set_yticks(range(3), [f"{a}–{b}" for a, b in PAIRS])
    ax.set_xlim(0, 1)
    ax.set_xlabel("ARI")
    ax.set_title("B  Observed (◆) vs permuted age labels (gray)", fontsize=9.5)
    for row, stat, lab in ((0, "dice", "Dice overlap of each module"), (1, "hub_corr", "Meta-hub profile correlation")):
        for c, (ga, gb) in enumerate([("young", "old"), ("young", "middle")]):
            ax = fig.add_subplot(gs[row, 1 + c])
            key = f"{ga}_vs_{gb}"
            n = null[f"{key}/{stat}/null"]
            part = perm[(perm.pair == key) & (perm.stat == stat)].reset_index(drop=True)
            o = part.observed.values                     # mean of the repeats; NaN if never defined
            for k in range(t.K_ref):
                fin = n[:, k][np.isfinite(n[:, k])]
                if len(fin):
                    lo, hi = np.percentile(fin, [2.5, 97.5])
                    ax.plot([k, k], [lo, hi], color=AXIS, lw=5, solid_capstyle="round")
                ax.scatter([k], [o[k]], s=48, color=mcolor(k), zorder=3, edgecolors=SURF, linewidths=0.8)
                if np.isfinite(part.q_fdr[k]) and part.q_fdr[k] < 0.05:
                    ax.text(k, min(o[k], np.nanmin(n[:, k]) if np.isfinite(n[:, k]).any() else o[k]) - 0.05,
                            stars(part.q_fdr[k]), ha="center", va="top", fontsize=9, color=INK)
            ax.set_xticks(range(t.K_ref), [f"M{k + 1}" for k in range(t.K_ref)], fontsize=7.5)
            ax.set_ylim(min(0, np.nanmin(o) - 0.15), 1.02)
            ax.set_title(f"{'CDEF'[row * 2 + c]}  {lab}: {ga} vs {gb}", fontsize=9.5)
            ax.grid(axis="y")
    fig.text(0.37, 0.005, "Bars: 95% of permutations (same procedure, shuffled age labels). Dots: observed "
             "(mean of 10 repeats). Stars: below the null, FDR across modules (* q<.05, ** q<.01, *** q<.001).",
             fontsize=8, color=MUTED)
    fig.suptitle(f"{TASK_TITLE[t.task]}: how similar are the modules of different age groups?", x=0.125,
                 ha="left", fontweight="semibold")
    save(fig, t.path("fig7_similarity"))


# ---------------------------------------------------------------------------
# 8. subject-level age effects
# ---------------------------------------------------------------------------
def fig_subjects(t):
    sm = pd.read_csv(t.pre + "subject_metrics.csv")
    stt = pd.read_csv(t.pre + "age_stats.csv")
    fig = plt.figure(figsize=(14, 7.4))
    gs = fig.add_gridspec(2, 3, height_ratios=[1, 1.1], hspace=0.5, wspace=0.3)
    nonlin = pd.read_csv(t.pre + "age_nonlinear.csv").set_index("measure")
    curves = pd.read_csv(t.pre + "age_curves.csv")
    for c, (col, meas, lab) in enumerate([("Q", "Q (pooled modules)", "modularity Q of the pooled modules"),
                                          ("within_mean", "mean within-module MC", "mean within-module MC"),
                                          ("global_speed", "global dFC speed", "global dFC speed (median)")]):
        ax = fig.add_subplot(gs[0, c])
        grp = sm.group.fillna("")
        ax.scatter(sm.age[grp == ""], sm[col][grp == ""], s=7, color=NONGROUP, linewidths=0)
        for g in GROUPS:
            ax.scatter(sm.age[grp == g], sm[col][grp == g], s=8, color=AGE_C[g], linewidths=0, alpha=0.85)
        for kind, color, ls in (("unadjusted", INK, "-"), ("adjusted", CURVE_ADJ, "--")):
            cv = curves[(curves.measure == meas) & (curves.kind == kind)]
            ax.fill_between(cv.age, cv.lo, cv.hi, color=color, alpha=0.13, linewidth=0)
            ax.plot(cv.age, cv.fit, color=color, lw=1.5, ls=ls)
        lo, hi = np.nanpercentile(sm[col], [0.5, 99.5])            # a few outliers would flatten the cloud
        lo, hi = lo - 0.05 * (hi - lo), hi + 0.42 * (hi - lo)
        ax.set_ylim(lo, hi)
        out = int(((sm[col] < lo) | (sm[col] > hi)).sum())
        n = nonlin.loc[meas]
        ax.set_title(f"{'ABC'[c]}  {lab}", fontsize=9.5)
        ax.text(0.02, 0.97, f"age (spline, df {int(n.spline_df)}): p = {n.p_age_unadjusted:.2g} raw, "
                f"{n.p_age_adjusted:.2g} with sex + FD\n"
                f"nonlinearity (spline vs line): p = {n.p_nonlinear_unadjusted:.2g} raw, "
                f"{n.p_nonlinear_adjusted:.2g} with sex + FD" +
                (f"\n{out} subject{'s' * (out > 1)} outside the axis" if out else ""), transform=ax.transAxes,
                va="top", fontsize=7.5, color=INK2)
        ax.set_xlabel("age (years)")
    fig.legend(handles=[Line2D([], [], marker="o", ls="", color=AGE_C[g], label=g) for g in GROUPS] +
               [Line2D([], [], marker="o", ls="", color=NONGROUP, label="other ages"),
                Line2D([], [], color=INK, lw=1.5, label="spline fit, raw (95 % CI)"),
                Line2D([], [], color=CURVE_ADJ, lw=1.5, ls="--", label="spline fit with sex + FD (at mean FD)")],
               loc="upper left", bbox_to_anchor=(0.12, 0.965), ncol=6, fontsize=8, handletextpad=0.2)
    for c, (fam, lab) in enumerate([("within_module_mc", "within-module MC"), ("modular_speed", "modular dFC speed")]):
        ax = fig.add_subplot(gs[1, c])
        part = stt[stt.family == fam].reset_index(drop=True)
        col0 = "within_M" if fam == "within_module_mc" else "speed_M"
        for k, r in part.iterrows():
            sd = sm[f"{col0}{k + 1}"].std()
            b, se = r.beta_age_per_decade / sd, r.se / sd
            sig = r.q_ols < 0.05
            ax.plot([k, k], [b - 1.96 * se, b + 1.96 * se], color=mcolor(k), lw=1.6)
            ax.scatter([k], [b], s=34, color=mcolor(k) if sig else SURF, edgecolors=mcolor(k), linewidths=1.4,
                       zorder=3)
        ax.axhline(0, color=AXIS, lw=0.8)
        ax.set_xticks(range(len(part)), [f"M{k + 1}" for k in range(len(part))], fontsize=7.5)
        ax.set_ylabel("standardized β per decade")
        ax.set_title(f"{'DE'[c]}  Age effect on {lab} (filled: FDR q < 0.05)", fontsize=9.5)
        ax.grid(axis="y")
    ax = fig.add_subplot(gs[1, 2])
    part = stt[stt.family == "between_module_mc"]
    T = np.full((t.K_ref, t.K_ref), np.nan)
    Q = np.ones((t.K_ref, t.K_ref))
    for _, r in part.iterrows():
        i, j = int(r.module[1:]) - 1, int(r.module_b[1:]) - 1
        T[i, j] = T[j, i] = r.t
        Q[i, j] = Q[j, i] = r.q_ols
    for _, r in stt[stt.family == "within_module_mc"].iterrows():
        k = int(r.module[1:]) - 1
        T[k, k], Q[k, k] = r.t, r.q_ols
    v = np.nanmax(np.abs(T))
    im = ax.imshow(T, cmap=DIV, vmin=-v, vmax=v)
    for i in range(t.K_ref):
        for j in range(t.K_ref):
            if Q[i, j] < 0.05:
                ax.text(j, i, "•", ha="center", va="center", fontsize=8, color=INK)
    ax.set_xticks(range(t.K_ref), [f"M{k + 1}" for k in range(t.K_ref)], fontsize=7, rotation=90)
    ax.set_yticks(range(t.K_ref), [f"M{k + 1}" for k in range(t.K_ref)], fontsize=7)
    for s in ax.spines.values():
        s.set_visible(False)
    cb = fig.colorbar(im, ax=ax, fraction=0.045, pad=0.03)
    cb.set_label("t of age (age+sex+FD)", color=INK2)
    cb.outline.set_visible(False)
    ax.set_title("F  Age effect on mean MC within (diagonal)\nand between modules (•: FDR q < 0.05)", fontsize=9.5)
    fig.suptitle(f"{TASK_TITLE[t.task]}: every subject (n = {len(sm)}) measured on the pooled modules",
                 x=0.125, ha="left", fontweight="semibold")
    save(fig, t.path("fig8_subject_age_effects"))


# ---------------------------------------------------------------------------
# 9. meta-hub age effects
# ---------------------------------------------------------------------------
def fig_hub_age(t):
    stt = pd.read_csv(t.pre + "age_stats.csv")
    order, bounds = region_order(t.short)
    part = stt[stt.family == "meta_strength"]
    tot = stt[stt.family == "meta_strength_total"].set_index("region")
    T = np.full((N_REGIONS, t.K_ref + 1), np.nan)
    Q = np.ones_like(T)
    idx = {n: i for i, n in enumerate(t.names)}
    for _, r in part.iterrows():
        T[idx[r.region], int(r.module[1:]) - 1], Q[idx[r.region], int(r.module[1:]) - 1] = r.t, r.q_ols
    for n, r in tot.iterrows():
        T[idx[n], -1], Q[idx[n], -1] = r.t, r.q_ols
    T, Q = T[order], Q[order]
    fig, ax = plt.subplots(figsize=(8.5, 10.5))
    v = np.nanpercentile(np.abs(T), 99)
    im = ax.imshow(T, cmap=DIV, vmin=-v, vmax=v, aspect="auto", interpolation="nearest")
    yy, xx = np.nonzero(Q < 0.05)
    ax.scatter(xx, yy, s=5, color=INK, linewidths=0)
    ax.axvline(t.K_ref - 0.5, color=SURF, lw=4)
    for lobe, a, b in bounds[1:]:
        ax.axhline(a - 0.5, color=SURF, lw=2)
    for lobe, a, b in bounds:
        ax.text(t.K_ref + 0.9, (a + b - 1) / 2, lobe, va="center", fontsize=8, color=INK2, rotation=90)
    ax.set_yticks(range(N_REGIONS), [t.short[i] for i in order], fontsize=6.5)
    ax.set_xticks(range(t.K_ref + 1), [f"M{k + 1}" for k in range(t.K_ref)] + ["all"], fontsize=8)
    ax.tick_params(axis="x", top=True, labeltop=True, bottom=False, labelbottom=False, length=0)
    for s in ax.spines.values():
        s.set_visible(False)
    cb = fig.colorbar(im, ax=ax, fraction=0.035, pad=0.06)
    cb.set_label("t of age (age + sex + FD); red = stronger in older", color=INK2)
    cb.outline.set_visible(False)
    ax.set_title(f"{TASK_TITLE[t.task]}: age effect on the meta-strength of each region in each pooled module\n"
                 f"(•: FDR q < 0.05 over the 68 × {t.K_ref} tests; 'all' = total meta-strength)", pad=22, fontsize=9.5)
    save(fig, t.path("fig9_meta_hub_age"))


def main(argv=None):
    p = argparse.ArgumentParser(description=__doc__, formatter_class=argparse.RawDescriptionHelpFormatter)
    p.add_argument("--out", default=DEFAULT_OUT)
    p.add_argument("--tasks", nargs="+", default=["rest", "movie"])
    p.add_argument("--only", nargs="+", help="figure numbers to draw (1-9)")
    a = p.parse_args(argv)
    for task in a.tasks:
        t = Task(a.out, task)
        figs = {1: lambda: fig_cohort(t), 2: lambda: fig_gamma(t), 3: lambda: fig_matrices(t, t.means()),
                4: lambda: fig_brains(t), 5: lambda: fig_meta_strength(t), 6: lambda: fig_alluvial(t),
                7: lambda: fig_similarity(t), 8: lambda: fig_subjects(t), 9: lambda: fig_hub_age(t)}
        for k, f in figs.items():
            if a.only is None or str(k) in a.only:
                f()


if __name__ == "__main__":
    main()
