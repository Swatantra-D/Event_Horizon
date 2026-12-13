#!/usr/bin/env python
"""
verify_outputs.py - check the outputs of camcan_fc_dfc_mc.py.

1. Integrity: every chunk file opens, is flagged complete, has the expected
   subjects (manifest order) and window groups, and the FC in the chunks
   equals <task>_fc_all_subjects.h5.
2. Correctness: for a few subjects per task, every stored quantity is
   recomputed from the input .mat with plain np.corrcoef loops (no dfcwalk)
   and compared with what is stored.

python verify_outputs.py [--out F:\\connectivity_dsk] [--subjects 0 233 466]
"""

from __future__ import annotations

import argparse
import os
import sys

import h5py
import numpy as np
import pandas as pd

sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
from camcan_fc_dfc_mc import (DEFAULT_OUT, DEFAULT_TS, TASKS, Z_CLIP,  # noqa: E402
                              read_mc, task_files)

TOL_R, TOL_Z = 1e-6, 1e-5            # float32 storage of values in [-1, 1] / [-8.4, 8.4]


def check_integrity(out, man):
    ok = True
    for task in TASKS:
        files = task_files(out, task)
        rows = man[man.task == task]
        ids, fc_chunks = [], []
        for p in files:
            with h5py.File(p, "r") as f:
                ok &= bool(f.attrs["complete"])
                ids += list(f["subject_ids"].asstr()[:])
                fc_chunks.append(f["fc/raw"][:])
                for w in ("W20s", "W40s", "W60s"):
                    n = f[w].attrs["n_frames"]
                    ok &= f[f"{w}/dfc_stream/raw"].shape[1:] == (n, 2278)
                    ok &= not np.isnan(f[f"{w}/mc"][-1]).any()
        with h5py.File(os.path.join(out, task, f"{task}_fc_all_subjects.h5"), "r") as f:
            same_fc = np.array_equal(np.concatenate(fc_chunks), f["fc/raw"][:])
            same_ids = list(f["subject_ids"].asstr()[:]) == ids
        order = ids == rows.subject_id.tolist()
        partial = [p for p in os.listdir(os.path.join(out, task)) if p.endswith(".partial.h5")]
        print(f"[integrity] {task}: {len(files)} files, {len(ids)} subjects, manifest order {order}, "
              f"fc_all identical {same_fc and same_ids}, partial files {partial}")
        ok &= order and same_fc and same_ids and not partial and len(ids) == len(rows)
    return ok


def brute_force(out, man, task, pos):
    """Recompute everything for manifest row `pos` of `task` and compare."""
    r = man[man.task == task].iloc[pos]
    path, i = os.path.join(out, r.file), int(r.index_in_file)
    with h5py.File(path, "r") as f:
        s_in = int(f["subject_index"][i])
        labels = f["region_atlas_labels"][:]
        links = f["link_table"][:]
        stored = {"fc": f["fc/raw"][i], "fcz": f["fc/z"][i]}
        wins = {w: (int(f[w].attrs["window_tr"]), {k: f[f"{w}/{k}"][i] for k in
                    ("dfc_stream/raw", "dfc_stream/z", "dfc_matrix", "dfc_speed", "dfc_speed_median")})
                for w in ("W20s", "W40s", "W60s")}
        sid = f["subject_ids"].asstr()[i]
    with h5py.File(DEFAULT_TS, "r") as f:                     # (N, T, S) as seen by h5py
        ts = np.asarray(f["aligned_timeseries/" + TASKS[task][0]][:, :, s_in], dtype=float).T
    ts = ts[:, labels - 1]
    T, N = ts.shape

    def z(x):
        return np.arctanh(np.clip(x, -Z_CLIP, Z_CLIP))

    fc = np.corrcoef(ts.T)
    fcz = z(fc)
    np.fill_diagonal(fcz, 0)
    err = {"fc": np.abs(stored["fc"] - fc).max(), "fc_z": np.abs(stored["fcz"] - fcz).max()}
    for w, (W, st) in wins.items():
        F = T - W + 1
        stream = np.array([np.corrcoef(ts[k:k + W].T)[links[:, 0], links[:, 1]] for k in range(F)])
        speed = np.array([1 - np.corrcoef(stream[k], stream[k + W])[0, 1] for k in range(F - W)])
        mc = np.corrcoef(stream.T)
        err[f"{w} stream"] = np.abs(st["dfc_stream/raw"] - stream).max()
        err[f"{w} stream_z"] = np.abs(st["dfc_stream/z"] - z(stream)).max()
        err[f"{w} dfc"] = np.abs(st["dfc_matrix"] - np.corrcoef(stream)).max()
        err[f"{w} speed"] = np.abs(st["dfc_speed"] - speed).max()
        err[f"{w} median"] = abs(st["dfc_speed_median"] - np.median(speed))
        err[f"{w} mc"] = np.abs(read_mc(path, w, index=i) - mc).max()
    worst_r = max(v for k, v in err.items() if not k.endswith("_z"))
    worst_z = max(v for k, v in err.items() if k.endswith("_z"))
    ok = worst_r < TOL_R and worst_z < TOL_Z
    print(f"[values] {task} {sid} (manifest row {pos}): max |diff| r-scale {worst_r:.1e}, "
          f"z-scale {worst_z:.1e}  {'OK' if ok else 'FAIL'}")
    return ok


def main(argv=None):
    p = argparse.ArgumentParser(description=__doc__, formatter_class=argparse.RawDescriptionHelpFormatter)
    p.add_argument("--out", default=DEFAULT_OUT)
    p.add_argument("--subjects", type=int, nargs="+", default=[0, 233, 466],
                   help="manifest rows (per task) to recompute")
    a = p.parse_args(argv)
    man = pd.read_csv(os.path.join(a.out, "manifest.csv"))
    ok = check_integrity(a.out, man)
    for task in TASKS:
        for pos in a.subjects:
            ok &= brute_force(a.out, man, task, pos)
    print("[verify] ALL OK" if ok else "[verify] PROBLEMS FOUND")
    return 0 if ok else 1


if __name__ == "__main__":
    sys.exit(main())
