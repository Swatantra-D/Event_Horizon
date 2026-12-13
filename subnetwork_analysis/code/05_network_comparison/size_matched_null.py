"""Size-matched null for the network differences in age-related vdFC slowing (Short windows).

Networks differ in size (10-18 ROIs). To check that the network differences are not a
size effect, vdFC is recomputed for ROI sets of matched size:
  * real   : the 7 thesis networks (validates this reimplementation against the MATLAB medians)
  * random : 200 random ROI sets of each size 10, 12, 14, 18, drawn from AAL 1-108
  * within : 100 random 10-ROI subsamples of each network larger than 10 ROIs
vdFC follows dFC-walk exactly: Pearson FC in windows of W TR sliding by 1 TR, lower-triangle
vector, speed = 1 - corr(FC_t, FC_t+1), NaN speeds set to 0 (as in vdfc_extraction_sub_networks.m),
per-subject median of all speeds pooled over the Short windows (rest/SMT 3-8 TR, movie 3-6 TR).

Output (Short):  results/network_comparison/size_null/medians_<task>.npy, subsets.csv, validation.json
Output (Medium): results/network_comparison/size_null/medians_<task>_Medium.npy, subsets_Medium.csv,
                 validation_Medium.json, progress_Medium.log
Run with the natem311 env:
    python -I size_matched_null.py            # Short windows, 200 random sets/size, 100 within/network
    python -I size_matched_null.py Medium     # Medium windows, 100 random sets/size, 100 within (Cerebellum only)
Both use all but 4 cores. Results do not depend on the speed-ups (pair indexing, BLAS FC).
"""
import os
import sys
for _v in ["OMP_NUM_THREADS", "OPENBLAS_NUM_THREADS", "MKL_NUM_THREADS"]:
    os.environ.setdefault(_v, "1")
import json
import re
import time
from multiprocessing import Pool
from pathlib import Path

import numpy as np
import pandas as pd
import scipy.io as sio
from numpy.lib.stride_tricks import sliding_window_view

ROOT = Path(__file__).resolve().parents[2]
OUT = ROOT / "results" / "network_comparison" / "size_null"
TS_DIR = Path("C:/Datasets/Main/sumans_data")
BIN = sys.argv[1] if len(sys.argv) > 1 else "Short"
WINDOWS = {"Short": {"rest": range(3, 9), "movie": range(3, 7), "smt": range(3, 9)},
           "Medium": {"rest": range(9, 31), "movie": range(7, 25), "smt": range(9, 31)}}[BIN]
SUFFIX = "" if BIN == "Short" else f"_{BIN}"
TASKS = {"rest": ("timeseries_115_suman_rst_dtd_bp_214928012026.mat", "time_series_data_rst_dtd", WINDOWS["rest"]),
         "movie": ("timeseries_115_suman_movie_dtd_bp_214928012026.mat", "time_series_data_movie_dtd", WINDOWS["movie"]),
         "smt": ("timeseries_115_suman_smt_dtd_bp_214928012026.mat", "time_series_data_smt_dtd", WINDOWS["smt"])}
SEED = 20261203
N_RANDOM = 200 if BIN == "Short" else 100
N_WITHIN = 100
WITHIN_NETS = None if BIN == "Short" else ["Cerebellum"]
SIZES = [10, 12, 14, 18]


def parse_networks():
    src = (ROOT / "code/02_extract_subnetwork_vdfc/vdfc_extraction_sub_networks.m").read_text()
    nets = {}
    for m in re.finditer(r"^subnetworks\.(\w+)\s*=\s*([^;]+);", src, re.M):
        idx = []
        for part in m.group(2).strip().strip("[]").split(","):
            part = part.strip()
            if ":" in part:
                a, b = part.split(":")
                idx += list(range(int(a), int(b) + 1))
            elif part:
                idx.append(int(part))
        nets[m.group(1)] = idx
    return nets


def build_subsets():
    rng = np.random.default_rng(SEED)
    rows = []
    for name, idx in parse_networks().items():
        rows.append(("real", name, name, idx))
    for s in SIZES:
        for r in range(N_RANDOM):
            rows.append(("random", f"rand{s}_{r:03d}", "", sorted(rng.choice(np.arange(1, 109), s, replace=False).tolist())))
    for name, idx in parse_networks().items():
        if len(idx) > 10 and (WITHIN_NETS is None or name in WITHIN_NETS):
            for r in range(N_WITHIN):
                rows.append(("within", f"{name}_sub10_{r:03d}", name, sorted(rng.choice(idx, 10, replace=False).tolist())))
    return pd.DataFrame(rows, columns=["type", "name", "parent", "aal_idx"]).assign(size=lambda d: d.aal_idx.apply(len))


def window_fc(ts, W):
    """F x N x N Pearson FC for windows of length W sliding by 1."""
    win = sliding_window_view(ts, W, axis=0)            # F x N x W
    win = win - win.mean(-1, keepdims=True)
    win = win / np.sqrt((win ** 2).sum(-1, keepdims=True))
    return win @ win.transpose(0, 2, 1)


def speeds_for_group(C, idx):
    """C: F x N x N; idx: R x s (0-based). Returns (F-1) x R speeds."""
    s = idx.shape[1]
    N = C.shape[1]
    ti, tj = np.tril_indices(s, -1)
    lin = idx[:, ti] * N + idx[:, tj]                    # R x L linear pair indices
    V = C.reshape(C.shape[0], -1)[:, lin]                # F x R x L
    V = V - V.mean(-1, keepdims=True)
    V = V / np.sqrt((V ** 2).sum(-1, keepdims=True))
    sp = 1 - (V[:-1] * V[1:]).sum(-1)
    return np.nan_to_num(sp, nan=0.0)


def subject_medians(args):
    ts, windows, groups = args                           # groups: list of (cols, R x s array)
    n_sub = sum(len(c) for c, _ in groups)
    pooled = [[] for _ in range(n_sub)]
    with np.errstate(invalid="ignore", divide="ignore"):
        for W in windows:
            C = window_fc(ts, W)
            for cols, idx in groups:
                sp = speeds_for_group(C, idx)
                for j, c in enumerate(cols):
                    pooled[c].append(sp[:, j])
    return np.array([np.median(np.concatenate(p)) for p in pooled])


def main():
    OUT.mkdir(parents=True, exist_ok=True)
    log = open(OUT / f"progress{SUFFIX}.log", "a", buffering=1)
    log.write(f"{time.strftime('%H:%M:%S')} start bin={BIN}\n")
    subsets = build_subsets()
    subsets.assign(aal_idx=subsets.aal_idx.apply(lambda v: " ".join(map(str, v)))).to_csv(OUT / f"subsets{SUFFIX}.csv", index=False)
    groups = []
    for s, g in subsets.groupby("size"):
        groups.append((g.index.to_list(), np.array(g.aal_idx.to_list()) - 1))  # AAL k -> column k-1 (k <= 108)

    ref = pd.read_csv(ROOT / "results/summary/subject_median_vdfc_long.csv")
    validation = {}
    for task, (fname, key, windows) in TASKS.items():
        X = sio.loadmat(TS_DIR / fname)[key]
        subjects = [np.asarray(X[i], float) for i in range(X.shape[0])]
        with Pool(max(1, os.cpu_count() - 4)) as pool:
            res = pool.map(subject_medians, [(ts, list(windows), groups) for ts in subjects], chunksize=8)
        M = np.vstack(res)                               # subjects x subsets
        np.save(OUT / f"medians_{task}{SUFFIX}.npy", M)
        log.write(f"{time.strftime('%H:%M:%S')} {task} done\n")
        r = ref[(ref.task == task) & (ref.window_bin == BIN)]
        diffs = {}
        for i, row in subsets[subsets.type == "real"].iterrows():
            mat = r[r.network == row["name"]].median_vdfc.to_numpy()
            diffs[row["name"]] = float(np.max(np.abs(M[:, i] - mat)))
        validation[task] = {"max_abs_diff_vs_matlab": diffs, "n_subjects": int(M.shape[0])}
        log.write(f"  max |python - matlab|: {max(diffs.values()):.2e}\n")
    (OUT / f"validation{SUFFIX}.json").write_text(json.dumps(validation, indent=2))
    log.write(f"{time.strftime('%H:%M:%S')} finished\n")


if __name__ == "__main__":
    main()
