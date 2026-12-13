"""Per-subject median vdFC of the 7 networks for Medium and Long windows (Python).

The MATLAB thesis run computed W = 3..30 TR only, so the Long bin (rest/SMT 31-107 TR,
movie 25-85 TR, as in the thesis whole-brain analysis) never existed for subnetworks.
This script computes Medium (to validate against MATLAB) and Long with the same algorithm
as size_matched_null.py (dFC-walk: Pearson FC in windows sliding by 1 TR, lower triangle,
speed = 1 - corr(FC_t, FC_t+1), NaN -> 0, median over all speeds pooled across the bin).

Output: results/summary/subject_median_vdfc_all_bins.csv
        (MATLAB Short + Medium rows, plus Python Long rows; same columns as
         subject_median_vdfc_long.csv) and results/summary/extend_windows_validation.json
Run with the natem311 env:  python -I extend_windows.py
"""
import json
import os
import re
from multiprocessing import Pool
from pathlib import Path

import numpy as np
import pandas as pd
import scipy.io as sio
from numpy.lib.stride_tricks import sliding_window_view

ROOT = Path(__file__).resolve().parents[2]
TS_DIR = Path("C:/Datasets/Main/sumans_data")
FILES = {"rest": ("timeseries_115_suman_rst_dtd_bp_214928012026.mat", "time_series_data_rst_dtd"),
         "movie": ("timeseries_115_suman_movie_dtd_bp_214928012026.mat", "time_series_data_movie_dtd"),
         "smt": ("timeseries_115_suman_smt_dtd_bp_214928012026.mat", "time_series_data_smt_dtd")}
BINS = {"Medium": {"rest": range(9, 31), "smt": range(9, 31), "movie": range(7, 25)},
        "Long": {"rest": range(31, 108), "smt": range(31, 108), "movie": range(25, 86)}}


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
        nets[m.group(1)] = np.array(idx) - 1
    return nets


def speeds(ts, W):
    win = sliding_window_view(ts, W, axis=0)
    win = win - win.mean(-1, keepdims=True)
    win = win / np.sqrt((win ** 2).sum(-1, keepdims=True))
    C = np.einsum("fiw,fjw->fij", win, win)
    ti, tj = np.tril_indices(ts.shape[1], -1)
    V = C[:, ti, tj]
    V = V - V.mean(-1, keepdims=True)
    V = V / np.sqrt((V ** 2).sum(-1, keepdims=True))
    return np.nan_to_num(1 - (V[:-1] * V[1:]).sum(-1), nan=0.0)


def subject(args):
    ts, nets, windows = args
    out = {}
    with np.errstate(invalid="ignore", divide="ignore"):
        for name, idx in nets.items():
            out[name] = float(np.median(np.concatenate([speeds(ts[:, idx], W) for W in windows])))
    return out


def main():
    nets = parse_networks()
    ref = pd.read_csv(ROOT / "results/summary/subject_median_vdfc_long.csv")
    meta = ref[(ref.task == "rest") & (ref.window_bin == "Short") & (ref.network == "DMN")][["subject_id", "age", "group"]]
    rows, validation = [], {}
    for task, (fname, key) in FILES.items():
        X = sio.loadmat(TS_DIR / fname)[key]
        subs = [np.asarray(X[i], float) for i in range(X.shape[0])]
        for bin_name, wins in BINS.items():
            w = list(wins[task])
            with Pool(max(1, os.cpu_count() - 4)) as pool:
                res = pool.map(subject, [(ts, nets, w) for ts in subs], chunksize=8)
            for net in nets:
                vals = np.array([r[net] for r in res])
                if bin_name == "Medium":
                    mat = ref[(ref.task == task) & (ref.window_bin == "Medium") & (ref.network == net)].median_vdfc.to_numpy()
                    validation[f"{task}/{net}"] = float(np.max(np.abs(vals - mat)))
                else:
                    rows.append(meta.assign(task=task, window_bin="Long", network=net,
                                            windows_TR=f"{w[0]}-{w[-1]}", median_vdfc=vals, n_speed_values=np.nan))
            print(task, bin_name, "done", flush=True)
    allb = pd.concat([ref] + rows, ignore_index=True)
    allb.to_csv(ROOT / "results/summary/subject_median_vdfc_all_bins.csv", index=False)
    (ROOT / "results/summary/extend_windows_validation.json").write_text(json.dumps(
        {"medium_python_vs_matlab_max_abs_diff": validation, "max": max(validation.values())}, indent=2))
    print("max |python - matlab| (Medium):", max(validation.values()))


if __name__ == "__main__":
    main()
