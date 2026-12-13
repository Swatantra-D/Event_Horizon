"""Check which atlas order the thesis ("suman") ROI time series follow.

1. Raw files (C:/Datasets/Main/camcan_preproc_data_suman/*_sorted.mat) have 116 columns.
   Find the columns that are NaN, and confirm that the 115-ROI file equals the raw data
   with that column removed (so indices below it are unchanged).
2. Compare group-mean resting FC between column blocks whose anatomy differs between
   AAL (116, Tzourio-Mazoyer 2002) and AAL2 (120, Rolls 2015). High FC between blocks
   that are neighbours in AAL but unrelated in AAL2 identifies the AAL order.

Output: ../../results/summary/atlas_order_check.json
Run with the natem311 env:  python -I check_atlas_order.py
"""
import json
from pathlib import Path

import numpy as np
import scipy.io as sio

ROOT = Path(__file__).resolve().parents[2]
RAW = Path("C:/Datasets/Main/camcan_preproc_data_suman")
TS115 = Path("C:/Datasets/Main/sumans_data")

out = {}
raw = sio.loadmat(RAW / "rest_sorted.mat")["rest_sorted"]
ts115 = sio.loadmat(TS115 / "timeseries_115_suman_rst.mat")["time_series_data_rst"]
out["n_subjects"] = int(raw.shape[0])
out["raw_shapes"] = sorted({str(np.asarray(raw[i, 1]).shape) for i in range(raw.shape[0])})

nan_cols = set()
all_match = True
for i in range(raw.shape[0]):
    t = np.asarray(raw[i, 1], float)
    nan_cols |= set((np.where(np.isnan(t).any(0))[0] + 1).tolist())
    s = np.asarray(ts115[i, 0], float)
    if s.shape != (t.shape[0], 115) or not np.allclose(s, np.delete(t, 108, 1), equal_nan=True):
        all_match = False
out["raw_columns_with_nan_1based"] = sorted(int(c) for c in nan_cols)
out["ts115_equals_raw_minus_col109_all_subjects"] = all_match

# group-mean FC (Fisher z averaged), columns are raw 1-based numbers (col 109 removed before FC)
F = np.zeros((115, 115))
for i in range(raw.shape[0]):
    t = np.delete(np.asarray(raw[i, 1], float), 108, 1)
    F += np.arctanh(np.clip(np.corrcoef(t.T), -0.999, 0.999))
F = np.tanh(F / raw.shape[0])


def block(a, b):
    return float(F[np.ix_([x - 1 for x in a], [x - 1 for x in b])].mean())


tests = [
    ("1,2 vs 57,58", [1, 2], [57, 58], "Precentral vs Postcentral", "Precentral vs Occipital_Inf"),
    ("43-46 vs 47-52", [43, 44, 45, 46], [47, 48, 49, 50, 51, 52],
     "Calcarine+Cuneus vs Lingual+Occipital_Sup", "ParaHippocampal+Amygdala vs Calcarine+Cuneus+Lingual"),
    ("67,68 vs 35,36", [67, 68], [35, 36], "Precuneus vs Cingulum_Post", "SupraMarginal vs Cingulate_Ant"),
    ("91-94 vs 95-108", [91, 92, 93, 94], list(range(95, 109)),
     "Cerebellum Crus1/2 vs other cerebellum", "Temporal_Pole_Mid+Temporal_Inf vs cerebellum"),
    ("101-108 vs 95-100", list(range(101, 109)), list(range(95, 101)),
     "cerebellum vs cerebellum (reference)", "cerebellum vs cerebellum (reference)"),
]
out["fc_tests"] = [
    {"columns": n, "mean_fc": round(block(a, b), 3), "if_AAL116": l1, "if_AAL2": l2}
    for n, a, b, l1, l2 in tests
]

dest = ROOT / "results" / "summary" / "atlas_order_check.json"
dest.write_text(json.dumps(out, indent=2))
print(json.dumps(out, indent=2))
