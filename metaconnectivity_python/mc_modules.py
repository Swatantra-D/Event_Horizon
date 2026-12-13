"""
mc_modules.py - dFC modules from meta-connectivity (MC), as in
Lombardo, ..., Battaglia (2020, NeuroImage 222:117155), section 2.9.

* Louvain community detection on the MC matrix, a graph whose nodes are FC
  links, with the "negative_sym" objective of community_louvain.m (Brain
  Connectivity Toolbox, Rubinov & Sporns), copied in dFCwalk-main. The port
  below follows that file line by line.
* The compact MC (L x L, diagonal 1) gives the same modularity as the
  redundant N(N-1) x N(N-1) form used in the paper: the full form is the
  compact form with every link duplicated (i->j, j->i, MC = 1 between the
  copies), which multiplies every term of Q by the same factor.
* Meta-strength of region i in module m (paper, section 2.7):
  sum of MC between all pairs of distinct links incident on i that both
  belong to m (ordered pairs, as in ExtractTrimerStrengths.m).

0-based indices throughout; links follow dw.link_table(n) order.
"""

from __future__ import annotations

import os
import sys
import tempfile
import uuid
from concurrent.futures import ProcessPoolExecutor

import numpy as np
from scipy.optimize import linear_sum_assignment
from sklearn.metrics import adjusted_rand_score, normalized_mutual_info_score

sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
import dfcwalk as dw                                         # noqa: E402

# Desikan-Killiany names of atlas labels 2..35 (left) and 37..70 (right) of
# Desikan_space-MNI152NLin6_res-2x2x2.nii.gz: FreeSurfer aparc order without
# "unknown" (labels 1, 36) and without insula, which has no label in this
# volume. Checked against the label centroids (see README of modules_age).
DK_NAMES = [
    "bankssts", "caudalanteriorcingulate", "caudalmiddlefrontal", "corpuscallosum",
    "cuneus", "entorhinal", "fusiform", "inferiorparietal", "inferiortemporal",
    "isthmuscingulate", "lateraloccipital", "lateralorbitofrontal", "lingual",
    "medialorbitofrontal", "middletemporal", "parahippocampal", "paracentral",
    "parsopercularis", "parsorbitalis", "parstriangularis", "pericalcarine",
    "postcentral", "posteriorcingulate", "precentral", "precuneus",
    "rostralanteriorcingulate", "rostralmiddlefrontal", "superiorfrontal",
    "superiorparietal", "superiortemporal", "supramarginal", "frontalpole",
    "temporalpole", "transversetemporal"]
DK_SHORT = [
    "BSTS", "cACC", "cMFG", "CC", "CUN", "ENT", "FUS", "IPL", "ITG", "ISTC", "LOC",
    "lOFC", "LING", "mOFC", "MTG", "PHG", "PCL", "pOPER", "pORB", "pTRI", "PCAL",
    "postC", "PCC", "preC", "PCUN", "rACC", "rMFG", "SFG", "SPL", "STG", "SMG",
    "FP", "TP", "TTG"]


def region_names(atlas_labels, short=False):
    """'L superiorfrontal' (or 'L SFG') for each atlas label (2..35, 37..70)."""
    names = DK_SHORT if short else DK_NAMES
    out = []
    for lab in np.asarray(atlas_labels).astype(int):
        if 2 <= lab <= 35:
            out.append("L " + names[lab - 2])
        elif 37 <= lab <= 70:
            out.append("R " + names[lab - 37])
        else:
            raise ValueError(f"Atlas label {lab} has no Desikan-Killiany name here.")
    return out


# ---------------------------------------------------------------------------
# Louvain (community_louvain.m)
# ---------------------------------------------------------------------------
def modularity_matrix(W, gamma=1.0, kind="negative_sym"):
    """Objective matrix B of community_louvain.m (already divided by the
    total weight, so Q = sum of B over same-module pairs)."""
    W = np.asarray(W, dtype=np.float64)
    if kind == "negative_sym":                          # in place: ~4 n x n arrays at peak
        B = np.maximum(W, 0.0)
        k0 = B.sum(1)
        neg = np.maximum(-W, 0.0)
        k1 = neg.sum(1)
        s0, s1 = k0.sum(), k1.sum()
        B -= neg                                        # = W0 - W1
        del neg
        B -= gamma * np.outer(k0, k0) / s0
        if s1:
            B += gamma * np.outer(k1, k1) / s1
        B /= s0 + s1
        B += B.T                                        # symmetrize, as community_louvain.m
        B /= 2
        return B
    if kind == "modularity":
        s = W.sum()
        B = (W - gamma * np.outer(W.sum(1), W.sum(0)) / s) / s
    elif kind == "negative_asym":
        W0 = np.where(W > 0, W, 0.0)
        s0 = W0.sum()
        B0 = W0 - gamma * np.outer(W0.sum(1), W0.sum(0)) / s0
        W1 = np.where(W < 0, -W, 0.0)
        s1 = W1.sum()
        B1 = W1 - gamma * np.outer(W1.sum(1), W1.sum(0)) / s1 if s1 else 0.0
        B = B0 / s0 - B1 / (s0 + s1)
    else:
        raise ValueError(f"Unknown objective {kind!r}.")
    return (B + B.T) / 2


def community_louvain(B, rng, M0=None):
    """Port of community_louvain.m for a precomputed objective matrix B.
    Returns (labels 0..K-1, Q). Node-to-module strengths are recomputed with
    bincount instead of kept in Hnm; the moves are the same."""
    B = np.asarray(B, dtype=np.float64)
    n = len(B)
    Mb = np.arange(n) if M0 is None else np.unique(M0, return_inverse=True)[1]
    M = Mb.copy()
    Q0, Q = -np.inf, B[Mb[:, None] == Mb[None, :]].sum()
    Bc, first = B, True
    while Q - Q0 > 1e-10:
        nb, nm = len(Bc), Mb.max() + 1
        diag = Bc.diagonal().copy()
        flag = True
        while flag:                                      # within-level node moves
            flag = False
            for u in rng.permutation(nb):
                ma = Mb[u]
                h = np.bincount(Mb, weights=Bc[u], minlength=nm)
                dQ = h - h[ma] + diag[u]
                dQ[ma] = 0
                mb = int(dQ.argmax())
                if dQ[mb] > 1e-10:
                    flag = True
                    Mb[u] = mb
        Mb = np.unique(Mb, return_inverse=True)[1]
        M = Mb.copy() if first else Mb[M]
        first = False
        k = Mb.max() + 1
        P = np.zeros((nb, k))
        P[np.arange(nb), Mb] = 1.0
        Bc = P.T @ Bc @ P                                 # pool modules into nodes
        Mb = np.arange(k)
        Q0, Q = Q, np.trace(Bc)
    return M, float(Q)


def modularity_q(B, labels):
    """Q of a given partition for objective matrix B."""
    labels = np.asarray(labels)
    P = np.zeros((len(labels), labels.max() + 1))
    P[np.arange(len(labels)), labels] = 1.0
    return float(np.einsum("am,ab,bm->", P, B, P))


_WORKER_B = {}


def limit_threads():
    """Process-pool initializer: one BLAS thread per worker process."""
    from threadpoolctl import threadpool_limits
    _WORKER_B["_limit"] = threadpool_limits(1)


def _louvain_batch(args):
    path, seeds = args
    if path not in _WORKER_B:
        for k in [k for k in _WORKER_B if k != "_limit"]:
            del _WORKER_B[k]
        _WORKER_B[path] = np.load(path)
    B = _WORKER_B[path]
    out = []
    for s in seeds:
        m, q = community_louvain(B, np.random.default_rng(s))
        out.append((m.astype(np.int16), q))
    return out


class LouvainRunner:
    """Many independent Louvain runs on one matrix, spread over processes.
    Run r of a call with `seed` uses rng seed (seed, r), so results do not
    depend on n_jobs."""

    def __init__(self, n_jobs=None, tmp_dir=None):
        self.n_jobs = n_jobs or max(1, (os.cpu_count() or 2) - 2)
        self.pool, self.tmp = None, None
        if self.n_jobs > 1:
            self.tmp = tempfile.mkdtemp(prefix="louvain_", dir=tmp_dir)
            self.pool = ProcessPoolExecutor(self.n_jobs, initializer=limit_threads)

    def run(self, B, n_runs, seed):
        """Returns (labels (n_runs, n) int16, Q (n_runs,))."""
        seeds = [(int(seed), r) for r in range(n_runs)]
        if self.pool is None:
            res = [(m.astype(np.int16), q) for m, q in
                   (community_louvain(B, np.random.default_rng(s)) for s in seeds)]
        else:
            path = os.path.join(self.tmp, uuid.uuid4().hex + ".npy")
            np.save(path, np.asarray(B, dtype=np.float64))
            size = max(1, int(np.ceil(n_runs / (4 * self.n_jobs))))
            batches = [(path, seeds[k:k + size]) for k in range(0, n_runs, size)]
            res = [r for out in self.pool.map(_louvain_batch, batches) for r in out]
            os.remove(path)
        return np.stack([m for m, _ in res]), np.array([q for _, q in res])

    def close(self):
        if self.pool is None:
            return
        self.pool.shutdown()
        for p in os.listdir(self.tmp):
            os.remove(os.path.join(self.tmp, p))
        os.rmdir(self.tmp)


def group_partition(mc, gamma, n_runs, reps, seed, runner=None):
    """Modules of one (group-mean) MC: n_runs Louvain runs, then consensus.
    Returns (labels, Q of each run). Single-process unless a runner is given."""
    own = runner is None
    runner = LouvainRunner(1) if own else runner
    parts, q = runner.run(modularity_matrix(mc, gamma), n_runs, seed)
    labels, _ = consensus_partition(parts, runner, reps=reps, seed=seed)
    if own:
        runner.close()
    return labels, q


# ---------------------------------------------------------------------------
# Many runs -> one partition
# ---------------------------------------------------------------------------
def agreement(parts):
    """Fraction of runs in which each pair of nodes shares a module."""
    parts = np.asarray(parts)
    R, n = parts.shape
    H = np.concatenate([np.eye(p.max() + 1, dtype=np.float32)[p] for p in parts], axis=1)
    return (H @ H.T).astype(np.float64) / R


def canonical(labels):
    """Relabel modules in order of first appearance (to compare partitions)."""
    _, first, inv = np.unique(labels, return_index=True, return_inverse=True)
    rank = np.empty(len(first), dtype=int)
    rank[np.argsort(first)] = np.arange(len(first))
    return rank[inv]


def consensus_partition(parts, runner, tau=0.5, reps=100, seed=0, max_iter=50):
    """Consensus clustering (Lancichinetti & Fortunato 2012), as
    consensus_und.m of the BCT: threshold the agreement matrix at tau, run
    Louvain (classic modularity) `reps` times on it, and repeat with the new
    agreement matrix until all runs return the same partition.
    Returns (labels, n_iterations)."""
    d = agreement(parts)
    n = d.shape[0]
    for it in range(1, max_iter + 1):
        dt = np.where(d >= tau, d, 0.0)
        np.fill_diagonal(dt, 0.0)
        if not dt.any():
            return np.arange(n), it
        ci, _ = runner.run(modularity_matrix(dt, 1.0, kind="modularity"), reps, seed=seed * 1000 + it)
        c0 = canonical(ci[0])
        if all(np.array_equal(c0, canonical(c)) for c in ci[1:]):
            return c0, it
        d = agreement(ci)
    raise RuntimeError(f"Consensus not reached in {max_iter} iterations.")


def pairwise_ari(parts, max_pairs=20000, seed=0):
    """Mean ARI between runs (on a random subset of pairs if there are many)."""
    parts = np.asarray(parts)
    R = len(parts)
    pairs = [(a, b) for a in range(R) for b in range(a + 1, R)]
    if len(pairs) > max_pairs:
        rng = np.random.default_rng(seed)
        pairs = [pairs[k] for k in rng.choice(len(pairs), max_pairs, replace=False)]
    return float(np.mean([adjusted_rand_score(parts[a], parts[b]) for a, b in pairs]))


# ---------------------------------------------------------------------------
# Comparing partitions
# ---------------------------------------------------------------------------
def order_by_size(labels):
    """Relabel so that module 0 is the largest."""
    labels = np.asarray(labels)
    sizes = np.bincount(labels)
    rank = np.empty_like(sizes)
    rank[np.argsort(-sizes, kind="stable")] = np.arange(len(sizes))
    return rank[labels]


def match_to_reference(ref, part, min_size=0):
    """Relabel `part` so that its modules carry the label of the reference
    module they overlap most (Hungarian assignment = minimum Hamming distance,
    as in the paper). Modules of `part` smaller than min_size (fragments) are
    left out of the assignment. Unmatched modules get labels K_ref, K_ref+1, ...
    Returns (relabelled part, overlap matrix ref x part)."""
    ref, part = np.asarray(ref), np.asarray(part)
    Kr, Kp = ref.max() + 1, part.max() + 1
    C = np.zeros((Kr, Kp), dtype=int)
    np.add.at(C, (ref, part), 1)
    big = np.flatnonzero(np.bincount(part, minlength=Kp) >= max(min_size, 1))
    rows, cols = linear_sum_assignment(-C[:, big])
    new = -np.ones(Kp, dtype=int)
    new[big[cols]] = rows
    extra = [c for c in range(Kp) if new[c] < 0]
    for k, c in enumerate(sorted(extra, key=lambda c: -C[:, c].sum())):
        new[c] = Kr + k
    return new[part], C


def partition_similarity(a, b):
    return {"ari": float(adjusted_rand_score(a, b)),
            "nmi": float(normalized_mutual_info_score(a, b))}


def dice_per_module(ref, part, K):
    """Dice overlap of module k in ref and in part (after matching)."""
    out = np.full(K, np.nan)
    for k in range(K):
        a, b = ref == k, part == k
        if a.any() or b.any():
            out[k] = 2 * (a & b).sum() / (a.sum() + b.sum())
    return out


# ---------------------------------------------------------------------------
# Module descriptors
# ---------------------------------------------------------------------------
def incident_links(n):
    """(n, n-1) stream indices of the links incident on each region."""
    out = np.zeros((n, n - 1), dtype=int)
    for i in range(n):
        others = np.r_[0:i, i + 1:n]
        out[i] = dw.stream_index(np.full(n - 1, i), others, n)
    return out


def meta_strength(mc, labels, K, n, inc=None):
    """(n, K) meta-strength of each region within each module, and (n,)
    total meta-strength (all incident link pairs, any module).
    mc: (L, L) compact MC; labels: (L,) module of each link."""
    inc = incident_links(n) if inc is None else inc
    sub = np.asarray(mc, dtype=np.float64)[inc[:, :, None], inc[:, None, :]]  # (n, n-1, n-1)
    idx = np.arange(n - 1)
    sub[:, idx, idx] = 0.0
    E = np.zeros(inc.shape + (K,))
    E[np.arange(n)[:, None], np.arange(n - 1)[None, :], np.asarray(labels)[inc]] = 1.0
    ms = np.einsum("iam,iab,ibm->im", E, sub, E)
    return ms, sub.sum(axis=(1, 2))


def module_reach(labels, K, n):
    """(K, n) number of links of module k incident on each region."""
    links = dw.link_table(n)
    R = np.zeros((K, n), dtype=int)
    np.add.at(R, (labels, links[:, 0]), 1)
    np.add.at(R, (labels, links[:, 1]), 1)
    return R


def block_means(mc, labels, K):
    """(K, K) mean MC between links of module a and module b (self pairs
    excluded on the diagonal)."""
    labels = np.asarray(labels)
    P = np.zeros((len(labels), K))
    P[np.arange(len(labels)), labels] = 1.0
    m = np.asarray(mc, dtype=np.float64)
    S = P.T @ m @ P
    size = P.sum(0)
    S[np.diag_indices(K)] -= m.diagonal() @ P            # drop the 1s on the diagonal
    cnt = np.outer(size, size) - np.diag(size)
    with np.errstate(invalid="ignore", divide="ignore"):
        return S / cnt


def partition_q(mc, labels, K, gamma):
    """Q (negative_sym) of a fixed partition on one MC matrix, without
    building the n x n objective matrix."""
    labels = np.asarray(labels)
    P = np.zeros((len(labels), K))
    P[np.arange(len(labels)), labels] = 1.0
    W = np.asarray(mc, dtype=np.float64)
    W0 = np.where(W > 0, W, 0.0)
    W1 = np.where(W < 0, -W, 0.0)
    s0, s1 = W0.sum(), W1.sum()
    k0, k1 = W0.sum(1) @ P, W1.sum(1) @ P
    q0 = np.trace(P.T @ W0 @ P) - gamma * (k0 @ k0) / s0
    q1 = (np.trace(P.T @ W1 @ P) - gamma * (k1 @ k1) / s1) if s1 else 0.0
    return float((q0 - q1) / (s0 + s1))


def modular_speeds(stream, labels, K, vstep):
    """Median dFC speed of each module's sub-stream (paper, section 2.10):
    1 - corr(FC_m(t), FC_m(t + vstep)) over the links of module m, as
    dw.dfc_speeds (which only accepts whole-brain streams)."""
    labels = np.asarray(labels)
    out = np.full(K, np.nan)
    for k in range(K):
        s = np.asarray(stream, dtype=np.float64)[:, labels == k]
        if s.shape[1] < 2 or len(s) <= vstep:
            continue
        z = (s - s.mean(1, keepdims=True)) / s.std(1, keepdims=True)
        r = np.einsum("ij,ij->i", z[:-vstep], z[vstep:]) / s.shape[1]
        out[k] = np.median(1.0 - np.clip(r, -1.0, 1.0))
    return out
