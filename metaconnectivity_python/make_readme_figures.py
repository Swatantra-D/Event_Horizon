#!/usr/bin/env python
"""
make_readme_figures.py - illustrations for <out>/README.md, drawn from the
stored outputs of camcan_fc_dfc_mc.py (one example rest subject) and, for the
BOLD panel only, from the input time-series file.

python make_readme_figures.py [--out F:\\connectivity_dsk]
"""

from __future__ import annotations

import argparse
import os
import sys

import h5py
import matplotlib
import numpy as np

matplotlib.use("Agg")
import matplotlib.pyplot as plt                              # noqa: E402
from matplotlib.colors import LinearSegmentedColormap       # noqa: E402

sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
import dfcwalk as dw                                         # noqa: E402
from camcan_fc_dfc_mc import (DEFAULT_OUT, DEFAULT_TS, TASKS, Z_CLIP,  # noqa: E402
                              fisher_z, task_files)

# chart chrome and series colours (reference palette, light surface)
SURF, INK, INK2, MUTED, GRID, AXIS = "#fcfcfb", "#0b0b0b", "#52514e", "#898781", "#e1e0d9", "#c3c2b7"
S1, S2, S3 = "#2a78d6", "#eb6834", "#1baf7a"
DIV = LinearSegmentedColormap.from_list(
    "blue_gray_red", ["#0d366b", "#2a78d6", "#9ec5f4", "#f0efec", "#f3a9a8", "#e34948", "#8c1f1e"])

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


def heat(ax, m, title, extent=None, xlabel=None, ylabel=None, vmin=-1, vmax=1):
    im = ax.imshow(m, cmap=DIV, vmin=vmin, vmax=vmax, aspect="auto", extent=extent)
    ax.set_title(title)
    for s in ax.spines.values():
        s.set_visible(False)
    if xlabel:
        ax.set_xlabel(xlabel)
    if ylabel:
        ax.set_ylabel(ylabel)
    return im


def cbar(fig, im, ax, label="Pearson r"):
    cb = fig.colorbar(im, ax=ax, fraction=0.04, pad=0.02)
    cb.outline.set_visible(False)
    cb.set_label(label, color=INK2)
    cb.ax.tick_params(colors=MUTED, labelcolor=INK2)
    return cb


def zs(x, axis=0):
    return (x - x.mean(axis=axis, keepdims=True)) / x.std(axis=axis, keepdims=True)


def load_example(out):
    path = task_files(out, "rest")[0]
    d = {"path": path}
    with h5py.File(path, "r") as f:
        d["sid"] = f["subject_ids"].asstr()[0]
        d["age"], d["gender"] = float(f["age"][0]), f["gender"].asstr()[0]
        d["s_in"] = int(f["subject_index"][0])
        d["labels"] = f["region_atlas_labels"][:]
        d["links"] = f["link_table"][:]
        d["fc"] = f["fc/raw"][0]
        d["tr"] = float(f.attrs["tr_sec"])
        for w in ("W20s", "W40s", "W60s"):
            g = f[w]
            d[w] = {"W": int(g.attrs["window_tr"]), "stream": g["dfc_stream/raw"][0],
                    "dfc": g["dfc_matrix"][0], "speed": g["dfc_speed"][0],
                    "median": float(g["dfc_speed_median"][0]), "mc": g["mc"][0]}
        d["W20s"]["z"] = f["W20s/dfc_stream/z"][0]
        # group-mean MC of this chunk, one subject at a time
        acc = np.zeros(f["W20s/mc"].shape[1])
        for k in range(f["W20s/mc"].shape[0]):
            acc += f["W20s/mc"][k]
        d["mc_chunk_mean"] = acc / f["W20s/mc"].shape[0]
        d["n_chunk"] = f["W20s/mc"].shape[0]
    with h5py.File(DEFAULT_TS, "r") as f:                    # (N, T, S) in h5py
        bold = np.asarray(f["aligned_timeseries/" + TASKS["rest"][0]][:, :, d["s_in"]]).T
    d["bold"] = bold[:, d["labels"] - 1].astype(float)        # same columns as the outputs
    return d


# ---------------------------------------------------------------------------
def fig_windows(d, path):
    """BOLD -> sliding windows -> FC(f), FC(f+1), FC(f+W)."""
    tr, W, s = d["tr"], d["W20s"]["W"], d["W20s"]["stream"]
    f0 = 100
    fc = d["fc"].copy()
    np.fill_diagonal(fc, np.nan)
    i, j = np.unravel_index(np.nanargmax(fc), fc.shape)          # strongly coupled pair
    k = int(np.nanargmin(np.abs(fc[i])))                          # region ~uncoupled from i
    regs = [(i, S1), (j, S2), (k, S3)]

    fig = plt.figure(figsize=(10, 6.2))
    gs = fig.add_gridspec(2, 4, height_ratios=[1.05, 1], width_ratios=[1, 1, 1, 0.06],
                          hspace=0.55, wspace=0.35)
    ax = fig.add_subplot(gs[0, :3])
    t = np.arange(d["bold"].shape[0]) * tr
    lo, hi = f0 - 25, f0 + 2 * W + 25
    z = zs(d["bold"])
    for n, (r, c) in enumerate(regs):
        y = z[lo:hi, r] - 4.2 * n
        ax.plot(t[lo:hi], y, color=c, lw=1.4)
        ax.text(t[lo] - 1.5, y[0], f"atlas label {d['labels'][r]}", ha="right", va="center",
                color=INK2, fontsize=8)
    for start, txt, fill in [(f0, "window f", GRID), (f0 + W, "window f + W", "#eef0eb")]:
        ax.axvspan(start * tr, (start + W) * tr, color=fill, zorder=0, lw=0)
        ax.text((start + W / 2) * tr, -12.4, txt, ha="center", color=INK2, fontsize=8)
    ax.axvspan((f0 + 1) * tr, (f0 + 1 + W) * tr, fill=False, ec=INK2, ls=(0, (3, 2)), lw=0.9,
               ymin=0.08, ymax=0.8)
    ax.annotate("", xy=((f0 + 1) * tr, 3.4), xytext=(f0 * tr, 3.4),
                arrowprops=dict(arrowstyle="->", color=INK2, lw=0.9, shrinkA=0, shrinkB=0))
    ax.text((f0 + 1) * tr + 1.5, 3.4, "dashed: window f + 1 (step = 1 TR)", va="center",
            color=INK2, fontsize=8)
    ax.annotate("", xy=((f0 + W) * tr, 5.0), xytext=(f0 * tr, 5.0),
                arrowprops=dict(arrowstyle="<->", color=INK2, lw=0.9, shrinkA=0, shrinkB=0))
    ax.text((f0 + W / 2) * tr, 5.5, f"W = {W} TR = {W * tr:.1f} s", ha="center", color=INK, fontsize=8.5)
    ax.set_ylim(-13.2, 6.4)
    ax.set_yticks([])
    ax.spines["left"].set_visible(False)
    ax.set_xlim(t[lo] - 0.5, t[hi - 1] + 0.5)
    ax.set_xlabel("time (s)")
    ax.set_title(f"A  Regional BOLD (z-scored, excerpt) of example rest subject, TR = {tr} s", pad=12)

    frames = [(f0, "B  FC(f)"), (f0 + 1, "FC(f + 1)"), (f0 + W, "FC(f + W)")]
    for c, (fr, title) in enumerate(frames):
        a = fig.add_subplot(gs[1, c])
        im = heat(a, dw.vec2matrix(s[fr]), title, xlabel="region", ylabel="region" if c == 0 else None)
    cax = fig.add_subplot(gs[1, 3])
    cb = fig.colorbar(im, cax=cax)
    cb.outline.set_visible(False)
    cb.set_label("Pearson r", color=INK2)
    r1 = np.corrcoef(s[f0], s[f0 + 1])[0, 1]
    rW = np.corrcoef(s[f0], s[f0 + W])[0, 1]
    fig.text(0.5, 0.015,
             f"corr(FC(f), FC(f+1)) = {r1:.2f}  (windows overlap by W-1 TRs)      "
             f"corr(FC(f), FC(f+W)) = {rW:.2f}  ->  dFC speed v(f) = 1 - {rW:.2f} = {1 - rW:.2f}"
             f"  (stored: {d['W20s']['speed'][f0]:.2f})", ha="center", color=INK2, fontsize=8.5)
    fig.savefig(path, dpi=160, bbox_inches="tight")
    plt.close(fig)


def fig_stream(d, path):
    """dFC stream, dFC matrix, dFC speed for W = 20 s."""
    tr, w = d["tr"], d["W20s"]
    s, F = w["stream"], w["stream"].shape[0]
    tend = (F - 1) * tr
    fig = plt.figure(figsize=(10, 6.4))
    gs = fig.add_gridspec(2, 2, height_ratios=[1.15, 0.75], width_ratios=[1.35, 1], hspace=0.5, wspace=0.28)
    a = fig.add_subplot(gs[0, 0])
    heat(a, s.T, f"A  dFC stream: {s.shape[1]} links x {F} frames",
         extent=[0, tend, s.shape[1], 0], xlabel="window start (s)", ylabel="link l (link_table order)")
    b = fig.add_subplot(gs[0, 1])
    im = heat(b, w["dfc"], f"B  dFC matrix ({F} x {F})", extent=[0, tend, tend, 0],
              xlabel="window start t2 (s)", ylabel="window start t1 (s)")
    cbar(fig, im, b)
    c = fig.add_subplot(gs[1, :])
    x = np.arange(len(w["speed"])) * tr
    c.plot(x, w["speed"], color=S1)
    c.axhline(w["median"], color=INK2, ls=(0, (3, 2)), lw=0.9)
    c.text(x[-1] + 4, w["median"], f"median\n{w['median']:.2f}", ha="left", va="center",
           color=INK2, fontsize=8, clip_on=False)
    c.grid(axis="y")
    c.set_xlim(0, x[-1])
    c.set_xlabel("time of FC(f) window start (s)")
    c.set_ylabel("1 - corr(FC(f), FC(f+W))")
    c.set_title(f"C  dFC speed, W = {w['W']} TR ({w['W'] * tr:.1f} s); low = 'knot', high = 'leap'")
    fig.savefig(path, dpi=160, bbox_inches="tight")
    plt.close(fig)


def fig_windows_effect(d, path):
    tr = d["tr"]
    fig, axes = plt.subplots(1, 4, figsize=(12, 3.4), gridspec_kw={"width_ratios": [1, 1, 1, 1.25]})
    for a, (name, letter) in zip(axes[:3], [("W20s", "A"), ("W40s", "B"), ("W60s", "C")]):
        w = d[name]
        F = w["dfc"].shape[0]
        im = heat(a, w["dfc"], f"{letter}  dFC matrix, W = {w['W']} TR ({w['W'] * tr:.1f} s)",
                  extent=[0, (F - 1) * tr, (F - 1) * tr, 0], xlabel="window start (s)",
                  ylabel="window start (s)" if letter == "A" else None)
    cbar(fig, im, axes[2])
    a = axes[3]
    bins = np.linspace(0, 1.1, 34)
    top = 0
    for (name, col) in [("W20s", S1), ("W40s", S2), ("W60s", S3)]:
        w = d[name]
        h, e = np.histogram(w["speed"], bins=bins, density=True)
        top = max(top, h.max())
        a.stairs(h, e, color=col, lw=1.6, label=f"{w['W']} TR, {w['W'] * tr:.1f} s (median {w['median']:.2f})")
    a.set_ylim(0, top * 1.6)                                    # headroom for the legend
    a.legend(loc="upper left", fontsize=8, labelcolor=INK2)
    a.set_xlim(0.3, 1.1)
    a.grid(axis="y")
    a.set_xlabel("dFC speed")
    a.set_ylabel("density")
    a.set_title("D  Speed distribution by window")
    fig.tight_layout()
    fig.savefig(path, dpi=160, bbox_inches="tight")
    plt.close(fig)


def fig_mc(d, path):
    tr, w = d["tr"], d["W20s"]
    mc = dw.vec2matrix(w["mc"])
    s, L, links, lab = w["stream"], w["stream"].shape[1], d["links"], d["labels"]
    fig = plt.figure(figsize=(11, 7.6))
    gs = fig.add_gridspec(2, 3, height_ratios=[1, 0.78], hspace=0.5, wspace=0.42)

    # order links by average-linkage clustering of the group-mean MC (display only)
    from scipy.cluster.hierarchy import leaves_list, linkage
    from scipy.spatial.distance import squareform
    gm = dw.vec2matrix(d["mc_chunk_mean"])
    order = leaves_list(linkage(squareform(1 - gm, checks=False), method="average"))
    a = fig.add_subplot(gs[0, 0])
    heat(a, mc[np.ix_(order, order)], f"A  MC, example subject ({L} x {L})",
         xlabel="link (clustered order)", ylabel="link (clustered order)", vmin=-0.5, vmax=0.5)
    b = fig.add_subplot(gs[0, 1])
    im = heat(b, gm[np.ix_(order, order)], f"B  MC, mean of {d['n_chunk']} subjects",
              xlabel="link (clustered order)", vmin=-0.5, vmax=0.5)
    cbar(fig, im, b)
    c = fig.add_subplot(gs[0, 2])
    n = 67 + 66 + 65                                               # links starting at regions 0, 1, 2
    im = heat(c, mc[:n, :n], f"C  Zoom: links with first region\n    = atlas labels {lab[0]}, {lab[1]}, {lab[2]}",
              xlabel="link")
    for e in (67, 67 + 66):
        c.axhline(e - 0.5, color=SURF, lw=1.2)
        c.axvline(e - 0.5, color=SURF, lw=1.2)
    cbar(fig, im, c)

    # one MC entry = correlation of two link time courses
    a0 = int(np.argmax(np.sort(np.abs(mc), axis=1)[:, -2]))           # link with a strong partner
    row = mc[a0].copy()
    row[a0] = np.nan
    pos, neg = int(np.nanargmax(row)), int(np.nanargmin(row))
    x = np.arange(s.shape[0]) * tr

    def name(l):
        return f"link {lab[links[l, 0]]}-{lab[links[l, 1]]}"

    for col, (partner, letter) in enumerate([(pos, "D"), (neg, "E")]):
        ax = fig.add_subplot(gs[1, col])
        ax.plot(x, s[:, a0], color=S1, label=name(a0))
        ax.plot(x, s[:, partner], color=S2, label=name(partner))
        ax.set_ylim(-1.05, 1.25)
        ax.grid(axis="y")
        ax.set_xlim(0, x[-1])
        ax.set_xlabel("window start (s)")
        ax.set_ylabel("FC(t) of the link (r)" if col == 0 else None)
        ax.legend(loc="upper left", fontsize=8, labelcolor=INK2, ncol=2)
        ax.set_title(f"{letter}  Two link time courses, MC = {mc[a0, partner]:+.2f}")
    t = fig.add_subplot(gs[1, 2])
    t.axis("off")
    t.text(0, 0.95,
           "How to read the MC matrix\n\n"
           "Row/column l = FC link l = regions\n"
           "link_table[l] = (i, j), i < j.\n\n"
           "MC[l, m] = Pearson correlation, over\n"
           "the dFC frames, between FC_l(t) and FC_m(t).\n\n"
           "Links are ordered by first region i, so\n"
           "the 67, 66, 65 ... blocks in panel C group\n"
           "links that share a region (the 'star'\n"
           "sub-graphs around meta-hubs).\n\n"
           "A and B are re-ordered by clustering the\n"
           "group mean, which exposes dFC modules;\n"
           "the stored MC keeps link_table order.",
           va="top", color=INK2, fontsize=8.5, linespacing=1.35)
    fig.savefig(path, dpi=160, bbox_inches="tight")
    plt.close(fig)


def fig_fisher(d, path):
    r = d["W20s"]["stream"].ravel()
    z = d["W20s"]["z"].ravel()
    wtxt = f"W = {d['W20s']['W']} TR ({d['W20s']['W'] * d['tr']:.1f} s)"
    fig, axes = plt.subplots(1, 3, figsize=(11, 3.1))
    a = axes[0]
    rr = np.linspace(-0.999, 0.999, 500)
    a.plot(rr, np.arctanh(rr), color=S1)
    a.plot(rr, rr, color=MUTED, lw=0.9, ls=(0, (3, 2)))
    a.text(0.35, -0.25, "z = r", color=INK2, fontsize=8, va="top")
    a.text(-0.95, 2.6, "z = arctanh(r)", color=INK2, fontsize=8)
    a.grid(True)
    a.set_xlabel("Pearson r")
    a.set_ylabel("Fisher z")
    a.set_title(f"A  Fisher z  (r clipped at ±{Z_CLIP:.7f})")
    for ax, v, xl, letter in [(axes[1], r, "r", "B"), (axes[2], z, "z", "C")]:
        h, e = np.histogram(v, bins=80, density=True)
        ax.stairs(h, e, color=S1, lw=1.4, fill=False)
        ax.grid(axis="y")
        ax.set_xlabel(xl)
        ax.set_yticks([])
        ax.spines["left"].set_visible(False)
        ax.set_title(f"{letter}  dFC stream values, {wtxt}, as {xl}")
    fig.tight_layout()
    fig.savefig(path, dpi=160, bbox_inches="tight")
    plt.close(fig)


def main(argv=None):
    p = argparse.ArgumentParser(description=__doc__)
    p.add_argument("--out", default=DEFAULT_OUT)
    a = p.parse_args(argv)
    figdir = os.path.join(a.out, "readme_figures")
    os.makedirs(figdir, exist_ok=True)
    d = load_example(a.out)
    print(f"example subject {d['sid']} ({d['age']:.0f} y, {d['gender']}) from {d['path']}")
    fig_windows(d, os.path.join(figdir, "fig1_bold_windows_fc.png"))
    fig_stream(d, os.path.join(figdir, "fig2_dfc_stream_matrix_speed.png"))
    fig_windows_effect(d, os.path.join(figdir, "fig3_window_length.png"))
    fig_mc(d, os.path.join(figdir, "fig4_meta_connectivity.png"))
    fig_fisher(d, os.path.join(figdir, "fig5_fisher_z.png"))
    print(f"figures in {figdir}")


if __name__ == "__main__":
    main()
