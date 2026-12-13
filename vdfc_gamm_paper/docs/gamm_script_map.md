# GAMM folder: script → slide claim → output map

Folder: `Work/Gamm_model_codes_and_presentations/` (22 files, 24 MB; **not in git history**: `git log -- <folder>` returns nothing, so it is untracked or newly added. Files are dated 2026-10-21/22). All paths below are relative to it.

Mapping is inferred from figure titles/subtitles in the slides matched to subtitles/`ggsave` names in the scripts. Confidence: **matched** = the plot subtitle string in the script equals the slide figure subtitle; **inferred** = by topic only.

## 1. Data inputs the scripts need

| Input read by scripts | Used by | In repo? |
|---|---|---|
| `vDFC_SC_BOLD_merged_632.csv` (also spelled `…_Merged_632.csv`) | all 8 `Analysis_by_Pratika/` GAMM/SC scripts | **MISSING** |
| `merged_vdfc_SC_outliers_removed.csv` (n = 542) | the two top-level scripts | **MISSING** |
| `vdfc_central_tendency_all_data_120830032026.csv` (long format) | `vdfc_wide_format.R` | **MISSING** (name decodes as HHMM ddmmyyyy = 12:08, 30-03-2026) |
| `Subjects_BOLD_amplitudes.csv` | `vdfc_mean_short_with_BOLD_amp.R` | **MISSING** |
| `vdfc_central_tendency_wide_format.csv` (645 subjects) | output of `vdfc_wide_format.R` | present |
| `vdfc_mean_short_with_BOLD_amp.csv` (645 subjects; columns Subject_ID, Age, Sex, vdfc_mean_{rest,movie,smt}_short, Average_Amplitude_{Rest,Movie,SMT}) | output of `vdfc_mean_short_with_BOLD_amp.R` | present |
| `vdfc_central_tendency_scf400_dswau_2026-09-18_11-23-36.csv` (long: ID, age, sex, condition, window, vdfc_mean/median/sd; 5817 rows) | not read by any script in the folder | present, orphan within the folder |
| SC columns `Mean_All_SC`, `Network_Density`, `Global_Node_Strength` | `GAMM_global_ SC_age.R` and 3 SC scripts | **MISSING** (no script in the repo computes these three summaries). The raw SC arrives as an externally supplied `Normalized_SC_with_subIDs.mat` (path `C:\Users\Swata\Downloads\…`, not in repo), which `Work/convert_mat_to_python.py` and `Work/matlab_to_numpy.m` (git: "added scripts" 2026-06-25) split into SC matrices and subject IDs/ages. UNCERTAIN whether `Work/merged_data.pkl` (Jun 8) is the result. See §4 |
| `vdfc_HCP/01_vdfc_{mean,median,sd}_histograms.png`, `02_BOLD_amplitude_histograms.png` | deck 2 slides 2–14 | present (4 PNGs) |

Every script starts with a `setwd("/media/cbdl…/Pratika/…")` to a lab server, so none runs from this repo as is.

Upstream of the CSVs (inferred, in `Work/`): `V_dFC_central_tendency_output.m` builds the Short/Medium/Long bins (3:8 / 8:30 / 31:107 TR; movie 3:6 / 7:24 / 25:85), exactly as thesis §3.4 describes, and reads `vDFC_results_suman_*_dtd_bp_*_<timestamp>.mat`. The `.mat` files are not in the repo (`.gitignore` excludes `*.mat`). BOLD amplitude is probably produced by `Work/amplitude_subject.m` / `compute_roi_amplitude.m` (RMS amplitude, "values typically 0.5–5", the same range as deck 1's x-axis). UNCERTAIN: nothing in the repo writes `Subjects_BOLD_amplitudes.csv` by that name.

## 2. Script map

### 2a. Deck 1 (632 subjects) ↔ `Analysis_by_Pratika/`

| Script | What it computes | Slide / claim | Output file named in script | Output exists in repo? | Confidence |
|---|---|---|---|---|---|
| `GAMM_vdfc_BOLD_amp.R` | wide→long (vDFC_{Rest,Movie,SMT} = **vdfc_mean_*_short**, BOLD = Average_Amplitude_*); `gam` m0 `s(BOLD)` vs m1 `s(BOLD, by=Condition)`; AIC; plots | s3-4: BOLD×task dependence (ΔAIC −15.8, p 0.0044; rest p<0.001, movie 0.187, SMT 0.126) | `BOLD_vDFC_Interaction_Transparent.png`, `BOLD_vDFC_Predictions_Transparent.png` | no (figure only embedded in deck 1) | matched (subtitle line 224 = slide 4 subtitle) |
| `GAMM_vdfc_age.R` | `bam` m1 (BOLD only) vs m2 (+ `s(Age)`), AIC, predicted age curve | s5-6: age independent of BOLD (Δ −24.03, p 0.0014; EDF 2.76) | `GAMM_vDFC_vs_age.png` | no | matched (subtitle line 130) |
| `GAMM_vdfc_age_across_tasks.R` | m1 `s(Age)` vs m2 `s(Age, by=Condition)`, AIC, predicted curves | s7-8: age effect differs by task (Δ −31.6, p 9.6e-06) | `Predicted vDFC Trajectories by Age across different tasks.png` | no | matched (subtitle line 145). The slide shows "FDR p" labels, which this script does not compute (0 FDR hits); they come from the post-hoc script |
| `GAMM_vdfc_age_across_tasks_with_post_hoc_tests.R` | same models + FDR; `difference_smooths(m2, "s(Age)")`; `derivatives(m2, "s(Age)")`; `emmeans(m2, pairwise ~ Condition, adjust="fdr")` | s8 (FDR labels), s9-10 (divergence intervals), s11-12 (baseline), s13-14 (rate of change) | `Predicted_vDFC_Trajectories_by_Age.png`, `Age_Interval_Differences.csv`, `Difference_Smooths_DarkTheme.png`, `Rate_of_change_of_vDFC_across_lifespan.png`, `Baseline_vDFC_Differences_across_tasks.png` | none of the five in repo | inferred (topic and calls match; no string match) |
| `GAMM_global_ SC_age.R` | `gam` of Mean_All_SC, Network_Density, Global_Node_Strength on `s(Age) + Sex` | s15-16: SC lifespan trajectories | `SC_Lifespan_Trajectories_Dark_Plots.png` | no | matched (subtitle line 86) |
| `GAMM_vdfc_SC_age_model_comparisions.R` | baseline `s(Age,by=Condition)+s(BOLD,by=Condition)` vs the same + `s(SC metric)` for 3 SC metrics; ΔAIC, ANOVA | s17-18: SC independent effect (Δ −0.47/−0.47/−1.29) | `GAMM_vDFC_SC_Model_Comparison_Dark.png` | no | inferred. **Baseline here uses `s(Age, by=Condition)`; slide 17 text says `s(Age)`** |
| `vdfc_SC_relation_across_tasks.R` | descriptive `geom_smooth(gam, bs="cs")` of vDFC vs each SC metric by task | s19: raw SC–vDFC | `Raw_SC_vDFC_Dark.png` | no | matched (subtitle line 80) |
| `GAMM_vdfc_SC_age_interaction_models.R` | m1 baseline vs m2/m3 with `s(SC)` + `ti(Age, SC, by=Condition)` | **no slide** (no figure written, results not in either deck) | none | n/a | orphan analysis |
| `vdfc_wide_format.R` | pivot long→wide (condition × window) | data prep for deck 1 | `vdfc_central_tendency_wide_format.csv` | yes | script text |
| `vdfc_mean_short_with_BOLD_amp.R` | joins wide vDFC with `Subjects_BOLD_amplitudes.csv` | data prep; header comment: "only vdfc_mean_short showed significant decline with age" | `vdfc_mean_short_with_BOLD_amp.csv` | yes | script text |

### 2b. Deck 2 (542 subjects, 3 parcellations, 3 windows) ↔ top-level scripts

| Script | What it computes | Slides it can support | Output file | Exists? | Confidence |
|---|---|---|---|---|---|
| `GAMM_vDFC_mean_BOLD_relation.R` | null `s(BOLD)` vs full `s(BOLD, by=Condition)`, `gam` (ML) + `anova` + `compareML` + `gam.check`; **vdfc_mean, Short, one atlas dir ("DK_atlas")** | s16, s19, s22 (mean rows) | printed to console only; no `write`/`ggsave` | no | inferred. The median/sd rows and the HCP_360/Schaefer versions would need the script re-run with other data paths |
| `GAMM_vDFC_Age_relation_Short_WL.R` | Part A: null `s(BOLD,by=Condition)` vs full + `s(Age)` for mean/median/sd, `compareML`, `gam.check`; Part B (age × measure type). **Short window only; DK_atlas dir** | s26, s29, s32 (short window "Age beyond BOLD") | console only | no | inferred |
| none found | Age × Condition per measure/atlas; medium and long windows; derivative / simultaneous-CI curves (slides 27–28 and 36–54, 56–82) | s27-28, s36-54, s56-82 | | | **no script in repo** |

So deck 2 is supported by 2 short-window DK-atlas scripts, while about 60 of its 84 slides (medium/long windows, age×task, plots, and all Glasser/Schaefer outputs) have no producing script in the repo. The deck-2 result figures (BOLD, age curves) also have no PNG files, only the 4 histograms in `vdfc_HCP/`.

## 3. Mismatches between script, slides and thesis (flagged, not resolved)

1. **Metric:** all deck-1 scripts model `vdfc_mean_*_short` (`GAMM_vdfc_BOLD_amp.R:15-23`). The thesis's headline metric is the median vdFC across short/medium/long windows (§3.4, Fig 4.1).
2. **Contradiction in a script comment:** `vdfc_mean_short_with_BOLD_amp.R` says only vdfc_mean_short "showed significant decline with age". Thesis Fig 4.1 reports all 9 task × window correlations negative with p < 0.0001 (median-based). These could both be true for different metrics, but the statements as written conflict. UNCERTAIN.
3. **N:** 632 (`…merged_632.csv`) vs 645 (`vdfc_central_tendency_wide_format.csv`: 645 unique IDs, verified by count; thesis n = 645) vs 542 (`merged_vdfc_SC_outliers_removed.csv`). Neither the 13-subject nor the 90-subject drop is documented in the folder. UNCERTAIN: 632 may be the subset with SC data (not stated anywhere). The Schaefer-400 CSV has 651 unique IDs with 646–647 rows per task × window cell, and 9 IDs lack some of the 9 task × window rows, so it is a different, slightly larger subject set than the 645.
4. **Different data vintages (verified by value):** deck 1's vDFC is the 645-subject wide CSV: its rest/short mean is 0.292, matching deck 1's ≈0.293 baseline for Rest. Deck 2's scale (≈0.21 rest/short) matches the Schaefer-400 CSV (rest/short mean 0.210). Thesis dated April 2026; wide CSV derives from the 30-03-2026 run, Schaefer from 2026-09-18.
4b. **BOLD amplitude is a different quantity in the two decks.** `vdfc_mean_short_with_BOLD_amp.csv` (645 subjects) has `Average_Amplitude_*` values around 2–4 with **no zeros** (verified), consistent with deck 1's 2–5 axis. Deck 2's amplitude histograms show values of 0.04–0.14 and a spike of ~14–22 subjects at exactly 0. So deck 2 used a different BOLD-amplitude measure and file, which is not in the repo. This also means the "BOLD threshold < 1e-10" outlier rule in deck 2 cannot be reproduced from the repo.
5. **Slide 17 vs script:** see 2a.
6. **Atlas for deck 1:** UNCERTAIN. The thesis says AAL (115 ROIs). `Work/amplitude_subject.m` loads `timeseries_115_suman_*`. The deck 1 data CSV name does not state an atlas.

## 4. Do other files in the repo or the thesis relate to the GAMM work?

**Thesis (read selectively; grep over the whole text):** no mention of GAMM, mgcv, BOLD amplitude, structural connectivity or SC. The thesis states its own limitations and future work without them (§5.8–5.9). The only thesis claims GAMM output could speak to:
- §5.7 "two-stage lifespan pattern" (middle-aged keep vdFC in driven tasks, lose it at rest). Deck 1 slides 8, 10, 14 (rest nonlinear, movie/SMT linear; divergence intervals) are the only outputs in the repo that look related. The thesis does not cite them.
- A possible reviewer question the thesis does not answer: is vdFC slowing independent of amplitude? Deck 1 says yes (p = 0.0014), deck 2 (HCP_360 mean, short) says weakly or no (ANOVA p = 0.421, compareML p = 0.022).

**Repo:**
- **BOLD amplitude pipeline** (`Work/run_amplitude_analysis_pipeline.m`, `compute_roi_amplitude.m`, `normalize_amplitude.m`, `correlate_amplitude_age.m`, `plot_amplitude_vs_age.m`, `load_age_metadata.m`, `amplitude_subject.m`; dated 2026-05-07 for the first six): ROI RMS amplitude vs age for 645 subjects × 115 ROIs × 3 tasks with FDR. This is a separate age–amplitude analysis that feeds the GAMM "BOLD" covariate (inferred). It is a candidate narrative of its own (age-related amplitude dampening).
- **Parcellation scripts** (`Work/parcellation_all_Schefar.py`, `parcellation_rest_multi.py` incl. Glasser, `parcellation_all_Resting_state.py` / `parcellation_all_new.py` for Desikan) are the only upstream of deck 2's three atlases.
- **Mixed-effects (LME) work** in `Work/vdfc_lme_analysis*.R/.m`, `ALTERNATIVES_NO_MOTION.md`, `ANALYSIS_DOCUMENTATION.md`, `QUICK_*` (Mar 2026) is an earlier, similar "age × window × task" modelling effort, a possible predecessor of the GAMM idea (to be confirmed in the by-folder pass).
- **Structural connectivity:** the repo only *ingests* SC. There is no tractography or SC derivation. `Work/convert_mat_to_python.py`, `Work/matlab_to_numpy.m` and `Work/mat2py.ipynb` (June 2026) read `Normalized_SC_with_subIDs.mat` (variable `Norm_SC`, a subject-stacked connectivity array with IDs and ages) from a Downloads folder, i.e. the SC was supplied by someone else. The three global SC summaries used in the GAMMs are not computed in any repo script. One more mention is a comment in `Leida/LEiDA/Remission from Major Depression/plot_nodes_in_cortex_new.m:34` (third-party LEiDA example).
- **`vdFC_vs_age_paper/`** is a LaTeX manuscript on vdFC × age (April–June 2026); whether it already contains GAMM material is checked in `01_narratives.md`.

**Preliminary judgement (before the folder pass):** the GAMM work does not look like a standalone paper yet. It reuses the thesis-vintage vdFC (deck 1) and asks "is it independent of amplitude / task / SC", which is a *missing robustness-and-mechanism layer* for the vdFC-ageing narrative, with a possible second use as the vdFC half of a separate amplitude–vdFC–SC paper. The strongest obstacles to either are (a) the deck-1 / deck-2 disagreement, (b) missing inputs and scripts (≥ 60 slides unsupported), and (c) an SC measure that was supplied externally, whose summary metrics are not computed in the repo, and whose effect is marginal (ΔAIC ≤ 1.3). Revisited in `05_papers_proposal.md`.
