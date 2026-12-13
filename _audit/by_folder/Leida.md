# Leida/ (written by the main session)

## 1. Overview
136 files outside `.git`, 120 MB. The main repo does **not track its files**: it records `Leida/LEiDA` only as an embedded-repo gitlink (mode 160000, commit `8676662`, added in `3b66d95` 2025-12-13) with **no `.gitmodules` entry** (`git submodule status` errors "no submodule mapping found"), so a clone of the main repo gets an empty folder and a broken reference. All file mtimes 2025-12-03/04. It is a **clone of a third-party repo**: `origin https://github.com/juanitacabral/LEiDA` (Joana Cabral et al.; 30 commits, newest 2025-05-12 "LEiDA Toolbox running on an example dataset"). Provenance verified through `Leida/LEiDA/.git` (remote and log).

## 2. What is upstream vs local
- Upstream-tracked top-level files: `Aging_data.mat`, `LEiDA_data.m`, `LEiDA_Cluster.m`, `LEiDA_analysis.m`, `LEiDA_Clusters.mat`, `Static_FC.mat`, `LEiDA_Toolbox_Matlab_May2025.zip`, `MNI152_T1_10mm_brain_mask.nii`, `aal_cog.txt`, `adif.m`, `demean.m`, `dunns.m`, `plot_nodes_in_cortex.m`, `readme.txt`, plus subfolders `LEiDA/`, `MUSIC_preadolescents/`, `Remission from Major Depression/`.
- Local additions (not tracked upstream): `Leida/LEiDA/LEiDA_results.mat` (2.3 MB) and `Leida/LEiDA_results.mat` (2.3 MB, outside the clone); and a copy `LEiDA_results.mat` in the repo root (2,316,319 B vs 2,316,522 B and 2,310,012 B: three different sizes, contents not opened).
- Modified vs upstream HEAD: `Leida/LEiDA/LEiDA/LEiDA.m` (one file; the diff was not read).
- `readme.txt` says the example data `Aging_data.mat` come from Cabral et al., "Fine-grained analysis of functional connectivity dynamics links cognitive performance in healthy aging to spontaneous switching between brain states" (the toolbox's own aging example, not Cam-CAN).

## 3. Reading
- This is a **tutorial/reproduction run of the LEiDA toolbox** (Dec 2025) on its bundled dataset. No script outside `Leida/` calls LEiDA on Cam-CAN data (grep: the only mentions of "LEiDA" outside `Leida/` are in `codeforproject2/calc_dom_subspaces.m` (a phase-coherence step), two `Work/event_evoked_activity_*` notebooks, `Work/Plots_new_data copy.ipynb` and `Work/QUICK_START_GUIDE.md`; I did not open them: see `Work_part1.md`/`Work_part2.md`).
- Tag: SUPPORT (third-party code); **N-STATE? is not supported by any Cam-CAN result in the repo**. Status: abandoned exploration.

## 4. Links to thesis / GAMM
None found. The thesis does not mention LEiDA. (Do not cite or include third-party results as your own.)

## 5. Questions for the researcher
- Was the LEiDA run meant to become an analysis of Cam-CAN states (a possible "state-based" paper) or only a learning exercise?
- Is the modified `Leida/LEiDA/LEiDA/LEiDA.m` your change, and are the three `LEiDA_results.mat` files outputs of your run?
