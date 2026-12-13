# codeforproject2/ (written by the main session)

## 1. Overview
16 files, all git-tracked; added 2024-09-28; most files have mtime 2024-06-20 (earlier than the commit, so the code predates the repo import). Three files were touched later: `calc_stochastic_charac.m` (mtime 2025-12-21, git 2026-01-03), `mahal1.m` (mtime 2026-09-15), `run_temporal_dynamics.m` (mtime 2026-09-15, git 2026-10-22; the only file first committed late). Content: a MATLAB toolkit for **dFC "dominant subspaces → temporal stability (Mahalanobis and angular distance) → entropy"** analyses. Authorship of the original toolkit is not stated in the files I read. UNCERTAIN: whether it is third-party code (the `readme.txt` pipeline description matches the Battaglia-style stability framework cited in the thesis, but I did not find a citation in the files).

## 2. File table
| path | mtime / git | what it does | tag |
|---|---|---|---|
| `codeforproject2/readme.txt` | 2024-06-20 | Pipeline order: `calc_dom_subspaces.m` (BOLD phase coherence + PCA → `dom_sub.mat`) → `calc_temp_stability.m` (Mahalanobis & angular distance temporal-stability matrices) → `calc_stochastic_charac.m` (mean and SD of entropy) → `AIC_plot.m`, `entropy_plot_errorbar.m`, `frobenius_entropy_calc.m`, `fro_ent_violin.m` (violin of Frobenius distance between "ToM" and "Pain" ROI groups, and entropy for three ROI groups) | N-STATE? / SUPPORT |
| `codeforproject2/SD_Notes.md` | 2025-02-28 | The researcher's edit plan: "(1) Edit the dFC from the whole time to event boundary and within event time (TRs); (2) which brain regions to calculate dFC; (3) all matlab files" | **bridge N-EVENT × dFC** (plan only) |
| `codeforproject2/run_temporal_dynamics.m` | 2026-09-15 / 2026-10-22 | Driver for a 3-D array subjects × time × ROIs. It loads `C:\Datasets\Main\TS_p25ai0202\time_series_1\TS_HCP_common_subjects.mat`, variable `aligned_timeseries.{rest_ts,movie_ts,smt_ts}` (condition set in code, movie by default), requires ≥ 30 subjects and **uses only the last 30**, then runs dominant subspaces. The data path sits in another account's folder (`p25ai0202`). | N-STATE? (new, exploratory) |
| `codeforproject2/mahal1.m`, `calc_*.m`, `zscore_conversion.m`, `demean.m`, `violin.m`, `AIC_plot.m`, `entropy_plot_errorbar.m`, `fro_ent_violin.m`, `frobenius_entropy_calc.m` | 2024-06-20 (mahal1: 2026-09-15) | Helper/analysis functions of the toolkit | SUPPORT |
| `codeforproject2/README.md`, `adif.m` | 2025-02-28 / 2025-12-05 | README is 18 bytes; `adif.m` is an 81-byte stub (same-named files: `Leida/LEiDA/adif.m` 81 B, `Work/adif.m` 87 B; contents not compared) | orphan |

## 3. Reading
- Two eras: a 2024-06 toolkit (probably imported) plus a **very recent (Sep–Oct 2026) re-use on HCP-parcellation time series, 3 tasks, 30 subjects**. `Work/recreate_figure2_angular_stability.m` (2026-09-15) is a same-day companion (see `Work_part2.md`). This looks like the start of a **temporal-stability (Battaglia-style) analysis across rest/movie/SMT**, not yet connected to age.
- Zero outputs are stored in this folder: no `dom_sub.mat`, no figures. Status: **scaffold, no results**.
- `TS_HCP_common_subjects.mat` has the same HCP-Glasser naming as the "HCP_360" parcellation in the GAMM deck 2. UNCERTAIN whether the same collaborator-produced time series are used.

## 4. Links to thesis / GAMM
- Thesis §3.2 defines vdFC as 1 − corr between consecutive FC matrices; this toolkit's Mahalanobis/angular stability is a different dFC metric family. The thesis does not use it.
- Possible link to GAMM deck 2 (Glasser time series). UNCERTAIN.

## 5. Questions for the researcher
- Is `codeforproject2` your code or a lab-provided toolkit? Who is the author to credit?
- Is the Sep–Oct 2026 temporal-stability work intended as part of a paper, and does it include age?
- `TS_p25ai0202` belongs to which collaborator? Can their data be used in a paper that carries your authorship?
