# Repo root files (written by the main session)

14 files at the repo root (not in a subfolder; file list from `_audit/file_inventory.tsv`). Everything is git-tracked except `LEiDA_results.mat` (also excluded by `.gitignore` `*.mat`).

| path | mtime / git | what it is | tag / status |
|---|---|---|---|
| `README.md` | 2024-05-30 / 2024-05-29→05-30 | 67 bytes: "# Event_Horizon / Codes for Event Boundary Activity of BOLD signals". Original project statement. | N-EVENT (intent) |
| `LICENSE` | 2024-05-29 | 7 KB licence text (not read in detail). | n/a |
| `.gitignore` | 2025-10-31 | 3 patterns: `*.mat`, `dfc_all_results.mat`, `*_speed_series_MC.mat`. So **all `.mat` results (the vdFC outputs) are deliberately not in git**. | note |
| `.gitmodules` | 2025-03-07 | One submodule: `Event_horizon_public` → github.com/Swatantra-D/Event_horizon_public. `Leida/LEiDA` and `insideout` are gitlinks with no entry here. | hygiene |
| `cam-cann_memolab.R` | 2024-06-03 / 2024-05-30→06-10 | 5.8 KB R script that installs packages (tidyverse, igraph, NetworkToolbox …); it appears to be the memory-lab R code the June 2024 plan says to translate to Python (`Log_notebooks/First_set_of_tasks_June.md`). The first lines read only; origin author UNCERTAIN (cf. "code accompanying Rose Cooper"). | SUPPORT (third-party, onboarding) |
| `dfc_speeds_summary.csv` | 2025-07-02 / 2025-07-15 | 2-column table `Group,dFC_Speed` with 543 data rows: Young 181, Middle 180, Old 182. A July 2025 group-level dFC-speed summary on a **543-subject** set (not 645). Probably produced by a dFC-walk script like `untitled.m` (inferred from the date and the group split, not verified). Not referenced by any later script I looked at (I did not grep every file for it). | N-VDFC (early vintage) |
| `untitled.m` | 2025-06-24 / 2025-06-30 | "dFC Walk Analysis for Three Age Groups": adds `dFCwalk-main` to path, calculates dFC-walk speeds per subject, group statistics for young/middle/old. 299 bytes, header comments only. | N-VDFC (early) |
| `LEiDA_results.mat` | 2025-12-03 / untracked | Output of the LEiDA toolbox run (see `Leida.md`). | SUPPORT |
| `plot_parcellation.ipynb` | 2025-12-21 / 2026-01-03 | 12 code cells: loads Desikan–Killiany (neuroparc) and Shen-268 atlases, a Sherlock free-recall subject (`C:\Datasets\Sherlock\sub5_ts\…`), extracts sphere-masker time series and plots with plotly; 1 embedded image. A notebook on a different dataset (Sherlock) used to visualise atlases/ROIs. | SUPPORT / scratch |
| `140391.log`, `140391.err` | 2025-08-27 / same | SLURM job output of a MATLAB R2024a run: error "Unable to change current folder to '/iitjhome/r23ab0003/event_horizon/Event_Horizon/HPC_scripts/mat_files/conn_all_final_resting.m'" (path is a file, not a folder). | SUPPORT (failed job log) |
| `copied_subjects.log`, `copy.err`, `missing_subjects.log` | 2025-08-27 / same | `copied_subjects.log`: list of 543 `sub-CC…` IDs copied (subject IDs only; not reproduced here). `copy.err`, `missing_subjects.log` are empty. 543 matches the 543-subject set in `dfc_speeds_summary.csv`. | SUPPORT |

Notes
- The **543-subject** vintage (Jul–Aug 2025: `dfc_speeds_summary.csv`, `copied_subjects.log`) differs from the 645 used in the thesis. UNCERTAIN how 543 → 645 happened (more preprocessing in 2026?).
- The Aug 2025 `HPC_scripts` job failure and subject-copy logs suggest a cluster preprocessing push in Aug 2025.
