"""
dfcwalk.py - Python port of the core of the dFCwalk MATLAB toolbox
====================================================================

Original toolbox: https://github.com/FunDyn/dFCwalk
Arbabyazd, Lombardo, Blin, Didic, Battaglia & Jirsa (2020).
"Dynamic Functional Connectivity as a complex random walk: definitions and
the dFCwalk toolbox", MethodsX.

MATLAB function           -> Python function
-----------------------------------------------------------------
TS2FC.m                   -> ts2fc
TS2dFCstream.m            -> ts2dfc_stream       (+ ts2dfc_streams: many W at once)
Matrix2Vec.m              -> matrix2vec          (+ vec2matrix, inverse)
dFCstream2dFC.m           -> dfc_stream2dfc
dFC_Speeds.m              -> dfc_speeds
dFCstream2MC.m            -> dfc_stream2mc       (compact or full form)
Which_StreamIndex_ThisLink.m -> stream_index
Which_MCIndex_ThisLink.m  -> mc_index
Which_Link_ThisMCIndex.m  -> link_from_mc_index

ARRAY LAYOUT (read this once)
-----------------------------
Time / frames are ALWAYS the first axis, exactly like nilearn maskers
(NiftiLabelsMasker.transform -> (n_timepoints, n_regions); Multi*Masker
.transform -> list of such arrays):

    ts                 (T, N)       T time points, N regions
    FC  fmt='2D'       (N, N)
    FC  fmt='1D'       (L,)         L = N(N-1)/2 links
    dFC stream '2D'    (F, L)       F = number of windows ("frames")
    dFC stream '3D'    (F, N, N)
    dFC matrix         (F, F)
    speeds             (F - vstep,)
    MC  form='compact' (L, L)       link x link meta-connectivity
    MC  form='full'    (N(N-1), N(N-1))  redundant directed-link form,
                                    identical to dFCstream2MC.m output

MATLAB stores streams as (L, F) and (N, N, F); use to_matlab_stream /
from_matlab_stream to convert. All indices here are 0-based
(MATLAB region 1 == Python region 0).

Link ordering is identical to MATLAB's find(tril(ones(n),-1)), which is the
same as numpy's triu_indices(n, 1): (0,1), (0,2), ..., (0,N-1), (1,2), ...
so link k in Python is link k+1 in MATLAB.

NaN behaviour follows MATLAB corr(): a region (or link) that is constant
or contains NaN inside a window gives NaN correlations for that region.
"""

from __future__ import annotations

import warnings
from functools import lru_cache

import numpy as np
from numpy.lib.stride_tricks import sliding_window_view

__all__ = [
    "n_links", "n_regions_from_links", "n_regions_from_mc_size",
    "n_frames", "window_starts",
    "ts2fc", "ts2dfc_stream", "ts2dfc_streams", "matrix2vec", "vec2matrix",
    "dfc_stream2dfc", "dfc_speeds", "dfc_stream2mc",
    "mc_compact_to_full", "mc_full_to_compact", "mc_bytes",
    "stream_index", "mc_index", "link_from_mc_index",
    "link_table", "mc_link_table", "mc_to_stream_index", "mc_rows_of_region",
    "to_matlab_stream", "from_matlab_stream",
]

# Peak memory (bytes) used by one block of intermediate correlations.
_BLOCK_BYTES = 256 * 1024 ** 2


# ---------------------------------------------------------------------------
# Size helpers
# ---------------------------------------------------------------------------
def n_links(n_regions: int) -> int:
    """Number of undirected links L = N(N-1)/2."""
    return int(n_regions) * (int(n_regions) - 1) // 2


def n_regions_from_links(L: int) -> int:
    """Invert L = N(N-1)/2 (same formula as the MATLAB code)."""
    n = (1 + np.sqrt(1 + 8 * L)) / 2
    if not np.isclose(n, round(n)):
        raise ValueError(f"{L} is not a valid number of links N(N-1)/2.")
    return int(round(n))


def n_regions_from_mc_size(M: int) -> int:
    """Invert M = N(N-1) for the full (redundant) MC."""
    n = (1 + np.sqrt(1 + 4 * M)) / 2
    if not np.isclose(n, round(n)):
        raise ValueError(f"{M} is not a valid full-MC size N(N-1).")
    return int(round(n))


def n_frames(T: int, W: int, lag: int | None = None) -> int:
    """Number of sliding windows produced by TS2dFCstream for (T, W, lag)."""
    lag = W if lag is None else lag
    return 0 if T < W else (T - W) // lag + 1


def window_starts(T: int, W: int, lag: int | None = None) -> np.ndarray:
    """0-based start index of each window (window k covers [s, s+W))."""
    lag = W if lag is None else lag
    return np.arange(0, T - W + 1, lag) if T >= W else np.arange(0)


@lru_cache(maxsize=16)
def _triu(n: int):
    iu, ju = np.triu_indices(n, 1)
    iu.flags.writeable = False
    ju.flags.writeable = False
    return iu, ju


# ---------------------------------------------------------------------------
# Input checks
# ---------------------------------------------------------------------------
def _check_ts(ts) -> np.ndarray:
    ts = np.asarray(ts)
    if ts.ndim == 1:
        raise ValueError(
            "Time series is 1-D. nilearn maskers return a 1-D (n_regions,) "
            "array when given a single 3-D volume; you need a 4-D image "
            "giving a (n_timepoints, n_regions) array.")
    if ts.ndim != 2:
        raise ValueError(
            f"Expected one subject's time series with shape (T, N); got "
            f"{ts.shape}. For a group array (S, T, N) loop over axis 0.")
    if ts.shape[0] < 3:
        raise ValueError(f"Need at least 3 time points, got shape {ts.shape}.")
    if ts.shape[1] < 2:
        raise ValueError(f"Need at least 2 regions, got shape {ts.shape}.")
    return ts.astype(np.float64, copy=False)


def _check_stream(stream) -> np.ndarray:
    """Return a dFC stream in '2D' (F, L) form, accepting (F, L) or (F, N, N)."""
    s = np.asarray(stream)
    if s.ndim == 3:
        if s.shape[1] != s.shape[2]:
            raise ValueError(
                f"A 3D dFC stream must be (F, N, N); got {s.shape}. If this "
                "is a MATLAB (N, N, F) stream use from_matlab_stream() first.")
        return matrix2vec(s)
    if s.ndim != 2:
        raise ValueError(f"dFC stream must be 2D (F, L) or 3D (F, N, N); got {s.shape}.")
    F, L = s.shape

    def _tri(x):
        n = (1 + np.sqrt(1 + 8 * x)) / 2
        return x >= 1 and np.isclose(n, round(n))

    if not _tri(L):
        hint = (" It looks like a MATLAB-layout (L, F) stream - use "
                "from_matlab_stream()." if _tri(F) else "")
        raise ValueError(f"Stream second axis ({L}) is not N(N-1)/2.{hint}")
    return s


def _corr_finalize(c: np.ndarray, square: bool) -> np.ndarray:
    """Clip rounding overshoot; put exact 1 on the diagonal (NaN stays NaN),
    as MATLAB corr() does."""
    np.clip(c, -1.0, 1.0, out=c)
    if square:
        d = np.diagonal(c, axis1=-2, axis2=-1).copy()
        d[np.isfinite(d)] = 1.0
        idx = np.arange(c.shape[-1])
        c[..., idx, idx] = d
    return c


def _zscore(x: np.ndarray, axis: int) -> np.ndarray:
    """Population z-score along `axis`. Constant or NaN-containing vectors
    become all-NaN, so they yield NaN correlations (MATLAB corr behaviour)."""
    x = np.asarray(x, dtype=np.float64)
    mu = x.mean(axis=axis, keepdims=True)
    xc = x - mu
    sd = np.sqrt((xc * xc).mean(axis=axis, keepdims=True))
    constant = np.ptp(x, axis=axis, keepdims=True) == 0
    with np.errstate(invalid="ignore", divide="ignore"):
        z = xc / sd
    z = np.where(constant | ~np.isfinite(sd), np.nan, z)
    return z


# ---------------------------------------------------------------------------
# Static FC  (TS2FC.m)
# ---------------------------------------------------------------------------
def ts2fc(ts, fmt: str = "2D") -> np.ndarray:
    """Static functional connectivity (Pearson correlation between regions).

    Parameters
    ----------
    ts : array (T, N)   - rows are time points, columns are regions
                          (direct output of NiftiLabelsMasker.transform).
    fmt : '2D' -> (N, N) matrix,  '1D' -> (L,) upper-triangle link vector.
    """
    ts = _check_ts(ts)
    T, N = ts.shape
    z = _zscore(ts, axis=0)
    fc = _corr_finalize((z.T @ z) / T, square=True)
    fmt = fmt.upper()
    if fmt == "1D":
        return fc[_triu(N)]
    if fmt == "2D":
        return fc
    raise ValueError("fmt must be '1D' or '2D'.")


# ---------------------------------------------------------------------------
# dFC stream  (TS2dFCstream.m)
# ---------------------------------------------------------------------------
def ts2dfc_stream(ts, W: int, lag: int | None = None, fmt: str = "2D",
                  dtype=np.float64, method: str = "auto") -> np.ndarray:
    """Sliding-window dFC stream.

    Windows are [0, W), [lag, lag+W), ... while the window fits in T,
    exactly as TS2dFCstream.m. Number of frames F = (T - W) // lag + 1.

    Parameters
    ----------
    ts  : (T, N) time series.
    W   : window length in samples (TRs), >= 2.
    lag : window shift in samples. Default = W (non-overlapping), the
          toolbox default.
    fmt : '2D' -> (F, L) link-by-frame stream; '3D' -> (F, N, N).
    method : 'direct'  - one correlation matrix per window (MATLAB algorithm);
             'cumsum'  - running sums, same result to ~1e-12 but much faster
                         for many windows / large N;
             'auto'    - 'cumsum' when ts has no NaN/inf, else 'direct'
                         (keeps MATLAB's per-window NaN behaviour).
    """
    ts = _check_ts(ts)
    W, lag = _check_window(ts.shape[0], W, lag)
    fmt = fmt.upper()
    if fmt not in ("2D", "3D"):
        raise ValueError("fmt must be '2D' or '3D'.")
    method = _pick_method(ts, method)
    if method == "cumsum":
        s = _SlidingCorr(ts).stream(W, lag, dtype)
        return s if fmt == "2D" else vec2matrix(s)
    return _stream_direct(ts, W, lag, fmt, dtype)


def ts2dfc_streams(ts, windows, lag: int | None = None, dtype=np.float64,
                   method: str = "auto"):
    """Generator over several window sizes: yields (W, stream (F, L)).
    Running sums are computed once and reused, so W = 3..107 costs little
    more than a single window. lag=None means lag = W for every window."""
    ts = _check_ts(ts)
    method = _pick_method(ts, method)
    engine = _SlidingCorr(ts) if method == "cumsum" else None
    for W in windows:
        W_, lag_ = _check_window(ts.shape[0], W, lag)
        if engine is not None:
            yield W_, engine.stream(W_, lag_, dtype)
        else:
            yield W_, _stream_direct(ts, W_, lag_, "2D", dtype)


def _check_window(T, W, lag):
    W = int(W)
    lag = W if lag is None else int(lag)
    if W < 2:
        raise ValueError("Window size W must be >= 2 (correlation needs 2 points).")
    if lag < 1:
        raise ValueError("lag must be >= 1.")
    if n_frames(T, W, lag) == 0:
        raise ValueError(f"Window W={W} is longer than the time series (T={T}).")
    return W, lag


def _pick_method(ts, method):
    method = method.lower()
    if method not in ("auto", "direct", "cumsum"):
        raise ValueError("method must be 'auto', 'direct' or 'cumsum'.")
    finite = bool(np.isfinite(ts).all())
    if method == "auto":
        return "cumsum" if finite else "direct"
    if method == "cumsum" and not finite:
        raise ValueError("method='cumsum' needs finite data; use 'direct' or 'auto'.")
    return method


def _stream_direct(ts, W, lag, fmt, dtype, starts=None):
    T, N = ts.shape
    starts = window_starts(T, W, lag) if starts is None else np.asarray(starts)
    F = len(starts)
    windows = sliding_window_view(ts, W, axis=0)          # (T-W+1, N, W)
    iu, ju = _triu(N)
    out = np.empty((F, len(iu)) if fmt == "2D" else (F, N, N), dtype=dtype)
    chunk = max(1, _BLOCK_BYTES // (8 * (N * N + N * W)))
    for c0 in range(0, F, chunk):
        x = windows[starts[c0:c0 + chunk]]                 # (f, N, W)
        z = _zscore(x, axis=-1)
        c = _corr_finalize(np.matmul(z, z.transpose(0, 2, 1)) / W, square=True)
        out[c0:c0 + len(x)] = c[:, iu, ju] if fmt == "2D" else c
    return out


class _SlidingCorr:
    """Windowed Pearson correlations from running sums.

    corr_w(x, y) = (Sxy - Sx*Sy/W) / sqrt((Sxx - Sx^2/W) (Syy - Sy^2/W)),
    with S. the sums inside the window, taken as differences of cumulative
    sums, so every window size reuses the same O(T*L) pre-computation.
    Regions are centred and scaled over the whole run first (Pearson
    correlation is invariant to this). Frames in which some region has an
    almost-zero variance inside the window (where this formula loses
    precision, mainly W = 2 or 3) are recomputed with the direct method, so
    results match the MATLAB algorithm to ~1e-10 or better, including NaN
    for regions that are constant inside a window.
    """

    def __init__(self, ts):
        T, N = ts.shape
        self.ts = ts
        self.T, self.N = T, N
        self.iu, self.ju = _triu(N)
        self.const = np.ptp(ts, axis=0) == 0
        sd = ts.std(axis=0)
        x = (ts - ts.mean(axis=0)) / np.where(self.const | (sd == 0), 1.0, sd)
        z = np.zeros((1, N))
        self.cx = np.vstack([z, np.cumsum(x, axis=0)])
        self.cxx = np.vstack([z, np.cumsum(x * x, axis=0)])
        L = len(self.iu)
        self.cxy = np.empty((T + 1, L))
        self.cxy[0] = 0.0
        step = max(1, _BLOCK_BYTES // (8 * 3 * T))
        for l0 in range(0, L, step):
            sl = slice(l0, l0 + step)
            self.cxy[1:, sl] = np.cumsum(x[:, self.iu[sl]] * x[:, self.ju[sl]], axis=0)
        # below this window "variance sum" the one-pass formula is not trusted
        self.recheck = 1e8 * np.finfo(float).eps * max(T, 1)

    def stream(self, W, lag, dtype=np.float64):
        F = n_frames(self.T, W, lag)
        s = slice(0, (F - 1) * lag + 1, lag)               # window starts
        e = slice(W, W + (F - 1) * lag + 1, lag)           # window ends (exclusive)
        sx = self.cx[e] - self.cx[s]                       # (F, N)
        var = (self.cxx[e] - self.cxx[s]) - sx * sx / W    # W * window variance
        mx = sx / W
        with np.errstate(invalid="ignore", divide="ignore"):
            inv = 1.0 / np.sqrt(np.where(var > 0, var, np.nan))
        inv[:, self.const] = np.nan
        L = len(self.iu)
        out = np.empty((F, L), dtype=dtype)
        step = max(1, _BLOCK_BYTES // (8 * 3 * F))
        for l0 in range(0, L, step):
            sl = slice(l0, l0 + step)
            i, j = self.iu[sl], self.ju[sl]
            r = self.cxy[e, sl] - self.cxy[s, sl]
            r -= sx[:, i] * mx[:, j]
            r *= inv[:, i]
            r *= inv[:, j]
            np.clip(r, -1.0, 1.0, out=r)
            out[:, sl] = r
        # frames needing the exact (direct) computation
        redo = np.flatnonzero(((var < self.recheck) & ~self.const[None, :]).any(axis=1))
        if redo.size:
            out[redo] = _stream_direct(self.ts, W, lag, "2D", dtype,
                                       starts=redo * lag)
        return out


# ---------------------------------------------------------------------------
# Matrix <-> vector  (Matrix2Vec.m)
# ---------------------------------------------------------------------------
def matrix2vec(m) -> np.ndarray:
    """(N, N) -> (L,)   or   (F, N, N) -> (F, L)   (upper triangle, k=1)."""
    m = np.asarray(m)
    if m.ndim not in (2, 3) or m.shape[-1] != m.shape[-2]:
        raise ValueError(f"Expected (N, N) or (F, N, N); got {m.shape}.")
    iu, ju = _triu(m.shape[-1])
    return m[..., iu, ju]


def vec2matrix(v, diag: float = 1.0) -> np.ndarray:
    """Inverse of matrix2vec: (L,) -> (N, N) or (F, L) -> (F, N, N), symmetric."""
    v = np.asarray(v)
    if v.ndim not in (1, 2):
        raise ValueError(f"Expected (L,) or (F, L); got {v.shape}.")
    N = n_regions_from_links(v.shape[-1])
    iu, ju = _triu(N)
    m = np.zeros(v.shape[:-1] + (N, N), dtype=v.dtype)
    m[..., iu, ju] = v
    m[..., ju, iu] = v
    idx = np.arange(N)
    m[..., idx, idx] = diag
    return m


def to_matlab_stream(stream) -> np.ndarray:
    """Python layout -> MATLAB layout: (F, L)->(L, F), (F, N, N)->(N, N, F)."""
    s = np.asarray(stream)
    if s.ndim == 2:
        return s.T
    if s.ndim == 3:
        return np.moveaxis(s, 0, -1)
    raise ValueError(f"Unexpected stream shape {s.shape}.")


def from_matlab_stream(stream) -> np.ndarray:
    """MATLAB layout -> Python layout: (L, F)->(F, L), (N, N, F)->(F, N, N)."""
    s = np.asarray(stream)
    if s.ndim == 2:
        return s.T
    if s.ndim == 3:
        return np.moveaxis(s, -1, 0)
    raise ValueError(f"Unexpected stream shape {s.shape}.")


# ---------------------------------------------------------------------------
# dFC matrix  (dFCstream2dFC.m)
# ---------------------------------------------------------------------------
def dfc_stream2dfc(stream) -> np.ndarray:
    """dFC matrix (F, F): correlation between the FC link-vectors of every
    pair of frames. Accepts (F, L) or (F, N, N)."""
    s = _check_stream(stream)
    z = _zscore(s, axis=1)                                 # over links
    return _corr_finalize((z @ z.T) / s.shape[1], square=True)


# ---------------------------------------------------------------------------
# dFC speeds  (dFC_Speeds.m)
# ---------------------------------------------------------------------------
def dfc_speeds(stream, vstep: int = 1):
    """dFC speed: v(s) = 1 - corr(FC(s), FC(s + vstep)).

    Returns (typical_speed, speeds) where typical_speed = median(speeds)
    (NaN if any speed is NaN, like MATLAB median) and speeds has length
    F - vstep.

    Toolbox advice: with lag = W use vstep = 1; with an oversampled stream
    (lag = 1) use vstep = W to compare non-overlapping windows.
    """
    s = _check_stream(stream)
    vstep = int(vstep)
    if vstep < 1:
        raise ValueError("vstep must be >= 1.")
    F, L = s.shape
    if F - vstep < 1:
        return np.nan, np.empty(0)
    z = _zscore(s, axis=1)
    r = np.einsum("ij,ij->i", z[:-vstep], z[vstep:]) / L
    speeds = 1.0 - np.clip(r, -1.0, 1.0)
    typ = np.nan if np.isnan(speeds).any() else float(np.median(speeds))
    return typ, speeds


# ---------------------------------------------------------------------------
# Index helpers (0-based)  (Which_*.m)
# ---------------------------------------------------------------------------
def stream_index(i, j, n: int):
    """Stream (link) index of the undirected link {i, j}; i != j.
    Vectorised. MATLAB Which_StreamIndex_ThisLink(i+1, j+1) - 1."""
    i, j = np.asarray(i), np.asarray(j)
    if np.any(i == j):
        raise ValueError("Self-links are not part of the stream.")
    a, b = np.minimum(i, j), np.maximum(i, j)
    if np.any(b >= n) or np.any(a < 0):
        raise ValueError(f"Region index out of range for n={n}.")
    return a * n - a * (a + 1) // 2 + (b - a - 1)


def mc_index(i, j, n: int):
    """Row/column of the directed link i->j in the full MC. Vectorised.
    MATLAB Which_MCIndex_ThisLink(i+1, j+1) - 1."""
    i, j = np.asarray(i), np.asarray(j)
    if np.any(i == j):
        raise ValueError("Self-loops are excluded from the MC representation.")
    if np.any(np.maximum(i, j) >= n) or np.any(np.minimum(i, j) < 0):
        raise ValueError(f"Region index out of range for n={n}.")
    return (n - 1) * i + np.where(j < i, j, j - 1)


def link_from_mc_index(idx, n: int):
    """Directed link (i, j) for a full-MC row/column index. Vectorised.
    MATLAB Which_Link_ThisMCIndex(idx+1) - 1."""
    idx = np.asarray(idx)
    if np.any(idx >= n * (n - 1)) or np.any(idx < 0):
        raise ValueError(f"MC index out of range for n={n}.")
    i = idx // (n - 1)
    s = idx % (n - 1)
    return i, np.where(s < i, s, s + 1)


def link_table(n: int) -> np.ndarray:
    """(L, 2) table: row k = regions (i, j), i < j, of stream link k."""
    iu, ju = _triu(n)
    return np.column_stack([iu, ju])


def mc_link_table(n: int) -> np.ndarray:
    """(N(N-1), 2) table: row m = directed link (i, j) of full-MC index m."""
    i, j = np.nonzero(~np.eye(n, dtype=bool))             # row-major == MATLAB order
    return np.column_stack([i, j])


def mc_to_stream_index(n: int) -> np.ndarray:
    """For each full-MC index, the stream index of the same undirected link."""
    t = mc_link_table(n)
    return stream_index(t[:, 0], t[:, 1], n)


def mc_rows_of_region(region: int, n: int) -> slice:
    """Rows of the full MC holding all links that start at `region`
    (the reason the toolbox uses the redundant form)."""
    return slice(region * (n - 1), (region + 1) * (n - 1))


# ---------------------------------------------------------------------------
# Meta-connectivity  (dFCstream2MC.m)
# ---------------------------------------------------------------------------
def mc_bytes(n_regions: int, form: str = "compact", dtype=np.float32) -> int:
    """Memory needed for one MC matrix."""
    size = n_links(n_regions) if form == "compact" else n_regions * (n_regions - 1)
    return size * size * np.dtype(dtype).itemsize


def dfc_stream2mc(stream, form: str = "compact", dtype=np.float64,
                  out: str | None = None, max_memory_gb: float = 4.0,
                  verbose: bool = False) -> np.ndarray:
    """Meta-connectivity: correlation between the time courses (across
    frames) of every pair of links of the dFC stream.

    Parameters
    ----------
    stream : (F, L) or (F, N, N) dFC stream (from ts2dfc_stream).
    form   : 'compact' -> (L, L), one row per undirected link (stream order);
             'full'    -> (N(N-1), N(N-1)), the redundant directed-link
                          matrix returned by dFCstream2MC.m. Every compact
                          entry appears four times in it.
    dtype  : output dtype (float32 halves memory).
    out    : optional .npy path. If given, the result is written block-wise
             into a memory-mapped file, so matrices larger than RAM work.
    max_memory_gb : refuse to allocate an in-RAM result larger than this.

    Notes
    -----
    * Same-link entries are exactly 1 (also for constant links), like MATLAB.
    * Size grows as N^4: N=68 -> compact 2278^2 (~21 MB float32),
      N=400 -> compact 79800^2 (~25 GB float32). Use `out=` for large N.
    """
    s = _check_stream(stream)
    F, L = s.shape
    n = n_regions_from_links(L)
    if F < 3:
        warnings.warn(f"MC from only {F} frames is degenerate; use a smaller "
                      "window or lag to obtain more frames.")
    form = form.lower()
    if form not in ("compact", "full"):
        raise ValueError("form must be 'compact' or 'full'.")

    z = _zscore(s, axis=0)                                 # each link over frames
    if form == "compact":
        key = np.arange(L)
    else:
        key = mc_to_stream_index(n)                        # MC index -> link
        z = z[:, key]
    size = z.shape[1]
    dtype = np.dtype(dtype)
    nbytes = size * size * dtype.itemsize

    if out is None:
        if nbytes > max_memory_gb * 1024 ** 3:
            raise MemoryError(
                f"MC ({form}) for N={n} needs {nbytes / 1024 ** 3:.1f} GB "
                f"(> max_memory_gb={max_memory_gb}). Pass out='file.npy' to "
                "write it to disk" + (", use form='compact'" if form == "full" else "")
                + (", or dtype=float32" if dtype.itemsize > 4 else "") + ".")
        mc = np.empty((size, size), dtype=dtype)
    else:
        mc = np.lib.format.open_memmap(out, mode="w+", dtype=dtype,
                                       shape=(size, size))

    block = max(1, _BLOCK_BYTES // (8 * size))
    for r0 in range(0, size, block):
        r1 = min(size, r0 + block)
        b = (z[:, r0:r1].T @ z) / F
        np.clip(b, -1.0, 1.0, out=b)
        b[key[r0:r1, None] == key[None, :]] = 1.0          # same undirected link
        mc[r0:r1] = b
        if verbose and (r1 == size or (r0 // block) % 20 == 0):
            print(f"     MC rows {r1}/{size}")
    if out is not None:
        mc.flush()
    return mc


def mc_compact_to_full(mc_compact, out: str | None = None) -> np.ndarray:
    """Expand a compact (L, L) MC to the full redundant (N(N-1), N(N-1)) form."""
    mc_compact = np.asarray(mc_compact) if out is None else mc_compact
    n = n_regions_from_links(mc_compact.shape[0])
    key = mc_to_stream_index(n)
    size = len(key)
    if out is None:
        return mc_compact[np.ix_(key, key)]
    full = np.lib.format.open_memmap(out, mode="w+", dtype=mc_compact.dtype,
                                     shape=(size, size))
    block = max(1, _BLOCK_BYTES // (mc_compact.dtype.itemsize * size))
    for r0 in range(0, size, block):
        full[r0:r0 + block] = np.asarray(mc_compact[key[r0:r0 + block]])[:, key]
    full.flush()
    return full


def mc_full_to_compact(mc_full) -> np.ndarray:
    """Reduce a full MC to compact (L, L), keeping the i<j direction of each link."""
    n = n_regions_from_mc_size(np.shape(mc_full)[0])
    t = link_table(n)
    sel = mc_index(t[:, 0], t[:, 1], n)
    return np.asarray(mc_full)[np.ix_(sel, sel)]
