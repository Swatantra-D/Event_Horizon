# 00 · Index: structure, timeline, key files

Phase 1 (understand and map). Nothing in the repo was modified; all output is in `_audit/`. Evidence level is marked everywhere: **verified** = I read the number or file myself or it is in a saved output; **inferred** = from code, names or dates; **UNCERTAIN** = could not settle.

## 0. How this map was made (assumptions, deviations)

| Item | What happened |
|---|---|
| Thesis path | Your brief had the placeholder `[path]`. I used `Work/Gamm_model_codes_and_presentations/Analysis_by_Pratika/thesis_final_Swatantra.pdf`, the only thesis file in the repo (49 pp, cover dated April 2026, PDF printed 2026-10-21). Read selectively; see `thesis_digest.md` for what I opened and why |
| "[is not]" in the GAMM sentence | I read it as "is not" and checked it: the thesis contains no GAMM, BOLD amplitude, SC or HCP material (grep over the full text) |
| CLAUDE.md "Exclusions" | No `CLAUDE.md` exists in the repo, `C:\Codes`, or `~/.claude`, so **nothing was excluded**. `_audit/my_notes.md` and `corrections.md` did not exist, so no inference was overridden |
| Subagents | 3 in parallel, each wrote only its own `by_folder/*.md`. `Work/` is **flat** (only `data/` and the GAMM folder are subfolders), so I split it by file type (`Work_part1` = notebooks/py/data, `Work_part2` = .m/.R/.md/.csv/...). One agent covered `vdFC_vs_age_paper`, `dFCwalk-main`, `HPC_scripts`, `Event_horizon_public`. I wrote the small-folder reports myself (`Log_notebooks`, `codeforproject2`, `Leida`, `insideout`, `dartbrain`, `Naturalustic_Data_Analysis`, `root_files`) |
| Read-only | Only `git log/show/ls-files/ls-tree/diff --name-only` were used. I extracted a few historical figures from git into my scratchpad (outside the repo). No code was run except my own inspection scripts |
| Not done | Slides' images were not OCRed (I opened 16 of them). Notebook images were not inspected except those listed in the by-folder reports. Binary data (`.mat`, `.npy`, `.pkl`) were never opened |

## 1. Structure

| Top-level item | Files (excl. nested .git) | Size | In main-repo git? | mtime / git span | What it is | Report |
|---|---|---|---|---|---|---|
| `Work/` | 260 total (168 loose + `data/` 70 + GAMM folder 22) | 381 MB | yes (237 of 260); the GAMM folder (22) and one `.mat` are **untracked** | 2024-09 → 2026-10-22 | All research code, notebooks, results | `by_folder/Work_part1.md`, `Work_part2.md`, `gamm_*` |
| `Work/Gamm_model_codes_and_presentations/` | 22 | 24 MB | **no** (no git history) | 2026-10-21/22 | 2 decks, 12 R scripts, 3 CSVs, 4 PNGs, thesis PDF; collaborator folder `Analysis_by_Pratika/` | `gamm_slides_digest.md`, `gamm_script_map.md` |
| `Work/data/` | 70 | 184 MB | yes | files from 2024-09 → 2026-04 | 34 `.npy`, 2 `.pkl`, 17 `.csv`, 10 `.png`, 7 slurm logs | `Work_part1.md` §5 |
| `vdFC_vs_age_paper/` | 34 | 8 MB | yes (committed 2026-05-25) | 2026-04-04 → 06-03 | LaTeX **skeleton** + unmodified Science template + 8 loose figures | `by_folder/vdFC_vs_age_paper.md` |
| `dFCwalk-main/` | 34 | 0.4 MB | yes | 2025-06-18 → 2026-04-05 | Third-party dFC-walk toolbox (CC0) + 11 researcher-added files | `by_folder/dFCwalk-main.md` |
| `HPC_scripts/` | 23 | ~50 KB | yes | 2025-01 → 2025-08 (touched 2026-04) | CONN/fMRIPrep SLURM + MATLAB job scripts, a lab log | `by_folder/HPC_scripts.md` |
| `Event_horizon_public/` | 4 | 17 KB | gitlink to GitHub submodule | 2025-03-07 | Sanitised copy of the movie CONN script | `by_folder/Event_horizon_public.md` |
| `codeforproject2/` | 16 | 68 KB | yes | files 2024-06; edits 2025-12 / 2026-09 | Temporal-stability / entropy toolkit + new driver | `by_folder/codeforproject2.md` |
| `Log_notebooks/` | 6 | 16 KB | yes | 2024-06 → 2025-02 | **Your own plan notes (original research question)** | `by_folder/Log_notebooks.md` |
| `Leida/` | 136 | 120 MB | **gitlink only, no .gitmodules entry** | 2025-12-03/04 | Clone of Cabral's LEiDA toolbox + bundled aging example | `by_folder/Leida.md` |
| `insideout/` | 12 | 210 KB | **gitlink only, no .gitmodules entry** | 2026-08-28 | Clone of Deco et al. code | `by_folder/insideout.md` |
| `Naturalustic_Data_Analysis/`, `dartbrain/` | 2 + 1 | 32 KB + 24 KB | yes | 2024-06 | Course onboarding notebooks (no analysis) | `by_folder/Naturalustic_Data_Analysis.md`, `dartbrain.md` |
| root files | 14 | | mostly yes | 2024-05 → 2025-12 | README, `.gitignore` (`*.mat`), logs, `dfc_speeds_summary.csv`, `untitled.m`, `LEiDA_results.mat` | `by_folder/root_files.md` |

Full per-file inventory with size, mtime, tracked flag and first/last commit: `_audit/file_inventory.tsv` (542 rows).

### Work/ internals (flat, by file type)
`.m` 73 · `.ipynb` 49 (82 MB) · `.py` 11 · `.md` 9 · `.csv` 6 · `.png` 4 · `.sh` 4 · `.txt` 3 · `.asv` 2 · `.R` 2 · `.ps1`, `.pkl`, `.mat`, `.gz`, `comparism_results` 1 each.

## 2. Timeline (git + file dates)

115 commits by one account (`Swatantra-D` / `Swatantra`), 2024-05-29 → 2026-10-22. Busiest months: 2025-02 (24), 2025-03 (20), 2025-08 (11), 2025-01 (10). Many commits are bulk imports ("added scripts", "updates before push"), so **git dates for 2026 files often mean "pushed", not "written"**. Many notebooks have mtime 2025-10-31 from a bulk copy (`Work_part1.md` §1).

| Era | Dates | What the files show | Evidence |
|---|---|---|---|
| 0 Onboarding | 2024-05 → 06 | Repo created; R memory-lab code (`cam-cann_memolab.R`), Dartmouth naturalistic-analysis course, DataLad attempts | `README.md`, `Log_notebooks/First_set_of_tasks_June.md`, `Naturalustic_Data_Analysis/`, `dartbrain/` |
| 1 Event-boundary / PM-network | 2024-09 → 2025-08 (last substantive), stale variant 2025-12 | Plan stated 2024-12-03: "how the dorsal and ventral subnetworks of the posterior medial network change with age". HPC CONN preprocessing Jan–Mar 2025; 543 subjects × 17 ROIs; boundary-evoked amplitude, GLM, event FC; HMM scaffold | `Log_notebooks/Work_next_03122024.txt`; `Work_part1.md` §2a, §3 (P0/P1); `HPC_scripts/` |
| 2 Pivot to vdFC | 2025-06-19 → 2025-09 | dFC-walk toolbox added (2025-06-19). First vdFC-vs-age plots **show no age effect** (r = −0.020 at W=12, 0.007 at W=40; 2025-07-17). Event vs between-event vdFC tried (2025-07-31, history-only). 456 and 546 PNGs committed 2025-07-31 / 09-22, later removed | `dFCwalk-main/vDFC_speed_vs_age_all_windows.png`; git `b205d79`, `0e442ce`; `Work/dfc_speed_graph.m` |
| 3 Collaborator's AAL-115 data | 2025-10 → 2026-01 | Switch to Suman Saha's 645-subject AAL-115 series; phase-based vidFC/MC begins (2025-12); LEiDA toolbox run (2025-12-03) | `Work/dfc_speed_analysis_movie_all_sumansdata.m`, `Work/detrend_data.ipynb`, `Leida/` |
| 4 Thesis-vintage vdFC | 2026-01 → 2026-04 | `6_20` runs (29 Jan); main W3:107 runs incl. surrogates (30 Mar); PR CSVs (4–5 Apr); LME scripts (20 Mar–4 Apr); subnetworks (6 Apr); thesis dated April 2026; figures 2026-04-04/05 | `Work/V_dFC_central_tendency_output.m`, `Work/vdfc_lme_analysis_NO_MOTION.m`, `vdFC_vs_age_paper/…/figures/` |
| 5 Manuscript + amplitude + SC | 2026-04 → 06 | Science template (04-23), manuscript .tex (06-03; committed 05-25); amplitude scripts (05-07..05-19); SC conversion (06-08); subject-exclusion utilities (06-17) | `vdFC_vs_age_paper/`, `Work/amplitude_subject.m`, `Work/convert_mat_to_python.py` |
| 6 Re-preprocessing and replication | 2026-06 → 2026-10 | CONN reruns (Desikan/Schaefer-400/Glasser, "dswau"); **2026-07-02 figure: re-preprocessed rest data show no age effect**; Aug–Sep single-task and band-pass tests; angular-stability replication (09-15); `insideout` clone (08-28); GAMM decks and scripts (10-21/22); thesis PDF printed 10-21 | `Work/vdfc_age_vs_median_by_window_and_file.png`, `Work/vdfc_analysis_single_task.ipynb`, `Work/conn_all_final_*batch.m`, `gamm_*` |

## 3. Data vintages (important: results from different vintages disagree)

| Vintage | N | Atlas / ROIs | Date | Where | Age effect on vdFC |
|---|---|---|---|---|---|
| A. Event cohort | 543 | 17 hand-picked ROIs (movie only) | 2025-03 → 08 | `Work/data/time_series_allroi_87869.npy` (543,193,17) | n/a (amplitude/FC, not vdFC) |
| B. Early vdFC | ≈543–600 | Desikan/Schaefer, own CONN | 2025-06 → 09 | `dfc_speeds_summary.csv` (543 rows), `dFCwalk-main/vDFC_speed_vs_age_*.png` | **none** (|r| < 0.03) |
| C. Thesis vintage ("suman", "movrest") | 645 | AAL-115 (collaborator's series) | runs 2026-01-29 / 03-30 / 04-04..05 | CSV `vdfc_central_tendency_all_data_120830032026.csv` **not in repo**; figures in `vdFC_vs_age_paper/…`, KS CSVs in `Work/` | **negative, r = −0.17 … −0.48** (9/9 cells) |
| D. Re-preprocessed ("dswau") | 646–651 | Desikan-70/68, Schaefer-400, Glasser-360 | 2026-06 → 10 | `…scf400_dswau_2026-09-18….csv` (GAMM folder); `Work/vdfc_age_vs_median_by_window_and_file.png` | **flat for rest (short)**; Glasser mean shows **positive** r ≈ +0.33…+0.35 (`Work/v_dfc_central_tendency_add_ageSex.ipynb` cell 28) |
| E. GAMM deck 1 | 632 | = vintage C wide CSV (645 IDs; mean 0.292 verified) | 2026-10 | `vDFC_SC_BOLD_merged_632.csv` **not in repo** | negative, independent of BOLD (p = 0.0014) |
| F. GAMM deck 2 | 542 | = vintage D (scale ≈0.21; zero-spike) | 2026-10 | `merged_vdfc_SC_outliers_removed.csv` **not in repo** | weak/none after BOLD (HCP_360 short: ANOVA p = 0.42; rest p = 0.75) |

## 4. Key files (shortlist)

| Role | File |
|---|---|
| Thesis | `Work/Gamm_model_codes_and_presentations/Analysis_by_Pratika/thesis_final_Swatantra.pdf` |
| Your plans | `Log_notebooks/Work_next_03122024.txt`, `Log_notebooks/Work_list_2.md`, `README.md` |
| vdFC core | `dFCwalk-main/{TS2FC,TS2dFCstream,dFC_Speeds,reshapedFCstream,PhaseRand_surrogates,BuildAgeGroupHistograms_3Groups}.m` |
| vdFC extraction / pooling | `Work/vdfc_extraction_local.m` (surrogate toggle lines 82–84), `Work/V_dFC_central_tendency_output.m` (bins, lines 128–129; coherent loader swap lines 117–119), `Work/vdfc_extraction_sub_networks.m` |
| Thesis figure/stat sources | `Work/vdfc_lme_analysis_NO_MOTION.m` (Fig 4.1 block 186–252), `Work/plot_tasks_groups_.ipynb` (hard-coded r dictionary, cell 22), `Work/vdfc_age_group_ks_test_summary.csv`, `Work/vdfc_ks_test_summary.csv`, `Work/plot_dist_final*.m`, `Work/plot_subnetwork_dist.m`, `Work/between_group_and_task_comparisn.m` |
| Manuscript | `vdFC_vs_age_paper/science_template/vdfc_manuscript/vdfc_x_age_manuscript.tex` (skeleton) and `…/figures/` |
| Replication conflict | `Work/vdfc_age_vs_median_by_window_and_file.png`, `Work/vdfc_analysis_single_task.ipynb`, `Work/v_dfc_central_tendency_add_ageSex.ipynb`, `dFCwalk-main/vDFC_speed_vs_age_all_windows.png` |
| Preprocessing | `HPC_scripts/mat_files/conn_all_final.m` (movie), `…/conn_all_final_resting.m`, `Work/new_preprocessing_denoising.m`, `Work/conn_all_final_{rest_group16,smt_part1}_batch.m`, `Work/detrend_data.ipynb` |
| Event-boundary | `Work/event_evoked_activity_graph_a1.ipynb`, `Work/glm_events_between_events.ipynb`, `Work/FC_graph1a1.ipynb`, `Work/FC_analysis_from_Young111_Oold98.ipynb`, `Work/EventsBYDCopy.csv`, `Work/data/time_series_allroi_87869.npy` |
| GAMM | `Work/Gamm_model_codes_and_presentations/*` (see `gamm_script_map.md`), `Work/amplitude_subject.m`, `Work/convert_mat_to_python.py` |

## 5. What lives where (git vs disk vs history)

- **Results are mostly not in the repo.** `.gitignore` excludes `*.mat`; the vdFC CSVs/`.mat` (vintage C and D), all LME exports, the amplitude CSVs, `fdr_stats_*`, subnetwork outputs and the thesis `Final_results_for_paper` folder live under `C:\Datasets\...` (`Work_part2.md` §4). Figure-to-script links therefore rest on code-to-caption matches, not on regenerated outputs.
- **History-only results.** 960 of 1,330 files ever committed are no longer at HEAD: 559 under `Work/data/` (543 PNGs from Feb–Sep 2025, mainly `Work/data/images/age_vs_vDFC/…`: 468 files, 77 stems such as `vDFC_histogram_events_W#`, `vDFC_vs_age_W#`) and 331 `Work/nilearn_cache` json/pkl. Recoverable with `git show <commit>:<path>` (e.g. `b205d79`, 2025-07-31). I viewed two (`vDFC_histogram_events_W5`, `…between_events_W5`): the Young/Middle/Old curves overlap almost entirely. Also in `b205d79`: `age_analysis_summary.csv` and `directional_analysis_summary.csv` (event vs between-event vdFC).
- **Untracked:** the GAMM folder (22 files), `Work/time_series_movie_data_2026-06-25_19-34-59.mat`, `LEiDA_results.mat`.
- **Embedded repos recorded as bare gitlinks without `.gitmodules` entries:** `Leida/LEiDA`, `insideout` (anyone cloning gets empty folders). `Event_horizon_public` is a proper submodule.

## 6. Hygiene and sensitivity flags (listed, not acted on)

1. Remote `origin = https://github.com/Swatantra-D/Event_Horizon` and commit messages say "before push". **Participant-level tables are tracked**: `Work/data/participant_data_CanCANall.csv` (707 rows, demographics), the nine `Work/data/subject_ids_*.csv`, `subjects_*age_info.csv`, `{young,middle,old}_subjects_age.csv`, `Work/missing_subjects.txt`, `copied_subjects.log`, `Work/merged_data.pkl` (23.7 MB; possibly subject-level SC/age; UNCERTAIN). Visibility of the GitHub repo is unknown (no web lookup in this phase).
2. `HPC_scripts/bash_files/Untitled-1.yaml` has subject-ID lists and a lab-server username/IP; `HPC_scripts/sh_files/one_sub_conn_batch.sh` has your e-mail.
3. Other people's accounts and data are referenced: HPC accounts `p24ai0201`, `p25ai0202`; `C:\Datasets\Main\TS_p25ai0202\…` (`codeforproject2/run_temporal_dynamics.m`); `HPC_scripts/mat_files/conn_all_final_resting_Jeet_server.m`; Suman Saha's series and `AAL2_subnet_sumanda.txt`; "Gargi" pipeline outputs (`Work/comparisn.ipynb`); `Normalized_SC_with_subIDs.mat` from Downloads.
4. All scripts have absolute `C:\Datasets\…` or `/scratch/…` paths; nothing runs from the repo as is.
5. Build junk and duplicates tracked: LaTeX aux/log, `.asv`, `Work/…copy.m/.ipynb`. Details in `02_orphans_overlaps.md`.
6. Third-party code lives inside the repo (dFCwalk CC0, LEiDA, insideout, dartbrain course); licensing and attribution need care in any code release.

## 7. Update after your answers

- Your answers are consolidated in `corrections.md` (they override inferences in the other files).
- New locations I looked at: `C:\Codes\camcan-vdfc-aging` (reprocessing and vDFC extraction code, GitHub `Swatantra-D/camcan-vdfc-aging`, 57 files, README "codes for camcan vdfc slowing down paper") and `C:\Datasets\Main` (data and thesis-lineage results; `results/subnet_results/`, `results/Final_results_for_paper/`, `Hirerchy_results/` is empty). Neither is inside `Event_Horizon/`, so neither is in `file_inventory.tsv`.
- The partial draft of the main paper is in `drafts/gamm_main_paper/` (`gamm_main_paper_draft.pdf`, `draft_notes.md`).
- All four paper drafts (GAMM paper, surrogates/networks/meta-connectivity, structural connectivity, event boundaries) are indexed in `drafts/README.md`, with what each still needs.
