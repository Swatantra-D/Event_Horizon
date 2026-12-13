#!/usr/bin/env python
"""
camcan_fc_dfc_mc.py - static FC, sliding-window dFC and meta-connectivity (MC)
for every subject and task of the Cam-CAN Desikan time-series file
TS_Dsk_common_subjects_motion_excluded.mat (MATLAB v7.3, read with h5py).

Input (MATLAB names)
--------------------
aligned_timeseries.rest_ts / smt_ts / movie_ts   (S, T, N) single, N = 70 atlas labels
aligned_timeseries.subject_ids                   (S, 1) string  (decoded from MCOS)
aligned_timeseries.age                           (1, S)
Gender comes from subID_<task>_dsk_*_with_Metadata.csv in the same folder;
the script stops if the ages there differ from the ages in the .mat
(that would mean the subject order is not the one assumed).

Settings
--------
* Atlas labels 1 and 36 (0-based columns 0 and 35) are dropped by default, as
  in vdfc_extractionRD.m: they are the two large non-cortical "unknown"
  parcels (centroids MNI (-18,-10,1) and (24,-8,3)). N = 68, L = 2278 links.
* Windows ~20, 40, 60 s rounded to whole TRs, window step (lag) = 1 TR:
      rest, smt  TR 1.97 s -> W = 10, 20, 30 TR (19.7, 39.4, 59.1 s)
      movie      TR 2.47 s -> W =  8, 16, 24 TR (19.8, 39.5, 59.3 s)
  The same W is used for the dFC stream and the MC (MC = correlation between
  the frame-by-frame time courses of every pair of links of that stream).
* Fisher z = arctanh(clip(r, +-(1 - 1e-7))), so |z| <= 8.4; the FC diagonal
  is set to z = 0. FC and dFC stream are saved raw and z; the dFC matrix,
  speeds and MC are raw only. MC is computed from the raw (r) stream.

Output (--out)
--------------
<task>/<task>_fc_all_subjects.h5      subject_ids, age, gender, fc/raw, fc/z (all subjects)
<task>/<task>_chunk<k>of<K>.h5        --chunk-size subjects per file:
    subject_ids (S_c,) str     age (S_c,)     gender (S_c,) str     subject_index (S_c,)
    region_atlas_labels (N,)   region_centroids_mni (N, 3)
    link_table (L, 2)          regions (i, j), i<j, of link l = stream column l = MC row l
    fc/raw, fc/z               (S_c, N, N)
    W<sec>s/dfc_stream/raw     (S_c, F, L)   frame f = window of TRs [f, f+W)
    W<sec>s/dfc_stream/z       (S_c, F, L)
    W<sec>s/dfc_matrix         (S_c, F, F)   corr(FC(f1), FC(f2))
    W<sec>s/dfc_speed          (S_c, F-W)    1 - corr(FC(f), FC(f+W)) (non-overlapping)
    W<sec>s/dfc_speed_median   (S_c,)
    W<sec>s/mc                 (S_c, L(L-1)/2)  compact MC, strict upper triangle in
                               np.triu_indices(L, 1) order; read with read_mc()
    group attrs: window_tr, window_sec, lag_tr, n_frames, tr_sec
manifest.csv                           task, subject_id, age, gender, file, index_in_file
meta.json                              parameters, windows, regions, exclusions

Reading
-------
    from camcan_fc_dfc_mc import read_mc, task_files
    for path in task_files(out_dir, "rest"):
        mc = read_mc(path, "W20s", index=0)                 # (L, L), one subject
        mc_full = read_mc(path, "W20s", index=0, form="full")  # (N(N-1), N(N-1))

Full documentation (methods, storage, use for neural networks): README.md in
the output folder; checks: verify_outputs.py, test_readme_snippets.py.

Example
-------
python camcan_fc_dfc_mc.py                                   # all defaults
python camcan_fc_dfc_mc.py --tasks rest --max-subjects 3 --out test_out
"""

from __future__ import annotations

import argparse
import glob
import json
import os
import sys
import time
import warnings

import h5py
import numpy as np
import pandas as pd

sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
import dfcwalk as dw                                         # noqa: E402

DEFAULT_TS = r"C:\Datasets\Main\TS_p25ai0202\time_series_1\TS_Dsk_common_subjects_motion_excluded.mat"
DEFAULT_ATLAS = r"C:\Datasets\Main\atlases_andmasks\Desikan_space-MNI152NLin6_res-2x2x2.nii.gz"
DEFAULT_OUT = r"F:\connectivity_dsk"

# task -> (field of aligned_timeseries, TR in s); TRs from conn_*_batch.m
TASKS = {"rest": ("rest_ts", 1.97), "smt": ("smt_ts", 1.97), "movie": ("movie_ts", 2.47)}
Z_CLIP = 1.0 - 1e-7


# ---------------------------------------------------------------------------
# Loading
# ---------------------------------------------------------------------------
def decode_matlab_strings(f, ds) -> list:
    """MATLAB `string` arrays are opaque MCOS objects in v7.3 files. The
    variable holds [0xDD000000, 2, 1, 1, object_id, class_id]; the data is
    cell object_id + 1 of #subsystem#/MCOS, a uint64 vector
    [version, ndims, dims..., n_chars of each string..., UTF-16 code units]."""
    ref = np.asarray(ds).ravel()
    if ref.size != 6 or ref[0] != 0xDD000000:
        raise ValueError(f"{ds.name} is not a MATLAB string object.")
    raw = np.asarray(f[f["#subsystem#/MCOS"][0, int(ref[4]) + 1]]).ravel().astype(np.uint64)
    nd = int(raw[1])
    n = int(np.prod(raw[2:2 + nd]))
    lens = raw[2 + nd:2 + nd + n].astype(int)
    chars = raw[2 + nd + n:].view(np.uint16)
    if lens.sum() > chars.size:
        raise ValueError(f"Could not decode the strings of {ds.name}.")
    out, o = [], 0
    for k in lens:
        out.append(chars[o:o + k].tobytes().decode("utf-16-le"))
        o += k
    return out


def load_dataset(path, tasks):
    """Return ids, age, {task: (S, T, N) float64}, exclusion lists."""
    with h5py.File(path, "r") as f:
        g = f["aligned_timeseries"]
        ids = decode_matlab_strings(f, g["subject_ids"])
        age = np.asarray(g["age"], dtype=float).ravel()
        # h5py reverses MATLAB's axis order: (N, T, S) -> (S, T, N)
        ts = {t: np.asarray(g[TASKS[t][0]], dtype=np.float64).transpose(2, 1, 0) for t in tasks}
        excluded = {"any_task": decode_matlab_strings(f, f["excluded_subject_ids"])}
        for t in f["excluded_by_task"]:
            excluded[t] = decode_matlab_strings(f, f["excluded_by_task"][t])
    S = len(ids)
    if len(set(ids)) != S or age.size != S:
        raise ValueError(f"{len(set(ids))} unique ids, {age.size} ages for {S} subjects.")
    for t, x in ts.items():
        if x.shape[0] != S:
            raise ValueError(f"{t}: {x.shape[0]} subjects in the time series, {S} ids.")
    return ids, age, ts, excluded


def load_gender(ids, age, data_dir):
    """Gender from the *_with_Metadata.csv files; also checks their ages."""
    files = sorted(glob.glob(os.path.join(data_dir, "subID_*_dsk_*_with_Metadata.csv")))
    if not files:
        raise FileNotFoundError(f"No subID_*_dsk_*_with_Metadata.csv in {data_dir}.")
    m = pd.concat([pd.read_csv(p, dtype={"subject_id": str}) for p in files])
    m = m.drop_duplicates(["subject_id", "gender_text", "age"])
    dup = m["subject_id"][m["subject_id"].duplicated()].tolist()
    if dup:
        raise ValueError(f"Metadata files disagree on gender/age for {dup[:5]}.")
    m = m.set_index("subject_id").reindex(ids)
    missing = m.index[m["gender_text"].isna()].tolist()
    if missing:
        warnings.warn(f"No gender for {len(missing)} subject(s): {missing[:5]}; stored as ''.")
    if not np.allclose(m["age"].to_numpy(float), age, equal_nan=True):
        raise ValueError("Ages in the metadata csv differ from the .mat: subject order mismatch.")
    return m["gender_text"].fillna("").str.upper().tolist(), files


def atlas_centroids(path, labels):
    """MNI centroid of each atlas label. Assumes column k of the time series is
    atlas label k + 1 (NiftiLabelsMasker sorts labels; all 70 are present)."""
    nan = np.full((len(labels), 3), np.nan)
    if not path or not os.path.exists(path):
        print(f"[atlas] {path} not found; centroids set to NaN")
        return nan
    import nibabel as nib
    img = nib.load(path)
    d = np.asarray(img.dataobj).astype(int)
    for k, lab in enumerate(labels):
        vox = np.argwhere(d == lab)
        if len(vox):
            nan[k] = nib.affines.apply_affine(img.affine, vox).mean(axis=0)
    return nan


# ---------------------------------------------------------------------------
# Connectivity
# ---------------------------------------------------------------------------
def fisher_z(r):
    return np.arctanh(np.clip(r, -Z_CLIP, Z_CLIP))


def fc_pair(ts):
    """(N, N) Pearson FC and its Fisher z (diagonal z = 0)."""
    fc = dw.ts2fc(ts)
    z = fisher_z(fc)
    np.fill_diagonal(z, 0.0)
    return fc, z


def window_connectivity(ts, windows, lag):
    """Per window W (TRs): stream (F, L), dFC matrix (F, F), speeds (F - W,)
    and packed compact MC (L(L-1)/2,)."""
    out = {}
    for W, stream in dw.ts2dfc_streams(ts, windows, lag=lag):     # stream (F, L), r
        if not np.isfinite(stream).all():
            warnings.warn(f"W={W}: {np.isnan(stream).sum()} NaN entries in the dFC stream.")
        typ, speed = dw.dfc_speeds(stream, vstep=W)
        mc = dw.dfc_stream2mc(stream, form="compact", dtype=np.float32)
        out[W] = {"stream": stream, "dfc": dw.dfc_stream2dfc(stream),
                  "speed": speed, "speed_median": typ, "mc": dw.matrix2vec(mc)}
    return out


# ---------------------------------------------------------------------------
# Writing
# ---------------------------------------------------------------------------
def _strings(f, name, values):
    f.create_dataset(name, data=np.array(values, dtype=object), dtype=h5py.string_dtype())


def _subject_info(f, sel, ids, age, gender, info):
    _strings(f, "subject_ids", [ids[s] for s in sel])
    f["age"] = age[sel]
    _strings(f, "gender", [gender[s] for s in sel])
    f["subject_index"] = np.asarray(sel)                       # row in the input file
    f["region_atlas_labels"] = info["atlas_labels"]
    f["region_centroids_mni"] = info["centroids"]
    f["link_table"] = dw.link_table(info["N"])


def write_fc_all(path, task, ts_all, ids, age, gender, info):
    sel = np.arange(len(ids))
    pairs = [fc_pair(ts_all[s]) for s in sel]
    with h5py.File(path, "w") as f:
        f.attrs.update(task=task, tr_sec=TASKS[task][1])
        _subject_info(f, sel, ids, age, gender, info)
        f["fc/raw"] = np.stack([p[0] for p in pairs]).astype(np.float32)
        f["fc/z"] = np.stack([p[1] for p in pairs]).astype(np.float32)


def write_chunk(path, task, sel, ts_all, ids, age, gender, info, wins, cfg):
    """One chunk file, filled one subject at a time (RAM ~ one subject)."""
    tmp = path[:-3] + ".partial.h5"
    S, N, L = len(sel), info["N"], info["L"]
    T = ts_all.shape[1]
    lag = cfg["lag"]
    comp = {} if cfg["compress"] == "none" else (
        {"compression": "gzip", "compression_opts": 1, "shuffle": True}
        if cfg["compress"] == "gzip" else {"compression": "lzf", "shuffle": True})

    def new(name, shape):
        return f.create_dataset(name, shape=shape, dtype="f4", chunks=(1,) + shape[1:], **comp)

    with h5py.File(tmp, "w") as f:
        f.attrs.update(task=task, tr_sec=TASKS[task][1], n_timepoints=T, lag_tr=lag,
                       mc_packing="strict upper triangle of (L, L), np.triu_indices(L, 1)",
                       fisher_z_clip=Z_CLIP, complete=False)
        _subject_info(f, sel, ids, age, gender, info)
        fc_raw, fc_z = new("fc/raw", (S, N, N)), new("fc/z", (S, N, N))
        ds = {}
        for name, W, sec in wins:
            F = dw.n_frames(T, W, lag)
            g = f.create_group(name)
            g.attrs.update(window_tr=W, window_sec=W * TASKS[task][1], window_sec_requested=sec,
                           lag_tr=lag, n_frames=F, tr_sec=TASKS[task][1], speed_vstep_tr=W)
            ds[W] = {"raw": new(f"{name}/dfc_stream/raw", (S, F, L)),
                     "z": new(f"{name}/dfc_stream/z", (S, F, L)),
                     "dfc": new(f"{name}/dfc_matrix", (S, F, F)),
                     "speed": new(f"{name}/dfc_speed", (S, F - W)),
                     "speed_median": g.create_dataset("dfc_speed_median", shape=(S,), dtype="f4"),
                     "mc": new(f"{name}/mc", (S, L * (L - 1) // 2))}

        for k, s in enumerate(sel):
            ts = ts_all[s]
            fc_raw[k], fc_z[k] = fc_pair(ts)
            for W, r in window_connectivity(ts, [w[1] for w in wins], lag).items():
                d = ds[W]
                d["raw"][k] = r["stream"]
                d["z"][k] = fisher_z(r["stream"])
                d["dfc"][k] = r["dfc"]
                d["speed"][k] = r["speed"]
                d["speed_median"][k] = r["speed_median"]
                d["mc"][k] = r["mc"]
        f.attrs["complete"] = True
    os.replace(tmp, path)


def _is_complete(path):
    try:
        with h5py.File(path, "r") as f:
            return bool(f.attrs.get("complete", False))
    except OSError:
        return False


# ---------------------------------------------------------------------------
# Reading helpers (import these in downstream code)
# ---------------------------------------------------------------------------
def task_files(out_dir, task) -> list:
    """Chunk files of one task, in subject order."""
    return sorted(glob.glob(os.path.join(out_dir, task, f"{task}_chunk*of*.h5")))


def read_subjects(path) -> pd.DataFrame:
    with h5py.File(path, "r") as f:
        return pd.DataFrame({"subject_id": f["subject_ids"].asstr()[:],
                             "age": f["age"][:], "gender": f["gender"].asstr()[:]})


def read_mc(path, window, index=None, form="compact"):
    """MC of one subject (index int) or of all subjects in the file (None).
    form='compact' -> (L, L); 'full' -> (N(N-1), N(N-1)), the redundant
    directed-link form of dFCstream2MC.m (the 600x600 MC of 25 ROIs in
    Bhavna et al. 2025 is this form)."""
    with h5py.File(path, "r") as f:
        packed = f[f"{window}/mc"][slice(None) if index is None else index]
    mc = dw.vec2matrix(packed, diag=1.0)
    if form == "full":
        mc = dw.mc_compact_to_full(mc) if mc.ndim == 2 else \
            np.stack([dw.mc_compact_to_full(m) for m in mc])
    return mc


# ---------------------------------------------------------------------------
# Main
# ---------------------------------------------------------------------------
def build_parser():
    p = argparse.ArgumentParser(
        description="FC / dFC / meta-connectivity for the Cam-CAN Desikan tasks.",
        formatter_class=argparse.RawDescriptionHelpFormatter, epilog=__doc__)
    p.add_argument("--ts", default=DEFAULT_TS, help="TS_Dsk_common_subjects_motion_excluded.mat")
    p.add_argument("--data-dir", help="folder with the *_with_Metadata.csv files (default: --ts folder)")
    p.add_argument("--atlas", default=DEFAULT_ATLAS, help="atlas NIfTI, for region centroids")
    p.add_argument("--out", default=DEFAULT_OUT)
    p.add_argument("--tasks", nargs="+", choices=list(TASKS), default=list(TASKS))
    p.add_argument("--window-sec", type=float, nargs="+", default=[20, 40, 60],
                   help="window lengths in s, rounded to whole TRs per task")
    p.add_argument("--lag", type=int, default=1, help="window step in TRs")
    p.add_argument("--drop-regions", type=int, nargs="*", default=[0, 35],
                   help="0-based columns to remove (default atlas labels 1, 36); "
                        "give the flag with no values to keep all")
    p.add_argument("--chunk-size", type=int, default=25, help="subjects per chunk file")
    p.add_argument("--compress", choices=["none", "lzf", "gzip"], default="none")
    p.add_argument("--max-subjects", type=int, help="only the first n subjects (testing)")
    p.add_argument("--overwrite", action="store_true", help="redo finished chunk files")
    return p


def main(argv=None):
    a = build_parser().parse_args(argv)
    t0 = time.time()
    os.makedirs(a.out, exist_ok=True)

    ids, age, ts, excluded = load_dataset(a.ts, a.tasks)
    gender, meta_files = load_gender(ids, age, a.data_dir or os.path.dirname(a.ts))
    if a.max_subjects:
        ids, age, gender = ids[:a.max_subjects], age[:a.max_subjects], gender[:a.max_subjects]
        ts = {t: x[:a.max_subjects] for t, x in ts.items()}
    S = len(ids)

    N0 = next(iter(ts.values())).shape[2]
    kept = np.setdiff1d(np.arange(N0), a.drop_regions)
    for t in ts:
        ts[t] = ts[t][:, :, kept]
        if not np.isfinite(ts[t]).all() or (np.ptp(ts[t], axis=1) == 0).any():
            warnings.warn(f"{t}: NaN or constant regions; their correlations will be NaN.")
    N, L = len(kept), dw.n_links(len(kept))
    info = {"N": N, "L": L, "atlas_labels": kept + 1,
            "centroids": atlas_centroids(a.atlas, kept + 1)}
    print(f"[load] {S} subjects, tasks {a.tasks}, N={N} (dropped columns "
          f"{sorted(set(a.drop_regions))}), L={L}, MC entries/subject/window="
          f"{L * (L - 1) // 2}")

    windows, manifest = {}, []
    for task in a.tasks:
        tr = TASKS[task][1]
        T = ts[task].shape[1]
        wins = [(f"W{sec:g}s", int(round(sec / tr)), sec) for sec in a.window_sec]
        windows[task] = {n: {"window_tr": W, "window_sec": round(W * tr, 3),
                             "n_frames": dw.n_frames(T, W, a.lag)} for n, W, _ in wins}
        print(f"[{task}] T={T}, TR={tr} s, windows "
              + ", ".join(f"{n}={W} TR ({W * tr:.2f} s, {dw.n_frames(T, W, a.lag)} frames)"
                          for n, W, _ in wins))

        tdir = os.path.join(a.out, task)
        os.makedirs(tdir, exist_ok=True)
        write_fc_all(os.path.join(tdir, f"{task}_fc_all_subjects.h5"),
                     task, ts[task], ids, age, gender, info)

        chunks = [np.arange(c, min(c + a.chunk_size, S)) for c in range(0, S, a.chunk_size)]
        K = len(chunks)
        tt = time.time()
        for k, sel in enumerate(chunks, 1):
            name = f"{task}_chunk{k:02d}of{K:02d}.h5"
            path = os.path.join(tdir, name)
            for i, s in enumerate(sel):
                manifest.append({"task": task, "subject_id": ids[s], "age": age[s],
                                 "gender": gender[s], "file": f"{task}/{name}",
                                 "index_in_file": i})
            if not a.overwrite and _is_complete(path):
                print(f"  [{task}] {name} exists, skipped")
                continue
            tc = time.time()
            write_chunk(path, task, sel, ts[task], ids, age, gender, info, wins,
                        {"lag": a.lag, "compress": a.compress})
            done = (time.time() - tt) / k
            print(f"  [{task}] {name}: subjects {sel[0] + 1}-{sel[-1] + 1}, "
                  f"{time.time() - tc:.0f} s, {os.path.getsize(path) / 1024 ** 3:.2f} GB, "
                  f"task ETA {done * (K - k) / 60:.1f} min", flush=True)

    pd.DataFrame(manifest).to_csv(os.path.join(a.out, "manifest.csv"), index=False)
    meta = {
        "created": time.strftime("%Y-%m-%d %H:%M:%S"),
        "input": os.path.abspath(a.ts), "metadata_csv": meta_files, "atlas": a.atlas,
        "args": vars(a), "n_subjects": S, "tasks": a.tasks,
        "tr_sec": {t: TASKS[t][1] for t in a.tasks}, "lag_tr": a.lag, "windows": windows,
        "n_regions_input": int(N0), "n_regions": N, "n_links": L,
        "kept_columns_0based": kept.tolist(), "kept_atlas_labels": (kept + 1).tolist(),
        "excluded_subjects_in_input": {k: len(v) for k, v in excluded.items()},
        "fisher_z": f"arctanh(clip(r, -{Z_CLIP}, {Z_CLIP})); fc/z diagonal = 0",
        "mc": "compact (L, L) from the raw dFC stream, stored as strict upper triangle "
              "(np.triu_indices(L, 1)); diagonal = 1; use read_mc() to unpack",
        "dfc_speed": "1 - corr(FC(f), FC(f + W)) on the lag-1 stream (vstep = W)",
        "versions": {"numpy": np.__version__, "h5py": h5py.__version__,
                     "python": sys.version.split()[0]},
        "runtime_min": round((time.time() - t0) / 60, 2),
    }
    with open(os.path.join(a.out, "meta.json"), "w") as f:
        json.dump(meta, f, indent=1, default=str)
    print(f"[done] outputs in {a.out}  ({meta['runtime_min']} min)")


if __name__ == "__main__":
    main()
