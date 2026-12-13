"""Does age-related vdFC slowing differ between subnetworks?

Input : results/summary/subject_median_vdfc_all_bins.csv (Short/Medium from MATLAB, Long from extend_windows.py)
Output: results/network_comparison/*.csv, *.json

Tests (separately for each task x window bin):
1. Age effect per network: Spearman rho of median vdFC with age, 95% bootstrap CI
   (subjects resampled with replacement; the same resample is used for all networks,
   so the dependence between networks measured in the same subjects is kept).
2. Omnibus heterogeneity: H0 all seven rho equal. Wald chi2 (df = 6) on Fisher-z rho,
   covariance of the z values from the bootstrap.
3. Pairwise: delta rho for all 21 network pairs, Wald z with bootstrap SE, BH-FDR over the
   21 pairs; percentile 95% CI of delta rho.
4. Percent change of the group median, Old vs Young, with bootstrap CI (resampled within group).
5. Consistency of the network ordering across tasks: Kendall's W of the rho ranks over
   rest / movie / SMT, permutation p (ranks shuffled within task).
6. Robustness: linear mixed model on vdFC z-scored within network,
   z ~ age_z * network + (1 | subject), likelihood-ratio test of the age x network term.

Run with the natem311 env:  python -I compare_network_slowing.py
"""
import json
import warnings
from itertools import combinations
from pathlib import Path

import numpy as np
import pandas as pd
import statsmodels.formula.api as smf
from scipy import stats

ROOT = Path(__file__).resolve().parents[2]
OUT = ROOT / "results" / "network_comparison"
OUT.mkdir(parents=True, exist_ok=True)
NETS = ["DMN", "VN", "Limbic", "Subcort", "FPN", "SMN", "Cerebellum"]
TASKS = ["rest", "movie", "smt"]
BINS = ["Short", "Medium", "Long"]
B = 10000
SEED = 20261202
N_PERM = 100000

d = pd.read_csv(ROOT / "results" / "summary" / "subject_median_vdfc_all_bins.csv")


def spearman_cols(age, X):
    """Spearman rho of age with each column of X; X is (n, k) or (b, n, k)."""
    ra = stats.rankdata(age, axis=-1)
    rx = stats.rankdata(X, axis=-2)
    ra = ra - ra.mean(axis=-1, keepdims=True)
    rx = rx - rx.mean(axis=-2, keepdims=True)
    num = np.einsum("...n,...nk->...k", ra, rx)
    den = np.sqrt((ra ** 2).sum(-1))[..., None] * np.sqrt((rx ** 2).sum(-2))
    return num / den


def bh(p):
    p = np.asarray(p, float)
    o = np.argsort(p)
    q = p[o] * len(p) / np.arange(1, len(p) + 1)
    q = np.minimum(np.minimum.accumulate(q[::-1])[::-1], 1)
    out = np.empty_like(q)
    out[o] = q
    return out


rng = np.random.default_rng(SEED)
rho_rows, omni_rows, pair_rows, lmm_rows = [], [], [], []
rho_table = {}

for wb in BINS:
    for task in TASKS:
        sub = d[(d.task == task) & (d.window_bin == wb)]
        wide = sub.pivot(index="subject_id", columns="network", values="median_vdfc")[NETS]
        meta = sub.drop_duplicates("subject_id").set_index("subject_id").loc[wide.index]
        age = meta.age.to_numpy(float)
        grp = meta.group.to_numpy()
        X = wide.to_numpy(float)
        n = len(age)

        rho = spearman_cols(age, X)
        boot = np.empty((B, len(NETS)))
        for s in range(0, B, 500):
            idx = rng.integers(0, n, size=(min(500, B - s), n))
            boot[s:s + idx.shape[0]] = spearman_cols(age[idx], X[idx])
        zb = np.arctanh(boot)
        z = np.arctanh(rho)
        cov = np.cov(zb, rowvar=False)

        # omnibus Wald test of equal rho
        C = np.hstack([np.eye(len(NETS) - 1), -np.ones((len(NETS) - 1, 1))])
        cz = C @ z
        chi2 = float(cz @ np.linalg.solve(C @ cov @ C.T, cz))
        dfree = len(NETS) - 1
        omni_rows.append({"window_bin": wb, "task": task, "chi2": chi2, "df": dfree,
                          "p": float(stats.chi2.sf(chi2, dfree)),
                          "rho_min": float(rho.min()), "rho_max": float(rho.max()),
                          "network_strongest": NETS[int(np.argmin(rho))],
                          "network_weakest": NETS[int(np.argmax(rho))]})

        # percent change Old vs Young with within-group bootstrap
        iy, io = np.where(grp == "Young")[0], np.where(grp == "Old")[0]
        my, mo = np.median(X[iy], 0), np.median(X[io], 0)
        pct = 100 * (mo - my) / my
        pct_b = np.empty((B, len(NETS)))
        for s in range(0, B, 500):
            m = min(500, B - s)
            by = X[iy][rng.integers(0, len(iy), size=(m, len(iy)))]
            bo = X[io][rng.integers(0, len(io), size=(m, len(io)))]
            yb, ob = np.median(by, 1), np.median(bo, 1)
            pct_b[s:s + m] = 100 * (ob - yb) / yb

        for k, net in enumerate(NETS):
            lo, hi = np.percentile(boot[:, k], [2.5, 97.5])
            plo, phi = np.percentile(pct_b[:, k], [2.5, 97.5])
            rho_rows.append({"window_bin": wb, "task": task, "network": net, "n": n,
                             "rho": float(rho[k]), "rho_ci_low": float(lo), "rho_ci_high": float(hi),
                             "pct_change_old_vs_young": float(pct[k]),
                             "pct_ci_low": float(plo), "pct_ci_high": float(phi)})
        rho_table[(wb, task)] = rho

        # pairwise differences
        prs = []
        for a, b in combinations(range(len(NETS)), 2):
            dz = z[a] - z[b]
            se = float(np.std(zb[:, a] - zb[:, b], ddof=1))
            zstat = dz / se
            dr = boot[:, a] - boot[:, b]
            prs.append({"window_bin": wb, "task": task, "network_a": NETS[a], "network_b": NETS[b],
                        "rho_a": float(rho[a]), "rho_b": float(rho[b]),
                        "delta_rho": float(rho[a] - rho[b]),
                        "delta_rho_ci_low": float(np.percentile(dr, 2.5)),
                        "delta_rho_ci_high": float(np.percentile(dr, 97.5)),
                        "z": float(zstat), "p": float(2 * stats.norm.sf(abs(zstat)))})
        q = bh([r["p"] for r in prs])
        for r, qq in zip(prs, q):
            r["p_fdr"] = float(qq)
        pair_rows += prs

        # LMM robustness check
        long = sub[["subject_id", "age", "network", "median_vdfc"]].copy()
        long["z"] = long.groupby("network").median_vdfc.transform(lambda v: (v - v.mean()) / v.std(ddof=0))
        long["age_z"] = (long.age - long.age.mean()) / long.age.std(ddof=0)
        with warnings.catch_warnings():
            warnings.simplefilter("ignore")
            full = smf.mixedlm("z ~ age_z * C(network)", long, groups=long.subject_id).fit(reml=False)
            red = smf.mixedlm("z ~ age_z + C(network)", long, groups=long.subject_id).fit(reml=False)
        lr = 2 * (full.llf - red.llf)
        lmm_rows.append({"window_bin": wb, "task": task, "lr_chi2": float(lr), "df": dfree,
                         "p": float(stats.chi2.sf(lr, dfree)), "converged_full": bool(full.converged),
                         "converged_reduced": bool(red.converged)})

# Kendall's W of network ranks across tasks (rank 1 = most negative rho)
conc = []
for wb in BINS:
    R = np.vstack([stats.rankdata(rho_table[(wb, t)]) for t in TASKS])  # m x n
    m, k = R.shape

    def kendall_w(R):
        Rj = R.sum(0)
        return 12 * ((Rj - Rj.mean()) ** 2).sum() / (m ** 2 * (k ** 3 - k))

    w = kendall_w(R)
    prng = np.random.default_rng(SEED + 1)
    perm = np.array([kendall_w(np.vstack([prng.permutation(r) for r in R])) for _ in range(N_PERM)])
    mean_rank = R.mean(0)
    conc.append({"window_bin": wb, "kendall_w": float(w), "p_perm": float((1 + (perm >= w).sum()) / (1 + N_PERM)),
                 "n_perm": N_PERM, "mean_rank_order": ", ".join(
                     f"{NETS[i]} {mean_rank[i]:.2f}" for i in np.argsort(mean_rank))})

pd.DataFrame(rho_rows).to_csv(OUT / "network_age_rho_bootstrap.csv", index=False)
pd.DataFrame(omni_rows).to_csv(OUT / "omnibus_heterogeneity_wald.csv", index=False)
pd.DataFrame(pair_rows).to_csv(OUT / "pairwise_network_differences.csv", index=False)
pd.DataFrame(lmm_rows).to_csv(OUT / "lmm_age_by_network.csv", index=False)
pd.DataFrame(conc).to_csv(OUT / "rank_concordance_kendall_w.csv", index=False)
(OUT / "settings.json").write_text(json.dumps({"bootstrap_resamples": B, "seed": SEED, "n_perm_kendall": N_PERM,
                                               "input": "results/summary/subject_median_vdfc_all_bins.csv"}, indent=2))

pd.set_option("display.width", 200)
print(pd.DataFrame(omni_rows).round(4).to_string(index=False))
print(pd.DataFrame(lmm_rows).round(4).to_string(index=False))
print(pd.DataFrame(conc).to_string(index=False))
P = pd.DataFrame(pair_rows)
print(P[P.p_fdr < 0.05].groupby(["window_bin", "task"]).size())
print(P[(P.window_bin == "Short")].sort_values(["task", "p"]).round(4).head(60).to_string(index=False))
