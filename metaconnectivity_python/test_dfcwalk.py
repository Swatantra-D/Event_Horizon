"""
Self-checks for dfcwalk.py / timeseries_io.py.
Run:  python test_dfcwalk.py      (or: pytest test_dfcwalk.py)

* nilearn masker output dimensions (synthetic NIfTI, needs nilearn)
* MATLAB 1-based index formulas, translated literally, vs the 0-based port
* literal loop re-implementations of TS2FC / TS2dFCstream / dFC_Speeds /
  dFCstream2dFC / dFCstream2MC (np.corrcoef) vs the vectorised port
"""
import os
import sys
import warnings

import numpy as np

sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
import dfcwalk as dw                                          # noqa: E402
import timeseries_io as tio                                   # noqa: E402

RNG = np.random.default_rng(42)


def _ts(T=90, N=9):
    x = np.cumsum(RNG.standard_normal((T, N)), axis=0) + RNG.standard_normal((T, N)) * 3
    return x + 500.0                                          # raw-BOLD-like offset


# ---------------------------------------------------------------- nilearn
def test_nilearn_dimensions():
    try:
        import nibabel as nib
        from nilearn.maskers import (MultiNiftiLabelsMasker, MultiNiftiMasker,
                                     NiftiLabelsMasker)
    except ImportError:
        print("  (nilearn not installed - skipped)")
        return
    aff = np.diag([3.0, 3.0, 3.0, 1.0])
    atlas = np.zeros((8, 8, 8), np.int32)
    atlas[:4, :4], atlas[4:, :4], atlas[:4, 4:], atlas[4:, 4:, :4] = 1, 2, 5, 9
    atlas_img = nib.Nifti1Image(atlas, aff)
    imgs = [nib.Nifti1Image(RNG.standard_normal((8, 8, 8, T)).astype(np.float32), aff)
            for T in (40, 40, 33)]
    with warnings.catch_warnings():
        warnings.simplefilter("ignore")
        m = NiftiLabelsMasker(labels_img=atlas_img).fit()
        one = m.transform(imgs[0])
        multi = MultiNiftiLabelsMasker(labels_img=atlas_img).fit().transform(imgs)
        vox = MultiNiftiMasker(mask_img=nib.Nifti1Image((atlas > 0).astype(np.int8), aff)
                               ).fit().transform(imgs)
    assert one.shape == (40, 4)                                    # (T, N)
    assert [a.shape for a in multi] == [(40, 4), (40, 4), (33, 4)]  # list of (T_i, N)
    assert all(a.shape[0] == T for a, T in zip(vox, (40, 40, 33)))  # list of (T_i, V)
    assert tio.labels_from_masker(m) == [1, 2, 5, 9]
    subs = tio.to_subject_list(multi, n_regions=4, verbose=False)
    assert dw.ts2fc(subs[2]).shape == (4, 4)
    assert dw.ts2dfc_stream(subs[2], 10, 1).shape == (24, 6)       # F = (33-10)//1+1
    print("  nilearn: NiftiLabelsMasker (T, N); Multi* -> list of (T_i, N|V)  OK")


# ---------------------------------------------------------------- indices
def test_matlab_index_formulas():
    n = 7
    for i in range(1, n + 1):
        for j in range(1, n + 1):
            if i == j:
                continue
            a, b = min(i, j), max(i, j)                           # Which_StreamIndex_ThisLink
            ml_stream = (a - 1) * n - sum(range(0, a)) + b - a
            assert dw.stream_index(i - 1, j - 1, n) + 1 == ml_stream
            suffix = j if j < i else j - 1                        # Which_MCIndex_ThisLink
            ml_mc = (n - 1) * (i - 1) + suffix
            assert dw.mc_index(i - 1, j - 1, n) + 1 == ml_mc
            ii = int(np.ceil(ml_mc / (n - 1)))                    # Which_Link_ThisMCIndex
            suf = ml_mc - (n - 1) * (ii - 1)
            jj = suf + 1 if suf >= ii else suf
            li, lj = dw.link_from_mc_index(ml_mc - 1, n)
            assert (li + 1, lj + 1) == (ii, jj) == (i, j)
    # MATLAB find(tril(ones(n),-1)) is column-major -> same links as triu_indices
    r, c = np.nonzero(np.tril(np.ones((n, n)), -1).T)            # transpose = column-major walk
    assert np.array_equal(np.column_stack([r, c]), dw.link_table(n))
    print("  MATLAB index formulas and link ordering  OK")


# ---------------------------------------------------------------- literal references
def _ref_fc(ts):
    return np.corrcoef(ts, rowvar=False)


def _ref_stream(ts, W, lag):
    T, N = ts.shape
    iu, ju = np.triu_indices(N, 1)
    out, wstart, wstop = [], 0, W
    while wstop <= T:                                             # same loop as TS2dFCstream.m
        out.append(_ref_fc(ts[wstart:wstop])[iu, ju])
        wstart += lag
        wstop += lag
    return np.array(out)


def _ref_speeds(stream, vstep):
    F = stream.shape[0]
    sp = [1 - np.corrcoef(stream[s], stream[s + vstep])[0, 1]
          for s in range(F - 1) if s + vstep < F]
    return np.median(sp), np.array(sp)


def _ref_mc_full(stream):
    F, L = stream.shape
    n = dw.n_regions_from_links(L)
    small = np.corrcoef(stream, rowvar=False)
    np.fill_diagonal(small, 1.0)
    links = [(i, j) for i in range(n) for j in range(n) if i != j]
    mc = np.empty((len(links), len(links)))
    for p, (i, j) in enumerate(links):
        for q, (k, l) in enumerate(links):
            mc[p, q] = small[dw.stream_index(i, j, n), dw.stream_index(k, l, n)]
    return mc


def test_against_literal_references():
    ts = _ts()
    assert np.allclose(dw.ts2fc(ts), _ref_fc(ts), atol=1e-12)
    for W, lag in [(2, 1), (3, 1), (10, 1), (15, 4), (30, None)]:
        ref = _ref_stream(ts, W, W if lag is None else lag)
        for method in ("direct", "cumsum"):
            got = dw.ts2dfc_stream(ts, W, lag, method=method)
            assert got.shape == ref.shape
            assert np.allclose(got, ref, atol=1e-8), (W, lag, method)
        assert np.allclose(dw.matrix2vec(dw.ts2dfc_stream(ts, W, lag, "3D")), ref, atol=1e-8)
    st = dw.ts2dfc_stream(ts, 12, 2)
    assert np.allclose(dw.dfc_stream2dfc(st), np.corrcoef(st), atol=1e-12)
    for vstep in (1, 3):
        t, sp = dw.dfc_speeds(st, vstep)
        tr, spr = _ref_speeds(st, vstep)
        assert np.allclose(sp, spr, atol=1e-12) and np.isclose(t, tr)
    full = dw.dfc_stream2mc(st, form="full")
    assert np.allclose(full, _ref_mc_full(st), atol=1e-12)
    comp = dw.dfc_stream2mc(st, form="compact")
    assert np.allclose(dw.mc_compact_to_full(comp), full, atol=1e-12)
    assert np.allclose(dw.mc_full_to_compact(full), comp, atol=1e-12)
    print("  FC / dFC stream (direct + cumsum) / dFC / speeds / MC vs literal loops  OK")


def test_nan_behaviour():
    ts = _ts(60, 6)
    ts[:, 2] = 0.0                                                # dead region
    ts[20:26, 4] = 7.0                                            # constant inside some windows
    fc = dw.ts2fc(ts)
    assert np.isnan(fc[2, [0, 1, 3, 4, 5]]).all() and np.isnan(fc[2, 2])
    a = dw.ts2dfc_stream(ts, 5, 1, method="direct")
    b = dw.ts2dfc_stream(ts, 5, 1, method="cumsum")
    assert np.array_equal(np.isnan(a), np.isnan(b))
    assert np.nanmax(np.abs(a - b)) < 1e-8
    print("  NaN pattern for constant regions/windows matches MATLAB corr  OK")


# ---------------------------------------------------------------- loading
def test_loader_layouts():
    S, T, N = 3, 50, 8
    x = RNG.standard_normal((S, T, N))
    assert tio.to_subject_list(x, verbose=False)[0].shape == (T, N)
    assert tio.to_subject_list(np.transpose(x, (1, 2, 0)), layout="TNS",
                               verbose=False)[1].shape == (T, N)
    rag = np.empty((2, 1), dtype=object)                          # MATLAB cell / ragged npy
    rag[0, 0], rag[1, 0] = x[0], x[1, :41]
    assert [a.shape for a in tio.to_subject_list(rag, verbose=False)] == [(T, N), (41, N)]
    try:
        tio.to_subject_list(np.transpose(x, (0, 2, 1)), n_regions=N, verbose=False)
        raise AssertionError("transposed data not caught")
    except ValueError:
        pass
    try:
        dw.ts2fc(x[0, 0])
        raise AssertionError("1-D data not caught")
    except ValueError:
        pass
    kept, keep, _ = tio.drop_regions(list(x), [0, 5])
    assert kept[0].shape == (T, N - 2) and keep.tolist() == [1, 2, 3, 4, 6, 7]
    print("  loader layouts, ragged data, orientation guards  OK")


if __name__ == "__main__":
    for name, fn in list(globals().items()):
        if name.startswith("test_") and callable(fn):
            print(name)
            fn()
    print("all checks passed")
