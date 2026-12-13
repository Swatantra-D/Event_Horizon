"""Figures, report and LaTeX number macros for the network-comparison analysis.

The abstract presents MAIN_BIN (Medium windows); Short and Long are reported as robustness checks.

Reads (all produced by code in this folder):
  results/network_comparison/{network_age_rho_bootstrap, omnibus_heterogeneity_wald, pairwise_network_differences,
      lmm_age_by_network, rank_concordance_kendall_w, task_modulation, task_modulation_omnibus}.csv, settings.json
  results/network_comparison/size_null/{medians_<task>[_Medium].npy, subsets[_Medium].csv, validation[_Medium].json}
  results/summary/{subject_median_vdfc_all_bins.csv, extend_windows_validation.json, filtering_check.json}
Writes:
  results/network_comparison/size_null_summary.csv
  results/network_comparison/fig2_network_age_effects.png   (abstract figure, MAIN_BIN, <= 1000 px)
  results/network_comparison/figS_all_bins_and_pairwise.png (detail figure)
  NETWORK_COMPARISON.md                                     (generated report)
  ohbm2027_abstract/numbers.tex                             (macros used by the abstract)

Run with the natem311 env:  python -I make_network_comparison_report.py
"""
import json
from pathlib import Path

import matplotlib
matplotlib.use("Agg")
import matplotlib.pyplot as plt
import numpy as np
import pandas as pd
from matplotlib.colors import LinearSegmentedColormap
from scipy import stats

MAIN_BIN = "Medium"
BINS = ["Short", "Medium", "Long"]
ROOT = Path(__file__).resolve().parents[2]
NC = ROOT / "results" / "network_comparison"
NULL = NC / "size_null"
SUM = ROOT / "results" / "summary"
ABS = ROOT / "ohbm2027_abstract"
ABS.mkdir(exist_ok=True)
TASKS = ["rest", "movie", "smt"]
TR = {"rest": 1.97, "movie": 2.47, "smt": 1.97}
TASK_LABEL = {"rest": "Rest", "movie": "Movie", "smt": "SMT"}
NETS = ["DMN", "VN", "Limbic", "Subcort", "FPN", "SMN", "Cerebellum"]
NET_LABEL = {"DMN": "DMN", "VN": "Visual", "Limbic": "Limbic", "Subcort": "Subcortical",
             "FPN": "FPN", "SMN": "Sensorimotor", "Cerebellum": "Cerebellum"}
INK, INK2, GRID, AXIS = "#191919", "#666666", "#e7e7e7", "#c2c2c2"
# no colour (user request): tasks differ by marker shape only, all in black ink;
# the movie square is open so overlapping marks stay distinguishable
STYLE = {"rest": dict(marker="o", mfc=INK), "movie": dict(marker="s", mfc="white"), "smt": dict(marker="^", mfc=INK)}
CI_INK = "#4d4d4d"

rho = pd.read_csv(NC / "network_age_rho_bootstrap.csv")
omni = pd.read_csv(NC / "omnibus_heterogeneity_wald.csv")
pairs = pd.read_csv(NC / "pairwise_network_differences.csv")
lmm = pd.read_csv(NC / "lmm_age_by_network.csv")
conc = pd.read_csv(NC / "rank_concordance_kendall_w.csv")
tmod = pd.read_csv(NC / "task_modulation.csv")
tomni = pd.read_csv(NC / "task_modulation_omnibus.csv")
settings = json.loads((NC / "settings.json").read_text())
allb = pd.read_csv(SUM / "subject_median_vdfc_all_bins.csv")
extv = json.loads((SUM / "extend_windows_validation.json").read_text())
filt = json.loads((SUM / "filtering_check.json").read_text())
assert set(BINS) <= set(rho.window_bin) and set(BINS) <= set(tmod.window_bin), "re-run the test scripts for all bins"
WIN_TR = allb.groupby(["window_bin", "task"]).windows_TR.first()


def spearman_matrix(age, M):
    ra = stats.rankdata(age) - (len(age) + 1) / 2
    rm = stats.rankdata(M, axis=0)
    rm = rm - rm.mean(0)
    return (ra @ rm) / np.sqrt((ra ** 2).sum() * (rm ** 2).sum(0))


def fp(p):
    if p < 1e-300:
        return "<1e-300"
    if p < 0.001:
        m, e = f"{p:.1e}".split("e")
        return f"{m}e{int(e)}"
    return f"{p:.3f}"


# ------------------------------------------------------------------ size-matched null (Short, Medium)
age = allb[(allb.task == "rest") & (allb.window_bin == "Short") & (allb.network == "DMN")].age.to_numpy(float)
null_rows, real_rows, within_rows, null_valid, HAVE_NULL = [], [], [], {}, {}
for b in ["Short", "Medium"]:
    suf = "" if b == "Short" else f"_{b}"
    HAVE_NULL[b] = (NULL / f"validation{suf}.json").exists()
    if not HAVE_NULL[b]:
        continue
    v = json.loads((NULL / f"validation{suf}.json").read_text())
    null_valid[b] = max(x for t in v.values() for x in t["max_abs_diff_vs_matlab"].values())
    subsets = pd.read_csv(NULL / f"subsets{suf}.csv")
    for t in TASKS:
        s = subsets.assign(rho=spearman_matrix(age, np.load(NULL / f"medians_{t}{suf}.npy")))
        rnd = s[s.type == "random"]
        for size, g in rnd.groupby("size"):
            null_rows.append({"window_bin": b, "task": t, "size": size, "n_sets": len(g), "rho_mean": g.rho.mean(),
                              "rho_p2_5": g.rho.quantile(0.025), "rho_p97_5": g.rho.quantile(0.975)})
        sz_rho, sz_p = stats.spearmanr(rnd["size"], rnd.rho)
        for _, x in s[s.type == "real"].iterrows():
            g = rnd[rnd["size"] == x["size"]].rho
            real_rows.append({"window_bin": b, "task": t, "network": x["name"], "size": x["size"], "rho": x.rho,
                              "null_mean": g.mean(), "null_sd": g.std(ddof=1), "z_vs_null": (x.rho - g.mean()) / g.std(ddof=1),
                              "frac_null_more_negative": float((g <= x.rho).mean()), "n_random": len(g),
                              "size_rho_spearman_random": sz_rho, "size_rho_p_random": sz_p})
        for parent, g in s[s.type == "within"].groupby("parent"):
            within_rows.append({"window_bin": b, "task": t, "network": parent, "n_subsamples": len(g),
                                "rho_mean_10roi": g.rho.mean(), "rho_p2_5": g.rho.quantile(0.025),
                                "rho_p97_5": g.rho.quantile(0.975),
                                "rho_full": float(s[(s.type == "real") & (s.name == parent)].rho.iloc[0])})
NULLS, REAL, WITHIN = pd.DataFrame(null_rows), pd.DataFrame(real_rows), pd.DataFrame(within_rows)
if len(REAL):
    pd.concat([NULLS.assign(kind="random_by_size"), REAL.assign(kind="real_vs_null"), WITHIN.assign(kind="within_10roi")]
              ).to_csv(NC / "size_null_summary.csv", index=False)


def order_for(b):
    x = rho[rho.window_bin == b]
    return list(x.assign(r=x.groupby("task").rho.rank()).groupby("network").r.mean().sort_values().index)


ORDER = order_for(MAIN_BIN)                                  # strongest (most negative) first


def style(ax):
    for sp in ["top", "right"]:
        ax.spines[sp].set_visible(False)
    for sp in ["left", "bottom"]:
        ax.spines[sp].set_color(AXIS)
    ax.tick_params(colors=INK2, labelcolor=INK, length=3)
    ax.grid(axis="x", color=GRID, lw=0.8)
    ax.set_axisbelow(True)


def forest(ax, b, order, legend=True, xlabel="Spearman ρ, age vs median vdFC"):
    x = rho[rho.window_bin == b]
    offs = {"rest": -0.22, "movie": 0.0, "smt": 0.22}
    for t in TASKS:
        g = x[x.task == t].set_index("network").loc[order]
        y = np.arange(len(order)) + offs[t]
        ax.hlines(y, g.rho_ci_low, g.rho_ci_high, color=CI_INK, lw=1.1)
        ax.plot(g.rho, y, ls="none", ms=5.5, mec=INK, mew=1.0, label=TASK_LABEL[t], zorder=3, **STYLE[t])
    ax.set_yticks(range(len(order)), [NET_LABEL[n] for n in order])
    ax.axvline(0, color=AXIS, lw=1)
    ax.set_xlabel(xlabel)
    style(ax)
    if legend:
        ax.legend(loc="lower left", frameon=False, handletextpad=0.3, borderaxespad=0.2, labelcolor=INK)


plt.rcParams.update({"font.family": "DejaVu Sans", "font.size": 8.5, "axes.titlesize": 9.5,
                     "axes.labelcolor": INK, "text.color": INK})

# ------------------------------------------------------------------ Figure 1 (abstract, MAIN_BIN)
has_b = HAVE_NULL.get(MAIN_BIN, False)
if has_b:
    fig, axes = plt.subplots(1, 2, figsize=(6.6, 3.6), dpi=150, sharey=True,
                             gridspec_kw={"width_ratios": [1.15, 1], "wspace": 0.08})
else:
    fig, ax0 = plt.subplots(1, 1, figsize=(4.4, 3.6), dpi=150)
    axes = [ax0]
forest(axes[0], MAIN_BIN, ORDER)
axes[0].set_title("A  Age effect per network", loc="left", fontweight="bold")
if has_b:
    ax = axes[1]
    R = REAL[REAL.window_bin == MAIN_BIN]
    # empirical percentile: share of equal-size random sets that slow MORE than the network
    # (left = network slows more than random, matching panel A's direction)
    ax.axvspan(2.5, 97.5, color="#efefef", zorder=0)
    ax.text(0.01, 0.985, "← more slowing", transform=ax.transAxes, ha="left", va="top", color=INK2, fontsize=7.5)
    ax.text(0.99, 0.985, "less slowing →", transform=ax.transAxes, ha="right", va="top", color=INK2, fontsize=7.5)
    offs = {"rest": -0.22, "movie": 0.0, "smt": 0.22}
    for t in TASKS:
        g = R[R.task == t].set_index("network").loc[ORDER]
        ax.plot(100 * g.frac_null_more_negative, np.arange(len(ORDER)) + offs[t], ls="none", ms=5.5,
                mec=INK, mew=1.0, clip_on=False, zorder=3, **STYLE[t])
    ax.set_xlim(-4, 104)
    ax.set_xlabel("% of equal-size random sets slowing more")
    ax.set_title("B  Relative to network size", loc="left", fontweight="bold")
    style(ax)
axes[0].set_ylim(len(ORDER) - 0.5, -1.25 if has_b else -0.6)
fig.subplots_adjust(left=0.15 if has_b else 0.24, right=0.98, top=0.9, bottom=0.14)
f1 = NC / "fig2_network_age_effects.png"
fig.savefig(f1, dpi=150, facecolor="white")
plt.close(fig)

# ------------------------------------------------------------------ Detail figure: all bins + pairwise (MAIN_BIN)
cmap = LinearSegmentedColormap.from_list("grey", ["#ffffff", "#5a5a5a"])   # |delta rho|; sign printed in cells
fig = plt.figure(figsize=(14, 7.4), dpi=110)
gs = fig.add_gridspec(2, 3, height_ratios=[1, 1], hspace=0.55, wspace=0.35)
lim_x = (min(rho.rho_ci_low.min(), -0.05) - 0.03, max(rho.rho_ci_high.max(), 0.05) + 0.03)
for i, b in enumerate(BINS):
    ax = fig.add_subplot(gs[0, i])
    forest(ax, b, ORDER, legend=(i == 0), xlabel="Spearman ρ")
    ax.set_xlim(*lim_x)
    ax.set_ylim(len(ORDER) - 0.5, -0.6)
    tr = ", ".join(f"{TASK_LABEL[t]} {WIN_TR[(b, t)]}" for t in TASKS)
    ax.set_title(f"{b} windows (TR: {tr})", fontsize=9)
lim = np.abs(pairs[pairs.window_bin == MAIN_BIN].delta_rho).max()
for i, t in enumerate(TASKS):
    ax = fig.add_subplot(gs[1, i])
    P = pairs[(pairs.window_bin == MAIN_BIN) & (pairs.task == t)]
    D = np.full((7, 7), np.nan)
    S = np.full((7, 7), "", dtype=object)
    for _, x in P.iterrows():
        a_, b_ = ORDER.index(x.network_a), ORDER.index(x.network_b)
        r_, c_ = (a_, b_) if a_ > b_ else (b_, a_)
        D[r_, c_] = x.delta_rho if a_ > b_ else -x.delta_rho          # row network minus column network
        S[r_, c_] = "***" if x.p_fdr < 0.001 else "**" if x.p_fdr < 0.01 else "*" if x.p_fdr < 0.05 else ""
    im = ax.imshow(np.abs(D), cmap=cmap, vmin=0, vmax=lim)
    for r_ in range(7):
        for c_ in range(7):
            if not np.isnan(D[r_, c_]):
                dark = abs(D[r_, c_]) > 0.6 * lim
                ax.text(c_, r_, f"{D[r_, c_]:+.2f}\n{S[r_, c_]}".rstrip(), ha="center", va="center", fontsize=6.5,
                        color="white" if dark else INK)
    ax.set_xticks(range(7), [NET_LABEL[n] for n in ORDER], rotation=60, ha="right")
    ax.set_yticks(range(7), [NET_LABEL[n] for n in ORDER])
    o = omni[(omni.window_bin == MAIN_BIN) & (omni.task == t)].iloc[0]
    ax.set_title(f"{TASK_LABEL[t]} ({MAIN_BIN}) pairwise Δρ: χ²(6) = {o.chi2:.1f}, p = {fp(o.p)}", fontsize=9)
    for sp in ax.spines.values():
        sp.set_visible(False)
cb = fig.colorbar(im, ax=fig.axes[3:], fraction=0.015, pad=0.01)
cb.set_label("|Δρ| (cells show row − column; negative = row slows more)", color=INK2)
fS = NC / "figS_all_bins_and_pairwise.png"
fig.savefig(fS, bbox_inches="tight", facecolor="white")
plt.close(fig)
old = NC / "figS_pairwise_and_medium.png"
if old.exists():
    old.unlink()

# ------------------------------------------------------------------ report
L = []
w = L.append
w("# Do subnetworks slow down with age at different rates?")
w("")
w("_Generated by `code/05_network_comparison/make_network_comparison_report.py`. "
  "Numbers come from the saved outputs; re-run the scripts instead of editing._")
w("")
w(f"Main analysis (abstract): **{MAIN_BIN} windows**. Short and Long are robustness checks.")
w("")
w("## Data and tests")
w("")
n_sub = int(rho.n.iloc[0])
w(f"- Per-subject median vdFC of 7 networks, n = {n_sub}. Short and Medium come from the thesis MATLAB run "
  "(W = 3–30 TR). Long did not exist for subnetworks; `extend_windows.py` computes it in Python. "
  f"Its Medium values reproduce the MATLAB medians (max |difference| = {extv['max']:.1e}).")
w("")
w("| Bin | rest / SMT windows (TR) | movie windows (TR) | rest / SMT (s) | movie (s) |")
w("|---|---|---|---|---|")
for b in BINS:
    a, z = [int(v) for v in WIN_TR[(b, "rest")].split("-")]
    am, zm = [int(v) for v in WIN_TR[(b, "movie")].split("-")]
    w(f"| {b} | {a}–{z} | {am}–{zm} | {a * TR['rest']:.1f}–{z * TR['rest']:.1f} | {am * TR['movie']:.1f}–{zm * TR['movie']:.1f} |")
w("")
w("- **Age effect per network**: Spearman ρ of age with median vdFC; 95% bootstrap CI.")
w(f"- **Omnibus heterogeneity** (H0: all 7 ρ equal): Wald χ²(6) on Fisher-z ρ, covariance from "
  f"{settings['bootstrap_resamples']} subject bootstrap resamples (subjects resampled jointly across networks).")
w("- **Pairwise**: 21 network pairs, bootstrap SE, BH-FDR over the 21 pairs.")
w(f"- **Consistency across tasks**: Kendall's W of network ranks, {settings['n_perm_kendall']} permutations.")
w("- **Robustness**: LMM `z ~ age_z * network + (1|subject)` (vdFC z-scored within network); LR test of age × network.")
w("- **Task modulation**: Δρ = ρ(task) − ρ(rest) per network, subjects resampled jointly across tasks; "
  "omnibus Wald χ²(6) that Δρ is equal across networks.")
w("- **Network size control** (Short and Medium): vdFC of random ROI sets of the network sizes (10, 12, 14, 18 ROIs "
  "from AAL 1–108) and 10-ROI subsamples of larger networks; same algorithm, validated against MATLAB.")
w("")
w("## Omnibus tests by window bin")
w("")
w("| Bin | Task | Wald χ²(6) | p | LMM LR χ²(6) | p | strongest | weakest |")
w("|---|---|---|---|---|---|---|---|")
for b in BINS:
    for t in TASKS:
        o = omni[(omni.window_bin == b) & (omni.task == t)].iloc[0]
        l = lmm[(lmm.window_bin == b) & (lmm.task == t)].iloc[0]
        w(f"| {b} | {t} | {o.chi2:.1f} | {fp(o.p)} | {l.lr_chi2:.1f} | {fp(l.p)} | "
          f"{NET_LABEL[o.network_strongest]} ({o.rho_min:+.2f}) | {NET_LABEL[o.network_weakest]} ({o.rho_max:+.2f}) |")
w("")
w("| Bin | Kendall's W | p | mean rank (1 = strongest) |")
w("|---|---|---|---|")
for b in BINS:
    c = conc[conc.window_bin == b].iloc[0]
    w(f"| {b} | {c.kendall_w:.2f} | {fp(c.p_perm)} | {c.mean_rank_order} |")
w("")
for b in BINS:
    w(f"## {b} windows: age effect per network (ρ [95% CI])")
    w("")
    w("| Network | Rest | Movie | SMT | Δ% Old vs Young (rest / movie / SMT) |")
    w("|---|---|---|---|---|")
    x = rho[rho.window_bin == b]
    for n in order_for(b):
        cells = [f"{r.rho:+.2f} [{r.rho_ci_low:+.2f}, {r.rho_ci_high:+.2f}]" for t in TASKS
                 for r in [x[(x.task == t) & (x.network == n)].iloc[0]]]
        pc = " / ".join(f"{x[(x.task == t) & (x.network == n)].pct_change_old_vs_young.iloc[0]:+.1f}" for t in TASKS)
        w(f"| {NET_LABEL[n]} | " + " | ".join(cells) + f" | {pc} |")
    w("")
    w("Task modulation (Δρ vs rest; positive = weaker age effect than at rest): " +
      "; ".join(f"{o.contrast} χ²(6) = {o.chi2:.1f}, p = {fp(o.p)}" for _, o in tomni[tomni.window_bin == b].iterrows()))
    w("")
    w("| Network | movie − rest Δρ [CI], q | SMT − rest Δρ [CI], q |")
    w("|---|---|---|")
    for n in order_for(b):
        cells = []
        for c in ["movie-rest", "smt-rest"]:
            r = tmod[(tmod.window_bin == b) & (tmod.contrast == c) & (tmod.network == n)].iloc[0]
            cells.append(f"{r.delta_rho:+.2f} [{r.ci_low:+.2f}, {r.ci_high:+.2f}], q = {fp(r.p_fdr)}")
        w(f"| {NET_LABEL[n]} | " + " | ".join(cells) + " |")
    w("")
    for t in TASKS:
        P = pairs[(pairs.window_bin == b) & (pairs.task == t) & (pairs.p_fdr < 0.05)].sort_values("p")
        w(f"- Pairwise, {t} ({len(P)} of 21 at FDR < 0.05): " + "; ".join(
            f"{NET_LABEL[a] if da < 0 else NET_LABEL[c]} > {NET_LABEL[c] if da < 0 else NET_LABEL[a]} (Δρ = {abs(da):.2f})"
            for a, c, da in zip(P.network_a, P.network_b, P.delta_rho)) + ".")
    w("")
    if HAVE_NULL.get(b):
        w(f"### {b}: is it network size?")
        w("")
        w(f"Python vdFC for the real networks matches MATLAB (max |difference| = {null_valid[b]:.1e}).")
        w("")
        w("| Task | 10 ROIs | 12 ROIs | 14 ROIs | 18 ROIs | size–ρ Spearman (random sets) |")
        w("|---|---|---|---|---|---|")
        for t in TASKS:
            g = NULLS[(NULLS.window_bin == b) & (NULLS.task == t)].set_index("size")
            rr = REAL[(REAL.window_bin == b) & (REAL.task == t)].iloc[0]
            w(f"| {t} | " + " | ".join(f"{g.loc[s, 'rho_mean']:+.2f} [{g.loc[s, 'rho_p2_5']:+.2f}, {g.loc[s, 'rho_p97_5']:+.2f}]"
                                      for s in [10, 12, 14, 18]) +
              f" | {rr.size_rho_spearman_random:+.2f} (p = {fp(rr.size_rho_p_random)}) |")
        w("")
        w("| Network (ROIs) | Rest z (% random more negative) | Movie | SMT |")
        w("|---|---|---|---|")
        for n in order_for(b):
            cells = [f"{r.z_vs_null:+.1f} ({100 * r.frac_null_more_negative:.0f}%)" for t in TASKS
                     for r in [REAL[(REAL.window_bin == b) & (REAL.task == t) & (REAL.network == n)].iloc[0]]]
            sz = int(REAL[REAL.network == n]["size"].iloc[0])
            w(f"| {NET_LABEL[n]} ({sz}) | " + " | ".join(cells) + " |")
        w("")
        WB = WITHIN[WITHIN.window_bin == b]
        if len(WB):
            w("10-ROI subsamples of larger networks (mean ρ [95% range]; full-size ρ): " + "; ".join(
                f"{NET_LABEL[r.network]} {r.task} {r.rho_mean_10roi:+.2f} [{r.rho_p2_5:+.2f}, {r.rho_p97_5:+.2f}], full {r.rho_full:+.2f}"
                for _, r in WB.iterrows()) + ".")
            w("")
    elif b == "Medium":
        w("### Medium: is it network size?")
        w("")
        w("_Size-matched null for Medium windows still running (`size_matched_null.py Medium`); re-run this script after it finishes._")
        w("")
w("## Figures")
w("")
w("![](results/network_comparison/fig2_network_age_effects.png)")
w("")
w(f"**Figure 2 (abstract).** {MAIN_BIN} windows. A: Spearman ρ between age and median vdFC per network and task, "
  "95% bootstrap CI. B: the same effects as z relative to random ROI sets of the same size.")
w("")
w("![](results/network_comparison/figS_all_bins_and_pairwise.png)")
w("")
w(f"**Detail figure.** Top: age effects for Short, Medium and Long windows. Bottom: pairwise Δρ ({MAIN_BIN}).")
w("")
w("## Caveats")
w("")
w("- DMN shares 4 ROIs with Limbic and 2 with FPN; differences between them are understated.")
w("- No size-matched null for Long windows.")
w("- Thesis (AAL-115 \"suman\") data lineage; not yet replicated on the reprocessed data.")
(ROOT / "NETWORK_COMPARISON.md").write_text("\n".join(L) + "\n", encoding="utf-8")


# ------------------------------------------------------------------ LaTeX macros (main bin unsuffixed)
def tex_p(p):
    if p < 1e-300:
        return r"$<10^{-300}$"
    if p < 0.001:
        m, e = f"{p:.1e}".split("e")
        return rf"${m}\times10^{{{int(e)}}}$"
    return f"{p:.3f}"


def tex_num(x, nd=2):
    s = f"{x:.{nd}f}"
    return s.replace("-", "$-$") if s.startswith("-") else s


def name(s):
    return "".join(ch for ch in s if ch.isalpha())


macros = {}
first = allb[(allb.task == "rest") & (allb.window_bin == "Short") & (allb.network == "DMN")]
macros["NSubj"] = str(len(first))
macros["AgeMin"], macros["AgeMax"] = f"{first.age.min():.0f}", f"{first.age.max():.0f}"
for b in BINS:
    for t in TASKS:
        a, z = [int(v) for v in WIN_TR[(b, t)].split("-")]
        macros[f"WinTR{b}{name(t)}"] = f"{a}--{z}"
        macros[f"WinSec{b}{name(t)}"] = f"{a * TR[t]:.0f}--{z * TR[t]:.0f}"
macros["NBoot"] = f"{settings['bootstrap_resamples']:,}".replace(",", "{,}")
macros["NPerm"] = f"{settings['n_perm_kendall']:,}".replace(",", "{,}")
sub_short = pd.read_csv(NULL / "subsets.csv")
net_sizes = sub_short[sub_short.type == "real"].set_index("name")["size"].to_dict()
macros["NetSizeMin"], macros["NetSizeMax"] = str(min(net_sizes.values())), str(max(net_sizes.values()))

for b in BINS:
    tag = "" if b == MAIN_BIN else b                         # main bin macros carry no bin suffix
    x = rho[rho.window_bin == b]
    sig = int(((x.rho_ci_high < 0)).sum())
    macros[f"NegCI{tag}"] = str(sig)
    macros[f"Cells{tag}"] = str(len(x))
    macros[f"RhoMin{tag}"], macros[f"RhoMax{tag}"] = tex_num(x.rho.min()), tex_num(x.rho.max())
    o = omni[omni.window_bin == b]
    macros[f"ChiMaxP{tag}"] = tex_p(o.p.max())
    macros[f"LmmMaxP{tag}"] = tex_p(lmm[lmm.window_bin == b].p.max())
    c = conc[conc.window_bin == b].iloc[0]
    macros[f"KendallW{tag}"], macros[f"KendallP{tag}"] = f"{c.kendall_w:.2f}", tex_p(c.p_perm)
    rk = x.assign(r=x.groupby("task").rho.rank())
    macros[f"MeanRankSMN{tag}"] = f"{rk[rk.network == 'SMN'].r.mean():.2f}"
    for t in TASKS:
        oo = o[o.task == t].iloc[0]
        macros[f"Chi{name(t)}{tag}"], macros[f"ChiP{name(t)}{tag}"] = f"{oo.chi2:.1f}", tex_p(oo.p)
        for n in NETS:
            r = x[(x.task == t) & (x.network == n)].iloc[0]
            k = f"{name(t)}{name(n)}{tag}"
            macros[f"Rho{k}"] = tex_num(r.rho)
            macros[f"Pct{k}"] = tex_num(r.pct_change_old_vs_young, 1)
    for c_ in ["movie-rest", "smt-rest"]:
        tag2 = name(c_.split("-")[0]).capitalize()
        to = tomni[(tomni.window_bin == b) & (tomni.contrast == c_)].iloc[0]
        macros[f"TaskMod{tag2}Chi{tag}"], macros[f"TaskMod{tag2}P{tag}"] = f"{to.chi2:.1f}", tex_p(to.p)
        tm = tmod[(tmod.window_bin == b) & (tmod.contrast == c_)].set_index("network")
        macros[f"NWeakened{tag2}{tag}"] = str(int(((tm.p_fdr < 0.05) & (tm.delta_rho > 0)).sum()))
        for n in NETS:
            macros[f"Delta{tag2}{name(n)}{tag}"] = tex_num(tm.loc[n, "delta_rho"])
            macros[f"Delta{tag2}Q{name(n)}{tag}"] = tex_p(tm.loc[n, "p_fdr"])
    if HAVE_NULL.get(b):
        R = REAL[REAL.window_bin == b]
        macros[f"NRandomSets{tag}"] = str(int(R.n_random.iloc[0]))
        for t in TASKS:
            for n in NETS:
                r = R[(R.task == t) & (R.network == n)].iloc[0]
                macros[f"Znull{name(t)}{name(n)}{tag}"] = tex_num(r.z_vs_null, 1)
                macros[f"PctNullWeaker{name(t)}{name(n)}{tag}"] = f"{100 * (1 - r.frac_null_more_negative):.0f}"
        for n in NETS:
            g = R[R.network == n]
            macros[f"ZnullMin{name(n)}{tag}"] = tex_num(g.z_vs_null.min(), 1)
            macros[f"ZnullMax{name(n)}{tag}"] = tex_num(g.z_vs_null.max(), 1)
            macros[f"PctNullStrongerMin{name(n)}{tag}"] = f"{100 * g.frac_null_more_negative.min():.0f}"
            macros[f"PctNullWeakerMin{name(n)}{tag}"] = f"{100 * (1 - g.frac_null_more_negative.max()):.0f}"
    elif b == MAIN_BIN:
        macros["NRandomSets"] = r"\pending{}"
macros["ValidMaxDiffLong"] = tex_p(extv["max"]).replace("$", "")
bad = [k for k in macros if not k.isalpha()]
assert not bad, f"macro names must be letters only: {bad}"
lines = ["% Generated by code/05_network_comparison/make_network_comparison_report.py -- do not edit",
         rf"% Main bin = {MAIN_BIN}; macros without a bin suffix refer to it"]
lines += [rf"\newcommand{{\{k}}}{{{v}}}" for k, v in sorted(macros.items())]
(ABS / "numbers.tex").write_text("\n".join(lines) + "\n", encoding="utf-8")
print("figures:", f1, fS)
print("macros:", len(macros), "| null available:", HAVE_NULL)
