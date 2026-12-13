"""Does the task change how much each network slows with age? (Short, Medium and Long windows)

Same subjects did rest, movie and SMT (same order in all files), so subjects are resampled
jointly across tasks and networks. For each network: delta = rho(task) - rho(rest), with
bootstrap 95% CI and Wald p (Fisher z, bootstrap SE). Omnibus network x task test: Wald chi2
that delta is equal across the 7 networks (df = 6), separately for movie-rest and SMT-rest.
Positive delta = weaker age effect than at rest.

Output: results/network_comparison/task_modulation.csv, task_modulation_omnibus.csv
Run with the natem311 env:  python -I task_modulation.py
"""
from pathlib import Path

import numpy as np
import pandas as pd
from scipy import stats

ROOT = Path(__file__).resolve().parents[2]
OUT = ROOT / "results" / "network_comparison"
NETS = ["DMN", "VN", "Limbic", "Subcort", "FPN", "SMN", "Cerebellum"]
TASKS = ["rest", "movie", "smt"]
B, SEED = 10000, 20261204

d_all = pd.read_csv(ROOT / "results/summary/subject_median_vdfc_all_bins.csv")
rows, omni = [], []
C = np.hstack([np.eye(6), -np.ones((6, 1))])


def rho(age, X):
    ra = stats.rankdata(age, axis=-1)
    rx = stats.rankdata(X, axis=-3)
    ra = ra - ra.mean(-1, keepdims=True)
    rx = rx - rx.mean(-3, keepdims=True)
    num = np.einsum("...n,...ntk->...tk", ra, rx)
    den = np.sqrt((ra ** 2).sum(-1))[..., None, None] * np.sqrt((rx ** 2).sum(-3))
    return num / den


for b_i, wb in enumerate(["Short", "Medium", "Long"]):
    d = d_all[d_all.window_bin == wb]
    ids = d[(d.task == "rest") & (d.network == "DMN")].subject_id.to_numpy()
    age = d[(d.task == "rest") & (d.network == "DMN")].age.to_numpy(float)
    X = np.stack([d[(d.task == t)].pivot(index="subject_id", columns="network", values="median_vdfc").loc[ids, NETS].to_numpy()
                  for t in TASKS], axis=1)                   # subjects x tasks x networks
    n = len(age)
    r0 = rho(age, X)
    rng = np.random.default_rng(SEED + b_i)
    boot = np.empty((B, 3, 7))
    for s in range(0, B, 250):
        idx = rng.integers(0, n, size=(min(250, B - s), n))
        boot[s:s + idx.shape[0]] = rho(age[idx], X[idx])
    z0, zb = np.arctanh(r0), np.arctanh(boot)
    for ti, t in enumerate(TASKS[1:], start=1):
        dz = z0[ti] - z0[0]
        dzb = zb[:, ti] - zb[:, 0]
        dr = boot[:, ti] - boot[:, 0]
        part = []
        for k, net in enumerate(NETS):
            se = dzb[:, k].std(ddof=1)
            part.append({"window_bin": wb, "contrast": f"{t}-rest", "network": net, "rho_rest": r0[0, k],
                         "rho_task": r0[ti, k], "delta_rho": r0[ti, k] - r0[0, k],
                         "ci_low": np.percentile(dr[:, k], 2.5), "ci_high": np.percentile(dr[:, k], 97.5),
                         "p": 2 * stats.norm.sf(abs(dz[k] / se))})
        pv = np.array([x["p"] for x in part])
        o = np.argsort(pv)
        q = pv[o] * 7 / np.arange(1, 8)
        q = np.minimum(np.minimum.accumulate(q[::-1])[::-1], 1)
        qq = np.empty(7)
        qq[o] = q
        for x, qv in zip(part, qq):
            x["p_fdr"] = qv
        rows += part
        cov = np.cov(dzb, rowvar=False)
        chi2 = float((C @ dz) @ np.linalg.solve(C @ cov @ C.T, C @ dz))
        omni.append({"window_bin": wb, "contrast": f"{t}-rest", "chi2": chi2, "df": 6, "p": stats.chi2.sf(chi2, 6)})

R = pd.DataFrame(rows)
R.to_csv(OUT / "task_modulation.csv", index=False)
pd.DataFrame(omni).to_csv(OUT / "task_modulation_omnibus.csv", index=False)
print(pd.DataFrame(omni).to_string(index=False))
print(R[R.window_bin == "Medium"].round(4).to_string(index=False))
