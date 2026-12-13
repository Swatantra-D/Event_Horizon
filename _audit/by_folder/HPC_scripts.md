# HPC_scripts/ (by-folder report)

Indexer: read-only subagent, 2026-10-23. Paths repo-relative. Base: `HPC_scripts/` (abbrev. `H/`).

## 1. Slice overview

- Job scripts and MATLAB/Python scripts used on the IIT Jodhpur HPC cluster (SLURM, partitions `fat`/`medium`, user dir `/iitjhome/r23ab0003/...`, data on `/scratch/data/r23ab0003/dataset/camcan/raw_data/...`) to **preprocess and denoise Cam-CAN movie and rest fMRI with CONN/SPM12**, plus 2 early fMRIPrep scripts and 2 Python ROI-time-series stubs. 23 files, about 50 KB. All tracked.
- Dates. mtime: 2025-02-25 (most; checkout/copy date), 2025-03-07/11, 2025-08-27, 2026-02-22. Git: first 2025-01-07 (fMRIPrep scripts, then at repo-top `HPC_scripts/`), reorganised into `sh_files/ mat_files/ py_files/ logs/ bash_files/` on 2025-02-22 (`aed9938`, `886d26b`), last touch 2026-04-04 (`48f3d0a`, only `bash_files/Untitled-1.yaml`). Real activity window: 2025-01 to 2025-03 (movie preprocessing for the three age groups) and 2025-08-27 (rest scripts).
- Nothing here computes vdFC, surrogates or parcellation proper. The scripts stop at "denoised, smoothed MNI NIfTI" (CONN output `swau*` / `dswau*`). The chain continues in `Work/` (section 3).
- Sensitive-ish items, listed by name only: `H/bash_files/Untitled-1.yaml` (and `H/logs/log_notebook.txt`, 5 lines) contain lists of Cam-CAN participant IDs (`sub-CC...`); `Untitled-1.yaml` line 12 contains a lab-server username and IP; `H/mat_files/conn_all_final_resting_Jeet_server.m` uses another person's cluster directory (`/scratch/data/p24ai0201/softwares/...`, "Jeet" per the file name) so it is a copy for someone else's account. No passwords or tokens found. The user's own e-mail is in `H/sh_files/one_sub_conn_batch.sh` (`#SBATCH --mail-user`).

## 2. File table

| path | type | mtime / git first-last | what it does | inputs -> outputs | pipeline step | tag | status |
|---|---|---|---|---|---|---|---|
| `H/sh_files/fmriprep_allsub_slurm.sh`, `fmriprep_allsub_slurm_small_mov.sh` | SLURM | 2025-02-25 / 2025-01-07 .. 2025-02-22 | fMRIPrep 23.2.1 via Singularity, one participant at a time, `--output-spaces T1w fsaverage`, `raw_rest_small` / `raw_mov_small` BIDS dirs | BIDS -> `derivatives/` | preprocessing (ABANDONED route) | SUPPORT | superseded by CONN; files differ only in `BASEDIR` |
| `H/sh_files/fmriprep_swarm_small.sh`, `datalad_get_all.sh` | empty (0 B) | 2025-02-25 | placeholders | | | | empty |
| `H/sh_files/one_sub_conn_batch.sh` | SLURM | 2025-02-25 / 2025-01-17 .. 2025-02-22 | 12 h, 128 CPU, 300 GB, runs `/iitjhome/.../slurm_commands/one_sub_connbatch.m` | -> CONN project per subject | CONN test (1 subject) | SUPPORT | test |
| `H/mat_files/one_sub_connbatch.m` | MATLAB | 2025-02-25 / 2025-01-17 .. | CONN `default_mni` one subject at a time, TR 2.47, band-pass [0.008 0.1], confounds WM, CSF, Motion, Scrubbing, conditions | `conn_test3/` | test | SUPPORT | test |
| `H/mat_files/twenty_sub_connbatch.m` | MATLAB | 2025-02-25 / 2025-01-17 .. | same, batches of 3, `default_mni` + `functional_coregister_affine` (conn_test4, "Movie") | | test | SUPPORT | test |
| `H/mat_files/conn_batch_allsub.m` | MATLAB | 2025-02-25 | template with `/path/to/data_folder` placeholders, batch of 5, default_mni, TR 2.47 | | template | SUPPORT | unused template |
| `H/sh_files/conn_batch_new_test.sh` | SLURM | 2025-02-25 | 10 h, 3 CPU x 64 GB, runs `/iitjhome/r23ab0003/matlab_scripts/Middle_age_preproc.m` | | CONN test (middle-age movie) | SUPPORT | test copy path |
| `H/mat_files/Middle_age_preproc.m`, `conn_allsub_preproc.m` | MATLAB | 2025-03-11, 2025-02-25 / both 2025-02-22 | CONN movie preprocessing+denoising of `raw_mov_small`; ART [3, 0.5] "Conservative"; labels original/smoothed; confounds `'Motion','Scrubbing'` (log says "Motion is not the right word") | -> `Middleage_Movie_camCAN.mat` | preprocessing (EARLY version) | SUPPORT | superseded by `conn_all_final.m` (the two are near-identical) |
| `H/mat_files/conn_all_final.m` | MATLAB | 2025-03-07 / 2025-02-22 .. 2025-03-07 (`516faae` "updated the last corrected version for preproc_denoise") | **Final MOVIE preprocessing + denoising**: realign&unwarp, center, slice-time (descending), ART, structural center, segment&normalize (indirect), smooth 6 mm; remove 4 scans; ART [5, 0.9] "Intermediate"; denoise despike + detrend + band-pass [0.008 0.1] (`regbp = 1`), confounds WM, CSF, realignment, scrubbing, "Effect of Movie"; TR 2.47; QA plots; writes `Conn_Movie_camCAN.mat`. Data folder `young_mov_BIDS/group1`; header comment says "all middleage subjects" (copy/paste) | BIDS subfolders (groups of about 50) -> CONN project + `swau*`/denoised NIfTI | **preprocessing + denoising (movie)** | SUPPORT | key script; public copy exists (section 5) |
| `H/sh_files/conn_batch.sh` | SLURM | 2025-08-27 / 2025-02-22 .. 2025-08-27 (`ea6e86c`) | 8 h, 24 CPU, 14 GB/CPU, `module load matlab`, runs `H/mat_files/conn_all_final_resting.m` (the ONLY job script that points into this repo, `/iitjhome/r23ab0003/event_horizon/Event_Horizon/HPC_scripts/mat_files/...`) | | submits rest CONN job | SUPPORT | live |
| `H/mat_files/conn_all_final_resting.m` | MATLAB | 2025-08-27 / 2025-08-27 | **Final REST version** of `conn_all_final.m`: `Rest_preproc/group_14`, files `sub-*_epi_rest.nii.gz`, TR 1.97, ART [3, 0.5] "Conservative", condition "Rest" | | preprocessing + denoising (rest) | SUPPORT | key script |
| `H/mat_files/conn_all_final_resting_Jeet_server.m` | MATLAB | 2025-08-27 / 2025-08-27 | same as above for another user's cluster paths and `group_10` | | rest (other account) | SUPPORT | other person's setup; flag |
| `H/sh_files/copy_move_middleage.sh` | SLURM | 2025-02-25 / 2025-02-22 | copies "Middle" group subjects (from `camCAN_data.csv`, column Group) between BIDS folders (96 CPU, 400 GB) | `Raw_movie_BIDS` -> `middle_age_mov_BIDS` | data organisation | SUPPORT | one-off |
| `H/sh_files/copy_sub_data.sh` | SLURM | 2025-08-27 / 2025-08-27 | copies subjects listed in `Work/data/subject_ids_desikan_68.csv` (name in comment; the repo has `subject_ids_desikan_70.csv` and others, not `_68`) from `Raw_rest` to `Rest_preproc`; **the whole body is commented out** | | data organisation (rest) | SUPPORT | no-op as saved |
| `H/sh_files/parcellation_python.sh` | SLURM | 2025-02-25 / 2025-02-22 | 3 min, medium, 12 CPU; `pip install nltools`; runs `/iitjhome/.../python_scripts/parcellation_PMN.py` | | ROI time-series (PMN) | N-EVENT | early |
| `H/py_files/parcellation_PMN.py` | Python | 2025-02-25 / 2025-02-22 | nilearn masker over `wausub*.nii.gz` of `middle_mov_BIDS` with ROI file `PM_voxel_clusters.nii` (posterior-medial network, ROIs from "Rose A. Cooper 2021" per comment: pHipp, Prec, PCC, MPFC, PHC, RSC, aAG, pAG); the sphere-masker version and the `np.save` are COMMENTED OUT, so the file loads files and prints a count only | -> (would write `Middle_age_PMN_time_series.npy`) | parcellation (PMN) | N-EVENT | stub; differs from `Work/parcellation_PMN.py` (74 vs 79 lines; Work version adds pip installs, seaborn, ipywidgets) |
| `H/py_files/boundary_evoked_psc.py` | Python | 2025-02-26 / 2025-02-22 .. 2025-02-26 (3 commits "boundary evoked psc changed", "updates of boundary_psc") | planning script: "boundary-evoked PSC for ROIs = PSC at boundary minus PSC between boundaries (GPT suggested)"; ROI list AMY, TP, aPHC, PRC, isthmus, MTG, VC (Desikan indices listed); ends at "get the paths of the files" with no computation | | **event-boundary PSC** (never implemented here) | N-EVENT | abandoned stub |
| `H/logs/log_notebook.txt` | text lab-notebook | 2025-02-25 / 2025-02-24 "added logs" | troubleshooting log for CONN jobs: "too many open files" (ulimit) traced to CONN's ROI-consistency check loading all subjects, so data are split into groups of 50 (middle_mov_1..4, young, old); one subject without T1w (sub-CC121144); job IDs; **"changed movement threshold to intermediate since some subs had too many scrubbing (25!)"**; added `realignment` for motion denoising, lower-cased `scrubbing`, added QA plots; "analysis done = 0" | | provenance of CONN settings | SUPPORT | valuable provenance; contains 5 participant IDs |
| `H/bash_files/Untitled-1.yaml` | NOT YAML; bash scratch (37 lines, 9.9 KB) | 2026-02-22 / 2025-02-22 .. 2026-04-04 | `cp -r` loops with lists of Cam-CAN subject IDs to build `young_mov_BIDS`, `old_mov_BIDS`, `middle`, `conn_test3/4/14`; one `pscp` from the cluster to `C:\Datasets\Main\conn_test4_swau` | | data organisation | SUPPORT | scratch; contains subject lists, server IP |
| `H/mat_files/script.txt` | 0 B | 2025-08-27 | empty | | | | empty |

## 3. Pipeline (what the scripts show, in order)

1. (Jan 2025, abandoned) fMRIPrep on small test sets: `fmriprep_allsub_slurm*.sh`.
2. Organise raw BIDS by age group: `Untitled-1.yaml`, `copy_move_middleage.sh`, later `copy_sub_data.sh`; groups of about 50 subjects (log).
3. CONN preprocessing + denoising per group: `conn_all_final.m` (movie, 2.47 s) and `conn_all_final_resting.m` (rest, 1.97 s), launched by `conn_batch.sh`. Output = CONN project + `swau*` / denoised volumes, copied to the local machine (`pscp` line in `Untitled-1.yaml`).
4. Local / `Work/` stage (other slices): `Work/parcellation_*.py` / `*_TS_allroi.ipynb` (ROI time series: PMN, Desikan, Schaefer, Glasser) -> `Work/vdfc_extraction_*.m` (uses `dFCwalk-main`) -> `Work/V_dFC_central_tendency_output.m` -> `Work/plot_*` and the notebook `Work/plot_tasks_groups_.ipynb`.
5. Later HPC work lives in `Work/`, not here: `Work/conn_all_final_rest_group16_batch.m` (2026-08-24), `Work/conn_all_final_smt_part1_batch.m` + `conn_all_final_smt_part1_array.sh` + `submit_conn_all_final_smt_part1_array.sh` (SMT, 2026-08-24), `Work/new_preprocessing_denoising.m` (2026-10-22), `Work/copy_selected_subjects.sh`, `Work/move_excluded_subjects.sh` (2026-06-25). The SMT preprocessing scripts are therefore NOT in `HPC_scripts/` (SMT is one of the thesis's three conditions), and they date from Aug 2026, after the thesis (April 2026) and after the March 2026 vdFC run. UNCERTAIN how SMT data entering the thesis were preprocessed (maybe earlier scripts on another machine, or the Aug 2026 run is a reprocessing).
6. Does any script here call a `Work/` script? Only one cross-reference exists, in a commented block of `copy_sub_data.sh` (`Work/data/subject_ids_desikan_68.csv`). Everything else points to cluster-home copies (`/iitjhome/.../matlab_scripts`, `/python_scripts`, `/slurm_commands`).

## 4. Settings vs the thesis (flags, not resolved)

| Setting | Thesis (section 3.1.3, `_audit/converted/thesis_final_Swatantra.md` lines 795-804) | Script | Match |
|---|---|---|---|
| remove first scans | 4 | `removescans = 4` (`conn_all_final.m:68`) | yes |
| slice order | descending | descending | yes |
| TR | movie 2.47, rest/SMT 1.97 | movie 2.47, rest 1.97 | yes |
| ART thresholds | "3 SD global signal, 0.5 mm" (all tasks) | **movie [5, 0.9]** (`conn_all_final.m:71`, "Intermediate"), rest [3, 0.5] (`conn_all_final_resting.m:70`) | **NO for movie.** `logs/log_notebook.txt` says the threshold was relaxed to "intermediate" for movie because some subjects had 25 scrubbed volumes. Later `Work/new_preprocessing_denoising.m:88` (movie, 2026-10-22) is back to [3, 0.5] |
| filtering | "high-pass 0.008 Hz (regbp = 1)" | `filter = [0.008 0.1]`, `regbp = 1` = band-pass 0.008-0.1 Hz | partly (thesis omits the upper cut-off). `Work/new_preprocessing_denoising.m:96` (Oct 2026) removes band-pass (`[0 inf]`), a different pipeline |
| confounds | WM, CSF, 6 motion, scrubbing, task boxcar | WM, CSF, realignment, scrubbing, Effect of Movie/Rest | yes (number of 'realignment' regressors not stated) |
| smoothing | not checked | FWHM 6 mm | n/a |
| preprocessing engine | CONN (SPM12) | CONN + SPM12 | yes; fMRIPrep is not mentioned in the thesis |

## 5. Results present / missing

- No analysis results are in this folder (no figures/CSV). Only code and one log. Missing outputs: CONN projects, `swau*`, `Conn_*_camCAN.mat`, SLURM `*.log/*.err`, `PMN_time_series.npy`, QA plots.
- The movie script has a public, path-sanitised copy in the submodule `Event_horizon_public/conn_preproc_denoise.m` (see `by_folder/Event_horizon_public.md`).

## 6. Narrative assignment

- SUPPORT (the entire CONN/fMRIPrep/copy stack): feeds N-VDFC and N-GAMM equally.
- N-EVENT (2 files): `py_files/boundary_evoked_psc.py`, `py_files/parcellation_PMN.py`, `sh_files/parcellation_python.sh`. They are the earliest dated trace of the repo's original aim (Feb 2025: boundary-evoked PSC in posterior-medial ROIs); both are stubs.
- N-STATE?: nothing.

## 7. Orphans / dead ends

- `fmriprep_swarm_small.sh`, `datalad_get_all.sh`, `mat_files/script.txt` (empty).
- fMRIPrep scripts (superseded), `one_sub_*`, `twenty_sub_connbatch.m`, `conn_batch_allsub.m` (templates/tests), `Middle_age_preproc.m` + `conn_allsub_preproc.m` (near-duplicates of an older version).
- `copy_sub_data.sh` (all commented), `conn_batch_new_test.sh` (points to a path outside the repo).
- `boundary_evoked_psc.py`, `parcellation_PMN.py` (stubs).
- `bash_files/Untitled-1.yaml` (wrong extension).
- `conn_all_final_resting_Jeet_server.m` (other user's setup).

## 8. Links to thesis / GAMM

- Thesis section 3.1.3 preprocessing: mostly matches, but ART threshold for the movie task and the band-pass wording do not (table above). This matters for the thesis claim "movie slowing is attenuated" (r = -0.373 short) because movie data used a more permissive motion threshold than rest, which could change motion-related vdFC variance (hypothesis, not tested).
- GAMM decks use BOLD amplitude (`Work/amplitude_subject.m` etc.), which depends on the same denoising (band-pass and despiking affect amplitude), so the pipeline version matters: March 2025 band-pass 0.008-0.1 Hz (this folder) vs October 2026 no band-pass (`Work/new_preprocessing_denoising.m`).
- N-EVENT: the 2025-02 stubs show the original plan (boundary-evoked PSC in PMN ROIs; ROI coordinates from a 2021 PMN paper), consistent with README "Codes for Event Boundary Activity of BOLD signals" and thesis 5.9 treating events as future work.

## 9. Questions for the researcher

- Which ART thresholds produced the movie data in the thesis, [5, 0.9] (this folder, March 2025) or [3, 0.5]? Was movie data later reprocessed (October 2026 `new_preprocessing_denoising.m`, no band-pass)?
- Which scripts preprocessed the SMT data (not in `HPC_scripts/`)? Were rest group 14/10 runs the final ones?
- Was any boundary-evoked PSC analysis ever completed (this folder only has the plan), and where are its outputs?
- Is `conn_all_final_resting_Jeet_server.m` yours or a colleague's? May it be shared/published?
- Can `Untitled-1.yaml`/`log_notebook.txt` (participant ID lists) be kept in the public repo?
