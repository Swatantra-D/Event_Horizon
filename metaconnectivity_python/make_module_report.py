#!/usr/bin/env python
"""
make_module_report.py - every number reported in modules_age/README.md,
computed from the saved outputs of camcan_mc_modules_age.py.

1. Writes markdown blocks: <out>/<task>/<task>_W20s_summary.md for each task
   and <out>/rest_vs_movie.md (blocks shared by the tasks).
2. --readme: replaces the text between '<!-- block:NAME -->' and
   '<!-- /block -->' in <out>/README.md by the block NAME, so the result
   tables of the README are never typed by hand.
3. --check: every number in the README outside the blocks (prose, typed
   tables) must equal, at its printed precision, a number printed in a
   block, a run parameter, an analysis constant, a reference year or one of
   the literature values in CITED. Numbers that match nothing are listed
   (exit code 1).

python make_module_report.py [--out F:\\connectivity_dsk\\modules_age] [--readme] [--check]
"""

from __future__ import annotations

import argparse
import inspect
import json
import os
import re
import sys

import numpy as np
import pandas as pd

sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
import dfcwalk as dw                                         # noqa: E402
import mc_modules as mm                                      # noqa: E402
from camcan_mc_modules_age import (AGE_GROUPS, DEFAULT_DATA, DEFAULT_OUT, FRAGMENT, GROUPS,  # noqa: E402
                                   N_REGIONS, PAIRS, SPLINE_DF, load_h5, window_attrs)
from make_module_figures import CAT, LOBES, hub_label        # noqa: E402

TASKS = ["rest", "movie"]
WINDOWS = ["W20s", "W40s", "W60s"]
MINUS = "\u2212"
# values quoted from the literature in the README (not computed by this code)
CITED = {1.045: "resolution γ chosen by Lombardo et al. (2020)",
         5: "number of modules in Lombardo et al. (2020)",
         19: "window length (s) used by Lombardo et al. (2020)"}


# ---------------------------------------------------------------------------
# Formatting
# ---------------------------------------------------------------------------
def fmt(x, d=2, sign=False):
    """Fixed decimals with a typographic minus; '–' when missing."""
    if x is None or not np.isfinite(float(x)):
        return "–"
    return (f"{x:+.{d}f}" if sign else f"{x:.{d}f}").replace("-", MINUS)


def sig(x, n=2, sign=True):
    """n significant digits (coefficients of very different sizes)."""
    if x is None or not np.isfinite(float(x)):
        return "–"
    s = f"{x:+.{n}g}" if sign else f"{x:.{n}g}"
    return s[0].replace("-", MINUS) + s[1:] if s[0] == "-" else s


def fp(p):
    """p or q value, two significant digits."""
    return "–" if p is None or not np.isfinite(float(p)) else f"{p:.2g}"


def md(df):
    cols = [str(c) for c in df.columns]
    lines = ["| " + " | ".join(cols) + " |", "| " + " | ".join("---" for _ in cols) + " |"]
    lines += ["| " + " | ".join(str(v) for v in r) + " |" for r in df.itertuples(index=False)]
    return "\n".join(lines)


def nmod(lab):
    """Modules with at least FRAGMENT links."""
    return int((np.bincount(lab) >= FRAGMENT).sum())


# ---------------------------------------------------------------------------
# One task
# ---------------------------------------------------------------------------
class Report:
    def __init__(self, out, data, task):
        self.task, self.out = task, out
        self.pre = os.path.join(out, task, f"{task}_W20s_")
        self.s = pd.read_csv(self.pre + "subjects.csv")
        self.s["group"] = self.s.group.fillna("")
        self.mods = load_h5(self.pre + "modules.h5")
        self.short = list(self.mods["region_short"])
        self.names = list(self.mods["region_names"])
        self.to_short = dict(zip(self.names, self.short))
        self.links = self.mods["link_table"].astype(int)
        self.labels = {g: self.mods[f"{g}/labels"].astype(int) for g in ["pooled"] + GROUPS}
        self.repeat = {g: self.mods[f"{g}/labels_repeat"].astype(int) for g in ["pooled"] + GROUPS}
        self.K_ref = int(self.labels["pooled"].max()) + 1
        self.null = load_h5(self.pre + "null.h5")
        self.perm = pd.read_csv(self.pre + "permutation.csv")
        self.sim = pd.read_csv(self.pre + "similarity.csv")
        self.stats = pd.read_csv(self.pre + "age_stats.csv")
        self.sm = pd.read_csv(self.pre + "subject_metrics.csv")
        self.rob = pd.read_csv(self.pre + "robustness.csv")
        self.gam = pd.read_csv(self.pre + "gamma_summary.csv")
        self.scan = pd.read_csv(self.pre + "gamma_scan.csv")
        self.nonlin = pd.read_csv(self.pre + "age_nonlinear.csv")
        self.curves = pd.read_csv(self.pre + "age_curves.csv")
        self.win = {w: window_attrs(data, task, w) for w in WINDOWS}
        self.lobe = {f"{h} {r}": lobe for lobe, regs in LOBES for r in regs for h in "LR"}

    def hubs(self, g, k, n=4):
        return hub_label(self.mods[f"{g}/meta_strength"][:, k], self.short, n).replace(" · ", ", ")

    def blocks(self):
        parts = [("data", self.b_data), ("groups", self.b_groups), ("gamma", self.b_gamma),
                 ("modules", self.b_modules), ("partitions", self.b_partitions), ("crosstab", self.b_crosstab),
                 ("permutation", self.b_permutation), ("module-compare", self.b_module_compare),
                 ("module-subjects", self.b_module_subjects), ("global", self.b_global),
                 ("nonlinear", self.b_nonlinear), ("counts", self.b_counts), ("robust", self.b_robust)]
        return {f"{self.task}-{name}": f() for name, f in parts}

    # --- data and groups ---------------------------------------------------
    def b_data(self):
        rows = [{"window": w, "TR (s)": fmt(x["tr_sec"], 2), "TRs per run": (x["n_frames"] - 1) * x["lag_tr"] + x["window_tr"],
                 "window (TR)": x["window_tr"], "window (s)": fmt(x["window_sec"], 2), "step (TR)": x["lag_tr"],
                 "dFC frames": x["n_frames"], "speed step (TR)": x["speed_vstep_tr"]} for w, x in self.win.items()]
        s = self.s
        bounds = sorted(AGE_GROUPS.values())
        bands = ([(int(s.age.min()), bounds[0][0] - 1)] + [(a[1] + 1, b[0] - 1) for a, b in zip(bounds, bounds[1:])]
                 + [(bounds[-1][1] + 1, int(s.age.max()))])
        outside = []
        for lo, hi in bands:
            x = s[(s.age >= lo) & (s.age <= hi)]
            if len(x):
                a0, a1 = int(x.age.min()), int(x.age.max())
                outside.append(f"{a0}–{a1} y: {len(x)}" if a1 > a0 else f"{a0} y: {len(x)}")
        cc = [i for i, n in enumerate(self.names) if n.endswith("corpuscallosum")]
        keep = ~np.isin(self.links, cc).any(axis=1)
        L = len(self.links)
        n_grouped = int((s.group != "").sum())
        return "\n".join([
            md(pd.DataFrame(rows)), "",
            f"Subjects: {len(s)}, ages {int(s.age.min())}–{int(s.age.max())} y; {n_grouped} in the age groups, "
            f"{len(s) - n_grouped} outside them ({'; '.join(outside)}).", "",
            f"Regions: {N_REGIONS}; links: {L}; links without the corpus-callosum parcels (atlas labels "
            f"{', '.join(str(int(self.mods['region_atlas_labels'][i])) for i in cc)}): {int(keep.sum())}.", "",
            f"Temporary memory-mapped MC array of the {n_grouped} grouped subjects: "
            f"{fmt(n_grouped * L * (L - 1) / 2 * 4 / 1e9, 1)} GB (float32)."])

    def b_groups(self):
        rows = []
        for g in GROUPS:
            x = self.s[self.s.group == g]
            male = x.gender == "MALE"
            rows.append({"group": g, "ages (y)": f"{AGE_GROUPS[g][0]}–{AGE_GROUPS[g][1]}", "n": len(x),
                         "male": int(male.sum()), "male %": fmt(100 * male.mean(), 0),
                         "mean age (y)": fmt(x.age.mean(), 1), "median FD (mm)": fmt(x.fd.median(), 3),
                         "mean FD (mm)": fmt(x.fd.mean(), 3)})
        r = np.corrcoef(self.s.age, self.s.fd)[0, 1]
        return (md(pd.DataFrame(rows)) + f"\n\nPearson correlation of age and mean FD over all {len(self.s)} "
                f"subjects: r = {fmt(r)}.")

    # --- partitions -----------------------------------------------------------
    def b_gamma(self):
        g = self.gam
        one, first, last = g[np.isclose(g.gamma, 1.0)].iloc[0], g.iloc[0], g.iloc[-1]
        hi = g[g.gamma >= 0.5 - 1e-9]
        runs = int(self.scan.groupby("gamma").size().iloc[0])
        tab = pd.DataFrame({"γ": g.gamma.map(lambda v: f"{v:g}"), "modal modules": g.K_mode,
                            "runs with the modal number %": (100 * g.frac_mode).map(lambda v: fmt(v, 0)),
                            "mean modules": g.K_mean.map(fmt), "mean Q": g.Q_mean.map(lambda v: fmt(v, 4)),
                            "ARI between runs": g.ari_between_runs.map(fmt)})
        return (f"{runs} Louvain runs per γ on the pooled MC. Modal number of modules: {int(first.K_mode)} at "
                f"γ = {first.gamma:g}, {int(one.K_mode)} at γ = 1, {int(last.K_mode)} at γ = {last.gamma:g}. "
                f"Share of runs giving the modal number: {fmt(100 * g.frac_mode.min(), 0)}–"
                f"{fmt(100 * g.frac_mode.max(), 0)} % (median over γ {fmt(100 * g.frac_mode.median(), 0)} %). "
                f"ARI between single runs: {fmt(hi.ari_between_runs.min())}–{fmt(hi.ari_between_runs.max())} "
                f"for γ ≥ 0.5, {fmt(first.ari_between_runs)} at γ = {first.gamma:g}, {fmt(one.ari_between_runs)} "
                f"at γ = 1.\n\n<details><summary>All γ values</summary>\n\n{md(tab)}\n\n</details>")

    def b_modules(self):
        lab, rows = self.labels["pooled"], []
        for k in range(self.K_ref):
            sel = self.links[lab == k]
            pairs = pd.Series([" – ".join(sorted([self.lobe[self.short[a]], self.lobe[self.short[b]]]))
                               for a, b in sel]).value_counts()
            same = np.mean([self.short[a][0] == self.short[b][0] for a, b in sel])
            rows.append({"module": f"M{k + 1}", "links": len(sel), "meta-hubs": self.hubs("pooled", k),
                         "lobes its links connect (3 most common pairs)":
                             "; ".join(f"{p} {fmt(100 * n / len(sel), 0)} %" for p, n in pairs.head(3).items()),
                         "links within a hemisphere %": fmt(100 * same, 0)})
        return md(pd.DataFrame(rows)) + f"\n\nQ of the pooled consensus partition: {fmt(float(self.mods['pooled/Q']), 4)}."

    def b_partitions(self):
        rep = self.sim[self.sim.kind == "reproducibility"].set_index("a")
        rows = []
        for g in ["pooled"] + GROUPS:
            lab = self.labels[g]
            sizes = np.bincount(lab)
            sizes = np.sort(sizes[sizes > 0])[::-1]
            row = {"partition": g, "modules": len(sizes), f"modules ≥ {FRAGMENT} links": nmod(lab),
                   "module sizes (links)": ", ".join(map(str, sizes)), "Q": fmt(float(self.mods[f"{g}/Q"]), 4),
                   "ARI with the repeat": fmt(rep.loc[g, "ari"], 3),
                   f"repeat: modules ≥ {FRAGMENT} links": nmod(self.repeat[g])}
            if g in GROUPS:
                fast = [p.astype(int) for p in self.null[f"observed_partitions/{g}"]]
                k = [nmod(p) for p in fast]
                ari = [mm.partition_similarity(p, lab)["ari"] for p in fast]
                row[f"fast partitions: modules ≥ {FRAGMENT} links"] = f"{min(k)}–{max(k)}"
                row["fast vs main partition: ARI mean (range)"] = f"{fmt(np.mean(ari))} ({fmt(min(ari))}–{fmt(max(ari))})"
            else:
                row[f"fast partitions: modules ≥ {FRAGMENT} links"] = "–"
                row["fast vs main partition: ARI mean (range)"] = "–"
            rows.append(row)
        between = self.sim[self.sim.kind == "between"]
        tab = pd.DataFrame({"a": between.a, "b": between.b, "ARI": between.ari.map(lambda v: fmt(v, 3)),
                            "NMI": between.nmi.map(lambda v: fmt(v, 3))})
        n_fast = len(self.null[f"observed_partitions/{GROUPS[0]}"])
        return (md(pd.DataFrame(rows)) + f"\n\nFast partitions: the {n_fast} partitions per group made with the "
                f"reduced procedure of the permutation test.\n\nSimilarity of the consensus partitions:\n\n" + md(tab))

    def b_crosstab(self):
        ref, out = self.labels["pooled"], []
        for g in GROUPS:
            ct = pd.crosstab(pd.Series(self.labels[g], name="g"), pd.Series(ref, name="p"))
            n = ct.sum(1).values
            df = pd.DataFrame({f"{g} module": [f"M{i + 1}" for i in ct.index], "links": n,
                               "meta-hubs": [self.hubs(g, i, 3) if c >= FRAGMENT else "– (fragment)"
                                             for i, c in zip(ct.index, n)]})
            for j in ct.columns:
                df[f"from M{j + 1}"] = ct[j].values
            out += [f"**{g}**: links of each {g} module (rows) by the pooled module they belong to (columns)", "",
                    md(df), ""]
        return "\n".join(out).rstrip()

    def b_permutation(self):
        rows = []
        for ga, gb in PAIRS:
            key = f"{ga}_vs_{gb}"
            c = self.sim[(self.sim.a == ga) & (self.sim.b == gb)].iloc[0]
            row = {"pair": f"{ga}–{gb}"}
            for stat in ("ari", "nmi"):
                r = self.perm[(self.perm.pair == key) & (self.perm.stat == stat)].iloc[0]
                S = stat.upper()
                row.update({f"{S} consensus": fmt(c[stat], 3), f"{S} observed (fast)": fmt(r.observed, 3),
                            f"{S} null mean [95 %]": f"{fmt(r.null_mean, 3)} [{fmt(r['null_2.5'], 3)}, "
                                                     f"{fmt(r['null_97.5'], 3)}]",
                            f"{S} p": fp(r.p)})
            rows.append(row)
        n = int(self.null["attrs"]["perm"])
        mod = self.perm[self.perm.module != "all"]
        low = mod[mod.p < 0.05]
        text = [md(pd.DataFrame(rows)), "",
                f"{n} permutations per pair; the smallest possible p is 1/({n} + 1) = {fmt(1 / (n + 1), 4)}. "
                f"Smallest FDR q of any single module: {fp(mod.q_fdr.min())}."]
        if len(low):
            tab = pd.DataFrame({"pair": low.pair.str.replace("_vs_", "–"), "statistic": low.stat, "module": low.module,
                                "observed": low.observed.map(fmt),
                                "null 95 %": [f"[{fmt(a)}, {fmt(b)}]" for a, b in zip(low["null_2.5"], low["null_97.5"])],
                                "p": low.p.map(fp), "q (FDR over modules)": low.q_fdr.map(fp)})
            text += ["", "Module-level statistics with p < 0.05 before correction:", "", md(tab)]
        else:
            text += ["", "No module-level statistic has p < 0.05 before correction."]
        return "\n".join(text)

    # --- every subject on the pooled modules ----------------------------------
    def b_module_compare(self):
        rows = []
        for k in range(self.K_ref):
            def pv(stat):
                r = self.perm[(self.perm.pair == "young_vs_old") & (self.perm.stat == stat) &
                              (self.perm.module == f"M{k + 1}")].iloc[0]
                return f"{fmt(r.observed)} [{fmt(r['null_2.5'])}, {fmt(r['null_97.5'])}]"
            rows.append({"module": f"M{k + 1}", "meta-hubs (pooled)": self.hubs("pooled", k),
                         "links pooled / young / middle / old":
                             " / ".join(str(int((self.labels[x] == k).sum())) for x in ["pooled"] + GROUPS),
                         "Dice young–old [null 95 %]": pv("dice"),
                         "meta-hub r young–old [null 95 %]": pv("hub_corr")})
        return md(pd.DataFrame(rows))

    def b_module_subjects(self):
        rows = []
        for k in range(self.K_ref):
            w = self.stats[(self.stats.family == "within_module_mc") & (self.stats.module == f"M{k + 1}")].iloc[0]
            v = self.stats[(self.stats.family == "modular_speed") & (self.stats.module == f"M{k + 1}")].iloc[0]
            sdw, sdv = self.sm[f"within_M{k + 1}"].std(), self.sm[f"speed_M{k + 1}"].std()
            rows.append({"module": f"M{k + 1}",
                         "within-module MC: std. β per decade": fmt(w.beta_age_per_decade / sdw, sign=True),
                         "t": fmt(w.t, 1, sign=True), "q": fp(w.q_ols), "Spearman ρ": fmt(w.rho_age, sign=True),
                         "median young / middle / old": " / ".join(fmt(w[f"median_{g}"], 4) for g in GROUPS),
                         "modular speed: std. β per decade": fmt(v.beta_age_per_decade / sdv, sign=True),
                         "speed t": fmt(v.t, 1, sign=True), "speed q": fp(v.q_ols),
                         "speed ρ": fmt(v.rho_age, sign=True)})
        return md(pd.DataFrame(rows))

    def b_global(self):
        col = {"Q (pooled modules)": "Q", "global dFC speed": "global_speed",
               "mean within-module MC": "within_mean", "mean between-module MC": "between_mean"}
        rows = []
        for r in self.stats[self.stats.family == "global"].itertuples():
            med = self.sm[col[r.measure]].median()
            rows.append({"measure": r.measure, "β per decade (age + sex + FD)": sig(r.beta_age_per_decade),
                         "β per decade, % of the median": fmt(100 * r.beta_age_per_decade / med, 1, sign=True),
                         "p": fp(r.p_ols), "q": fp(r.q_ols), "Spearman ρ": fmt(r.rho_age, sign=True),
                         "p (ρ)": fp(r.p_rho),
                         "median young / middle / old": " / ".join(f"{getattr(r, f'median_{g}'):.4g}" for g in GROUPS),
                         "Kruskal–Wallis p": fp(r.p_kw), "FD β per SD (p)": f"{sig(r.beta_fd_per_sd)} ({fp(r.p_fd)})"})
        return md(pd.DataFrame(rows))

    def b_nonlinear(self):
        rows = []
        for r in self.nonlin.itertuples():
            row = {"measure": r.measure,
                   "age p, raw": fp(r.p_age_unadjusted), "age p, sex + FD": fp(r.p_age_adjusted),
                   "nonlinearity p, raw": fp(r.p_nonlinear_unadjusted),
                   "nonlinearity p, sex + FD": fp(r.p_nonlinear_adjusted),
                   "AIC spline − linear, sex + FD": fmt(r.aic_spline_adjusted - r.aic_linear_adjusted, 1, sign=True)}
            for kind, lab in (("unadjusted", "raw"), ("adjusted", "sex + FD")):
                c = self.curves[(self.curves.measure == r.measure) & (self.curves.kind == kind)]
                top, bot = c.loc[c.fit.idxmax()], c.loc[c.fit.idxmin()]
                row[f"curve, {lab}: at {int(c.age.iloc[0])} / {int(c.age.iloc[-1])} y"] = \
                    f"{c.fit.iloc[0]:.4g} / {c.fit.iloc[-1]:.4g}"
                row[f"curve, {lab}: max (age) / min (age)"] = \
                    f"{top.fit:.4g} ({int(top.age)}) / {bot.fit:.4g} ({int(bot.age)})"
            rows.append(row)
        return (f"Natural cubic spline of age (df {SPLINE_DF}), OLS; 'raw' without covariates, 'sex + FD' with "
                f"them (curve at the mean FD, averaged over the sexes). Age p: spline vs no age; nonlinearity p: "
                f"spline vs a straight line.\n\n" + md(pd.DataFrame(rows)))

    def b_counts(self):
        names = {"global": "whole-brain measures", "within_module_mc": "within-module MC",
                 "between_module_mc": "between-module MC (module pairs)", "modular_speed": "modular dFC speed",
                 "meta_strength": "meta-strength (region × module)", "meta_strength_total": "total meta-strength (region)"}
        rows = []
        for fam in names:
            d = self.stats[(self.stats.family == fam) & self.stats.q_ols.notna()]
            sg = d[d.q_ols < 0.05]
            rows.append({"family": names[fam], "tests": len(d), "FDR q < 0.05": len(sg),
                         "of these, lower with age": int((sg.t < 0).sum()),
                         "of these, higher with age": int((sg.t > 0).sum())})
        tot = self.stats[self.stats.family == "meta_strength_total"]
        ms = self.stats[(self.stats.family == "meta_strength") & (self.stats.q_ols < 0.05)].copy()
        ms["region"] = ms.region.map(self.to_short)

        def tab(d):
            return md(pd.DataFrame({"region": d.region, "module": d.module, "t": d.t.map(lambda v: fmt(v, 1, sign=True)),
                                    "q": d.q_ols.map(fp)}))
        out = [md(pd.DataFrame(rows)), "",
               f"Total meta-strength: t of age from {fmt(tot.t.min(), 1, sign=True)} to {fmt(tot.t.max(), 1, sign=True)} "
               f"over the {len(tot)} regions.", "",
               "Largest decreases of meta-strength (FDR q < 0.05):", "", tab(ms[ms.t < 0].nsmallest(10, "t"))]
        if (ms.t > 0).any():
            out += ["", "Increases of meta-strength (FDR q < 0.05):", "", tab(ms[ms.t > 0].sort_values("t", ascending=False))]
        return "\n".join(out)

    def b_robust(self):
        between = self.sim[self.sim.kind == "between"]

        def bari(a, b):
            return fmt(between[(between.a == a) & (between.b == b)].ari.iloc[0])
        rows = [{"configuration": "main analysis (W20s, γ = 1)",
                 "modules pooled / young / middle / old": " / ".join(str(len(np.unique(self.labels[g])))
                                                                    for g in ["pooled"] + GROUPS),
                 "ARI to the main partition, young / middle / old": "–",
                 **{f"ARI {a}–{b}": bari(a, b) for a, b in PAIRS}}]
        for cfg, part in self.rob.groupby("config", sort=False):
            to_main = {r.a: r for r in part.itertuples() if "main analysis" in r.b}
            pair = {(r.a, r.b): r.ari for r in part.itertuples() if "main analysis" not in r.b}
            rows.append({"configuration": cfg,
                         "modules pooled / young / middle / old": " / ".join(str(int(to_main[g].K_a))
                                                                            for g in ["pooled"] + GROUPS),
                         "ARI to the main partition, young / middle / old": " / ".join(fmt(to_main[g].ari)
                                                                                      for g in GROUPS),
                         **{f"ARI {a}–{b}": fmt(pair[(a, b)]) for a, b in PAIRS}})
        return md(pd.DataFrame(rows)) + "\n\nModule counts include fragments (modules of fewer than " \
                                        f"{FRAGMENT} links)."


# ---------------------------------------------------------------------------
# Blocks shared by the tasks
# ---------------------------------------------------------------------------
def b_compare(R):
    r, m = R["rest"], R["movie"]
    fd = r.s[["subject_id", "fd"]].merge(m.s[["subject_id", "fd"]], on="subject_id", suffixes=("_rest", "_movie"))
    rows = []
    for g in ["pooled"] + GROUPS:
        s = mm.partition_similarity(r.labels[g], m.labels[g])
        rows.append({"partition": g, "ARI rest–movie": fmt(s["ari"], 3), "NMI rest–movie": fmt(s["nmi"], 3)})
    ct = pd.crosstab(pd.Series(m.labels["pooled"], name="movie"), pd.Series(r.labels["pooled"], name="rest"))

    def within(rep, k):
        w = rep.stats[(rep.stats.family == "within_module_mc") & (rep.stats.module == f"M{k + 1}")].iloc[0]
        return fmt(w.t, 1, sign=True), fp(w.q_ols)
    match = []
    for k in ct.index:
        j = int(ct.loc[k].idxmax())
        shared = int(ct.loc[k, j])
        tm, qm = within(m, k)
        tr, qr = within(r, j)
        match.append({"movie module": f"M{k + 1}", "movie meta-hubs": m.hubs("pooled", k, 3),
                      "rest module sharing most links": f"M{j + 1}", "rest meta-hubs": r.hubs("pooled", j, 3),
                      "shared links": shared, "Dice": fmt(2 * shared / (ct.loc[k].sum() + ct[j].sum())),
                      "within-module MC age t (q), movie": f"{tm} ({qm})",
                      "within-module MC age t (q), rest": f"{tr} ({qr})"})
    unmatched = [f"M{j + 1}" for j in ct.columns if j not in {int(ct.loc[k].idxmax()) for k in ct.index}]
    return (f"Pearson correlation of a subject's mean FD at rest and during the movie: "
            f"r = {fmt(np.corrcoef(fd.fd_rest, fd.fd_movie)[0, 1])} ({len(fd)} subjects).\n\n"
            + md(pd.DataFrame(rows)) + "\n\n" + md(pd.DataFrame(match)) +
            f"\n\nRest modules that share the most links with no movie module: {', '.join(unmatched) or 'none'}.")


def log_lines(path):
    rows = []
    with open(path, encoding="utf-8", errors="replace") as f:
        for line in f:
            m = re.match(r"(\d\d:\d\d:\d\d) (.*)", line.rstrip())
            if m:
                rows.append((pd.Timedelta(m.group(1)), m.group(2)))
    return rows


def b_runtime(out):
    lines = log_lines(os.path.join(out, "run_log.txt"))
    with open(os.path.join(out, "run_parameters.json")) as f:
        runs = json.load(f)

    def procs(t, key):
        started = [r for r in runs if pd.Timedelta(r["started"][-8:]) <= t]
        return started[-1][key] if started else "–"
    rows = []
    for task in TASKS:
        def last(pattern):
            hits = [(i, t, m) for i, (t, s) in enumerate(lines) for m in [re.search(pattern, s)] if m]
            return hits[-1] if hits else None
        means, gamma = last(rf"\[means\] {task}: MC of (\d+) subjects read in (\d+) s"), last(rf"\[gamma\] {task}:")
        mods, null = last(rf"\[modules\] {task} old:"), last(rf"\[null\] {task}: done in (\d+) s")
        subj = last(rf"\[subjects\] {task}: \d+/\d+ \((\d+) s\)")
        rob_idx = [i for i, (t, s) in enumerate(lines) if re.search(rf"\[robust\] {task} ", s)]
        first = rob_idx[-1]
        while first - 1 in rob_idx:
            first -= 1
        dur = [("group means", int(means[2].group(2)), 1),
               ("γ scan", (gamma[1] - means[1]).total_seconds(), procs(gamma[1], "jobs")),
               ("modules (pooled + 3 groups, with repeats)", (mods[1] - gamma[1]).total_seconds(), procs(mods[1], "jobs")),
               ("permutation test", int(null[2].group(1)), procs(null[1], "null_jobs")),
               ("per-subject measures", int(subj[2].group(1)), 1),
               ("robustness checks", (lines[rob_idx[-1]][0] - lines[first - 1][0]).total_seconds(),
                procs(lines[first][0], "jobs"))]
        rows += [{"task": task, "step": n, "minutes": fmt(s / 60, 1), "processes": p} for n, s, p in dur]
    total = sum(float(x["minutes"].replace(MINUS, "-")) for x in rows)
    return md(pd.DataFrame(rows)) + f"\n\nTotal: {fmt(total / 60, 1)} h (from the time stamps of `run_log.txt`)."


# ---------------------------------------------------------------------------
# README
# ---------------------------------------------------------------------------
BLOCK = re.compile(r"(<!-- block:([\w-]+) -->)(.*?)(<!-- /block -->)", re.S)
NUM = re.compile(r"(?<![\w.])(\d+(?:\.\d+)?(?:e[-+]?\d+)?)(?![A-Za-z\d])")
REFS = re.compile(r"\b(?:[Ff]igures?|[Ss]ections?|[Tt]ables?)\s+\d+(?:\.\d+)*[a-z]?"
                  r"(?:\s*(?:–|-|,|and)\s*\d+(?:\.\d+)*[a-z]?)*")


def fill_readme(path, blocks):
    with open(path, encoding="utf-8") as f:
        text = f.read()
    used = [m.group(2) for m in BLOCK.finditer(text)]
    missing = sorted(set(used) - set(blocks))
    if missing:
        raise KeyError(f"README asks for unknown blocks: {missing}")
    text = BLOCK.sub(lambda m: f"{m.group(1)}\n{blocks[m.group(2)]}\n{m.group(4)}", text)
    with open(path, "w", encoding="utf-8") as f:
        f.write(text)
    print(f"README: {len(used)} blocks filled; not used: {sorted(set(blocks) - set(used)) or 'none'}")


def numbers(text):
    return [float(x) for x in NUM.findall(text.replace(MINUS, "-"))]


def sources(out, data, blocks):
    """Values a README number may come from, with where they come from."""
    src = [(v, "block") for b in blocks.values() for v in numbers(b)]
    with open(os.path.join(out, "run_parameters.json")) as f:
        for run in json.load(f):
            for k, v in run.items():
                for x in (v if isinstance(v, list) else [v]):
                    if isinstance(x, (int, float)) and not isinstance(x, bool):
                        src.append((float(x), f"run parameter {k}"))
    import test_mc_modules
    const = {"age group bound": [b for lohi in AGE_GROUPS.values() for b in lohi], "FRAGMENT": [FRAGMENT],
             "SPLINE_DF": [SPLINE_DF], "regions": [N_REGIONS], "links": [dw.n_links(N_REGIONS)],
             "groups": [len(GROUPS)], "pairs": [len(PAIRS)], "categorical colours": [len(CAT)],
             "consensus tau": [inspect.signature(mm.consensus_partition).parameters["tau"].default],
             "unit tests": [len([k for k in dir(test_mc_modules) if k.startswith("test_")])]}
    with open(os.path.join(data, "meta.json")) as f:
        const["atlas labels"] = list(range(1, int(json.load(f)["n_regions_input"]) + 1))
    for t in TASKS:
        for w in WINDOWS:
            const[f"{t} {w}"] = [float(v) for v in window_attrs(data, t, w).values()]
    for k, vs in const.items():
        src += [(float(v), k) for v in vs]
    src += [(v, f"cited: {why}") for v, why in CITED.items()]
    return src


def check_readme(path, out, data, blocks):
    with open(path, encoding="utf-8") as f:
        text = f.read()
    text = BLOCK.sub(lambda m: "\n" * m.group(0).count("\n"), text)     # keep line numbers
    years = {float(y) for y in re.findall(r"\((\d{4})\)", text.split("References")[-1])}
    src = np.array([v for v, _ in sources(out, data, blocks)] + sorted(years))
    bad, fence = [], False
    for no, line in enumerate(text.split("\n"), 1):
        if line.lstrip().startswith("```"):
            fence = not fence
            continue
        if re.match(r"^#+ .*References", line):
            break
        if fence or line.lstrip().startswith(("#", "![")):
            continue
        clean = re.sub(r"`[^`]*`|<!--.*?-->|\]\([^)]*\)|<https?://[^>]*>", " ", line)
        clean = re.sub(r"^\s*\d+\.\s", " ", REFS.sub(" ", clean))
        for tok in NUM.findall(clean.replace(MINUS, "-")):
            x = float(tok)
            d = len(tok.split(".")[1]) if "." in tok and "e" not in tok else 0
            tol = 0.5 * 10 ** -d + 1e-9 if "e" not in tok else 0.05 * abs(x)
            pct = re.search(re.escape(tok) + r"\s*%", clean) is not None
            ok = np.any(np.abs(np.abs(src) - x) <= tol) or (pct and np.any(np.abs(100 * np.abs(src) - x) <= tol))
            if not ok:
                bad.append((no, tok, line.strip()[:110]))
    return bad


def main(argv=None):
    p = argparse.ArgumentParser(description=__doc__, formatter_class=argparse.RawDescriptionHelpFormatter)
    p.add_argument("--out", default=DEFAULT_OUT)
    p.add_argument("--data", default=DEFAULT_DATA)
    p.add_argument("--readme", action="store_true", help="fill the blocks of <out>/README.md")
    p.add_argument("--check", action="store_true", help="check the README's numbers against the outputs")
    a = p.parse_args(argv)
    R = {t: Report(a.out, a.data, t) for t in TASKS}
    blocks = {}
    for t, rep in R.items():
        b = rep.blocks()
        with open(rep.pre + "summary.md", "w", encoding="utf-8") as f:
            f.write(f"# {t}: numbers of the module analysis (make_module_report.py)\n\n" +
                    "\n\n".join(f"## {k}\n\n{v}" for k, v in b.items()) + "\n")
        print("wrote", rep.pre + "summary.md")
        blocks.update(b)
    with open(os.path.join(a.out, "verify_log.txt"), encoding="utf-8") as f:
        verify = "```text\n" + f.read().strip() + "\n```"
    shared = {"compare-tasks": b_compare(R), "runtime": b_runtime(a.out), "verify": verify}
    with open(os.path.join(a.out, "rest_vs_movie.md"), "w", encoding="utf-8") as f:
        f.write("# Rest vs movie and run time (make_module_report.py)\n\n" +
                "\n\n".join(f"## {k}\n\n{v}" for k, v in shared.items()) + "\n")
    blocks.update(shared)
    readme = os.path.join(a.out, "README.md")
    if a.readme:
        fill_readme(readme, blocks)
    if a.check:
        bad = check_readme(readme, a.out, a.data, blocks)
        for no, tok, line in bad:
            print(f"README line {no}: {tok} matches no output value: {line}")
        print(f"[check] {len(bad)} README numbers without a source" if bad else
              "[check] every README number matches an output value, a parameter or a cited value")
        return 1 if bad else 0
    return 0


if __name__ == "__main__":
    sys.exit(main())
