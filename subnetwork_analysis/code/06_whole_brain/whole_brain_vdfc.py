"""Whole-brain (115-region) vdFC and age, with the same window bins as the network analysis.

Input: the thesis MATLAB per-window whole-brain speed series (dFC-walk, W = 3..107 TR, lag 1)
  C:/Datasets/Main/vdfc_variables/vdfc_results/vdFC_clear_run/{rest,smt}_vdfc_3_107_172228032026.mat
  C:/Datasets/Main/vdfc_variables/vdfc_results/vdFC_clear_run/movie_vdfc_3_90_183727032026.mat
  ages/IDs: results/summary/subject_median_vdfc_all_bins.csv (movie_sorted order, same in all tasks)
Checks:
  1. re-binning the thesis bins (rest/SMT 3-8, 8-30, 31-107; movie 3-6, 7-24, 25-85) reproduces
     speed_series_binned_alltasks_194128032026.mat exactly;
  2. Python recomputation from timeseries_115_suman_<task>_dtd_bp_214928012026.mat (all 115 regions)
     reproduces the MATLAB W = 9 speeds for three subjects, so the input equals the network analysis input.
Analysis bins = network-analysis bins: Short 3-8 (movie 3-6), Medium 9-30 (movie 7-24), Long 31-107 (movie 25-85).
Per subject: median of all speeds pooled over the bin. Age: Spearman rho, 95% bootstrap CI (10000);
groups Young 18-44 / Middle 45-65 / Old 66-88: rank-sum on subject medians, BH-FDR over the 3 pairs;
percent change of the group median (Old vs Young). Distributions (figure): density of all pooled speeds per group.

Output: results/whole_brain/{whole_brain_age_effects.csv, whole_brain_subject_medians.csv,
        distributions_<bin>.npz, validation.json}, ohbm2027_abstract/numbers_wholebrain.tex
Run with the natem311 env:  python -I whole_brain_vdfc.py
"""
import json
from pathlib import Path

import h5py
import numpy as np
import pandas as pd
import scipy.io as sio
from numpy.lib.stride_tricks import sliding_window_view
from scipy import stats

ROOT = Path(__file__).resolve().parents[2]
OUT = ROOT / "results" / "whole_brain"
OUT.mkdir(parents=True, exist_ok=True)
SRC = Path("C:/Datasets/Main/vdfc_variables/vdfc_results/vdFC_clear_run")
TS = Path("C:/Datasets/Main/sumans_data")
FILES = {"rest": "rest_vdfc_3_107_172228032026.mat", "smt": "smt_vdfc_3_107_172228032026.mat",
         "movie": "movie_vdfc_3_90_183727032026.mat"}
TSFILES = {"rest": ("timeseries_115_suman_rst_dtd_bp_214928012026.mat", "time_series_data_rst_dtd"),
           "movie": ("timeseries_115_suman_movie_dtd_bp_214928012026.mat", "time_series_data_movie_dtd"),
           "smt": ("timeseries_115_suman_smt_dtd_bp_214928012026.mat", "time_series_data_smt_dtd")}
THESIS_BINS = {"rest": {"Short": range(3, 9), "Medium": range(8, 31), "Long": range(31, 108)},
               "smt": {"Short": range(3, 9), "Medium": range(8, 31), "Long": range(31, 108)},
               "movie": {"Short": range(3, 7), "Medium": range(7, 25), "Long": range(25, 86)}}
BINS = {"rest": {"Short": range(3, 9), "Medium": range(9, 31), "Long": range(31, 108)},
        "smt": {"Short": range(3, 9), "Medium": range(9, 31), "Long": range(31, 108)},
        "movie": {"Short": range(3, 7), "Medium": range(7, 25), "Long": range(25, 86)}}
TASKS = ["rest", "movie", "smt"]
GROUPS = ["Young", "Middle", "Old"]
B, SEED = 10000, 20261205

meta = pd.read_csv(ROOT / "results/summary/subject_median_vdfc_all_bins.csv")
meta = meta[(meta.task == "rest") & (meta.window_bin == "Short") & (meta.network == "DMN")][["subject_id", "age", "group"]]
age = meta.age.to_numpy(float)
grp = meta.group.to_numpy()
n = len(age)


def read_windows(path, windows):
    with h5py.File(path, "r") as h:
        ss = h["all_speed_series"]
        out = {}
        for w in windows:
            refs = ss[f"W{w}"][()].ravel()
            out[w] = [np.asarray(h[r][()], float).ravel() for r in refs]
    return out


def py_speeds(ts, W):
    win = sliding_window_view(ts, W, axis=0)
    win = win - win.mean(-1, keepdims=True)
    win = win / np.sqrt((win ** 2).sum(-1, keepdims=True))
    C = win @ win.transpose(0, 2, 1)
    ti, tj = np.tril_indices(ts.shape[1], -1)
    V = C[:, ti, tj]
    V = V - V.mean(-1, keepdims=True)
    V = V / np.sqrt((V ** 2).sum(-1, keepdims=True))
    return np.nan_to_num(1 - (V[:-1] * V[1:]).sum(-1), nan=0.0)


def spearman_cols(a, X):
    ra = stats.rankdata(a, axis=-1)
    rx = stats.rankdata(X, axis=-1)
    ra = ra - ra.mean(-1, keepdims=True)
    rx = rx - rx.mean(-1, keepdims=True)
    return (ra * rx).sum(-1) / np.sqrt((ra ** 2).sum(-1) * (rx ** 2).sum(-1))


def bh(p):
    p = np.asarray(p, float)
    o = np.argsort(p)
    q = p[o] * len(p) / np.arange(1, len(p) + 1)
    q = np.minimum(np.minimum.accumulate(q[::-1])[::-1], 1)
    out = np.empty_like(q)
    out[o] = q
    return out


validation, rows, med_rows = {}, [], []
rng = np.random.default_rng(SEED)
with h5py.File(SRC / "speed_series_binned_alltasks_194128032026.mat", "r") as hb:
    thesis_binned = {t: {b: [np.asarray(hb[r][()], float).ravel() for r in hb["speed_series_binned"][t][b][()].ravel()]
                         for b in ["Short", "Medium", "Long"]} for t in TASKS}
for t in TASKS:
    allw = sorted({w for b in THESIS_BINS[t].values() for w in b} | {w for b in BINS[t].values() for w in b})
    S = read_windows(SRC / FILES[t], allw)
    # check 1: thesis bins reproduce the thesis binned file
    ok = all(np.array_equal(np.concatenate([S[w][s] for w in THESIS_BINS[t][b]]), thesis_binned[t][b][s])
             for b in ["Short", "Medium", "Long"] for s in range(n))
    # check 2: python recomputation of W = 9 from the analysed time series
    X = sio.loadmat(TS / TSFILES[t][0])[TSFILES[t][1]]
    d9 = max(float(np.max(np.abs(py_speeds(np.asarray(X[s], float), 9) - S[9][s]))) for s in [0, n // 2, n - 1])
    validation[t] = {"thesis_bins_reproduce_binned_file": bool(ok), "python_vs_matlab_W9_max_abs_diff": d9}
    print(t, validation[t], flush=True)
    for b, wins in BINS[t].items():
        pooled = [np.concatenate([S[w][s] for w in wins]) for s in range(n)]
        med = np.array([np.median(p) for p in pooled])
        med_rows.append(pd.DataFrame({"subject_id": meta.subject_id.to_numpy(), "age": age, "group": grp, "task": t,
                                      "window_bin": b, "windows_TR": f"{wins[0]}-{wins[-1]}", "median_vdfc": med}))
        rho = spearman_cols(age, med)
        idx = rng.integers(0, n, size=(B, n))
        boot = spearman_cols(age[idx], med[idx])
        g = {k: med[grp == k] for k in GROUPS}
        raw = [stats.mannwhitneyu(g[a], g[c], alternative="two-sided", method="asymptotic", use_continuity=True).pvalue
               for a, c in [("Young", "Middle"), ("Middle", "Old"), ("Young", "Old")]]
        q = bh(raw)
        my, mm, mo = (float(np.median(g[k])) for k in GROUPS)
        rows.append({"task": t, "window_bin": b, "windows_TR": f"{wins[0]}-{wins[-1]}", "n": n,
                     "rho": float(rho), "rho_ci_low": float(np.percentile(boot, 2.5)),
                     "rho_ci_high": float(np.percentile(boot, 97.5)),
                     "rho_p": float(stats.spearmanr(age, med).pvalue),
                     "median_Young": my, "median_Middle": mm, "median_Old": mo,
                     "pct_change_old_vs_young": 100 * (mo - my) / my,
                     "pFDR_Young_vs_Middle": q[0], "pFDR_Middle_vs_Old": q[1], "pFDR_Young_vs_Old": q[2]})
        # pooled distributions for the figure (density on a common grid up to the 99.5th percentile)
        allv = np.concatenate(pooled)
        edges = np.linspace(0, np.percentile(allv, 99.5), 121)
        dens = {k: np.histogram(np.concatenate([pooled[s] for s in np.where(grp == k)[0]]), bins=edges, density=True)[0]
                for k in GROUPS}
        np.savez(OUT / f"distributions_{t}_{b}.npz", edges=edges, **dens)
    del S

E = pd.DataFrame(rows)
E.to_csv(OUT / "whole_brain_age_effects.csv", index=False)
pd.concat(med_rows).to_csv(OUT / "whole_brain_subject_medians.csv", index=False)
(OUT / "validation.json").write_text(json.dumps(validation, indent=2))


# ---- LaTeX macros (Medium unsuffixed, as in numbers.tex)
def tex_p(p):
    if p < 0.001:
        m, e = f"{p:.1e}".split("e")
        return rf"${m}\times10^{{{int(e)}}}$"
    return f"{p:.3f}"


def tex_num(x, nd=2):
    s = f"{x:.{nd}f}"
    return s.replace("-", "$-$") if s.startswith("-") else s


mac = {}
for _, r in E.iterrows():
    tag = "" if r.window_bin == "Medium" else r.window_bin
    k = f"{r.task}{tag}"
    mac[f"WBRho{k}"] = tex_num(r.rho)
    mac[f"WBRhoLo{k}"] = tex_num(r.rho_ci_low)
    mac[f"WBRhoHi{k}"] = tex_num(r.rho_ci_high)
    mac[f"WBPct{k}"] = tex_num(r.pct_change_old_vs_young, 1)
    mac[f"WBYOq{k}"] = tex_p(r.pFDR_Young_vs_Old)
for b in ["Short", "Medium", "Long"]:
    x = E[E.window_bin == b]
    tag = "" if b == "Medium" else b
    mac[f"WBRhoMin{tag}"], mac[f"WBRhoMax{tag}"] = tex_num(x.rho.min()), tex_num(x.rho.max())
    mac[f"WBPctMin{tag}"], mac[f"WBPctMax{tag}"] = tex_num(x.pct_change_old_vs_young.min(), 1), tex_num(x.pct_change_old_vs_young.max(), 1)
    mac[f"WBYOqMax{tag}"] = tex_p(x.pFDR_Young_vs_Old.max())
assert all(k.isalpha() for k in mac), [k for k in mac if not k.isalpha()]
lines = ["% Generated by code/06_whole_brain/whole_brain_vdfc.py -- do not edit (Medium = unsuffixed)"]
lines += [rf"\newcommand{{\{k}}}{{{v}}}" for k, v in sorted(mac.items())]
(ROOT / "ohbm2027_abstract" / "numbers_wholebrain.tex").write_text("\n".join(lines) + "\n", encoding="utf-8")
print(E.round(4).to_string(index=False))
