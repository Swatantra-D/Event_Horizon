#!/usr/bin/env python
"""
verify_modules.py - check the outputs of camcan_mc_modules_age.py against
independent brute-force code on the real data.

1. Group means: group_mc.h5 equals the mean of the subjects' MC (re-read).
2. Modules: labels are a partition of the 2278 links; the stored Q of each
   group equals sum_ab B_ab [same module] with B built from the definition
   (positive and negative parts, as community_louvain.m 'negative_sym').
   Meta-strength of a few regions equals the double loop of the paper on
   the full directed-link MC.
3. Subjects: for a few subjects (all ages), within/between-module MC, Q,
   meta-strength and modular speed are recomputed with plain loops and
   np.corrcoef on the stored dFC stream.

python verify_modules.py [--out F:\\connectivity_dsk\\modules_age] [--tasks rest movie]
"""

from __future__ import annotations

import argparse
import os
import sys

import h5py
import numpy as np
import pandas as pd

sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
import dfcwalk as dw                                         # noqa: E402
from camcan_mc_modules_age import (DEFAULT_DATA, DEFAULT_OUT, GROUPS, N_REGIONS,  # noqa: E402
                                   load_h5, unpack)

TOL = 1e-6


def q_bruteforce(mc, lab, gamma):
    W = mc.astype(np.float64)
    W0, W1 = np.clip(W, 0, None), np.clip(-W, 0, None)
    s0, s1 = W0.sum(), W1.sum()
    k0, k1 = W0.sum(1), W1.sum(1)
    same = lab[:, None] == lab[None, :]
    q0 = (W0[same]).sum() - gamma * sum(k0[lab == m].sum() ** 2 for m in np.unique(lab)) / s0
    q1 = (W1[same]).sum() - gamma * sum(k1[lab == m].sum() ** 2 for m in np.unique(lab)) / s1
    return (q0 - q1) / (s0 + s1)


def ms_bruteforce(mc, lab, i, m, n=N_REGIONS):
    """Paper: sum over k != l of MC_ik,il, both links in module m (full form)."""
    full = dw.mc_compact_to_full(mc)
    s = 0.0
    for k in range(n):
        for l in range(n):
            if len({i, k, l}) < 3:
                continue
            if lab[dw.stream_index(i, k, n)] == m and lab[dw.stream_index(i, l, n)] == m:
                s += full[dw.mc_index(i, k, n), dw.mc_index(i, l, n)]
    return s


def check_task(out, data, task, subj_rows):
    pre = os.path.join(out, task, f"{task}_W20s_")
    ok = True
    s = pd.read_csv(pre + "subjects.csv")
    gm = load_h5(pre + "group_mc.h5")
    mods = load_h5(pre + "modules.h5")
    gamma = float(mods["attrs"]["gamma"])
    L = dw.n_links(N_REGIONS)
    # 1. group mean of the young group, re-read subject by subject
    acc = np.zeros(dw.n_links(L))
    rows = s[s.group == "young"]
    for r in rows.itertuples():
        with h5py.File(os.path.join(data, r.file), "r") as f:
            acc += f["W20s/mc"][r.index_in_file]
    err = np.abs(acc / len(rows) - gm["young"]).max()
    ok &= err < TOL
    print(f"[{task}] young group mean vs re-read subjects: max |diff| {err:.1e}")
    # 2. partitions, Q, meta-strength
    for g in ["pooled"] + GROUPS:
        lab = mods[f"{g}/labels"].astype(int)
        mc = unpack(gm[g])
        good = lab.shape == (L,) and lab.min() >= 0
        dq = abs(q_bruteforce(mc, lab, gamma) - mods[f"{g}/Q"])
        k = int(np.bincount(lab).argmax())
        i = int(np.argmax(mods[f"{g}/meta_strength"][:, k]))
        dms = abs(ms_bruteforce(mc, lab, i, k) - mods[f"{g}/meta_strength"][i, k])
        ok &= good and dq < TOL and dms < 1e-6 * max(1, abs(mods[f"{g}/meta_strength"][i, k]))
        print(f"[{task}] {g}: labels ok {good}, |dQ| {dq:.1e}, meta-strength of region {i} in M{k + 1}: "
              f"|diff| {dms:.1e}")
    # 3. subject measures
    sub = load_h5(pre + "subject_metrics.h5")
    ref = mods["pooled/labels"].astype(int)
    K = int(sub["attrs"]["K"])
    W = int(sub["attrs"]["speed_vstep_tr"])
    for pos in subj_rows:
        r = s.iloc[pos]
        with h5py.File(os.path.join(data, r.file), "r") as f:
            mc = unpack(f["W20s/mc"][r.index_in_file])
            stream = f["W20s/dfc_stream/raw"][r.index_in_file].astype(np.float64)
        errs = []
        for a in range(K):
            for b in range(K):
                ia, ib = np.flatnonzero(ref == a), np.flatnonzero(ref == b)
                blk = mc[np.ix_(ia, ib)]
                mean = (blk.sum() - (len(ia) if a == b else 0)) / (len(ia) * len(ib) - (len(ia) if a == b else 0))
                errs.append(abs(mean - sub["block_means"][pos, a, b]))
        errs.append(abs(q_bruteforce(mc, ref, gamma) - sub["q"][pos]))
        for k in range(K):
            x = stream[:, ref == k]
            v = [1 - np.corrcoef(x[t], x[t + W])[0, 1] for t in range(len(x) - W)]
            errs.append(abs(np.median(v) - sub["modular_speed"][pos, k]))
        k = int(np.argmax(sub["meta_strength"][pos].sum(0)))
        i = int(np.argmax(sub["meta_strength"][pos][:, k]))
        errs.append(abs(ms_bruteforce(mc, ref, i, k) - sub["meta_strength"][pos, i, k]) /
                    max(1, abs(sub["meta_strength"][pos, i, k])))
        e = max(errs)
        ok &= e < TOL
        print(f"[{task}] subject {r.subject_id} (age {r.age:g}): max |diff| over block means, Q, "
              f"modular speeds, meta-strength {e:.1e}")
    return ok


def main(argv=None):
    p = argparse.ArgumentParser(description=__doc__, formatter_class=argparse.RawDescriptionHelpFormatter)
    p.add_argument("--out", default=DEFAULT_OUT)
    p.add_argument("--data", default=DEFAULT_DATA)
    p.add_argument("--tasks", nargs="+", default=["rest", "movie"])
    p.add_argument("--subjects", type=int, nargs="+", default=[0, 233, 466])
    a = p.parse_args(argv)
    ok = all([check_task(a.out, a.data, t, a.subjects) for t in a.tasks])
    print("[verify] ALL OK" if ok else "[verify] PROBLEMS FOUND")
    return 0 if ok else 1


if __name__ == "__main__":
    sys.exit(main())
