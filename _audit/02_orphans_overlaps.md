# 02 · Orphans and overlaps

Narrative IDs: A vdFC-ageing (thesis) · B event-boundary / PM network · C GAMM / amplitude / SC · D robustness to preprocessing · E phase / MC / stability (`01_narratives.md`). SUPPORT = infrastructure used by several.

## 1. Files that serve several narratives

| File(s) | Serves | Why it matters |
|---|---|---|
| `Work/V_dFC_central_tendency_output.m` (+ `copy`, `_single_task`) | A, C, D | Bin pooling and per-subject mean/median/sd. The base file feeds the thesis CSV (30 Mar 2026), the `copy` feeds the new Desikan runs (Jul 2026), `_single_task` is the 20-subject filter test. Bins overlap at W=8 (3:8 and 8:30) |
| `dFCwalk-main/` (TS2FC, TS2dFCstream, dFC_Speeds, reshapedFCstream) | A, C, D, E | One vdFC definition for everything. Same code gave r ≈ 0 (Jul 2025) and r = −0.17…−0.48 (Mar 2026) |
| `Work/vdfc_lme_analysis_NO_MOTION.m` | A (Fig 4.1 source), C (LME predecessor) | The only LME script wired to data; its Fig-1 block prints the thesis r values |
| `Work/plot_tasks_groups_.ipynb` | A (and the incoherent surrogate output) | Outputs of empirical and incoherent CSVs are interleaved; the correlation dictionary is hard-coded; interpretive markdown contradicts the plots |
| `Work/dfc_speed_graph.m` (107 KB, + `copy`, `_resting`, `.asv`) | A, B | Window sweeps, KS tests **and** event vs between-event vdFC sections |
| `Work/dynamics_FC_and_more.ipynb` | B, A | Sliding-window dFC on boundary data; exports `.mat` for dFC-walk, the only code bridge between event data and vdFC |
| `codeforproject2/` | E, B | `SD_Notes.md` plans "dFC from whole time to event boundary and within event time"; `run_temporal_dynamics.m` (Sep 2026) is E |
| `Work/Data_conversion_to_matlab.ipynb` | A, C, D | Builds the `.mat` files for MATLAB vdFC; age-group definitions; removes Desikan ROIs 0 and 36 |
| `Work/parcellation_rest_multi.py`, `parcellation_all_Schefar.py`, `parcellation_all_Resting_state.py` | C, D (and A for atlas comparison) | Origin of Glasser ("HCP_360"), Schaefer-400, Desikan series |
| `Work/vdfc_analysis.ipynb`, `v_dfc_central_tendency_add_ageSex.ipynb`, `vdfc_analysis_single_task.ipynb` | A, C, D | Read the dswau CSVs that GAMM deck 2 also uses |
| `HPC_scripts/mat_files/conn_all_final*.m`, `Work/conn_all_final_*batch.m`, `Work/new_preprocessing_denoising.m` | all (SUPPORT) | Preprocessing settings differ across tasks and dates; they define D |
| `Work/amplitude_subject.m` + amplitude helpers | C (and a possible A confound control) | Only BOLD-amplitude producer; outputs not in repo |
| `HPC_scripts/`, `Event_horizon_public/` | SUPPORT (names frame it as N-EVENT) | Public repo README says "event segmentation research" but it holds only movie CONN preprocessing |
| `Work/vdfc_extraction_local.m` | A, D | The surrogate toggle (lines 82–84) and the Aug-2026 data paths in the same file; thesis-era version only in git history (`48f3d0a`) |
| `Log_notebooks/*`, `README.md` | B (intent), context for A | Only written statement of the original research question |

## 2. Files that fit none of A–E

| File(s) | What they are |
|---|---|
| `Leida/` (136 files), `LEiDA_results.mat`, `Leida/LEiDA_results.mat` | Third-party LEiDA toolbox run on its own aging example (Cabral et al.); the only local additions are three results files and one modified `LEiDA.m`. No Cam-CAN LEiDA exists |
| `insideout/` | Third-party Deco et al. code, cloned 2026-08-28, never referenced (A reference for E at most) |
| `dartbrain/dartbrain_project.ipynb`, `Naturalustic_Data_Analysis/Getting_started.ipynb` | Course/DataLad onboarding; errors in outputs; no analysis |
| `cam-cann_memolab.R` | R package-loading script of the memory-lab code you were to translate (June 2024); origin author UNCERTAIN |
| `plot_parcellation.ipynb` (root) | Atlas plotting on a Sherlock dataset subject, not Cam-CAN |
| `Work/Plots_new_data.ipynb`, `Plots_new_data copy.ipynb` | "Plots for ACCS" conference material: single-subject BOLD and 40-TR FC |
| `vdFC_vs_age_paper/science_template/*` (template files) | Unmodified AAAS Science template; the manuscript uses a different JNeurosci-style preamble |
| `Work/comparisn.ipynb`, `nilearn_image_merge_test.ipynb`, `nilearn_imgage_merg_alldata.ipynb` | Validation of your CONN output against a collaborator's ("Gargi") pipeline; results printed (voxel r = 0.9954, FC SSIM 0.99996) but not tied to any paper |
| `Work/move_excluded_subjects.*`, `copy_*`, `find_excluded_subs.ipynb`, `bids_convert_raw_movie.ipynb`, `MOVE_SCRIPT_README.md` | File-handling utilities |
| `Work/combined_desikan_mask.nii.gz`, `Work/data/slurm_job_outs/*`, `140391.log/.err`, `copied_subjects.log` | Job logs and masks |

## 3. Dead ends and unfinished items

| Kind | Files | Evidence |
|---|---|---|
| Empty files | `Work/rough.m`, `Work/test_scatter_fit_script.m`, `Work/script.md`, **`Work/event_boundary_vdfc_speeds.ipynb`** (the intended A×B bridge), `Naturalustic_Data_Analysis/naturalistic_dart.py`, `HPC_scripts/sh_files/{fmriprep_swarm_small,datalad_get_all}.sh`, `HPC_scripts/mat_files/script.txt`, `Log_notebooks/Preprocessing_logs.txt` (2 B), `copy.err`, `missing_subjects.log` | 0-byte or 2-byte files in `file_inventory.tsv` |
| Never-run templates | `Work/vdfc_lme_analysis.R`, `vdfc_lme_analysis.m`, `vdfc_lme_analysis_NO_MOTION.R` | placeholder `read.csv("your_data.csv")` (`Work_part2.md` §2E) |
| Generic documentation, no results | `Work/ANALYSIS_DOCUMENTATION.md`, `ALTERNATIVES_NO_MOTION.md`, `QUICK_COMPARISON.md`, `QUICK_START_GUIDE.md`, `SECTION_2_3_EXPLANATION.md` | tutorial-style, placeholder numbers, mention 90-ROI AAL and LEiDA that do not match the data; they read as AI-assisted boilerplate: UNCERTAIN |
| Broken or stale notebooks | `Work/vdfc_fig4_aging_analysis.ipynb` (FileNotFoundError), `Work/Boundary_evoked_activity_change.ipynb` ("events: nan"), `Work/event_evoked_activity_graph_a1_suman.ipynb` (stale 17-ROI outputs under a 115-ROI load), `Work/Untitled-1.ipynb` (n=0 debug) | `Work_part1.md` §2 |
| Unfitted/placeholder analyses | `Work/HMM_States_analysis.ipynb`, `Work/t-SNE_vdfc_movie_rest.ipynb`, `HPC_scripts/py_files/boundary_evoked_psc.py`, `parcellation_PMN.py` (np.save commented out) | no outputs |
| Incomplete pipeline | `Work/run_amplitude_analysis_pipeline.m` + `compute_roi_amplitude.m`, `normalize_amplitude.m`, `correlate_amplitude_age.m`, `plot_amplitude_vs_age.m`, `load_age_metadata.m` | reads `time_series_data_rst_dtd` for movie and SMT; synthetic-age fallback; no output anywhere |
| Extraction-only (no consumers) | `Work/vidfc_*.m`, `Calculate_idFC*.m`, `vidfc_to_MC.m`, `vidfc_compact_MC.m`, `recreate_figure2_angular_stability.m`, `codeforproject2/run_temporal_dynamics.m` | no script reads their outputs |
| Black/empty figures | 3 PNGs `{short,medium,long}_window_age_vs_vdfc_scatter_all_groups_scatter.png` | byte-identical, 5,047 B, blank |
| Unused analysis | `Analysis_by_Pratika/GAMM_vdfc_SC_age_interaction_models.R` (`ti(Age, SC)` models) | writes no figure; absent from both decks |
| Folder with no result | `Leida/`, `insideout/`, `dartbrain/`, `Naturalustic_Data_Analysis/` | see §2 |

## 4. Duplicates and versions (which to treat as current)

| Group | Members | Note |
|---|---|---|
| `x` / `x copy` | `Calculate_idFC` (`copy` larger and newer), `plot_dist_final` (the two are different plots: Empirical/Coherent/Incoherent vs Rest/Movie/SMT), `plot_vdfc_correlation_mean_binned_windows` (`copy` larger and newer), `V_dFC_central_tendency_output` (`copy` = new Desikan lineage), `glm_events_between_events` (`copy` older, cleaner two-regressor design), `Plots_new_data` (`copy` newer superset), `plot_vdfc_correlation_and_three_groups` | |
| Byte-identical | `plot_vdfc_between_tasks_comparisn.m` = `…_new.m` (md5 a859b007…); 9 `Work/data/subject_ids_*.csv`; `fc_between_boundary_middle_182.npy` = `fc_between_boundary_young_5mm_111.npy` = `fc_event_windows_non_boundary_middle_182.npy` = `fc_event_windows_non_boundary_young_5mm_111.npy`; `fc_between_boundary_old_5mm_98.npy` = `fc_event_windows_non_boundary_old_5mm_98.npy`; the 3 black PNGs | The middle-age non-boundary FC files are almost certainly **young data under middle-age names** (blob hashes; `Work_part1.md` §5) |
| Near-duplicates | `Parcellation_TS_allroi.ipynb` / `parcellation_ranganath.ipynb`; `FC_testing_movie_vs_resting.ipynb` (misnamed; first half of `Data_conversion_to_matlab`); `Untitled-3.ipynb` vs `plot_tasks_groups_.ipynb`; `HPC_scripts/mat_files/Middle_age_preproc.m` vs `conn_allsub_preproc.m`; `Event_horizon_public/conn_preproc_denoise.m` = sanitised `conn_all_final.m`; `Work/parcellation_PMN.py` vs `HPC_scripts/py_files/parcellation_PMN.py` | |
| Superseded by newer scheme | 4-group age bins (18–35/36–50/51–65/66–88) in `Work/figure1.m`, `subplots_per_groups.m`, `box_plots_mean_vdfc.m`, `vdfc_fit_graph.m`, `dFCwalk-main/BuildAgeGroupHistograms.m` → 3-group (18–44/45–65/66–88) in `BuildAgeGroupHistograms_3Groups.m` (Feb 2026) | |
| Autosave / build junk (tracked) | `Work/dfc_speed_graph.asv`, `vdfc_fit_graph.asv`; LaTeX `.aux/.log/.fls/.fdb_latexmk/.synctex.gz/.bbl/.out` in `vdFC_vs_age_paper/` | |

## 5. Content that is third-party or belongs to someone else (names only)

| Item | Owner / source | Where |
|---|---|---|
| dFC-walk toolbox (CC0) | Battaglia, Arbabyazd, Jirsa | `dFCwalk-main/` (19 files untouched, 4 edited, 11 added by you) |
| LEiDA toolbox + aging example | Cabral et al. | `Leida/LEiDA/` |
| Non-reversibility code | Deco et al. (Communications Biology) | `insideout/` |
| Dartbrains course dataset code | Dartmouth course | `dartbrain/` |
| AAL-115 time series, subnetwork list | Suman Saha | `C:\Datasets\Main\sumans_data` (referenced), `Work/AAL2_subnet_sumanda.txt`, `Work/amplitude_subject.m` |
| GAMM scripts, decks, SC, 632/542-subject CSVs | "Pratika" (path `…/Pratika/Postdoc_Project/…`) | `Work/Gamm_model_codes_and_presentations/` |
| SC matrices | external (`Normalized_SC_with_subIDs.mat`) | `Work/convert_mat_to_python.py`, `matlab_to_numpy.m` |
| "Gargi" preprocessed data | collaborator | `Work/comparisn.ipynb`, `Log_notebooks/Work_list_2.md` |
| HPC accounts `p24ai0201`, `p25ai0202`, "Jeet server" | other lab members | `Work/parcellation_excluding_extreme_movement_subs.py`, `parcellation_rest_multi.py`, `HPC_scripts/mat_files/conn_all_final_resting_Jeet_server.m`, `codeforproject2/run_temporal_dynamics.m` |
| `camCAN_data_final.csv` (columns PMC, ANG, pHPC, Motion …) | third-party source-data release (path `…\ZReaghetal\source_data\…`) | `Work/Data_conversion_to_matlab.ipynb`, `Work/metadata_conversion.ipynb`, event notebooks |
| Rose A. Cooper / Ranganath PM-network coordinates and event annotations | published work | `Work/FC_analysis_from_Young111_Oold98.ipynb`, `HPC_scripts/py_files/parcellation_PMN.py`, `Log_notebooks/Work_list1.md` |
| Science and JNeurosci LaTeX templates | AAAS / SfN | `vdFC_vs_age_paper/` |

## 6. Files whose purpose I could not settle

| File | Why unclear |
|---|---|
| `Work/merged_data.pkl` (23.7 MB, tracked) | no script reads it; sits next to the SC conversion scripts; may contain subject-level SC/age |
| `Work/time_series_movie_data_2026-06-25_19-34-59.mat` (69.8 MB, untracked) | probably the 646-subject movie set; not confirmed |
| `Work/subject_ids_movie_data_2026-06-25_19-34-59.csv` | 646 IDs vs thesis n = 645 |
| `Work/entropy_ttest_results*.csv` | producer not in the `.m/.R` layer; probably an event notebook (B5) |
| `Work/comparism_results` | array of 0.78–0.98 flattened-series correlations; one-off |
| `dfc_speeds_summary.csv` (root) | 543-row group speed table (Jul 2025); no later reader found |
| `Work/vdfc_age_vs_median_by_window_and_file.png` | generating notebook is not in the repo (`vdfc_dswau`, `vdfc_movrest` appear in no file) |
| `Work/data_exported/` | written by `convert_mat_to_python.py` but absent |
| `Work/data/images/…` (543 PNGs) | history-only (`b205d79`, `0e442ce`); see `00_index.md` §5 |
