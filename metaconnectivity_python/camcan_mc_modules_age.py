#!/usr/bin/env python
"""
camcan_mc_modules_age.py - how dFC modules (communities of the meta-
connectivity, MC) change with age in Cam-CAN, following Lombardo, ...,
Battaglia (2020, NeuroImage 222:117155), sections 2.7, 2.9 and 2.10.

Age groups (years, inclusive): young 18-34, middle 44-60, old 66-86.
Tasks are analysed separately (default rest and movie). Main window W20s
(the paper uses short windows for MC); other windows are robustness checks.
Input: the MC files written by camcan_fc_dfc_mc.py (default F:\\connectivity_dsk).

Steps (per task; --steps runs a subset, later steps reload earlier outputs)
------------------------------------------------------------------------
means     group-mean MC (r) of each age group; "pooled" = mean of the three
          group means (age-balanced reference).
gamma     Louvain resolution scan on the pooled MC.
modules   pooled and each group: --runs Louvain runs (negative_sym, --gamma)
          -> consensus partition (tau 0.5, --reps runs per iteration); a
          second, independent consensus gives the reproducibility. Pooled
          modules are numbered by size (M1 = largest); group modules take
          the number of the pooled module they share most links with.
null      permutation test: the subjects of two groups are shuffled into two
          groups of the same sizes, partitions recomputed (--fast-runs runs +
          consensus); compared with --obs-repeats partitions of the real groups
          made the same way. Statistics: ARI, NMI, Dice of each module,
          correlation of the meta-strength profile of each module.
subjects  every subject (all ages) measured on the pooled modules:
          mean MC within and between modules, modularity Q, modular dFC speed
          (median 1 - corr between non-overlapping windows, module links only),
          meta-strength of each region in each module.
stats     age effects: OLS y ~ age + sex + mean FD (HC3 errors; all subjects),
          Spearman with age, Kruskal-Wallis and Mann-Whitney between groups,
          Benjamini-Hochberg FDR within each family of tests. Whole-brain
          measures also get a nonlinear age curve: natural cubic spline of age
          (df 4), with and without sex + FD, F tests of age and of
          nonlinearity.
robust    partitions and group similarity for other windows, other gammas
          and without the two corpus-callosum parcels.

Outputs (--out/<task>/, prefix <task>_<window>_)
--------------------------------------------------
subjects.csv           subject_id, age, gender, group, fd, file, index_in_file
group_mc.h5            young, middle, old, pooled: packed mean MC (float32)
gamma_scan.csv         gamma, run, n_modules, Q   (+ gamma_summary.csv)
modules.h5             per partition: labels (L,), labels_repeat, run_q,
                       meta_strength (68, K), block_means (K, K), reach (K, 68)
similarity.csv         ARI / NMI between partitions, reproducibility
null.h5, permutation.csv   permutation test
subject_metrics.h5     per subject: block_means, q, meta_strength, modular_speed
subject_metrics.csv    scalar per-subject measures
age_stats.csv          every test
age_nonlinear.csv      spline age tests of the whole-brain measures
age_curves.csv         fitted spline age curves with 95 % CI (age grid)
robustness.csv         robustness checks

python camcan_mc_modules_age.py                          # everything
python camcan_mc_modules_age.py --tasks rest --steps subjects stats
"""

from __future__ import annotations

import argparse
import json
import os
import shutil
import sys
import tempfile
import time
from concurrent.futures import ProcessPoolExecutor, wait, FIRST_COMPLETED

import h5py
import numpy as np
import pandas as pd
from scipy import stats as st

sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
import dfcwalk as dw                                         # noqa: E402
import mc_modules as mm                                      # noqa: E402

DEFAULT_DATA = r"F:\connectivity_dsk"
DEFAULT_OUT = os.path.join(DEFAULT_DATA, "modules_age")
FD_CSV = r"C:\Datasets\Main\TS_p25ai0202\time_series_1\motion_qc\mean_fd_all_subs.csv"
AGE_GROUPS = {"young": (18, 34), "middle": (44, 60), "old": (66, 86)}   # inclusive, years
GROUPS = list(AGE_GROUPS)
PAIRS = [("young", "middle"), ("middle", "old"), ("young", "old")]
N_REGIONS = 68
FRAGMENT = 10              # modules with fewer links are not matched to pooled modules
SPLINE_DF = 4              # natural cubic spline of age for the nonlinear age curves
STEPS = ["means", "gamma", "modules", "null", "subjects", "stats", "robust"]


def log(msg):
    print(time.strftime("%H:%M:%S"), msg, flush=True)


# ---------------------------------------------------------------------------
# Subjects and data
# ---------------------------------------------------------------------------
def subject_table(data_dir, task):
    """Manifest rows of one task + age group + mean framewise displacement."""
    man = pd.read_csv(os.path.join(data_dir, "manifest.csv"))
    s = man[man.task == task].reset_index(drop=True)
    s["group"] = ""
    for g, (lo, hi) in AGE_GROUPS.items():
        s.loc[(s.age >= lo) & (s.age <= hi), "group"] = g
    fd = pd.read_csv(FD_CSV)
    fd["subject_id"] = fd.subject.str.replace("sub-", "", regex=False)
    s = s.merge(fd[["subject_id", task]].rename(columns={task: "fd"}), on="subject_id", how="left")
    if s.fd.isna().any():
        raise ValueError(f"No mean FD for {s.fd.isna().sum()} {task} subjects.")
    return s


def load_packed_mc(data_dir, rows, window, cache_dir=None):
    """(S, L(L-1)/2) float32 packed MC of the given manifest rows, in order.
    With cache_dir the array is a memory-mapped .npy file there, so that RAM
    stays free for the worker processes (3.6 GB for 346 subjects)."""
    shape = (len(rows), dw.n_links(dw.n_links(N_REGIONS)))
    if cache_dir:
        out = np.lib.format.open_memmap(os.path.join(cache_dir, f"mc_{window}.npy"), mode="w+",
                                        dtype=np.float32, shape=shape)
    else:
        out = np.empty(shape, dtype=np.float32)
    pos = {k: n for n, k in enumerate(rows.index)}
    for path, part in rows.groupby("file", sort=False):
        with h5py.File(os.path.join(data_dir, path), "r") as f:
            d = f[f"{window}/mc"]
            for k, r in part.iterrows():
                out[pos[k]] = d[int(r.index_in_file)]
    return out


def region_info(data_dir, task):
    """Atlas labels, MNI centroids, names and short names of the 68 regions."""
    man = pd.read_csv(os.path.join(data_dir, "manifest.csv"))
    with h5py.File(os.path.join(data_dir, man[man.task == task].file.iloc[0]), "r") as f:
        labels = f["region_atlas_labels"][:]
        xyz = f["region_centroids_mni"][:]
    return labels, xyz, mm.region_names(labels), mm.region_names(labels, short=True)


def window_attrs(data_dir, task, window):
    man = pd.read_csv(os.path.join(data_dir, "manifest.csv"))
    with h5py.File(os.path.join(data_dir, man[man.task == task].file.iloc[0]), "r") as f:
        return {k: (v.item() if hasattr(v, "item") else v) for k, v in f[window].attrs.items()}


def group_means(X, index_lists):
    """Means of several subject subsets of X in one pass: (n_sets, P) float64."""
    w = np.zeros((len(index_lists), len(X)), dtype=np.float32)
    for k, idx in enumerate(index_lists):
        w[k, idx] = 1.0 / len(idx)
    return (w @ X).astype(np.float64)


def release(X):
    """Close a memory-mapped array so its file can be deleted (Windows)."""
    mm_ = getattr(X, "_mmap", None)
    if mm_ is not None:
        mm_.close()


def unpack(packed):
    return dw.vec2matrix(np.asarray(packed, dtype=np.float64), diag=1.0)


def prefix(a, task, window=None):
    d = os.path.join(a.out, task)
    os.makedirs(d, exist_ok=True)
    return os.path.join(d, f"{task}_{window or a.window}_")


def save_h5(path, data, attrs=None):
    tmp = path + ".partial"
    with h5py.File(tmp, "w") as f:
        for k, v in data.items():
            if isinstance(v, (list, tuple)) and v and isinstance(v[0], str):
                f.create_dataset(k, data=np.array(v, dtype=h5py.string_dtype()))
            else:
                f.create_dataset(k, data=np.asarray(v))
        for k, v in (attrs or {}).items():
            f.attrs[k] = v
    os.replace(tmp, path)


def load_h5(path):
    out = {}
    with h5py.File(path, "r") as f:
        def visit(name, obj):
            if isinstance(obj, h5py.Dataset):
                out[name] = obj.asstr()[:] if obj.dtype.kind == "O" else obj[()]
        f.visititems(visit)
        out["attrs"] = dict(f.attrs)
    return out


# ---------------------------------------------------------------------------
# Steps
# ---------------------------------------------------------------------------
def step_means(a, task, s, cache_dir):
    grouped = s[s.group != ""]
    t = time.time()
    X = load_packed_mc(a.data, grouped, a.window, cache_dir)
    log(f"[means] {task}: MC of {len(X)} subjects read in {time.time() - t:.0f} s")
    gpos = {g: np.flatnonzero(grouped.group.values == g) for g in GROUPS}
    means = dict(zip(GROUPS, group_means(X, [gpos[g] for g in GROUPS])))
    means["pooled"] = np.mean([means[g] for g in GROUPS], axis=0)
    save_h5(prefix(a, task) + "group_mc.h5", {k: v.astype(np.float32) for k, v in means.items()},
            {"task": task, "window": a.window, **{f"n_{g}": len(gpos[g]) for g in GROUPS},
             "pooled": "mean of the three group means"})
    return X, gpos, means


def load_means(a, task, window=None):
    d = load_h5(prefix(a, task, window) + "group_mc.h5")
    return {k: d[k].astype(np.float64) for k in ["pooled"] + GROUPS}


def step_gamma(a, task, runner, pooled):
    mc = unpack(pooled)
    rows, summ = [], []
    for k, g in enumerate(a.gamma_grid):
        parts, q = runner.run(mm.modularity_matrix(mc, g), a.gamma_runs, seed=a.seed + 10_000 + k)
        K = parts.max(1) + 1
        rows += [{"gamma": g, "run": r, "n_modules": int(K[r]), "Q": q[r]} for r in range(len(q))]
        vals, cnt = np.unique(K, return_counts=True)
        summ.append({"gamma": g, "K_mode": int(vals[cnt.argmax()]), "frac_mode": cnt.max() / len(K),
                     "K_mean": K.mean(), "Q_mean": q.mean(), "ari_between_runs": mm.pairwise_ari(parts)})
    pd.DataFrame(rows).to_csv(prefix(a, task) + "gamma_scan.csv", index=False)
    pd.DataFrame(summ).to_csv(prefix(a, task) + "gamma_summary.csv", index=False)
    log(f"[gamma] {task}: " + ", ".join(f"{r['gamma']:.2f}->{r['K_mode']}" for r in summ))


def describe(mc, labels, K, gamma, inc):
    ms, ms_tot = mm.meta_strength(mc, labels, K, N_REGIONS, inc)
    return {"meta_strength": ms, "meta_strength_total": ms_tot,
            "block_means": mm.block_means(mc, labels, K),
            "reach": mm.module_reach(labels, K, N_REGIONS),
            "Q": mm.partition_q(mc, labels, K, gamma)}


def find_partitions(means, gamma, runs, reps, seed, runner, repeat=True):
    """Consensus partitions of pooled + groups, numbered after the pooled one."""
    raw = {}
    for k, name in enumerate(["pooled"] + GROUPS):
        mc = unpack(means[name])
        lab, q = mm.group_partition(mc, gamma, runs, reps, seed + 100 * k, runner)
        lab2 = mm.group_partition(mc, gamma, runs, reps, seed + 100 * k + 50, runner)[0] if repeat else lab
        raw[name] = (mm.order_by_size(lab), mm.order_by_size(lab2), q)
    ref = raw["pooled"][0]
    out = {}
    for name, (lab, lab2, q) in raw.items():
        m = ref if name == "pooled" else mm.match_to_reference(ref, lab, FRAGMENT)[0]
        m2 = mm.match_to_reference(m, lab2, FRAGMENT)[0]
        out[name] = {"labels": m, "labels_repeat": m2, "run_q": q}
    return out


def step_modules(a, task, runner, means):
    parts = find_partitions(means, a.gamma, a.runs, a.reps, a.seed, runner)
    K = max(int(p["labels"].max()) + 1 for p in parts.values())
    inc = mm.incident_links(N_REGIONS)
    data, sim = {}, []
    labels, xyz, names, short = region_info(a.data, task)
    for name, p in parts.items():
        d = describe(unpack(means[name]), p["labels"], K, a.gamma, inc)
        for k, v in {**p, **d}.items():
            if k != "Q":
                data[f"{name}/{k}"] = v
        data[f"{name}/Q"] = d["Q"]
        rep = mm.partition_similarity(p["labels"], p["labels_repeat"])
        sim.append({"a": name, "b": name + " (repeat)", **rep, "kind": "reproducibility"})
        log(f"[modules] {task} {name}: K={len(np.unique(p['labels']))} sizes "
            f"{np.bincount(p['labels'], minlength=K).tolist()} Q={d['Q']:.4f} repeat ARI={rep['ari']:.3f}")
    names_all = ["pooled"] + GROUPS
    for i, x in enumerate(names_all):
        for y in names_all[i + 1:]:
            sim.append({"a": x, "b": y, **mm.partition_similarity(parts[x]["labels"], parts[y]["labels"]),
                        "kind": "between"})
    data.update({"link_table": dw.link_table(N_REGIONS), "region_atlas_labels": labels,
                 "region_centroids_mni": xyz, "region_names": names, "region_short": short})
    save_h5(prefix(a, task) + "modules.h5", data,
            {"task": task, "window": a.window, "gamma": a.gamma, "runs": a.runs, "reps": a.reps,
             "K": K, "objective": "negative_sym", "consensus_tau": 0.5,
             "numbering": "pooled modules by size; group modules matched to pooled (Hungarian)"})
    pd.DataFrame(sim).to_csv(prefix(a, task) + "similarity.csv", index=False)
    return load_h5(prefix(a, task) + "modules.h5")


# --- permutation null -------------------------------------------------------
_W = {}


def _init_worker():
    from threadpoolctl import threadpool_limits
    _W["limit"] = threadpool_limits(1)
    _W["inc"] = mm.incident_links(N_REGIONS)


def _null_task(args):
    packed, gamma, runs, reps, seed, ref, K = args
    mc = unpack(packed)
    lab, _ = mm.group_partition(mc, gamma, runs, reps, seed)
    m = mm.match_to_reference(ref, mm.order_by_size(lab), FRAGMENT)[0]
    ms, _ = mm.meta_strength(mc, m, max(K, int(m.max()) + 1), N_REGIONS, _W["inc"])
    return m.astype(np.int16), ms[:, :K]


def compare(pa, pb, msa, msb, K):
    dice = mm.dice_per_module(pa, pb, K)
    hub = np.array([np.corrcoef(msa[:, k], msb[:, k])[0, 1]
                    if msa[:, k].std() > 0 and msb[:, k].std() > 0 else np.nan for k in range(K)])
    return {**mm.partition_similarity(pa, pb), "dice": dice, "hub_corr": hub}


def step_null(a, task, X, gpos, mods):
    ref = mods["pooled/labels"].astype(int)
    K = int(ref.max()) + 1                               # modules of the pooled reference
    rng = np.random.default_rng(a.seed + 7)

    def jobs():                                          # (key, packed group mean, seed), made lazily
        obs = group_means(X, [gpos[g] for g in GROUPS]).astype(np.float32)
        for gi, g in enumerate(GROUPS):
            for r in range(a.obs_repeats):
                yield ("obs", g, r), obs[gi], a.seed + 20_000 + 100 * gi + r
        for pi, (ga, gb) in enumerate(PAIRS):
            pool_idx = np.concatenate([gpos[ga], gpos[gb]])
            na = len(gpos[ga])
            for p in range(a.perm):
                perm = rng.permutation(pool_idx)
                ma, mb = group_means(X, [perm[:na], perm[na:]]).astype(np.float32)
                yield ("null", pi, p, 0), ma, a.seed + 30_000 + 1000 * pi + 2 * p
                yield ("null", pi, p, 1), mb, a.seed + 30_000 + 1000 * pi + 2 * p + 1

    n_jobs = len(GROUPS) * a.obs_repeats + 2 * len(PAIRS) * a.perm
    res, t0, todo = {}, time.time(), jobs()
    with ProcessPoolExecutor(a.null_jobs, initializer=_init_worker) as ex:
        pending, left = {}, True
        while left or pending:
            while left and len(pending) < 2 * a.null_jobs:
                try:
                    key, mean, seed = next(todo)
                except StopIteration:
                    left = False
                    break
                pending[ex.submit(_null_task, (mean, a.gamma, a.fast_runs, a.fast_reps, seed, ref, K))] = key
            done, _ = wait(pending, return_when=FIRST_COMPLETED)
            for fut in done:
                res[pending.pop(fut)] = fut.result()
                if len(res) % 50 == 0:
                    log(f"[null] {task}: {len(res)}/{n_jobs} partitions, {time.time() - t0:.0f} s")

    def cmp(x, y):                                       # x, y = (labels, meta-strength)
        return compare(x[0], y[0], x[1], y[1], K)

    data = {}
    for pi, (ga, gb) in enumerate(PAIRS):
        obs = [cmp(res[("obs", ga, r)], res[("obs", gb, r)]) for r in range(a.obs_repeats)]
        null = [cmp(res[("null", pi, p, 0)], res[("null", pi, p, 1)]) for p in range(a.perm)]
        for stat in ("ari", "nmi", "dice", "hub_corr"):
            data[f"{ga}_vs_{gb}/{stat}/observed"] = np.array([x[stat] for x in obs], dtype=float)
            data[f"{ga}_vs_{gb}/{stat}/null"] = np.array([x[stat] for x in null], dtype=float)
    for g in GROUPS:
        data[f"observed_partitions/{g}"] = np.stack([res[("obs", g, r)][0] for r in range(a.obs_repeats)])
    save_h5(prefix(a, task) + "null.h5", data,
            {"perm": a.perm, "obs_repeats": a.obs_repeats, "fast_runs": a.fast_runs,
             "fast_reps": a.fast_reps, "p": "(1 + #null <= observed) / (1 + #null); one-sided, less similar"})
    permutation_table(data).to_csv(prefix(a, task) + "permutation.csv", index=False)
    log(f"[null] {task}: done in {time.time() - t0:.0f} s")


def permutation_table(data):
    """p-values of the permutation test from the arrays of null.h5. A statistic
    that is undefined in every observed repeat (hub correlation of a module
    missing from one group) gets p = NaN and stays out of the FDR."""
    rows = []
    for ga, gb in PAIRS:
        key = f"{ga}_vs_{gb}"
        for stat in ("ari", "nmi", "dice", "hub_corr"):
            o = np.asarray(data[f"{key}/{stat}/observed"], dtype=float)
            n = np.asarray(data[f"{key}/{stat}/null"], dtype=float)
            o, n = o.reshape(len(o), -1), n.reshape(len(n), -1)        # (repeats or perms, 1 or K)
            defined = np.isfinite(o).any(0)
            om = np.full(o.shape[1], np.nan)
            om[defined] = np.nanmean(o[:, defined], axis=0)
            pval = (1 + (n <= om).sum(0)) / (1 + np.isfinite(n).sum(0))
            pval[~defined] = np.nan
            cols = ["all"] if stat in ("ari", "nmi") else [f"M{m + 1}" for m in range(len(om))]
            for m, name in enumerate(cols):
                fin = n[:, m][np.isfinite(n[:, m])]
                rows.append({"pair": key, "stat": stat, "module": name, "observed": om[m],
                             "null_mean": fin.mean() if len(fin) else np.nan,
                             "null_2.5": np.percentile(fin, 2.5) if len(fin) else np.nan,
                             "null_97.5": np.percentile(fin, 97.5) if len(fin) else np.nan,
                             "p": pval[m]})
    df = pd.DataFrame(rows)
    df["q_fdr"] = np.nan
    for (pair, stat), part in df[df.module != "all"].groupby(["pair", "stat"]):
        ok = part.p.notna()
        df.loc[part.index[ok], "q_fdr"] = fdr(part.p[ok].values)
    return df


# --- subject-level measures -------------------------------------------------
def step_subjects(a, task, s, mods):
    ref = mods["pooled/labels"].astype(int)
    K = int(ref.max()) + 1                               # modules of the pooled reference
    W = int(window_attrs(a.data, task, a.window)["window_tr"])
    inc = mm.incident_links(N_REGIONS)
    S = len(s)
    out = {"block_means": np.zeros((S, K, K)), "q": np.zeros(S), "meta_strength": np.zeros((S, N_REGIONS, K)),
           "meta_strength_total": np.zeros((S, N_REGIONS)), "modular_speed": np.zeros((S, K)),
           "global_speed": np.zeros(S)}
    t0 = time.time()
    for path, part in s.groupby("file", sort=False):
        with h5py.File(os.path.join(a.data, path), "r") as f:
            for k, r in part.iterrows():
                i = int(r.index_in_file)
                mc = unpack(f[f"{a.window}/mc"][i])
                out["block_means"][k] = mm.block_means(mc, ref, K)
                out["q"][k] = mm.partition_q(mc, ref, K, a.gamma)
                out["meta_strength"][k], out["meta_strength_total"][k] = mm.meta_strength(mc, ref, K, N_REGIONS, inc)
                stream = f[f"{a.window}/dfc_stream/raw"][i].astype(np.float64)
                out["modular_speed"][k] = mm.modular_speeds(stream, ref, K, W)
                out["global_speed"][k] = f[f"{a.window}/dfc_speed_median"][i]
        log(f"[subjects] {task}: {k + 1}/{S} ({time.time() - t0:.0f} s)")
    save_h5(prefix(a, task) + "subject_metrics.h5", {**out, "subject_id": list(s.subject_id)},
            {"task": task, "window": a.window, "gamma": a.gamma, "K": K, "speed_vstep_tr": W,
             "partition": "pooled modules of modules.h5"})
    scalar = s[["subject_id", "age", "gender", "group", "fd"]].copy()
    scalar["Q"] = out["q"]
    scalar["global_speed"] = out["global_speed"]
    bm = out["block_means"]
    off = ~np.eye(K, dtype=bool)
    scalar["within_mean"] = np.nanmean(bm[:, np.arange(K), np.arange(K)], axis=1)
    scalar["between_mean"] = np.array([np.nanmean(b[off]) for b in bm])
    for m in range(K):
        scalar[f"within_M{m + 1}"] = bm[:, m, m]
        scalar[f"between_M{m + 1}"] = np.nanmean(np.where(off[m], bm[:, m, :], np.nan), axis=1)
        scalar[f"speed_M{m + 1}"] = out["modular_speed"][:, m]
    scalar.to_csv(prefix(a, task) + "subject_metrics.csv", index=False)


# --- statistics -------------------------------------------------------------
def fdr(p):
    from statsmodels.stats.multitest import multipletests
    p = np.asarray(p, dtype=float)
    q = np.full(p.shape, np.nan)
    ok = np.isfinite(p)
    if ok.any():
        q[ok] = multipletests(p[ok], method="fdr_bh")[1]
    return q


def age_tests(y, s):
    """OLS (age per decade + sex + FD, HC3), Spearman, group tests."""
    import statsmodels.api as sm
    y = np.asarray(y, dtype=float)
    ok = np.isfinite(y)
    if ok.sum() < 10 or np.nanstd(y) == 0:
        return {"n": int(ok.sum())}
    age, male, fd = s.age.values, (s.gender.values == "MALE").astype(float), s.fd.values
    X = np.column_stack([np.ones(len(y)), (age - age.mean()) / 10, male, (fd - fd.mean()) / fd.std()])
    fit = sm.OLS(y[ok], X[ok]).fit(cov_type="HC3")
    rho, p_rho = st.spearmanr(age[ok], y[ok])
    out = {"n": int(ok.sum()), "beta_age_per_decade": fit.params[1], "se": fit.bse[1], "t": fit.tvalues[1],
           "p_ols": fit.pvalues[1],
           "beta_fd_per_sd": fit.params[3], "p_fd": fit.pvalues[3], "rho_age": rho, "p_rho": p_rho}
    grp = {g: y[(s.group.values == g) & ok] for g in GROUPS}
    out["H_kw"], out["p_kw"] = st.kruskal(*grp.values())
    for g in GROUPS:
        out[f"median_{g}"] = np.median(grp[g])
    for ga, gb in PAIRS:
        u, p = st.mannwhitneyu(grp[gb], grp[ga])
        out[f"delta_{gb}_vs_{ga}"] = 2 * u / (len(grp[ga]) * len(grp[gb])) - 1   # Cliff's delta
        out[f"p_{gb}_vs_{ga}"] = p
    return out


def age_curves(s, measures, df=SPLINE_DF):
    """Nonlinear age effects: y ~ natural cubic spline of age (patsy cr, df),
    without covariates ('unadjusted') and with sex + FD ('adjusted'), OLS.
    tests: F test of the age terms (spline vs no age) and of nonlinearity
    (spline vs linear age, which is nested in it), AIC of both.
    curves: prediction and 95 % CI on a 1-year age grid; the adjusted curve
    is at the sample's mean FD, averaged over the sexes in their proportion."""
    import patsy
    import statsmodels.formula.api as smf
    base = pd.DataFrame({"age": s.age.values.astype(float), "male": (s.gender.values == "MALE").astype(float),
                         "fd": s.fd.values})
    grid = np.arange(base.age.min(), base.age.max() + 1)
    tests, curves = [], []
    for name, y in measures.items():
        d = base.assign(y=np.asarray(y, dtype=float))
        d = d[np.isfinite(d.y)]
        row = {"measure": name, "n": len(d), "spline_df": df}
        for kind, cov in (("unadjusted", ""), ("adjusted", " + male + fd")):
            spline = smf.ols(f"y ~ cr(age, df={df}){cov}", d).fit()
            linear = smf.ols(f"y ~ age{cov}", d).fit()
            no_age = smf.ols(f"y ~ 1{cov}", d).fit()
            F, p, _ = spline.compare_f_test(no_age)
            Fn, pn, _ = spline.compare_f_test(linear)
            row.update({f"F_age_{kind}": F, f"p_age_{kind}": p, f"F_nonlinear_{kind}": Fn,
                        f"p_nonlinear_{kind}": pn, f"aic_spline_{kind}": spline.aic,
                        f"aic_linear_{kind}": linear.aic})
            new = pd.DataFrame({"age": np.repeat(grid, 2), "male": np.tile([0.0, 1.0], len(grid)),
                                "fd": d.fd.mean()})
            X = np.asarray(patsy.build_design_matrices([spline.model.data.design_info], new)[0])
            pm = d.male.mean()
            X = X.reshape(len(grid), 2, -1)
            X = (1 - pm) * X[:, 0] + pm * X[:, 1]
            fit = X @ spline.params.values
            se = np.sqrt(np.einsum("ij,jk,ik->i", X, spline.cov_params().values, X))
            tq = st.t.ppf(0.975, spline.df_resid)
            curves += [{"measure": name, "kind": kind, "age": a_, "fit": f_, "lo": f_ - tq * e_, "hi": f_ + tq * e_}
                       for a_, f_, e_ in zip(grid, fit, se)]
        tests.append(row)
    return pd.DataFrame(tests), pd.DataFrame(curves)


def step_stats(a, task, s):
    m = load_h5(prefix(a, task) + "subject_metrics.h5")
    if list(m["subject_id"]) != list(s.subject_id):
        raise ValueError("subject_metrics.h5 does not match the subject table.")
    K = int(m["attrs"]["K"])
    _, _, names, _ = region_info(a.data, task)
    bm, rows = m["block_means"], []

    def add(family, y, **key):
        rows.append({"family": family, **key, **age_tests(y, s)})

    whole = {"Q (pooled modules)": m["q"], "global dFC speed": m["global_speed"],
             "mean within-module MC": np.nanmean(bm[:, np.arange(K), np.arange(K)], 1),
             "mean between-module MC": np.array([np.nanmean(b[~np.eye(K, dtype=bool)]) for b in bm])}
    for name, y in whole.items():
        add("global", y, measure=name)
    for k in range(K):
        add("within_module_mc", bm[:, k, k], measure="within-module MC", module=f"M{k + 1}")
        add("modular_speed", m["modular_speed"][:, k], measure="modular dFC speed", module=f"M{k + 1}")
        for j in range(k + 1, K):
            add("between_module_mc", bm[:, k, j], measure="between-module MC", module=f"M{k + 1}",
                module_b=f"M{j + 1}")
    for k in range(K):
        for i in range(N_REGIONS):
            add("meta_strength", m["meta_strength"][:, i, k], measure="meta-strength", module=f"M{k + 1}",
                region=names[i])
    for i in range(N_REGIONS):
        add("meta_strength_total", m["meta_strength_total"][:, i], measure="total meta-strength", region=names[i])
    df = pd.DataFrame(rows)
    for col in ("p_ols", "p_kw", "p_old_vs_young"):
        df["q_" + col[2:]] = np.nan
        for fam, part in df.groupby("family"):
            df.loc[part.index, "q_" + col[2:]] = fdr(part[col].values)
    df.to_csv(prefix(a, task) + "age_stats.csv", index=False)
    fd_rows = [{"group": g, "n": int((s.group == g).sum()), "fd_median": s.fd[s.group == g].median(),
                "fd_mean": s.fd[s.group == g].mean(), "male": int(((s.group == g) & (s.gender == "MALE")).sum())}
               for g in GROUPS]
    pd.DataFrame(fd_rows).to_csv(prefix(a, task) + "group_summary.csv", index=False)
    tests, curves = age_curves(s, whole)
    tests.to_csv(prefix(a, task) + "age_nonlinear.csv", index=False)
    curves.to_csv(prefix(a, task) + "age_curves.csv", index=False)
    sig = df[(df.q_ols < 0.05)]
    log(f"[stats] {task}: {len(df)} tests, {len(sig)} with FDR q < 0.05 (OLS age effect)")


# --- robustness ---------------------------------------------------------------
def step_robust(a, task, s, runner, mods, cache_dir):
    labels, _, names, _ = region_info(a.data, task)
    main = {g: mods[f"{g}/labels"].astype(int) for g in ["pooled"] + GROUPS}
    rows = []

    def run(config, means, gamma, keep=None):
        mm_ = {k: (unpack(v)[np.ix_(keep, keep)] if keep is not None else unpack(v)) for k, v in means.items()}
        raw = {}
        for k, name in enumerate(["pooled"] + GROUPS):
            lab, _ = mm.group_partition(mm_[name], gamma, a.robust_runs, a.reps, a.seed + 50_000 + 100 * k, runner)
            raw[name] = mm.order_by_size(lab)
        for name in GROUPS:
            raw[name] = mm.match_to_reference(raw["pooled"], raw[name], FRAGMENT)[0]
        for name in ["pooled"] + GROUPS:
            base = main[name] if keep is None else main[name][keep]
            rows.append({"config": config, "a": name, "b": f"{name} (main analysis)",
                         "K_a": len(np.unique(raw[name])), **mm.partition_similarity(raw[name], base)})
        for ga, gb in PAIRS:
            rows.append({"config": config, "a": ga, "b": gb, "K_a": len(np.unique(raw[ga])),
                         "K_b": len(np.unique(raw[gb])), **mm.partition_similarity(raw[ga], raw[gb])})
        log(f"[robust] {task} {config}: " + ", ".join(f"{r['a']}-{r['b']} ARI {r['ari']:.2f}"
                                                         for r in rows if r["config"] == config))

    means = load_means(a, task)
    for g in a.robust_gammas:
        run(f"gamma {g:g}", means, g)
    links = dw.link_table(N_REGIONS)
    cc = [i for i, n in enumerate(names) if n.endswith("corpuscallosum")]
    keep = np.flatnonzero(~np.isin(links, cc).any(axis=1))
    run("without corpus callosum", means, a.gamma, keep)
    grouped = s[s.group != ""]
    gpos = {g: np.flatnonzero(grouped.group.values == g) for g in GROUPS}
    for w in a.robust_windows:
        X = load_packed_mc(a.data, grouped, w, cache_dir)
        wm = dict(zip(GROUPS, group_means(X, [gpos[g] for g in GROUPS])))
        release(X)
        del X
        os.remove(os.path.join(cache_dir, f"mc_{w}.npy"))
        wm["pooled"] = np.mean([wm[g] for g in GROUPS], axis=0)
        save_h5(prefix(a, task, w) + "group_mc.h5", {k: v.astype(np.float32) for k, v in wm.items()},
                {"task": task, "window": w, "pooled": "mean of the three group means"})
        run(f"window {w}", wm, a.gamma)
    pd.DataFrame(rows).to_csv(prefix(a, task) + "robustness.csv", index=False)


# ---------------------------------------------------------------------------
# Main
# ---------------------------------------------------------------------------
def build_parser():
    p = argparse.ArgumentParser(description="dFC modules of meta-connectivity across age groups.",
                                formatter_class=argparse.RawDescriptionHelpFormatter, epilog=__doc__)
    p.add_argument("--data", default=DEFAULT_DATA, help="output folder of camcan_fc_dfc_mc.py")
    p.add_argument("--out", default=DEFAULT_OUT)
    p.add_argument("--tasks", nargs="+", default=["rest", "movie"])
    p.add_argument("--window", default="W20s")
    p.add_argument("--steps", nargs="+", choices=STEPS, default=STEPS)
    p.add_argument("--gamma", type=float, default=1.0, help="Louvain resolution")
    p.add_argument("--gamma-grid", type=float, nargs="+",
                   default=[round(x, 2) for x in np.arange(0.3, 1.51, 0.05)])
    p.add_argument("--gamma-runs", type=int, default=24, help="Louvain runs per gamma of the scan")
    p.add_argument("--runs", type=int, default=1000, help="Louvain runs per consensus partition")
    p.add_argument("--reps", type=int, default=100, help="runs per consensus iteration")
    p.add_argument("--perm", type=int, default=100, help="permutations per pair of groups")
    p.add_argument("--obs-repeats", type=int, default=10)
    p.add_argument("--fast-runs", type=int, default=100, help="Louvain runs per partition in the null")
    p.add_argument("--fast-reps", type=int, default=50)
    p.add_argument("--robust-runs", type=int, default=500)
    p.add_argument("--robust-gammas", type=float, nargs="+", default=[0.6, 1.4])
    p.add_argument("--robust-windows", nargs="+", default=["W40s", "W60s"])
    p.add_argument("--jobs", type=int, default=max(1, (os.cpu_count() or 2) - 2))
    p.add_argument("--null-jobs", type=int, default=min(12, max(1, (os.cpu_count() or 2) - 2)),
                   help="processes for the null (each needs ~0.3 GB)")
    p.add_argument("--cache-dir", default=None,
                   help="where the temporary memory-mapped MC array (3.6 GB) goes (default: system temp)")
    p.add_argument("--seed", type=int, default=2026)
    return p


def record_run(out, argv, a, started, status):
    """Append one invocation (arguments and outcome) to <out>/run_parameters.json."""
    path = os.path.join(out, "run_parameters.json")
    runs = []
    if os.path.exists(path):
        with open(path) as f:
            runs = json.load(f)
        runs = runs if isinstance(runs, list) else []
    runs.append({"started": started, "status": status, "argv": list(argv), **vars(a)})
    with open(path, "w") as f:
        json.dump(runs, f, indent=1)


def main(argv=None):
    argv = sys.argv[1:] if argv is None else argv
    a = build_parser().parse_args(argv)
    params = argparse.Namespace(**vars(a))                # before the per-task seeds are set
    started = time.strftime("%Y-%m-%d %H:%M:%S")
    os.makedirs(a.out, exist_ok=True)
    pool = {}

    def runner():                                        # Louvain workers, created when needed
        if "r" not in pool:
            pool["r"] = mm.LouvainRunner(a.jobs)
        return pool["r"]

    def close_runner():                                  # frees their memory for the null workers
        if "r" in pool:
            pool.pop("r").close()

    base_seed = a.seed
    cache = tempfile.mkdtemp(prefix="mc_cache_", dir=a.cache_dir)
    try:
        for task in a.tasks:
            a.seed = base_seed + 1_000_000 * ["rest", "smt", "movie"].index(task)
            s = subject_table(a.data, task)
            s.to_csv(prefix(a, task) + "subjects.csv", index=False)
            log(f"=== {task}: {len(s)} subjects, " + ", ".join(f"{g} {(s.group == g).sum()}" for g in GROUPS))
            X = gpos = None
            if "means" in a.steps:
                X, gpos, _ = step_means(a, task, s, cache)
            means = load_means(a, task)
            if "gamma" in a.steps:
                step_gamma(a, task, runner(), means["pooled"])
            mods = step_modules(a, task, runner(), means) if "modules" in a.steps else \
                load_h5(prefix(a, task) + "modules.h5")
            if "null" in a.steps:
                if X is None:
                    grouped = s[s.group != ""]
                    gpos = {g: np.flatnonzero(grouped.group.values == g) for g in GROUPS}
                    X = load_packed_mc(a.data, grouped, a.window, cache)
                close_runner()
                step_null(a, task, X, gpos, mods)
            if X is not None:
                release(X)
                del X
                os.remove(os.path.join(cache, f"mc_{a.window}.npy"))
            if "subjects" in a.steps:
                step_subjects(a, task, s, mods)
            if "stats" in a.steps:
                step_stats(a, task, s)
            if "robust" in a.steps:
                step_robust(a, task, s, runner(), mods, cache)
        record_run(a.out, argv, params, started, "finished")
    except BaseException as e:
        record_run(a.out, argv, params, started, f"failed: {type(e).__name__}: {e}")
        raise
    finally:
        close_runner()
        shutil.rmtree(cache, ignore_errors=True)


if __name__ == "__main__":
    main()
