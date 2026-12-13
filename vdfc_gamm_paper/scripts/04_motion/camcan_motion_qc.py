"""
Motion QC for CamCAN CONN/SPM preprocessed data.

For every <root>/<task>/<sub-*> it finds (recursively, so func/, epi_rest/,
epi_smt/ all work; .gz or uncompressed):
  - rp_<sub>_*.txt           SPM realignment parameters (3 trans mm, 3 rot rad)
  - art_regression_outliers_a*.mat   CONN/ART outlier regressors (R: T x n_outliers)

Outputs:
  mean_fd_per_subject_condition.csv  mean framewise displacement (Power et al. 2012)
  outlier_exclusion.csv              % ART outlier scans, exclude flag (> threshold)

Files are read directly from .gz in memory; nothing is decompressed to disk.
"""
import argparse
import gzip
import io
import re
from pathlib import Path

import numpy as np
import pandas as pd
from scipy.io import loadmat

HEAD_RADIUS_MM = 50.0

RP_RE = re.compile(r"^rp_.*\.txt(\.gz)?$")
OUT_RE = re.compile(r"^art_regression_outliers_(?!and_movement).*\.mat(\.gz)?$")


def read_bytes(path):
    with (gzip.open(path) if path.suffix == ".gz" else open(path, "rb")) as f:
        return f.read()


def pick(files, sub):
    """Choose one file from candidates: prefer the standard rp_<sub>_epi_* / au<sub>_epi_*
    naming, then the uncompressed copy."""
    if not files:
        return None
    files = sorted(files, key=lambda p: (f"{sub}_epi_" not in p.name, p.suffix == ".gz", p.name))
    return files[0]


def mean_fd(rp):
    d = np.abs(np.diff(rp[:, :6], axis=0))
    d[:, 3:] *= HEAD_RADIUS_MM
    fd = np.r_[0.0, d.sum(axis=1)]
    return fd.mean(), fd.max()


def n_outliers(path, n_vols):
    m = loadmat(io.BytesIO(read_bytes(path)))
    R = np.atleast_2d(np.asarray(m.get("R", np.zeros((n_vols, 0)))))
    if R.size == 0:
        return 0, R.shape[0] or n_vols
    if R.shape[0] != n_vols and R.shape[1] == n_vols:
        R = R.T
    return int((R != 0).any(axis=1).sum()), R.shape[0]


def main():
    ap = argparse.ArgumentParser()
    ap.add_argument("--root", default=r"F:\camcan\new_clean_data")
    ap.add_argument("--out", default=r"F:\camcan\motion_qc")
    ap.add_argument("--threshold", type=float, default=20.0, help="exclude if outlier %% > this")
    args = ap.parse_args()

    root, out = Path(args.root), Path(args.out)
    out.mkdir(parents=True, exist_ok=True)

    rows = []
    for task_dir in sorted(p for p in root.iterdir() if p.is_dir()):
        subs = sorted(p for p in task_dir.iterdir() if p.is_dir() and p.name.startswith("sub-"))
        if not subs:
            continue
        print(f"{task_dir.name}: {len(subs)} subjects")
        for sub_dir in subs:
            sub = sub_dir.name
            files = [p for p in sub_dir.rglob("*") if p.is_file()]
            rp_f = pick([p for p in files if RP_RE.match(p.name)], sub)
            out_f = pick([p for p in files if OUT_RE.match(p.name)], sub)
            row = dict(subject=sub, condition=task_dir.name, n_vols=np.nan,
                       mean_fd=np.nan, max_fd=np.nan, n_outliers=np.nan,
                       pct_outliers=np.nan, note="")
            try:
                if rp_f is None:
                    raise FileNotFoundError("no rp file")
                rp = np.loadtxt(io.StringIO(read_bytes(rp_f).decode()))
                row["n_vols"] = rp.shape[0]
                row["mean_fd"], row["max_fd"] = mean_fd(rp)
                row["rp_file"] = str(rp_f.relative_to(root))
            except Exception as e:
                row["note"] += f"FD: {e}; "
            try:
                if out_f is None:
                    raise FileNotFoundError("no ART outlier file")
                n_out, T = n_outliers(out_f, int(row["n_vols"]) if row["n_vols"] == row["n_vols"] else 0)
                if row["n_vols"] == row["n_vols"] and T != row["n_vols"]:
                    row["note"] += f"ART T={T} != rp T={row['n_vols']}; "
                row["n_outliers"] = n_out
                row["pct_outliers"] = 100.0 * n_out / T
                row["art_file"] = str(out_f.relative_to(root))
            except Exception as e:
                row["note"] += f"ART: {e}; "
            rows.append(row)

    df = pd.DataFrame(rows)

    fd = df[["subject", "condition", "n_vols", "mean_fd", "max_fd", "rp_file", "note"]]
    fd.to_csv(out / "mean_fd_per_subject_condition.csv", index=False)
    fd.pivot(index="subject", columns="condition", values="mean_fd") \
      .to_csv(out / "mean_fd_wide.csv")

    ex = df[["subject", "condition", "n_vols", "n_outliers", "pct_outliers", "art_file", "note"]].copy()
    ex["exclude"] = ex["pct_outliers"] > args.threshold
    ex.to_csv(out / "outlier_exclusion.csv", index=False)
    ex[ex["exclude"]].to_csv(out / "excluded_subjects.csv", index=False)

    # one column per condition, subject IDs only (columns padded with blanks)
    cols = {c: pd.Series(sorted(ex[(ex["condition"] == c) & ex["exclude"]]["subject"]), dtype=object)
            for c in ["rest", "movie", "smt"]}
    pd.DataFrame(cols).to_csv(out / "excluded_subjects_by_condition.csv", index=False)

    print(f"\nWrote CSVs to {out}")
    print(df.groupby("condition")["mean_fd"].describe().round(3))
    summ = ex.groupby("condition").agg(n=("subject", "size"),
                                       missing=("pct_outliers", lambda s: s.isna().sum()),
                                       excluded=("exclude", "sum"))
    print(f"\nExclusion (> {args.threshold}% outlier scans):\n{summ}")
    bad = df[df["note"] != ""]
    if len(bad):
        print(f"\n{len(bad)} rows with notes:")
        print(bad[["subject", "condition", "note"]].to_string(index=False))


if __name__ == "__main__":
    main()
