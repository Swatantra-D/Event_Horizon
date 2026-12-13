"""Check what filtering the *_dtd_bp_214928012026 time series actually carry.

detrend_data.ipynb (saved state) calls nilearn.signal.clean(detrend=True, high_pass=0.008)
with no low-pass, although the files are named "bp". This script measures, per task, the
share of spectral power below 0.008 Hz and above 0.1 Hz in the raw and the cleaned series.
Output: ../../results/summary/filtering_check.json
"""
import json
from pathlib import Path

import numpy as np
import scipy.io as sio

ROOT = Path(__file__).resolve().parents[2]
RAW = Path("C:/Datasets/Main/camcan_preproc_data_suman")
CLEAN = Path("C:/Datasets/Main/sumans_data")
spec = {"rest": (1.97, "rest_sorted", "timeseries_115_suman_rst_dtd_bp_214928012026.mat", "time_series_data_rst_dtd"),
        "movie": (2.47, "movie_sorted", "timeseries_115_suman_movie_dtd_bp_214928012026.mat", "time_series_data_movie_dtd"),
        "smt": (1.97, "smt_sorted", "timeseries_115_suman_smt_dtd_bp_214928012026.mat", "time_series_data_smt_dtd")}


def shares(ts, tr):
    ts = ts - ts.mean(0)
    p = np.abs(np.fft.rfft(ts, axis=0)) ** 2
    f = np.fft.rfftfreq(ts.shape[0], tr)
    tot = p[1:].sum()
    return float(p[1:][f[1:] < 0.008].sum() / tot), float(p[f > 0.1].sum() / tot)


out = {}
for task, (tr, rawname, cleanfile, key) in spec.items():
    raw = sio.loadmat(RAW / f"{rawname}.mat")[rawname]
    cl = sio.loadmat(CLEAN / cleanfile)[key]
    cl = [np.asarray(cl[i], float) for i in range(cl.shape[0])] if cl.dtype != object else [np.asarray(x, float) for x in cl.ravel()]
    r_lo, r_hi, c_lo, c_hi = [], [], [], []
    for i in range(len(cl)):
        a, b = shares(np.delete(np.asarray(raw[i, 1], float), 108, 1), tr)
        c, d = shares(cl[i], tr)
        r_lo.append(a); r_hi.append(b); c_lo.append(c); c_hi.append(d)
    out[task] = {"tr_s": tr, "n_subjects": len(cl), "n_timepoints": int(cl[0].shape[0]), "n_rois": int(cl[0].shape[1]),
                 "raw_power_below_0.008Hz": float(np.median(r_lo)), "clean_power_below_0.008Hz": float(np.median(c_lo)),
                 "raw_power_above_0.1Hz": float(np.median(r_hi)), "clean_power_above_0.1Hz": float(np.median(c_hi))}
(ROOT / "results/summary/filtering_check.json").write_text(json.dumps(out, indent=2))
print(json.dumps(out, indent=2))
