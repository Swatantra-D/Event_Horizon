# Work_part2: non-notebook, non-python, non-data files directly in `Work/`

Indexer: Work_part2 (read-only). Today = 2026-10-23. Paths are repo-relative. Git dates come from `_audit/file_inventory.tsv`. "m" = mtime. No `git diff` differences exist between the working tree and the index for these files, so a later mtime than the last commit is only a copy-date effect.

## 1. Slice overview

- 108 files directly in `Work/`: 73 `.m`, 2 `.R`, 9 `.md`, 6 `.csv`, 4 `.png`, 4 `.sh`, 1 `.ps1`, 3 `.txt`, 2 `.asv`, 1 `comparism_results` (no extension), 1 `.nii.gz`, 1 `.pkl`, 1 `.mat`.
- All are tracked in git except `Work/time_series_movie_data_2026-06-25_19-34-59.mat` (69.8 MB, excluded by `.gitignore` `*.mat`).
- Date range, from git first commit to last: 2024-09-28 (`merge_time_sereis_to_get_bold.m`) to 2026-10-22 (the Sep 2026 scripts, committed that day as "updates before push").
- Three vintages are visible:
  - 2025 exploratory vdFC (Jun-Dec 2025).
  - Thesis-vintage vdFC on Suman Saha's AAL-115 time series (Jan-May 2026, thesis dated April 2026).
  - Re-preprocessed data (CONN reruns on HPC, Jun-Sep 2026, Desikan / Schaefer-400 / Glasser-HCP atlases) with a new vdFC rerun and a phase-based "vidFC" and meta-connectivity (MC) extraction.
- Almost every script has hard-coded `C:\Datasets\...` or `/scratch/...` paths. No script runs from the repo as is.
- Most results (`.mat`, figures, CSV outputs) are NOT in the repo. See section 4.

## 2. File table (clusters)

Tag key: V = N-VDFC, G = N-GAMM, E = N-EVENT, S = SUPPORT, O = OTHER. `x` / `x copy` / `x_new` are collapsed into one row.

### A. Thesis-vintage vdFC extraction (2026) and central tendency

| path | m / git first-last | what it does | inputs -> outputs | tag | status |
|---|---|---|---|---|---|
| `Work/vdfc_extraction_local.m` | m 2026-08-19 / git 2026-02-05 -> 2026-08-24 | Sliding-window vdFC for all subjects and windows via dFCwalk (`TS2dFCstream`, `dFC_Speeds`, lag=1). Phase-randomisation call is a commented toggle (lines 82-84). Git version 48f3d0a (2026-04-04) had the incoherent call ACTIVE. Current version loads Aug-2026 movie Desikan/HCP data, windows 3:4. | `timeseries_115_suman_{rst,movie,smt}_dtd_bp_214928012026.mat` (Mar-Apr 2026 versions) -> `vDFC_results_suman_{task}_dtd_bp[_phase_rand_{coherent,incoherent}]_W3_107_<HHMMddmmyyyy>.mat` | V | **source of the surrogates**; the thesis-era version only survives in git history |
| `Work/vdfc_and_MC_extraction.m` | m 2026-08-24 / git 2026-08-24 | HPC copy of the above (`/scratch/data/p25ai0202/swat/...`), HCP-atlas movie data, W3:107, same commented surrogate toggle | `TS_movie_HCP_*.mat` -> `vdFC_results_HCP_movie_dswau_W3_107_*.mat` | V/G | Aug-2026 rerun lineage |
| `Work/vdfc_extraction_v2.m` | m 2026-09-18 / git 2026-10-22 | Same vdFC, W3:107, for one rest HCP file (bandpassed, with age) | `TS_rest_hcp_with_age_bandpass.mat` -> merged vdFC `.mat` | V/G | Sep-2026 rest-only test |
| `Work/vdfc_extraction_sub_networks.m` | m 2026-04-06 / git 2026-02-05 -> 2026-05-25 | vdFC per subnetwork (DMN, VN, Limbic, Subcort, FPN, SMN, Cerebellum; AAL-115 indices hard-coded), **windows 3:30 only**. The file path is edited by hand per task (only SMT active). | Suman AAL-115 TS -> `vDFC_results_suman_{task}_dtd_bp_3_30_all_subnetworks_<HHMM>_06042026.mat` | V | feeds thesis 4.2 |
| `Work/V_dFC_central_tendency_output.m` | m 2026-06-30 / git 2026-04-04 -> 2026-08-24 | **Window-bin pooling and per-subject mean/median/sd** (rest and SMT 3:8 / 8:30 / 31:107; movie 3:6 / 7:24 / 25:85). The loader block (lines 108-122) is commented, so it runs only after hand-uncommenting. Surrogate file names are in comments. | merged vdFC `.mat` (empirical, PR-coherent, PR-incoherent) + `movie_sorted.mat` + demographics CSV -> `speed_series_binned_alltasks_*.mat`, `{median,mean,sd}_speeds_alltasks_*.mat`, `vdfc_central_tendency_all_data_<HHMMddmmyyyy>.csv` | V (feeds G) | key script |
| `Work/V_dFC_central_tendency_output copy.m` | m 2026-08-19 / git 2026-08-24 | Per-condition variant for the NEW Desikan runs (`vDFC_results_dsk_{rst,movie,smt}_dswau_W3_107_<HHMM>01072026.mat`, i.e. 1 Jul 2026), same bins, one CSV per task | -> `vdfc_central_tendency_<task>_*.csv` | G | Aug-2026 lineage |
| `Work/V_dFC_central_tendency_output_single_task.m` | m 2026-09-19 / git 2026-10-22 | Same for a 20-subject rest test ("RH ... npo/bp ... 20sub", 18 Sep 2026); writes `.xlsx` | -> `vdfc_central_tendency_rest_rest20_nobp.xlsx` | O | bandpass / no-bandpass check |
| `Work/vdfc_valuescalculation.m`, `Work/dfc_get_speeds_server.m`, `Work/movie_vdfc.m` | git 2025-10-31; 2025-11-10; 2025-12-13 -> 2026-01-03 | Older fixed-window vdFC (W6:25; W3:8 for 30 subjects; W=4,48) | `movie_sorted` / `time_series_data_*` -> `merged_data.mat` | V | superseded |

### B. Phase-based "vidFC" (instantaneous FC speeds) and meta-connectivity (MC)

| path | m / git | what it does | tag | status |
|---|---|---|---|---|
| `Work/Calculate_idFC.m` (m 2025-12-28) and `Calculate_idFC copy.m` (m 2026-01-07, git 2026-01-03 -> 02-05) | 2025-12-13 -> 2026-02-05 | Hilbert-phase iFC per subject (Butterworth 0.02-0.1 Hz) -> `vidFC_rst_suman_nisha_nanremoved.mat`. The "copy" is the LARGER and NEWER file. It adds leading-eigenvector subspaces, temporal distance matrices (TDM) via `calc_temp_stability`, and age-group splitting. | O (phase / subspace stability) | `copy` is the more complete one |
| `Work/vidfc_server.m`, `Work/ivdfc_analysis.m` | git 2025-12 -> 2026-02; 2025-12-13 -> 2026-02-05 | Speeds + MC from stored iFC (`dFC_Speeds`, `dFCstream2MC`) for movie/SMT; `ivdfc_analysis.m` plots age vs vidFC with Spearman | O | exploratory |
| `Work/vidfc_extraction.m` (m 2026-08-24) / `vidfc_extraction copy.m` (m 2026-09-14) | 2026-08-24; 2026-10-22 | Phase iFC -> vidFC for HCP-atlas SMT. The copy stores the full iFC streams. They are NOT identical. | O/G | Aug-Sep 2026 |
| `Work/vidfc_central_tendency.m`, `Work/vidfc_check_age_corr.m` | 2026-08-24 | Merge vidFC to CSV (`vidfc_central_tendency_<task>_*.csv`); Pearson r of vidFC vs age (`age_vidFC_speed_correlation.csv`) | O | check scripts |
| `Work/vidfc_compact_MC.m`, `Work/vidfc_to_MC.m`, `Work/vidfc_old_subjects_and_ifc_correlations.m` | 2026-08-24 -> 2026-10-22 | vidFC plus meta-connectivity matrices (full or "compact top-4000-variance links"); iFC adjacent-time correlation for 5 subjects | O (MC) | extraction only, no downstream analysis (grep finds MC used nowhere else) |
| `Work/recreate_figure2_angular_stability.m` | m 2026-09-15 / git 2026-10-22 | Replicates "the paper's" 3x3 Figure 2B (angular distance of leading subspaces; Young/Middle/Old x Rest/Movie/SMT; 18-44 / 45-65 / 66-88) on 20 subjects per group | O | replication of an external paper. Probably the Saha et al. 2026 bioRxiv, UNCERTAIN |
| `Work/adif.m` | 2025-12-13 | angle-difference helper | S | |

### C. Thesis-figure plotting and group statistics (Jan-May 2026)

| path | m / git | what it does | tag | status |
|---|---|---|---|---|
| `Work/plot_dist_final.m` (m 04-08, git 04-05 -> 05-25), `plot_dist_final copy.m` (m 04-05, git 05-25) | | Age-group KDE histograms in 3 rows. `plot_dist_final.m`: Empirical / Coherent / Incoherent (movie long bin selected, `AgeGroupHistograms_movie_long*.png/.fig/.svg`). The copy: Rest / Movie / SMT (long bin, `AgeGroupHistograms_all_tasks_long*`). Both print KS tables. | V | candidates for Fig 4.8 and 4.9 / S1-S3 |
| `Work/plot_vdfc_correlation_mean_and_three_groups.m` (m 02-25, git 02-05 -> 04-04) | | Two panels: scatter + Pearson r of per-subject MEAN vdFC at **window=6 TR** (loaded from the `6_20` run of 29 Jan 2026), and violin/box plots with pairwise KS stars. Saves into `...\Final_results_for_paper`. | V | matches thesis Fig 4.5-4.7 |
| `Work/plot_vdfc_correlation_and_groups.m`, `plot_vdfc_correlation_and_three_groups copy.m` | m 02-05; 01-29 | Same two-panel plot for the MEDIAN, earlier version | V | superseded |
| `Work/plot_vdfc_correlation_mean_binned_windows.m` (m 02-11) / `... copy.m` (m 04-05, larger and newer) | git 2026-04-04 -> 04-05 | Binned-window correlation and violin plots. The copy adds the short-window Empirical / Incoherent / Coherent distribution panel (`vdfc_short_window_distributions_empirical_incoherent_coherent_<task>`) and `vdfc_speed_distribution_all_conditions_<window>_<task>`. | V | candidate for Fig 4.9 / S1-S3 |
| `Work/age_wise_bar_violin_plots.m` | m 2026-05-25 | Bar + violin plots by age group x task x window from `vdfc_central_tendency_all_data_120830032026.csv` | V | |
| `Work/between_group_and_task_comparisn.m` (m 04-04) | | Raincloud / violin grid of median vdFC per window with KS stars (`kstest2` lines 201-223), CSV input only (30 Mar 2026 run) | V | candidate for Fig 4.3 / 4.4 |
| `Work/plot_vdfc_between_tasks_comparisn.m` = `..._new.m` | identical, md5 a859b007... | Between-task distributions from the 29 Jan 2026 `6_20` runs | V | duplicate |
| `Work/plot_subnetwork_dist.m` (m 04-06) | git 2026-04-05 -> 05-25 | Subnetwork violins (speed-series and per-subject binned-median), rows rest/movie/smt, pairwise **rank-sum + BH-FDR** (`pairwise_ranksum_fdr`), writes `fdr_stats_{speed,median}_<window>_<ts>.csv`. Uses bins `{3:8, 9:30, 31:107}`. | V | candidate for Fig 4.10 / 4.11 |
| `Work/plot_vdfc_all_subnetworks.m`, `..._window_binned.m`, `..._binned.m` | 2026-02-05 -> 05-25 | Per-subnetwork scatter (Pearson) + violin (KS); the "binned" version is the newest | V | superseded by `plot_subnetwork_dist.m` |
| `Work/figure1.m`, `Work/subplots_per_groups.m`, `Work/box_plots_mean_vdfc.m`, `Work/calculate_group_stats.m` | git 2025-11 -> 2026-02 | 2025 plots with 4 age groups (18-34 / 35-50 / 51-65 / 66+), Spearman, boxcharts | V | old age-group scheme, not used in the thesis |
| `Work/vdfc_fit_graph.m` (+ `.asv`) | git 2025-11-10 -> 2026-02-05 | Quadratic fit, three-group distributions | V | old |
| `Work/plot_timeseries_first_subject.m` | 2026-02-05 | sanity plot | S | |

### D. 2025 exploratory vdFC (dFC-walk era), including event-related remnants

| path | git first-last | what it does | tag | status |
|---|---|---|---|---|
| `Work/dFC_walk_group_analysis.m` | 2025-06-30 | First vdFC pipeline on `young/middle/old_dfc.mat` | V | oldest |
| `Work/dfc_speed_graph.m` (107 KB) + `.asv`, `dfc_speed_graph_copy.m`, `dfc_speed_graph_resting.m` | 2025-06-30 -> 2025-09-22 | Big exploratory script: window sweeps, KS and Kruskal-Wallis tests, box plots, speed histograms, **event vs between-event vdFC** (`EventsBYDCopy.csv`; sections "Analysis 1: directional change (Events vs Between-Events)" and "Analysis 2: age effect on event processing"). ~173 "event" lines. | V + **E** | the only vdFC-at-event-boundary work in this slice |
| `Work/dfc_speed_analysis_resting_all.m`, `..._movie_all.m`, `..._movie_all_sumansdata.m`, `Work/dfc_speeds_server_extract.m` | 2025-09-22 -> 2025-12 | Desikan / Schaefer (then Suman AAL) all-subject runs; correlation summary CSVs and KS tables (`ks_test_results_*_window_movie.csv`) written to unseen folders | V | the switch to Suman's AAL data is `..._sumansdata.m`, 2025-10-31 -> 11-10 |
| `Work/merge_time_sereis_to_get_bold.m` | 2024-09-28 -> 11-28 | merge fMRI volumes into 4D | S | oldest file, pre-vdFC |
| `Work/EventsBYDCopy.csv` | 2025-02-22 | 192 rows: `Time,Events,Evs,Event_windows,Between_boundary` (movie event-boundary annotation) | E | |
| `Work/entropy_ttest_results.csv`, `entropy_ttest_results2.csv` | 2025-06-04 | Young/Middle/Old t-tests of sample and spectral entropy for 17 posterior-medial-type regions (aPHC, MPFC, RSC, aAG, pAG, ...). I counted 1/51 uncorrected sample-entropy p<0.05 and 2/51 spectral. Mostly null. Not produced by any script in this slice (the writers are probably the event notebooks). | E | |
| `Work/comparism_results` (no extension) | 2025-01-28 | Array of correlation coefficients between "flattened timeseries" (0.78-0.98). Preprocessing comparison. | S | |

### E. Statistics: LME (Mar-Apr 2026) and KS summaries

| path | m / git | what it does | tag | status |
|---|---|---|---|---|
| `Work/vdfc_lme_analysis_NO_MOTION.m` (40 KB, m 04-04) | git 2026-04-04 (single commit) | The only LME script wired to real data. Reads `vdfc_central_tendency_all_data_120830032026.csv` (empirical) or the `..._PR_incoherent142604042026.csv` / `..._PR_coherent142304042026.csv` ("for presentation"). `fitlme(vdfc_median ~ age_z*state*window + sex + (1+state+age_z|subject), REML)`, Holm correction, variance decomposition (Geerligs 2015). **Figure 1 block (lines 186-252) = 3x3 scatter, age_z vs median vdFC, prints `State, Window, r = %.3f, p`** (rows rest/SMT/movie, windows short/medium/long) and saves `Figure1_VdFC_vs_Age_pr_emp<ts>.png`. | V (and abandoned LME) | contains the source of thesis Fig 4.1 / 4.2 numbers |
| `Work/vdfc_lme_analysis.R`, `vdfc_lme_analysis.m`, `vdfc_lme_analysis_NO_MOTION.R` | m 03-20 / 03-20 / 03-25 | Template scripts. Data loader is a placeholder (`read.csv("your_data.csv")`, `% dataTable = readtable('your_data.csv')`); `df` is assumed to exist. They have never run as committed. | O | dead |
| `Work/ANALYSIS_DOCUMENTATION.md`, `ALTERNATIVES_NO_MOTION.md`, `QUICK_COMPARISON.md`, `QUICK_START_GUIDE.md`, `SECTION_2_3_EXPLANATION.md` | m 03-20..04-01 / git 2026-04-04 | Generic tutorial-style docs (decision tables, "Quick Answer: YES", example output tables with placeholder numbers such as `age_z 0.0005 p_holm 0.042`). `SECTION_2_3_EXPLANATION.md` line 6 calls V_dFC "voxelwise dynamic functional connectivity". They mention 90-ROI AAL and LEiDA, which do not match the data. They read as AI-assisted boilerplate, UNCERTAIN. | O | no results in them |
| `Work/vd_FC_lme_swat_note.md` (105 B), `Work/vdfc_phase_.md` (327 B) | 2026-04-04 | One-line notes. The first is a stub ("logical pipeline for the vd_FC mixed effect model ... age and window sizes", empty list). The second says coherent randomisation preserves static FC while randomising dFC, and the pipeline is FFT -> shuffle -> IFFT. | O / V | the `vdfc_phase_` note documents the surrogate rationale |
| `Work/vdfc_ks_test_summary.csv` (28 lines) | git 2026-04-04 | Between-TASK KS (rest/smt/movie) per age group x window. Columns: Window, Age Group, Comparison, KS Statistic, P-value, Significance, n1, n2. | V | written by Python notebooks `Work/Untitled-3.ipynb` / `Work/between_task_comparisn_rainclowd.ipynb` (git grep), not MATLAB |
| `Work/vdfc_age_group_ks_test_summary.csv` (28 lines) | git 2026-04-04 -> 05-25 | Between-AGE-GROUP KS per condition x window (27 rows). Same writers. **The numbers equal those quoted in thesis section 4.1.3.** | V | the strongest output-to-thesis link in this slice |

### F. BOLD-amplitude pipeline (m 2026-05-07 .. 05-19, git 2026-05-25 "paper manuscript tex")

| path | what it does | status |
|---|---|---|
| `Work/amplitude_subject.m` (m 05-19) | Working script. RMS per subject x ROI x task from Suman AAL-115 TS (645 x 193 x 115) and global absolute mean per subject; ages from `movie_sorted.mat`. Writes `rmsd_results.csv` (SubjectID, Age, TaskType, ROI, RMSD) and `global_signal_absolute_mean.csv` into `C:\Datasets\Main\vdfc_variables\vdfc_results`. | **outputs not in repo** |
| `Work/run_amplitude_analysis_pipeline.m` (orchestrator) with `compute_roi_amplitude.m`, `normalize_amplitude.m` (z-score per ROI), `correlate_amplitude_age.m` (Pearson, `mafdr` BH, slope/CI), `plot_amplitude_vs_age.m` (3 figures), `load_age_metadata.m` | Documented as producing `amplitude_rms_all_subjects_all_rois.csv`, `amplitude_correlation_results.csv`, `amplitude_by_age_group.csv`, `figures/`. **Defects:** (1) for movie and SMT it reads `data_movie.time_series_data_rst_dtd` and `data_smt.time_series_data_rst_dtd` (lines 71, 91), but `amplitude_subject.m` shows those files hold `time_series_data_movie_dtd` / `time_series_data_smt_dtd`, so the pipeline would error or silently use rest data. (2) `load_age_metadata.m` silently falls back to SYNTHETIC ages `linspace(18,90,645)` if `./data/subjects_age_info.csv` is missing. (3) No output exists anywhere in the repo. | never visibly completed, UNCERTAIN |

### G. Preprocessing (CONN), HPC, subject handling, alignment, SC, spectra

| path | m / git | what it does | tag |
|---|---|---|---|
| `Work/conn_all_final_rest_group16_batch.m` (m 07-29), `conn_all_final_smt_part1_batch.m` (m 07-31), `new_preprocessing_denoising.m` (m 09-13 / git 10-22), `%% This script runs DENOISING ONLY on yo.txt` (m 06-30 / git 08-24) | git 2026-08-24; 2026-10-22 | CONN batches. Steps: realign&unwarp, center, slice-time, ART (thresholds [3, 0.5]), segment&normalise, FWHM 6. Denoising: WM, CSF, realignment, scrubbing (+ "Effect of Rest" in the rest script), despike, detrend. **Band-pass differs by script:** `[0.008 0.1]` (rest batch), commented out (SMT batch), `[0 inf]` = none (`new_preprocessing_denoising.m`, movie TR 2.47, 16 subjects per batch), `[0.008 0.09]` with despiking off (the `.txt`, denoise-only rerun of movie batches). Accounts: `p24ai0201`, `r23ab0003`, `p25ai0202`. | S |
| `Work/conn_all_final_smt_part1_array.sh`, `submit_conn_all_final_smt_part1_array.sh` | git 2026-08-24 | Slurm array wrapper (fat partition, 350 GB, 10 subjects per batch) | S |
| `Work/aalign_subjects_TS.m`, `allign_subjectTS_singletask.m` | git 2026-10-22 | Intersect subjects across tasks, attach ages from `participant_data_all.xlsx` -> `TS_scf400_common_subjects.mat`, `TS_rest_hcp_scf_with_age_bandpass.mat` | S/G |
| `Work/fft.m`, `Work/fft_singletask.m` | m 09-13 / 09-18, git 2026-10-22 | Mean power spectra (per subject x ROI) for rest / movie / SMT time series, with and without band-pass (TR 1.97 / 2.47). Looks like a check of whether band-pass changes the spectrum. | S/O |
| `Work/Untitled-1.m`, `Work/copy_selected_subjects.sh` | m 09-13 | Select 30 young (18-44, the first 30 sorted by age) / 30 middle (48-55) / 30 old (77-85) subjects -> `selected_subjects/*_subjects.txt`, then copy on HPC. Probably feeds the 20-subject rest test. | S |
| `Work/move_excluded_subjects.sh` / `.ps1` + `MOVE_SCRIPT_README.md` | m 2026-06-17 / git 06-25 | Copy / move subjects listed in `excluded_subjects.csv` (the `.py` and `.ipynb` versions are in Part 1). | S |
| `Work/missing_subjects.txt` (53 IDs + header), `Work/subject_ids_movie_data_2026-06-25_19-34-59.csv` (646 IDs + header) | git 2026-08-24 | Participant-ID lists. **Flag: participant-level identifiers, not copied here.** The movie list has 646 IDs vs thesis n = 645. | S |
| `Work/matlab_to_numpy.m` | m 06-08 / git 06-25 | Splits externally supplied `Normalized_SC_with_subIDs.mat` (`Norm_SC`) into matrices, IDs, ages. Twin of `convert_mat_to_python.py`. | S (SC for G) |
| `Work/AAL2_subnet_sumanda.txt` | 2026-02-05 | Subnetwork ROI index lists with AAL2 labels. "sumanda" suggests Suman Saha supplied it. Same indices as `vdfc_extraction_sub_networks.m`. | S/V |

### H. Data / binaries (names only)

| path | size, dates | note |
|---|---|---|
| `Work/time_series_movie_data_2026-06-25_19-34-59.mat` | 69.8 MB, untracked | June-2026 movie time series. Probably the subjects of the 646-ID CSV. UNCERTAIN. |
| `Work/merged_data.pkl` | 23.7 MB, m 2026-06-08, tracked | No script references it. It is adjacent to the SC conversion scripts. **Possible subject-level SC / age data committed to git.** UNCERTAIN. |
| `Work/combined_desikan_mask.nii.gz` | 49 KB, 2025-03-09 | Desikan mask (older Event-boundary era). |
| `Work/dfc_speed_graph.asv` (104 KB), `Work/vdfc_fit_graph.asv` (65 KB) | tracked | MATLAB autosave files, noise. |
| 3 PNGs `{short,medium,long}_window_age_vs_vdfc_scatter_all_groups_scatter.png` | 5,047 B each, 1660x999, **byte-identical (same md5)** | Opened one: completely black or transparent image, no content. Written by `dfc_speed_analysis_resting_all.m` lines 586-604 (Sep 2025). Dead. |
| `Work/vdfc_age_vs_median_by_window_and_file.png` | 1.5 MB, 5352x3536, m 2026-07-02 / git 08-24 | Opened. See section 4. |

### I. Empty files

`Work/rough.m` (0 B), `Work/test_scatter_fit_script.m` (0 B), `Work/script.md` (0 B).

## 3. Clusters / pipelines (order of scripts and linking files)

1. **Thesis pipeline (Suman data, Jan-Apr 2026).**
   Suman's `timeseries_115_suman_{rst,movie,smt}_dtd_bp_214928012026.mat` (AAL-115, detrended, band-passed; TR 1.97 / 2.47)
   -> `vdfc_extraction_local.m` (W3:107, with empirical / coherent / incoherent switches; surrogate function from `dFCwalk-main/PhaseRand_surrogates.m`)
   -> merged `.mat` per task (`..._W3_107_<HHMMddmmyyyy>.mat`; surrogate runs dated 30 Mar 2026 by filename)
   -> `V_dFC_central_tendency_output.m` (bins -> median / mean / sd) -> `vdfc_central_tendency_all_data_120830032026.csv` (empirical, 30 Mar 2026) and the `..._PR_incoherent142604042026.csv` / `..._PR_coherent142304042026.csv` (4 Apr 2026)
   -> plotting/stats: `vdfc_lme_analysis_NO_MOTION.m` (Fig 4.1 scatter and r values), `between_group_and_task_comparisn.m` / `age_wise_bar_violin_plots.m` (rainclouds, KS), Python notebooks (KS CSVs, Fig 4.2 bars).
   Whole-brain scripts for Fig 4.5-4.9 read the earlier `6_20` (29 Jan 2026) and `rest_vdfc_3_107_172228032026` / `movie_vdfc_3_90_183727032026` / `smt_vdfc_3_107_172228032026` merged files.
   Subnetworks: `vdfc_extraction_sub_networks.m` (W3:30, 6 Apr 2026) -> `plot_subnetwork_dist.m`.
2. **Re-preprocessing and rerun (Jun-Oct 2026).**
   CONN scripts (`conn_all_final_*`, `new_preprocessing_denoising.m`) on HPC -> `TS_*_{dsk,HCP,scf400}_*.mat` (Desikan / Glasser-HCP / Schaefer-400; subject IDs in the files)
   -> `aalign_*` (common subjects + age)
   -> `vdfc_and_MC_extraction.m` / `vdfc_extraction_local.m` / `vdfc_extraction_v2.m` (vdFC)
   -> `V_dFC_central_tendency_output copy.m` (per-task CSVs)
   -> the GAMM CSVs and decks (see `_audit/gamm_script_map.md`; the `scf400_dswau` CSV in the GAMM folder is from this lineage).
   Side branches: `fft*.m` (spectra), `Untitled-1.m` + `copy_selected_subjects.sh` (30-per-group subset), `V_dFC_central_tendency_output_single_task.m` (20-subject rest test).
3. **Phase / vidFC / MC (Dec 2025 - Oct 2026).** `Calculate_idFC*.m`, `vidfc_*.m`, `vdfc_and_MC_extraction.m`, `recreate_figure2_angular_stability.m` -> `vidFC_*.mat`, `MC_*.mat` (outside the repo). No consumer script exists.
4. **BOLD amplitude (May 2026).** `amplitude_subject.m` -> `rmsd_results.csv` / `global_signal_absolute_mean.csv` (outside the repo). The orchestrator route (`run_amplitude_analysis_pipeline.m` and helpers) is parallel and broken.
5. **Event-related remnants (2025).** `dfc_speed_graph*.m` + `EventsBYDCopy.csv` (+ entropy CSVs from notebooks). Not carried into any 2026 script in this slice.

## 4. Results present vs missing

Present in this slice, and verified:

- `Work/vdfc_age_group_ks_test_summary.csv`: 27 rows, Young/Middle/Old pairwise KS per condition x window (Short/Medium/Long). Group sizes n = 220 / 212 / 213 (sum 645). The first rows (rest, Short): Young-Middle KS 0.2149, Young-Old 0.5456, Middle-Old 0.3411. These match thesis section 4.1.3 exactly, as do the SMT and movie values I compared (0.4623, 0.3128, 0.1952; 0.3826, 0.2435, 0.2249; movie Long Young-Old 0.2892 and Young-Middle 0.2075).
- `Work/vdfc_ks_test_summary.csv`: 27 rows, task-vs-task KS per age group x window. rest vs movie KS is 0.65-0.96 and significant in all 9 age-group x window cells (movie vs SMT likewise 0.59-0.97). rest vs SMT is non-significant only in the Old group at Short and Medium (e.g. Short, Old: KS 0.0657, p 0.748) and significant elsewhere, including Old at Long.
- `Work/vdfc_age_vs_median_by_window_and_file.png` (opened): two stacked scatter panels, "Age vs vdfc_median by window type and task", Short window, rest and movie. Panel `vdfc_dswau` (rest median about 0.17, movie about 0.245): visually flat across age 18-88, with about 15 rest subjects (and one movie subject) at exactly 0. Panel `vdfc_movrest` (rest about 0.10-0.28, movie about 0.15-0.38): visible decline with age. The generating notebook is not in the repo (grep for "movrest" and "dswau" finds nothing). It was made 2026-07-02, so it compares the new CONN-reprocessed ("dswau" = CONN denoised file prefix) data with an older set. The age effect is visible only in the older data in this panel. It looks like an unresolved replication difference, UNCERTAIN.
- `Work/entropy_ttest_results*.csv`: see D.
- `Work/EventsBYDCopy.csv`, `Work/comparism_results`: inputs and one-off outputs.

Written by scripts but NOT in the repo (and not locatable): `vdfc_central_tendency_all_data_*.csv` (all three), every vdFC `.mat`, `speed_series_binned_*`, `median/mean/sd_speeds_*`, `Figure1_VdFC_vs_Age_pr_emp*.png`, `fixed_effects_results_NO_MOTION.csv`, `variance_decomposition_by_state_NO_MOTION.csv`, `analysis_data_NO_MOTION.csv`, `lme_coefficients_NO_MOTION.csv`, `fdr_stats_*.csv`, `AgeGroupHistograms_*`, `rmsd_results.csv`, `global_signal_absolute_mean.csv`, `amplitude_*` CSVs/figures, `vidFC_*`, `MC_*`, `age_vidFC_speed_correlation.csv`.

## 5. Narrative assignment

| cluster | tag | evidence |
|---|---|---|
| A, C, E (KS CSVs, NO_MOTION.m Fig 1), subnetwork scripts | **N-VDFC** (the thesis) | Window bins, surrogate file names, age groups 18-44 / 45-65 / 66-88, figure layouts and KS numbers match the thesis |
| A (Aug-Oct 2026 reruns), F (amplitude), G (alignment, `TS_*_{dsk,HCP,scf400}`) | **N-GAMM** inputs | The re-preprocessed atlas data, `scf400_dswau` CSV and the BOLD covariate. UNCERTAIN: no script here writes the exact `Subjects_BOLD_amplitudes.csv` or `Average_Amplitude_*` columns the GAMM scripts read (closest: `amplitude_subject.m`) |
| E LME files | predecessor of N-GAMM | same CSV (30 Mar 2026) that GAMM deck 1 appears to use, same question (age x task x window, subject random effect); not in the thesis |
| B (vidFC, MC, angular stability) | **OTHER: "phase-coherence / meta-connectivity vdFC" (N-PHASE)** | A distinct line of work (instantaneous phase iFC, dFCwalk MC, replication of a published Fig 2) Dec 2025 - Oct 2026. It has no result and no consumer, and the thesis does not mention it. |
| D (event vs between-event vdFC, EventsBYDCopy, entropy CSVs) | **N-EVENT** (early, 2025) | `dfc_speed_graph.m` event sections (Aug-Sep 2025). The thesis lists event-boundary analysis only as future work. |
| G (CONN, Slurm, copy / move, SC conversion) | **SUPPORT** | |
| N-STATE (LEiDA, clustering) | not present in this slice | `QUICK_START_GUIDE.md` and the LME docs mention LEiDA only in passing. |

Clusters serving several narratives: `V_dFC_central_tendency_output*.m` (V and G), `vdfc_lme_analysis_NO_MOTION.m` (V figure source and abandoned LME), `dfc_speed_graph.m` (V and E).

## 6. Orphans / dead ends

- Empty: `rough.m`, `test_scatter_fit_script.m`, `script.md`.
- Black PNGs (3, identical): `*_window_age_vs_vdfc_scatter_all_groups_scatter.png`.
- Template-only: `vdfc_lme_analysis.R`, `vdfc_lme_analysis.m`, `vdfc_lme_analysis_NO_MOTION.R` (placeholder data loader).
- Superseded by newer versions: `plot_vdfc_between_tasks_comparisn_new.m` (identical to the non-new file), `plot_vdfc_correlation_and_groups.m`, `..._three_groups copy.m`, `plot_vdfc_all_subnetworks*.m`, `dfc_speed_graph_copy.m`, `dfc_speed_graph_resting.m`, `figure1.m`, `subplots_per_groups.m`, `box_plots_mean_vdfc.m`, `vdfc_fit_graph.m`, `vdfc_valuescalculation.m`, `movie_vdfc.m`, `dfc_get_speeds_server.m`.
- `.asv` autosaves: `dfc_speed_graph.asv`, `vdfc_fit_graph.asv`.
- Extraction-only (no downstream): the MC scripts, `vidfc_old_subjects_and_ifc_correlations.m`, `recreate_figure2_angular_stability.m`.
- Probably never completed: `run_amplitude_analysis_pipeline.m` and helpers (wrong variable names, synthetic-age fallback).
- `merged_data.pkl`: no referencing script.

## 7. Links to thesis / GAMM (answers to the key questions)

### (a) Which scripts produce which thesis figure or table

Mapping is by code-to-caption match, not by an existing output file. Confidence in brackets.

| thesis item | script / source | evidence |
|---|---|---|
| Fig 4.1 (3x3 scatter, Pearson r, rows Rest/SMT/Movie, cols Short/Medium/Long) | `Work/vdfc_lme_analysis_NO_MOTION.m` lines 186-252 [high] | Row order `mental_states([2,3,1])` = rest, SMT, movie. Prints `r = %.3f, p = %.4e`. Reads the 30 Mar 2026 CSV. Caption range r = -0.479 .. -0.173. |
| Fig 4.2 (bars Incoherent / Coherent / Empirical, "Spearman rho") | Values are **hard-coded** in `Work/plot_tasks_groups_.ipynb` (Part 1), typed from MATLAB console output of the NO_MOTION.m Fig 1 block run on the three CSVs [medium] | `'rest': {'Incoherent': -0.251, 'Coherent': -0.443, 'Empirical': -0.479}` etc. The MATLAB code uses `corr` default = Pearson, whereas the thesis caption says Spearman. See (c). |
| Fig 4.3 / 4.4 (rainclouds, KS) | `between_group_and_task_comparisn.m` (plot) and the KS CSVs from `Untitled-3.ipynb` / `between_task_comparisn_rainclowd.ipynb` [high for numbers, medium for plot] | KS numbers equal `vdfc_age_group_ks_test_summary.csv`. The empirical CSV is the only one loaded in `between_group_and_task_comparisn.m`; Fig 4.4 (incoherent) would need the `PR_incoherent` CSV, selected through the commented lines in `vdfc_lme_analysis_NO_MOTION.m`. |
| Fig 4.5-4.7 (single window W=6 TR, mean vdFC, scatter + violin + KS stars) | `plot_vdfc_correlation_mean_and_three_groups.m` (`window = 6`, per-subject MEAN, TR 1.97 rest/SMT, 2.47 movie) [high] | Reads the `6_20` runs of 29 Jan 2026; saves to `Final_results_for_paper`. Caption of 4.5 says "median" but plots mean. |
| Fig 4.8 (PDFs Empirical / Coherent / Incoherent by age group) | `plot_dist_final.m` [high] | `ylabels = {'Empirical','Coherent','Incoherent'}`, 3x1 subplots, age-group fills |
| Fig 4.9 and S1-S3 (distributions Rest/Movie/SMT x age group per window bin) | `plot_dist_final copy.m` (Rest/Movie/SMT rows, bin chosen by editing `window_bins_*(k)`) and/or `plot_vdfc_correlation_mean_binned_windows copy.m` [medium] | one script run per window bin |
| Fig 4.10 / 4.11 (7-network violins; median vs speed-series) | `plot_subnetwork_dist.m` [high]: "binned-median" figure and "speed-series" figure | Stats there are **rank-sum + BH-FDR**; thesis section 4.2.3 says KS for the network distributions |
| KS / FDR stats (section 4.1.3) | KS CSVs from Part-1 notebooks | The thesis text says "Bonferroni alpha 0.001852 for 27 tests" and also "FDR" in the same section |
| ST1 (ROI per subnetwork) | `AAL2_subnet_sumanda.txt`, `vdfc_extraction_sub_networks.m` | |
| Fig 3.x (methods) | not in this slice | |

### (b) Where the surrogate (phase-randomised) vdFC is computed

- Inline in `Work/vdfc_extraction_local.m`: `subj_ts = PhaseRand_surrogates(subj_ts, 1)` (coherent) or `(…, 0)` (incoherent), executed inside the window x subject loop, before `TS2dFCstream`. Git version 48f3d0a (2026-04-04) has the incoherent call active and saves `vDFC_results_suman_smt_dtd_bp_phase_rand_incoherent_W3_107_<time>.mat`. The coherent run is not in git history; only the toggle is. The same toggle sits in `Work/vdfc_and_MC_extraction.m` (Aug 2026).
- The function is third-party: `dFCwalk-main/PhaseRand_surrogates.m` (header: `value=1` coherent, same covariance, randomises dFC not FC; `value=0` incoherent, randomises both; credit to R. Hindriks 2016). It is committed 2025-06-19.
- Output file names are visible in `V_dFC_central_tendency_output.m` lines 113-119 and `plot_dist_final.m` lines 28-35. The timestamps give 30 Mar 2026 (rest incoherent 161930, movie 132530, SMT 182530; coherent rest 221729, movie 115330, SMT 185629).
- Issues to settle:
  - The surrogate is **re-drawn independently for every (window, subject)**, with no seed set in the script. Bins pool different surrogate realisations, and there is one realisation per subject-window.
  - In the commented coherent block of `V_dFC_central_tendency_output.m` (lines 117, 119) the `rest_vdfc` variable is assigned the file named `..._smt_..._coherent...185629` and `smt_vdfc` the `..._rst_..._coherent...221729`. The same labels are swapped in a comment in `plot_vdfc_correlation_mean_binned_windows copy.m`. `plot_dist_final.m` has them right. If the swapped block produced `..._PR_coherent142304042026.csv`, coherent rest and SMT would be exchanged in Fig 4.2.
  - `plot_dist_final.m` lines 216-217 contain a hard-coded print saying "Coherent shows MUCH stronger age separation ... Incoherent shows even stronger age separation (p-values near zero)". Thesis section 4.1.5 says significance for Old holds for empirical and coherent but not for incoherent. The script text and the thesis disagree. The script statement is static text, so it may predate the final run, UNCERTAIN.

### (c) Where r = -0.479 (REST, Short), -0.373 (movie, Short), -0.431 (SMT, Short) come from

- No `.md`, `.csv`, `.txt`, `.R`, `.m`, `.sh`, `.ps1` in `Work/` contains these numbers (grepped). No PNG in this slice shows them.
- They appear verbatim only in `Work/plot_tasks_groups_.ipynb` (a Part-1 file): `'Short': {'movie': {... 'Empirical': -0.373}, 'rest': {... 'Empirical': -0.479}, 'smt': {... 'Empirical': -0.431}}`. They are hard-coded, with Coherent (-0.383 / -0.443 / -0.484) and Incoherent (-0.206 / -0.251 / -0.215). The same dictionary holds the Medium and Long values, the Long Empirical SMT = -0.173 quoted in the Fig 4.1 caption, and the incoherent-medium values +0.232 (movie) and +0.274 (SMT) quoted in thesis section 4.1.2. So the thesis values trace to that dictionary.
- The only code in this slice that computes such r values for these cells is `vdfc_lme_analysis_NO_MOTION.m` (Pearson `corr` between z-scored age and `vdfc_median`, printed per state and window).
- Flag: thesis Fig 4.2 caption calls them Spearman rho, while the section 5.3 text and Fig 4.1 call the same numbers Pearson r. No script in this slice computes a Spearman for these cells (Spearman appears only in the 2025 plots `figure1.m`, `ivdfc_analysis.m`, `subplots_per_groups.m`, with mean or median over four old age groups).
- The thesis n = 645 and the cell-wise numbers cannot be re-derived without the missing CSVs.

### (d) Median vdFC over window bins

Confirmed in `Work/V_dFC_central_tendency_output.m` lines 128-129 and 160-245. Bins: `window_bins_smt_rst = {3:8, 8:30, 31:107}` and `window_bins_movie = {3:6, 7:24, 25:85}`, labelled Short / Medium / Long. For each subject and bin it **concatenates** the speed series of all windows in the bin (lines 172-177) and takes median / mean / sd of the pooled series. It is not a median of per-window medians. `n_subj = 645` is hard-coded.

Differences between versions:
- Rest and SMT Short (3:8) and Medium (8:30) **overlap at W=8** here, and in `V_dFC_central_tendency_output copy.m`.
- `plot_subnetwork_dist.m` and `plot_vdfc_all_subnetworks_binned.m` use 9:30 for Medium.
- Subnetwork vdFC exists only up to W30 (`vdfc_extraction_sub_networks.m`, file `3_30_all_subnetworks`). The Long bin (31:107, or 25:85 for movie) cannot be computed for subnetworks, so any thesis subnetwork figure with a "Long" bin must come from whole-brain data.
- `dFCwalk-main/dFC_Speeds.m` documents that an oversampled stream (lag 1) needs `vstep = W` to compare non-overlapping windows. The scripts call `dFC_Speeds(stream, 1)` on lag-1 streams, so consecutive windows overlap by W-1 TRs. That may contribute to the window-length dependence of the age effect. This is an observation for the researcher, not a verdict.

### (e) LME versus the thesis correlations

- The thesis uses per-cell Pearson r and pairwise KS with multiple-comparison correction and never mentions LME or GAMM.
- LME (Mar 20 - Apr 4 2026) is a one-model alternative: median vdFC ~ age x state x window + sex, with a random slope for state and age per subject, plus variance decomposition. Only `vdfc_lme_analysis_NO_MOTION.m` is wired to real data. It reads the same 30 Mar 2026 CSV that the thesis plots use and that GAMM deck 1 appears to use (`vdfc_central_tendency_all_data_120830032026.csv`, see `_audit/gamm_script_map.md`). The `.R` files and `vdfc_lme_analysis.m` are templates. The docs are generic and contain no results.
- Judgement: LME is a **predecessor** of the GAMM work (same data table, same age x task x window question, same subject random effect), abandoned before any output was kept; it is not a separate narrative. Its useful by-products are the Fig 4.1 block and the surrogate CSV names. Whether LME was dropped for convergence reasons is UNCERTAIN (the script has a `try/catch` "Error fitting model" path).

### (f) BOLD-amplitude pipeline outputs

- `amplitude_subject.m` writes `rmsd_results.csv` (645 x 3 tasks x 115 ROIs = 222,525 rows by construction, columns SubjectID, Age, TaskType, ROI, RMSD) and `global_signal_absolute_mean.csv`. The orchestrator set writes three CSVs and a `figures/` folder.
- **None exist in the repo.** The only amplitude artefact anywhere is the GAMM-folder figure `Work/Gamm_model_codes_and_presentations/Analysis_by_Pratika/vdfc_HCP/02_BOLD_amplitude_histograms.png`.
- The GAMM scripts read `Subjects_BOLD_amplitudes.csv` and `Average_Amplitude_*` columns. No script in this slice writes those names. Mapping them to `rmsd_results.csv` or `global_signal_absolute_mean.csv` is UNCERTAIN. The amplitude scripts read the Suman AAL-115 band-passed TS; deck 1's amplitude range (about 1.5-5) is compatible with the "0.5-5" comment in `compute_roi_amplitude.m`, nothing more.

### Other thesis / GAMM cross-checks

- Thesis n per age group is 215 each (section 3.1.5, section 4.1.3), while the KS CSVs and the masks in the scripts give 220 / 212 / 213 with Middle = 45-65.
- Thesis section 3.1.3 says "high-pass 0.008 Hz". The CONN scripts here use band-pass `[0.008 0.1]`, none, or `[0.008 0.09]` depending on the version. The thesis-era (Suman) preprocessing is not in the repo; `Calculate_idFC.m` applies its own 0.02-0.1 Hz Butterworth only to the phase pipeline.
- The thesis 4.2 / ST1 networks overlap: DMN and Limbic share ROIs 31, 32, 35, 36; DMN and FPN share 65, 66 (`vdfc_extraction_sub_networks.m` lines 14-20). `AAL2_subnet_sumanda.txt` places Parahippocampal and Amygdala in "VN" and Heschl in "Limbic". The atlas label is AAL2 in the txt, while thesis section 3.1.4 says AAL 116 -> 115 (see `_audit/thesis_digest.md` inconsistency 1). ROI 109 is dropped as NaN in older scripts.
- Thesis "voxel level" wording in S1-S3 (`_audit/thesis_digest.md` inconsistency 4) echoes `SECTION_2_3_EXPLANATION.md` line 6 ("voxelwise" V_dFC). A textual coincidence only; the pipeline is ROI based.
- GAMM deck 2 (Desikan / Schaefer / Glasser, N = 542, rest age effect not significant after BOLD) matches the **new CONN lineage**; the `vdfc_dswau` panel in the 2026-07-02 PNG (flat rest vs age) is consistent with it. Deck 1 (30 Mar 2026 CSV, Suman data) is the thesis lineage. This is an inference from file names, not from outputs.

## 8. Questions for the researcher

1. Is `Work/plot_tasks_groups_.ipynb` the true source of the Fig 4.2 numbers, and were they printed by the MATLAB NO_MOTION.m Fig 1 block? Pearson or Spearman is the right label for Fig 4.2?
2. Which exact `.mat` / CSV was used for coherent rest and SMT (the file-name swap in `V_dFC_central_tendency_output.m` lines 117-119)?
3. Was the surrogate seeded, or is it one random draw per subject-window? Were multiple surrogates ever averaged?
4. Thesis section 4.1.5 says the Old-group effect is not significant for incoherent surrogates; `plot_dist_final.m` prints the opposite statement. Which came from the final run?
5. Subnetwork vdFC exists only for W3:30. Which bins do Fig 4.10 / 4.11 and S1-S3 show? Was KS or rank-sum + BH-FDR used for section 4.2?
6. Group sizes: why 215 / 215 / 215 in the text but 220 / 212 / 213 in the code and CSV? Is Middle 45-65 or 45-66?
7. Medium bin overlap at W=8 (3:8 and 8:30): intended? And 8:30 versus 9:30 across scripts?
8. Is `Work/merged_data.pkl` (23.7 MB, tracked) subject-level SC / age data, and should it be in git?
9. Which script produced `Subjects_BOLD_amplitudes.csv` / `Average_Amplitude_*`? Did `run_amplitude_analysis_pipeline.m` ever run (it reads `time_series_data_rst_dtd` for movie and SMT, and falls back to synthetic ages)?
10. What is `vdfc_dswau` versus `vdfc_movrest` in the 2026-07-02 PNG, and where is its notebook? Does the re-preprocessed data really lose the age effect for rest (short window), and is that why the reruns (Jun-Oct 2026) continued?
11. Is the replicated "paper Figure 2B" (`recreate_figure2_angular_stability.m`) the Saha et al. 2026 bioRxiv? Is the vidFC / MC work meant to be a paper, or a side exploration for the collaborator?
12. Who supplied `AAL2_subnet_sumanda.txt` and the Suman time series ("camcan_preproc_data_suman", "sumans_data")? Credit and data-sharing terms for a paper?
13. What are "nisha" in `vidFC_rst_suman_nisha_nanremoved.mat` and the HPC accounts `p24ai0201` / `p25ai0202` (collaborators or earlier phases)?
14. The CONN scripts: which band-pass setting produced the thesis time series, and does the thesis "0.008 Hz high-pass" refer to Suman's pipeline?
15. `subject_ids_movie_data_2026-06-25_19-34-59.csv` lists 646 IDs against n = 645. Which subject is the extra one?
16. Was LME abandoned for a reason (convergence, reviewer advice), or just superseded by GAMM?
