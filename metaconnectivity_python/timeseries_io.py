"""
timeseries_io.py - load and validate parcellated fMRI time series
==================================================================

Dimension conventions verified against nilearn (0.14):

    NiftiLabelsMasker.transform(4D img)        -> (n_timepoints, n_regions)
    NiftiLabelsMasker.transform(3D img)        -> (n_regions,)        <- not usable
    MultiNiftiLabelsMasker.transform([imgs])   -> list of (n_timepoints_i, n_regions)
    MultiNiftiMasker.transform([imgs])         -> list of (n_timepoints_i, n_voxels)
    np.stack(list_of_subjects)                 -> (n_subjects, n_timepoints, n_regions)
    scipy.io.savemat 3D array -> MATLAB        -> (n_subjects, n_timepoints, n_regions)
    ragged list saved as object array / cell   -> (n_subjects, 1) object array

Everything here returns a plain Python list of float64 arrays, one per
subject, each with shape (T_i, N): T_i may differ between subjects, N may not.

Things this module guards against:
  * 1-D arrays (a 3-D volume was passed to the masker)
  * swapped (N, T) orientation, incl. MATLAB v7.3/HDF5 reversed axes
  * the T < N case, which is legitimate for fine atlases (Schaefer-400,
    Glasser-360 with CamCAN's 261 volumes) and therefore cannot be used to
    "auto-detect" orientation; pass n_regions to make the check strict
  * different N between subjects
  * regions that are constant / all-zero / NaN (e.g. atlas labels outside
    the brain mask) -> NaN correlations; detected at group level so every
    subject keeps the same set of regions
  * atlas labels dropped by nilearn (labels outside the mask are removed,
    so N can be smaller than the number of labels in the atlas file)
"""

from __future__ import annotations

import os
import warnings

import numpy as np

__all__ = [
    "load_timeseries", "to_subject_list", "find_bad_regions", "drop_regions",
    "apply_nan_policy", "labels_from_masker", "load_labels", "load_subject_ids",
]


# ---------------------------------------------------------------------------
# Loading
# ---------------------------------------------------------------------------
def load_timeseries(path: str, key: str | None = None):
    """Load raw time-series data from .npy / .npz / .mat / .csv / .tsv / .txt.

    Returns whatever is stored (array, object array or list); pass the result
    to to_subject_list() to validate it.
    """
    ext = os.path.splitext(path)[1].lower()
    if ext == ".npy":
        return np.load(path, allow_pickle=True)          # ragged files are object arrays
    if ext == ".npz":
        z = np.load(path, allow_pickle=True)
        keys = list(z.keys())
        if key is None:
            if "time_series" in keys:
                key = "time_series"
            elif len(keys) == 1:
                key = keys[0]
            else:
                raise ValueError(f"{path} holds {keys}; choose one with key=.")
        return z[key]
    if ext == ".mat":
        return _load_mat(path, key)
    if ext in (".csv", ".tsv", ".txt"):
        return _load_text(path)
    raise ValueError(f"Unsupported file type: {ext}")


def _load_mat(path, key):
    import scipy.io
    try:
        d = scipy.io.loadmat(path)
    except NotImplementedError:
        return _load_mat73(path, key)
    names = [k for k in d if not k.startswith("__")]
    if key is None:
        if "time_series" in names:
            key = "time_series"
        elif len(names) == 1:
            key = names[0]
        else:
            raise ValueError(f"{path} holds {names}; choose one with key=.")
    return d[key]


def _load_mat73(path, key):
    """MATLAB v7.3 (HDF5). h5py returns axes in REVERSED order because MATLAB
    is column-major, so the array is transposed back here."""
    try:
        import h5py
    except ImportError as e:
        raise ImportError("This is a MATLAB v7.3 file; install h5py to read it.") from e
    with h5py.File(path, "r") as f:
        names = [k for k in f.keys() if not k.startswith("#")]
        key = key or ("time_series" if "time_series" in names else names[0])
        ds = f[key]
        if ds.dtype == object or h5py.check_dtype(ref=ds.dtype) is not None:
            return [np.asarray(f[ref]).T for ref in np.asarray(ds).ravel()]
        return np.asarray(ds).T


def _load_text(path):
    import pandas as pd
    df = pd.read_csv(path, sep=None, engine="python", header=None)
    if not all(np.issubdtype(t, np.number) for t in df.dtypes):
        df = pd.read_csv(path, sep=None, engine="python", header=0)
    return df.to_numpy(dtype=np.float64)


# ---------------------------------------------------------------------------
# Validation
# ---------------------------------------------------------------------------
def to_subject_list(data, layout: str = "STN", n_regions: int | None = None,
                    allow_transpose: bool = False, verbose: bool = True):
    """Convert loaded data to a list of (T_i, N) float64 arrays.

    Parameters
    ----------
    data : 2-D array (one subject, (T, N)), 3-D array, list of 2-D arrays,
           or object array (ragged .npy / MATLAB cell).
    layout : axis order of a 3-D array. 'STN' (default) is what you get from
             np.stack() of nilearn outputs or the camcan parcellation script.
             Use e.g. 'TNS' if you stored (time, region, subject).
    n_regions : expected number of regions (columns). Strongly recommended:
             it makes the orientation check strict. Get it from
             len(labels_from_masker(masker)).
    allow_transpose : if True, a subject stored as (N, T) is transposed
             (only possible when n_regions is given and T != N).
    """
    subjects = _split(data, layout.upper())
    out = []
    for s, ts in enumerate(subjects):
        ts = np.asarray(ts, dtype=np.float64)
        if ts.ndim > 2:
            ts = np.squeeze(ts)
        if ts.ndim == 1:
            raise ValueError(
                f"Subject {s}: 1-D array of length {ts.size}. nilearn returns "
                "(n_regions,) when a single 3-D volume is transformed; use the "
                "4-D run.")
        if ts.ndim != 2:
            raise ValueError(f"Subject {s}: expected (T, N), got {ts.shape}.")
        if n_regions is not None and ts.shape[1] != n_regions:
            if ts.shape[0] == n_regions and allow_transpose:
                warnings.warn(f"Subject {s}: shape {ts.shape} looks like "
                              f"(N, T); transposing to {ts.shape[::-1]}.")
                ts = ts.T
            elif ts.shape[0] == n_regions:
                raise ValueError(
                    f"Subject {s}: shape {ts.shape} looks like (N, T). nilearn "
                    "gives (T, N); pass allow_transpose=True if this is intended.")
            else:
                raise ValueError(f"Subject {s}: {ts.shape[1]} columns but "
                                 f"n_regions={n_regions}.")
        out.append(ts)

    if not out:
        raise ValueError("No subjects found in the data.")
    Ns = {ts.shape[1] for ts in out}
    if len(Ns) > 1:
        Ts = {ts.shape[0] for ts in out}
        hint = (" All subjects share the same first-axis length - the data "
                "may be stored as (N, T); check the layout." if len(Ts) == 1 else "")
        raise ValueError(f"Subjects have different numbers of regions {sorted(Ns)}.{hint}")
    N = Ns.pop()
    Ts = [ts.shape[0] for ts in out]
    if min(Ts) < 3:
        raise ValueError(f"A subject has only {min(Ts)} time points.")
    if verbose:
        tdesc = f"T={Ts[0]}" if len(set(Ts)) == 1 else f"T={min(Ts)}..{max(Ts)} (varies)"
        print(f"[timeseries] {len(out)} subject(s), N={N} regions, {tdesc}; "
              "layout per subject = (time, region)")
        if n_regions is None and min(Ts) < N:
            print(f"[timeseries] NOTE: T < N for some subjects ({min(Ts)} < {N}). "
                  "Fine for fine-grained atlases, but confirm the orientation "
                  "or pass n_regions to enforce it.")
    return out


def _split(data, layout):
    if isinstance(data, (list, tuple)):
        return list(data)
    arr = np.asarray(data) if not isinstance(data, np.ndarray) else data
    if arr.dtype == object:
        return [np.asarray(a) for a in arr.ravel()]
    if arr.ndim == 2:
        return [arr]                                    # single subject (T, N)
    if arr.ndim == 3:
        if sorted(layout) != sorted("STN") or len(layout) != 3:
            raise ValueError("layout must be a permutation of 'STN'.")
        arr = np.transpose(arr, [layout.index(c) for c in "STN"])
        return [arr[i] for i in range(arr.shape[0])]
    if arr.ndim == 1:
        return [arr]                                    # rejected with a clear message later
    raise ValueError(f"Cannot interpret array of shape {arr.shape}.")


# ---------------------------------------------------------------------------
# Bad regions, NaNs
# ---------------------------------------------------------------------------
def find_bad_regions(subjects, verbose: bool = True) -> dict:
    """Find regions that are constant (incl. all-zero) or contain NaN/inf in
    ANY subject. Returned as a group-level union so all subjects keep the same
    regions after dropping."""
    N = subjects[0].shape[1]
    constant = np.zeros(N, bool)
    nonfinite = np.zeros(N, bool)
    per_subject = {}
    for s, ts in enumerate(subjects):
        nf = ~np.isfinite(ts).all(axis=0)
        with np.errstate(invalid="ignore"):
            c = np.ptp(np.where(np.isfinite(ts), ts, 0.0), axis=0) == 0
        constant |= c
        nonfinite |= nf
        if c.any() or nf.any():
            per_subject[s] = {"constant": np.flatnonzero(c).tolist(),
                              "nonfinite": np.flatnonzero(nf).tolist()}
    bad = np.flatnonzero(constant | nonfinite)
    if verbose:
        if bad.size:
            print(f"[timeseries] {bad.size} problematic region(s) (0-based): "
                  f"{bad.tolist()}  [constant: {np.flatnonzero(constant).tolist()}, "
                  f"NaN/inf: {np.flatnonzero(nonfinite).tolist()}] in "
                  f"{len(per_subject)} subject(s)")
        else:
            print("[timeseries] no constant or NaN regions found")
    return {"bad": bad, "constant": np.flatnonzero(constant),
            "nonfinite": np.flatnonzero(nonfinite), "per_subject": per_subject}


def drop_regions(subjects, indices, labels=None):
    """Remove the same 0-based region indices from every subject.
    MATLAB time_series(:, :, [1, 36]) = []  ==  drop_regions(subs, [0, 35]).
    Returns (subjects, kept_indices, kept_labels)."""
    N = subjects[0].shape[1]
    indices = np.unique(np.asarray(indices, dtype=int))
    if indices.size and (indices.min() < 0 or indices.max() >= N):
        raise ValueError(f"Region indices must be in 0..{N - 1}.")
    keep = np.setdiff1d(np.arange(N), indices)
    if keep.size < 2:
        raise ValueError("Fewer than 2 regions would remain.")
    new = [ts[:, keep] for ts in subjects]
    kept_labels = None if labels is None else [labels[k] for k in keep]
    return new, keep, kept_labels


def apply_nan_policy(ts, policy: str = "propagate"):
    """'propagate': leave NaNs (they give NaN correlations, like MATLAB corr);
    'zero': set NaN/inf to 0 (what vdfc_extraction*.m does);
    'raise': error if any NaN/inf is present."""
    bad = ~np.isfinite(ts)
    if not bad.any() or policy == "propagate":
        return ts
    if policy == "zero":
        ts = ts.copy()
        ts[bad] = 0.0
        return ts
    if policy == "raise":
        raise ValueError(f"{bad.sum()} NaN/inf values in time series.")
    raise ValueError("policy must be 'propagate', 'zero' or 'raise'.")


# ---------------------------------------------------------------------------
# Labels and subject IDs
# ---------------------------------------------------------------------------
def labels_from_masker(masker) -> list:
    """Atlas label values in the same order as the masker's output columns.

    Use this in the parcellation script right after masker.fit()/transform()
    and save it next to the time series: nilearn drops labels outside the
    mask, so the column count can differ from the atlas label count.
    """
    ids = getattr(masker, "region_ids_", None)
    if ids:
        cols = sorted(k for k in ids if k != "background")
        return [ids[k] for k in cols]
    labels = getattr(masker, "labels_", None)            # older nilearn
    if labels is not None:
        return [l for l in labels if l != getattr(masker, "background_label", 0)]
    raise AttributeError("Masker has no region_ids_/labels_; fit it first.")


def load_labels(path: str) -> list:
    """Region labels in column order: a text file with one label per line, or
    a csv whose first column holds the labels (a 'label'/'name' header line is
    skipped)."""
    with open(path) as f:
        rows = [ln.strip() for ln in f if ln.strip()]
    labels = [r.split(",")[0].split("\t")[0].strip() for r in rows]
    if labels and labels[0].lower() in ("label", "labels", "name", "names", "region"):
        labels = labels[1:]
    return labels


def load_subject_ids(path: str) -> list:
    """Subject IDs in row order of the time-series file: the camcan csv
    (column 'subject_id'), any csv/tsv with that column, or one id per line."""
    import re
    with open(path) as f:
        rows = [re.split(r"[,\t;]", ln.strip()) for ln in f if ln.strip()]
    header = [c.strip().strip('"').lower() for c in rows[0]]
    if "subject_id" in header:
        col = header.index("subject_id")
        return [r[col].strip().strip('"') for r in rows[1:]]
    return [r[0].strip().strip('"') for r in rows]
