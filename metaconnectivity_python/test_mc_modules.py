#!/usr/bin/env python
"""
test_mc_modules.py - checks of mc_modules.py against brute-force loops and
the definitions of Lombardo et al. (2020).

python test_mc_modules.py
"""

from __future__ import annotations

import os
import sys

import numpy as np

sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
import dfcwalk as dw                                         # noqa: E402
import mc_modules as mm                                      # noqa: E402

RNG = np.random.default_rng(0)


def planted(n=120, k=4, p_in=0.6, noise=0.25):
    """Signed graph with k planted modules."""
    truth = np.repeat(np.arange(k), n // k)
    W = RNG.normal(0, noise, (n, n))
    W[truth[:, None] == truth[None, :]] += p_in
    W = (W + W.T) / 2
    np.fill_diagonal(W, 1.0)
    return W, truth


def small_mc(n=9, T=200, W=15):
    ts = RNG.standard_normal((T, n)).cumsum(0) + RNG.standard_normal((T, n)) * 3
    stream = dw.ts2dfc_stream(ts, W, 1)
    return dw.dfc_stream2mc(stream, form="compact"), stream


def test_louvain_planted():
    W, truth = planted()
    for s in range(5):
        lab, q = mm.community_louvain(mm.modularity_matrix(W, 1.0), np.random.default_rng(s))
        assert mm.partition_similarity(lab, truth)["ari"] == 1.0
        assert abs(q - mm.modularity_q(mm.modularity_matrix(W, 1.0), lab)) < 1e-10


def test_modularity_matrix_negative_sym():
    """In-place negative_sym equals the formula of community_louvain.m."""
    W, _ = planted(60, 3, 0.3, 0.5)
    for g in (0.7, 1.0, 1.2):
        W0, W1 = np.where(W > 0, W, 0), np.where(W < 0, -W, 0)
        s0, s1 = W0.sum(), W1.sum()
        B0 = W0 - g * np.outer(W0.sum(1), W0.sum(0)) / s0
        B1 = W1 - g * np.outer(W1.sum(1), W1.sum(0)) / s1
        B = (B0 / (s0 + s1) - B1 / (s0 + s1))
        assert np.allclose(mm.modularity_matrix(W, g), (B + B.T) / 2, atol=1e-15)


def test_q_compact_equals_full():
    mc, _ = small_mc()
    lab = RNG.integers(0, 4, len(mc))
    full = dw.mc_compact_to_full(mc)
    idx = dw.mc_to_stream_index(9)
    for g in (0.8, 1.0, 1.3):
        qc = mm.modularity_q(mm.modularity_matrix(mc, g), lab)
        qf = mm.modularity_q(mm.modularity_matrix(full, g), lab[idx])
        assert abs(qc - qf) < 1e-12, (qc, qf)
        assert abs(mm.partition_q(mc, lab, 4, g) - qc) < 1e-12


def test_meta_strength_paper_definition():
    """MC(i) = sum over pairs of distinct links (i,k), (i,l) in module m of
    MC_ik,il, computed on the full directed-link MC of dFCstream2MC.m."""
    n = 9
    mc, _ = small_mc(n)
    K = 3
    lab = RNG.integers(0, K, len(mc))
    full = dw.mc_compact_to_full(mc)
    ms, tot = mm.meta_strength(mc, lab, K, n)
    for i in range(n):
        for m in range(K):
            s = 0.0
            for k in range(n):
                for l in range(n):
                    if len({i, k, l}) < 3:
                        continue
                    a, b = dw.mc_index(i, k, n), dw.mc_index(i, l, n)
                    if lab[dw.stream_index(i, k, n)] == m and lab[dw.stream_index(i, l, n)] == m:
                        s += full[a, b]
            assert abs(ms[i, m] - s) < 1e-10
        assert abs(tot[i] - ms[i].sum() - sum(
            full[dw.mc_index(i, k, n), dw.mc_index(i, l, n)] for k in range(n) for l in range(n)
            if len({i, k, l}) == 3 and lab[dw.stream_index(i, k, n)] != lab[dw.stream_index(i, l, n)])) < 1e-10


def test_block_means_and_reach():
    n = 9
    mc, _ = small_mc(n)
    K = 3
    lab = RNG.integers(0, K, len(mc))
    bm = mm.block_means(mc, lab, K)
    for a in range(K):
        for b in range(K):
            ia, ib = np.flatnonzero(lab == a), np.flatnonzero(lab == b)
            vals = [mc[x, y] for x in ia for y in ib if x != y]
            assert abs(bm[a, b] - np.mean(vals)) < 1e-12
    reach = mm.module_reach(lab, K, n)
    links = dw.link_table(n)
    for m in range(K):
        for i in range(n):
            assert reach[m, i] == sum(1 for l, (x, y) in enumerate(links) if lab[l] == m and i in (x, y))


def test_modular_speed():
    _, stream = small_mc()
    lab = RNG.integers(0, 3, stream.shape[1])
    sp = mm.modular_speeds(stream, lab, 3, 15)
    for m in range(3):
        s = stream[:, lab == m]
        v = [1 - np.corrcoef(s[t], s[t + 15])[0, 1] for t in range(len(s) - 15)]
        assert abs(sp[m] - np.median(v)) < 1e-10
    one = mm.modular_speeds(stream, np.zeros(stream.shape[1], int), 1, 15)[0]
    assert abs(one - dw.dfc_speeds(stream, 15)[0]) < 1e-12        # one module = global speed


def test_matching_agreement_consensus():
    truth = np.repeat(np.arange(5), 20)
    perm = np.array([3, 0, 4, 1, 2])
    part = perm[truth]
    m, _ = mm.match_to_reference(truth, part)
    assert (m == truth).all()
    extra = part.copy()
    extra[:5] = 7                                   # a sixth module
    m, _ = mm.match_to_reference(truth, np.unique(extra, return_inverse=True)[1])
    assert set(np.unique(m)) == set(range(6)) and (m[5:] == truth[5:]).all()
    frag = truth.copy()
    frag[frag == 2] = 0                                  # module 2 disappears...
    frag[40] = 9                                         # ...and a 1-link fragment sits inside it
    m, _ = mm.match_to_reference(truth, np.unique(frag, return_inverse=True)[1], min_size=10)
    assert m[40] >= 5 and not (m == 2).any()             # the fragment does not take label 2
    parts = np.stack([truth, part, truth, np.roll(truth, 3)])
    D = mm.agreement(parts)
    for i in range(0, 100, 7):
        for j in range(0, 100, 11):
            assert abs(D[i, j] - np.mean([p[i] == p[j] for p in parts])) < 1e-12
    runner = mm.LouvainRunner(1)
    c, _ = mm.consensus_partition(np.stack([truth, part, perm[perm[truth]]]), runner, reps=10)
    runner.close()
    assert mm.partition_similarity(c, truth)["ari"] == 1.0


def test_parallel_runner_matches_serial():
    W, _ = planted(80, 4, 0.3, 0.4)
    B = mm.modularity_matrix(W, 1.0)
    serial = mm.LouvainRunner(1).run(B, 6, seed=3)
    par = mm.LouvainRunner(3)
    try:
        parallel = par.run(B, 6, seed=3)
    finally:
        par.close()
    assert (serial[0] == parallel[0]).all() and np.allclose(serial[1], parallel[1])


def test_permutation_table():
    """p = (1 + #null <= observed) / (1 + #finite null); a statistic that is
    NaN in every observed repeat gets p = NaN and no FDR q."""
    from camcan_mc_modules_age import PAIRS, permutation_table
    null = np.linspace(0, 1, 100)
    data = {}
    for ga, gb in PAIRS:
        key = f"{ga}_vs_{gb}"
        for stat in ("ari", "nmi"):
            data[f"{key}/{stat}/observed"], data[f"{key}/{stat}/null"] = np.full(10, 0.05), null
        for stat in ("dice", "hub_corr"):
            o = np.tile([0.05, 0.5, np.nan], (10, 1))
            o[3, 1] = np.nan                                   # one undefined repeat is ignored
            data[f"{key}/{stat}/observed"], data[f"{key}/{stat}/null"] = o, np.tile(null[:, None], 3)
    df = permutation_table(data)
    r = df[(df.pair == "young_vs_old") & (df.stat == "ari")].iloc[0]
    assert np.isclose(r.p, (1 + 5) / 101)                      # null values 0, 1/99, ..., 4/99 are <= 0.05
    r = df[(df.pair == "young_vs_old") & (df.stat == "hub_corr")].set_index("module")
    assert np.isclose(r.loc["M1", "p"], 6 / 101) and np.isclose(r.loc["M2", "p"], 51 / 101)
    assert np.isclose(r.loc["M2", "observed"], 0.5)
    assert np.isnan(r.loc["M3", "p"]) and np.isnan(r.loc["M3", "q_fdr"]) and np.isfinite(r.loc["M2", "q_fdr"])


def test_region_names():
    names = mm.region_names([2, 5, 33, 35, 37, 70])
    assert names == ["L bankssts", "L corpuscallosum", "L frontalpole", "L transversetemporal",
                     "R bankssts", "R transversetemporal"]


if __name__ == "__main__":
    tests = [v for k, v in sorted(globals().items()) if k.startswith("test_")]
    for t in tests:
        t()
        print(f"[ok] {t.__name__}")
    print(f"{len(tests)}/{len(tests)} tests passed")
