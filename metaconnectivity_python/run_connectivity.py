#!/usr/bin/env python
"""
run_connectivity.py - FC, dFC, dFC speed and meta-connectivity for every
subject of a parcellated fMRI data set (any atlas).

Input: the time-series file written by the parcellation script
(NiftiLabelsMasker / MultiNiftiLabelsMasker output), i.e. one of
    .npy  (S, T, N) array, or ragged object array of (T_i, N)
    .mat  'time_series' (S, T, N) or (S, 1) cell     (scipy.io.savemat output)
    .npz / .csv / .tsv / .txt  (text = one subject (T, N))

Outputs (in --out):
    fc.npy                      (S, N, N)   static FC
    speeds.npz                  windows (K,), typical_speed (S, K),
                                series_W<W> (S, maxlen) NaN-padded, n_speeds_W<W> (S,)
    dfc_W<W>.npz                one (F_s, F_s) dFC matrix per subject (key = subject id)
    streams/W<W>/<id>.npy       (F_s, L) dFC stream          [--stream-windows]
    mc/W<W>/<id>.npy            (L, L) or (N(N-1), N(N-1))   [--mc-windows]
    mc_W<W>_group_mean.npy      NaN-aware mean MC over subjects (if it fits in RAM)
    meta.json                   parameters, kept/dropped regions, labels, shapes
    fc.mat, speeds.mat          [--save-mat] MATLAB copies; speeds.mat has the
                                all_dfc_speeds / all_speed_series structs used by
                                vdfc_excel_out.m

Examples
--------
# Desikan, same settings as vdfc_extractionRD.m (drops MATLAB ROIs 1 and 36)
python run_connectivity.py --ts TS_rest_dsk.npy --subject-ids subID_rest_dsk.csv \
    --out res/rest_dsk --drop-regions 0 35 --windows 3:107 --lag 1 --vstep 1 \
    --nan-policy zero --save-mat

# Schaefer-400: speeds for a few windows, dFC + MC for W=30, bad regions dropped
python run_connectivity.py --ts TS_rest_scf400.npy --n-regions 400 \
    --out res/rest_scf400 --windows 10:10:60 --lag 1 --vstep W \
    --dfc-windows 30 --mc-windows 30 --drop-bad-regions --n-jobs 4
"""

from __future__ import annotations

import argparse
import json
import os
import re
import sys
import time

import numpy as np

sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
import dfcwalk as dw                                         # noqa: E402
import timeseries_io as tio                                  # noqa: E402


# ---------------------------------------------------------------------------
# CLI helpers
# ---------------------------------------------------------------------------
def parse_windows(spec):
    """'30' | '20,30,40' | '3:107' (inclusive, MATLAB-like) | '10:10:60'
    (MATLAB a:step:b) | 'all' (= every window of --windows)."""
    if spec is None:
        return []
    spec = str(spec).strip().lower()
    if spec == "all":
        return "all"
    out = []
    for part in spec.split(","):
        part = part.strip()
        if not part:
            continue
        if ":" in part:
            p = [int(x) for x in part.split(":")]
            if len(p) == 2:
                a, step, b = p[0], 1, p[1]
            elif len(p) == 3:
                a, step, b = p
            else:
                raise ValueError(f"Bad window range '{part}'.")
            out.extend(range(a, b + 1, step))
        else:
            out.append(int(part))
    if any(w < 2 for w in out):
        raise ValueError("Window sizes must be >= 2.")
    return sorted(set(out))


def int_or_w(x):
    return "W" if str(x).upper() == "W" else int(x)


def safe_name(s):
    return re.sub(r"[^A-Za-z0-9_.-]", "_", str(s))


# ---------------------------------------------------------------------------
# Per-subject work (top level so joblib can pickle it)
# ---------------------------------------------------------------------------
def process_subject(s, sid, ts, cfg):
    ts = tio.apply_nan_policy(ts, cfg["nan_policy"])
    T = ts.shape[0]
    dtype = np.dtype(cfg["dtype"])
    res = {"fc": dw.ts2fc(ts).astype(dtype), "speeds": {}, "dfc": {},
           "n_frames": {}, "skipped": []}

    lag_of = (lambda W: W) if cfg["lag"] == "W" else (lambda W: cfg["lag"])
    valid = []
    for W in cfg["all_windows"]:
        F = dw.n_frames(T, W, lag_of(W))
        res["n_frames"][W] = F
        (valid if F >= 2 else res["skipped"]).append(W)

    # one running-sum pre-computation per subject serves every window size
    lag = None if cfg["lag"] == "W" else cfg["lag"]
    for W, stream in dw.ts2dfc_streams(ts, valid, lag=lag):     # stream: (F, L)
        if cfg["nan_policy"] == "zero":                          # as vdfc_extraction*.m
            stream = np.nan_to_num(stream, nan=0.0)

        if W in cfg["speed_windows"]:
            vstep = W if cfg["vstep"] == "W" else cfg["vstep"]
            typ, sp = dw.dfc_speeds(stream, vstep)
            if cfg["nan_policy"] == "zero":
                sp = np.nan_to_num(sp, nan=0.0)
            res["speeds"][W] = (typ, sp)
        if W in cfg["dfc_windows"]:
            res["dfc"][W] = dw.dfc_stream2dfc(stream).astype(dtype)
        if W in cfg["stream_windows"]:
            d = os.path.join(cfg["out"], "streams", f"W{W}")
            os.makedirs(d, exist_ok=True)
            np.save(os.path.join(d, f"{safe_name(sid)}.npy"), stream.astype(dtype))
        if W in cfg["mc_windows"]:
            d = os.path.join(cfg["out"], "mc", f"W{W}")
            os.makedirs(d, exist_ok=True)
            dw.dfc_stream2mc(stream, form=cfg["mc_form"], dtype=cfg["mc_dtype"],
                             out=os.path.join(d, f"{safe_name(sid)}.npy"))   # written to disk
    return s, res


# ---------------------------------------------------------------------------
# Main
# ---------------------------------------------------------------------------
def build_parser():
    p = argparse.ArgumentParser(
        description="FC / dFC / dFC speed / meta-connectivity (dFCwalk port).",
        formatter_class=argparse.RawDescriptionHelpFormatter, epilog=__doc__)
    g = p.add_argument_group("input")
    g.add_argument("--ts", required=True, help="time-series file")
    g.add_argument("--key", help="variable name inside .mat/.npz (default: time_series)")
    g.add_argument("--layout", default="STN",
                   help="axis order of a 3-D array, default STN = (subject, time, region)")
    g.add_argument("--n-regions", type=int,
                   help="expected number of regions (columns) BEFORE dropping; "
                        "makes the orientation check strict")
    g.add_argument("--allow-transpose", action="store_true",
                   help="transpose subjects stored as (N, T) (needs --n-regions)")
    g.add_argument("--subject-ids", help="csv with column subject_id, or one id per line")
    g.add_argument("--labels", help="region labels, one per line, in column order")

    g = p.add_argument_group("regions / NaNs")
    g.add_argument("--drop-regions", type=int, nargs="*", default=[],
                   help="0-based columns to remove (MATLAB [1 36] -> 0 35)")
    g.add_argument("--drop-bad-regions", action="store_true",
                   help="also remove regions constant/NaN in ANY subject")
    g.add_argument("--nan-policy", choices=["propagate", "zero", "raise"],
                   default="propagate",
                   help="propagate = MATLAB corr behaviour (NaN entries); zero = "
                        "set NaN to 0 in ts, streams and speeds like vdfc_extraction*.m")

    g = p.add_argument_group("dynamic FC")
    g.add_argument("--windows", help="windows for speeds, e.g. 3:107, 10:10:60, 30")
    g.add_argument("--lag", type=int_or_w, default="W",
                   help="window shift in TRs, or W (toolbox default, no overlap)")
    g.add_argument("--vstep", type=int_or_w, default=1,
                   help="speed step in frames, or W (toolbox advice when lag=1)")
    g.add_argument("--no-speeds", action="store_true")
    g.add_argument("--dfc-windows", help="windows for which to save (F, F) dFC matrices "
                                         "('all' = every --windows value)")
    g.add_argument("--stream-windows", help="windows for which to save dFC streams")

    g = p.add_argument_group("meta-connectivity")
    g.add_argument("--mc-windows", help="windows for which to compute MC")
    g.add_argument("--mc-form", choices=["compact", "full"], default="compact")
    g.add_argument("--mc-dtype", choices=["float32", "float64"], default="float32")
    g.add_argument("--mc-max-gb", type=float, default=8.0,
                   help="RAM budget for the group-mean MC (skipped if larger)")

    g = p.add_argument_group("output")
    g.add_argument("--out", required=True)
    g.add_argument("--dtype", choices=["float32", "float64"], default="float32",
                   help="dtype of saved FC / dFC / streams")
    g.add_argument("--save-mat", action="store_true", help="also write MATLAB .mat files")
    g.add_argument("--n-jobs", type=int, default=1, help="parallel subjects (joblib)")
    return p


def main(argv=None):
    a = build_parser().parse_args(argv)
    t0 = time.time()
    os.makedirs(a.out, exist_ok=True)

    # ---------------- load + validate ----------------
    raw = tio.load_timeseries(a.ts, key=a.key)
    print(f"[load] {a.ts}: {type(raw).__name__} "
          f"{getattr(raw, 'shape', len(raw))} dtype={getattr(raw, 'dtype', 'list')}")
    subjects = tio.to_subject_list(raw, layout=a.layout, n_regions=a.n_regions,
                                   allow_transpose=a.allow_transpose)
    del raw
    S, N0 = len(subjects), subjects[0].shape[1]

    sids = tio.load_subject_ids(a.subject_ids) if a.subject_ids else \
        [f"sub{idx:04d}" for idx in range(S)]
    if len(sids) != S:
        raise ValueError(f"{len(sids)} subject ids for {S} subjects.")
    if len(set(map(safe_name, sids))) != S:
        raise ValueError("Subject ids are not unique after sanitising for file names.")
    labels = tio.load_labels(a.labels) if a.labels else [str(i) for i in range(N0)]
    if len(labels) != N0:
        raise ValueError(f"{len(labels)} labels for {N0} regions.")

    # ---------------- regions ----------------
    kept = np.arange(N0)
    if a.drop_regions:
        subjects, kept, labels = tio.drop_regions(subjects, a.drop_regions, labels)
        print(f"[regions] dropped requested {sorted(set(a.drop_regions))} -> N={len(kept)}")
    bad = tio.find_bad_regions(subjects)
    bad_orig = kept[bad["bad"]].tolist()
    if bad["bad"].size:
        if a.drop_bad_regions:
            subjects, keep_local, labels = tio.drop_regions(subjects, bad["bad"], labels)
            kept = kept[keep_local]
            print(f"[regions] dropped bad (original 0-based) {bad_orig} -> N={len(kept)}")
        else:
            print(f"[regions] WARNING: regions {bad_orig} (original 0-based) will give "
                  "NaN correlations; use --drop-bad-regions or --drop-regions.")
    N, L = len(kept), dw.n_links(len(kept))

    # ---------------- windows ----------------
    speed_w = [] if a.no_speeds else parse_windows(a.windows)
    base = parse_windows(a.windows)

    def resolve(spec):
        w = parse_windows(spec)
        return list(base) if w == "all" else w

    dfc_w, stream_w, mc_w = resolve(a.dfc_windows), resolve(a.stream_windows), resolve(a.mc_windows)
    all_w = sorted(set(speed_w) | set(dfc_w) | set(stream_w) | set(mc_w))
    Ts = [ts.shape[0] for ts in subjects]
    for W in all_w:
        if W > min(Ts):
            print(f"[windows] W={W} > T of some subjects (min T={min(Ts)}); "
                  "those subjects get NaN for that window.")

    if mc_w:
        per = dw.mc_bytes(N, a.mc_form, a.mc_dtype) / 1024 ** 3
        print(f"[mc] {a.mc_form} MC for N={N}: {per:.3f} GB per subject per window; "
              f"disk total ~ {per * S * len(mc_w):.1f} GB")
        for W in mc_w:
            lg = W if a.lag == "W" else a.lag
            F = dw.n_frames(min(Ts), W, lg)
            if F < 20:
                print(f"[mc] W={W}, lag={lg}: only {F} frames for the shortest run; "
                      "MC correlations over so few frames are noisy (consider --lag 1).")

    cfg = {"out": a.out, "nan_policy": a.nan_policy, "dtype": a.dtype,
           "lag": a.lag, "vstep": a.vstep, "all_windows": all_w,
           "speed_windows": set(speed_w), "dfc_windows": set(dfc_w),
           "stream_windows": set(stream_w), "mc_windows": set(mc_w),
           "mc_form": a.mc_form, "mc_dtype": a.mc_dtype}
    print(f"[run] {S} subjects, N={N}, L={L}, windows={_short(all_w)}, lag={a.lag}, "
          f"vstep={a.vstep}, nan_policy={a.nan_policy}")

    # ---------------- compute ----------------
    jobs = ((s, sids[s], subjects[s], cfg) for s in range(S))
    results = [None] * S
    if a.n_jobs != 1:
        try:
            from joblib import Parallel, delayed
            for s, r in Parallel(n_jobs=a.n_jobs, verbose=5)(
                    delayed(process_subject)(*j) for j in jobs):
                results[s] = r
        except ImportError:
            print("[run] joblib not available, running serially")
            a.n_jobs = 1
    if a.n_jobs == 1:
        for j in jobs:
            s, r = process_subject(*j)
            results[s] = r
            print(f"  [{s + 1}/{S}] {sids[s]}  T={Ts[s]}")

    # ---------------- save ----------------
    files = save_outputs(a, results, sids, labels, kept, N0, speed_w, dfc_w, mc_w, Ts)
    meta = {
        "created": time.strftime("%Y-%m-%d %H:%M:%S"),
        "input": os.path.abspath(a.ts), "args": vars(a),
        "n_subjects": S, "subject_ids": sids, "n_timepoints": Ts,
        "n_regions_input": N0, "n_regions": N, "n_links": L,
        "kept_regions_0based": kept.tolist(),
        "kept_regions_matlab_1based": (kept + 1).tolist(),
        "region_labels": labels,
        "dropped_requested_0based": sorted(set(a.drop_regions)),
        "bad_regions_0based": bad_orig,
        "bad_regions_dropped": bool(a.drop_bad_regions and bad_orig),
        "windows": {"speeds": speed_w, "dfc": dfc_w, "streams": stream_w, "mc": mc_w},
        "n_frames": {str(W): [r["n_frames"].get(W, 0) for r in results] for W in all_w},
        "layouts": {
            "fc": "(subject, region, region)",
            "stream": "(frame, link); link k = regions link_table(N)[k], i<j",
            "dfc": "(frame, frame)",
            "mc_compact": "(link, link)",
            "mc_full": "(directed link, directed link); row m = mc_link_table(N)[m]",
            "speeds_series": "(subject, speed index), NaN padded; use n_speeds_W<W>",
        },
        "files": files,
        "versions": {"numpy": np.__version__, "python": sys.version.split()[0]},
        "runtime_min": round((time.time() - t0) / 60, 2),
    }
    with open(os.path.join(a.out, "meta.json"), "w") as f:
        json.dump(meta, f, indent=1, default=_json_default)
    print(f"[done] outputs in {a.out}  ({meta['runtime_min']} min)")


def save_outputs(a, results, sids, labels, kept, N0, speed_w, dfc_w, mc_w, Ts):
    S = len(results)
    files = []

    fc = np.stack([r["fc"] for r in results])
    np.save(os.path.join(a.out, "fc.npy"), fc)
    files.append("fc.npy")

    if speed_w:
        typ = np.full((S, len(speed_w)), np.nan)
        payload = {"windows": np.array(speed_w), "subject_ids": np.array(sids)}
        for k, W in enumerate(speed_w):
            series = [r["speeds"].get(W, (np.nan, np.empty(0)))[1] for r in results]
            for s, r in enumerate(results):
                if W in r["speeds"]:
                    typ[s, k] = r["speeds"][W][0]
            n = np.array([len(x) for x in series])
            pad = np.full((S, max(1, n.max())), np.nan)
            for s, x in enumerate(series):
                pad[s, :len(x)] = x
            payload[f"series_W{W}"] = pad
            payload[f"n_speeds_W{W}"] = n
        payload["typical_speed"] = typ
        np.savez_compressed(os.path.join(a.out, "speeds.npz"), **payload)
        files.append("speeds.npz")

    for W in dfc_w:
        d = {safe_name(sid): r["dfc"][W] for sid, r in zip(sids, results) if W in r["dfc"]}
        np.savez_compressed(os.path.join(a.out, f"dfc_W{W}.npz"), **d)
        files.append(f"dfc_W{W}.npz")

    for W in mc_w:
        paths = [os.path.join(a.out, "mc", f"W{W}", f"{safe_name(sid)}.npy")
                 for sid in sids]
        paths = [p for p in paths if os.path.exists(p)]
        files.append(f"mc/W{W}/<subject>.npy ({len(paths)} files)")
        if not paths:
            continue
        shape = np.load(paths[0], mmap_mode="r").shape
        need = shape[0] * shape[1] * 12 / 1024 ** 3                 # float64 sum + int32 count
        if need > a.mc_max_gb:
            print(f"[mc] group mean for W={W} needs {need:.1f} GB > --mc-max-gb; skipped")
            continue
        acc = np.zeros(shape)
        cnt = np.zeros(shape, dtype=np.int32)
        for p in paths:
            m = np.load(p)
            ok = np.isfinite(m)
            acc[ok] += m[ok]
            cnt += ok
        with np.errstate(invalid="ignore", divide="ignore"):
            mean = (acc / cnt).astype(a.mc_dtype)
        np.save(os.path.join(a.out, f"mc_W{W}_group_mean.npy"), mean)
        files.append(f"mc_W{W}_group_mean.npy")

    if a.save_mat:
        import scipy.io
        ids = np.array(sids, dtype=object).reshape(-1, 1)
        scipy.io.savemat(os.path.join(a.out, "fc.mat"), {
            "fc": fc, "subject_ids": ids,
            "region_labels": np.array(labels, dtype=object).reshape(-1, 1),
            "kept_regions_matlab": (kept + 1).reshape(-1, 1).astype(float)},
            do_compression=True)
        files.append("fc.mat")
        if speed_w:
            speeds_struct, series_struct = {}, {}
            for W in speed_w:
                speeds_struct[f"W{W}"] = np.array(
                    [r["speeds"].get(W, (np.nan,))[0] for r in results]).reshape(-1, 1)
                cell = np.empty((S, 1), dtype=object)
                for s, r in enumerate(results):
                    cell[s, 0] = r["speeds"].get(W, (np.nan, np.empty(0)))[1].reshape(-1, 1)
                series_struct[f"W{W}"] = cell
            scipy.io.savemat(os.path.join(a.out, "speeds.mat"), {
                "all_dfc_speeds": speeds_struct, "all_speed_series": series_struct,
                "subject_ids": ids}, do_compression=True)
            files.append("speeds.mat")
    return files


def _short(ws):
    if len(ws) <= 6:
        return ws
    return f"[{ws[0]}..{ws[-1]}] ({len(ws)} windows)"


def _json_default(o):
    if isinstance(o, (np.integer,)):
        return int(o)
    if isinstance(o, (np.floating,)):
        return float(o)
    if isinstance(o, np.ndarray):
        return o.tolist()
    if isinstance(o, set):
        return sorted(o)
    return str(o)


if __name__ == "__main__":
    main()
