# 01 · Narratives

> **Update after your answers (`corrections.md`):** the main paper is strand **C** (GAMM, reprocessed data, no SC); **B** and the **SC** extension are separate later papers; **A** (thesis lineage, AAL-115) stays the thesis; **D** is resolved by choosing the reprocessed pipeline (`C:\Codes\camcan-vdfc-aging`) as primary, while the contradiction with the thesis-lineage result at rest remains to be discussed in the paper. **E** is out of scope. The analysis below is unchanged.

## 0. How many are there?

You expected 2–5. Starting from the thesis structure (one developed narrative, plus event segmentation and behaviour link implied) and the GAMM slides (one more), then checking the repo, **the evidence supports five strands**, of different maturity:

| ID | Working title | Origin | Maturity |
|---|---|---|---|
| **A** | vdFC slows with age across rest, movie and SMT | thesis | analyses exist; provenance and replication problems |
| **B** | Event-boundary-evoked activity/FC in the posterior-medial network across age | repo name, your 2024 plan, thesis §2.2/§5.9 | first-pass analyses exist; stalled |
| **C** | vDFC × BOLD amplitude × structural connectivity across the lifespan (GAMM) | GAMM decks | analyses exist; two inconsistent tracks; inputs missing |
| **D** | Is the age–vdFC association robust to preprocessing, atlas and metric? | **not in thesis or slides; emerges from the repo** (Jul 2025 → Oct 2026) | in progress; unresolved; most recent work |
| **E** | Phase-based vidFC / meta-connectivity / angular stability | repo only (Dec 2025 → Oct 2026) | extraction scaffolds, no result |

Verdict: **3 paper-sized strands in principle (A, B, C), 1 gating methods strand (D), 1 exploratory strand (E).** The repo supports a different split from the thesis-plus-GAMM view in two ways: (i) **B exists as real work that the thesis leaves out**, and (ii) **D is a separate, unresolved strand that decides whether A is publishable as written**. I also checked for a behaviour-link narrative (thesis §5.9) and a state-based narrative (HMM / LEiDA / t-SNE): **neither has results in the repo** (no cognitive scores in any table I saw; HMM scaffold never fitted; t-SNE notebook imports only; the LEiDA clone runs only on its own bundled data), so I do not count them. Third-party code and onboarding material are listed in `02_orphans_overlaps.md`.

---

## A · Age-associated slowing of whole-brain FC dynamics (vdFC)

| Field | Content |
|---|---|
| Working title | *Age-associated slowing of the speed of functional-connectivity transitions across rest, naturalistic and sensorimotor states* (thesis title: "Characterizing Age-Associated Slowing Down of Speed of Transitions in Brain States"; manuscript title: "Age associated slowing down of state transitions of brain states") |
| Research question | Does vdFC decline with age across task states and timescales, beyond what static FC or signal autocorrelation produce, and which networks are most affected? (`thesis_digest.md` §2; no explicit aims paragraph exists in the thesis copy I read) |
| Hypothesis (as claimed) | vdFC decreases with age in all states; strongest at short windows and at rest; coherent surrogates preserve the effect, incoherent ones do not; DMN/FPN slow more than VN/Cerebellum (thesis Abstract, §5.1–5.5) |
| Method | Cam-CAN n = 645 (thesis); CONN preprocessing; AAL ROI series (collaborator's AAL-115 series; atlas label inconsistent, see `03_evidence.md`); sliding-window FC (lag 1), vdFC = 1 − corr(FC(t), FC(t+1)) via dFC-walk; window bins Short 3:8 / Medium 8:30 / Long 31:107 TR (movie 3:6 / 7:24 / 25:85); per-subject median; Pearson r / "Spearman rho" and two-sample KS across Young 18–44 / Middle 45–65 / Old 66–88; coherent/incoherent FFT phase-randomised surrogates; 7 subnetworks |
| Files that belong | `dFCwalk-main/{TS2FC,TS2dFCstream,dFC_Speeds,reshapedFCstream,PhaseRand_surrogates,BuildAgeGroupHistograms_3Groups}.m`; `Work/vdfc_extraction_local.m`, `Work/V_dFC_central_tendency_output.m`, `Work/vdfc_extraction_sub_networks.m`; `Work/vdfc_lme_analysis_NO_MOTION.m`; `Work/between_group_and_task_comparisn.m`, `Work/age_wise_bar_violin_plots.m`, `Work/plot_dist_final.m` (+ `copy`), `Work/plot_vdfc_correlation_mean_and_three_groups.m`, `Work/plot_vdfc_correlation_mean_binned_windows copy.m`, `Work/plot_subnetwork_dist.m`; `Work/plot_tasks_groups_.ipynb`, `Work/Untitled-3.ipynb`; `Work/vdfc_age_group_ks_test_summary.csv`, `Work/vdfc_ks_test_summary.csv`; `Work/AAL2_subnet_sumanda.txt`; `Work/detrend_data.ipynb`; CONN scripts `HPC_scripts/mat_files/conn_all_final*.m`; manuscript `vdFC_vs_age_paper/`; the saved figures `vdFC_vs_age_paper/science_template/vdfc_manuscript/figures/*`, `Work/data/vdfc_raincloud_*.png` |
| Time span | Code 2025-06-19 (dFC-walk added) → 2026-05-25; thesis April 2026; manuscript skeleton 2026-04 → 06 |
| Status | **Partial.** The whole-brain age effect is traceable to saved outputs (two figures, KS CSVs). Not traceable: the subnetwork results, the single-window figures' numbers, the input CSVs. The manuscript is a skeleton (thesis abstract pasted in, no results, empty third author slot). Replication on the re-preprocessed data does not reproduce the rest effect (strand D) |

Sub-questions and the code behind them:

| # | Sub-question | Code / outputs | Evidence status |
|---|---|---|---|
| A1 | Global age–vdFC correlation per state × window | `Work/vdfc_lme_analysis_NO_MOTION.m` lines 186–252 (3×3 scatter, prints r, p); `…/figures/vdfc_correlation_age_scatter_empirical_*.png` | verified in figure (9/9 negative, p < 0.0001); recomputation impossible (CSV missing) |
| A2 | Window-length dependence (|r| ≈ 0.43 / 0.29 / 0.19) | hard-coded dictionary `Work/plot_tasks_groups_.ipynb` cell 22 | verified in dictionary; "52%" not reproduced |
| A3 | Task modulation (rest > SMT > movie; movie sustained Y–O at long windows) | KS CSVs; `Work/between_group_and_task_comparisn.m` | verified in CSV; confounded by TR/preprocessing differences between movie and rest/SMT |
| A4 | Surrogate validation (coherent vs incoherent) | `Work/vdfc_extraction_local.m` lines 82–84 (manual toggle); `dFCwalk-main/PhaseRand_surrogates.m`; `Work/plot_dist_final.m`; bar-chart figure `…/vdfc_correlation_comparison_InCohEmpir_20260405124726.png` | pattern verified in figure/dictionary; run provenance not recorded; rest/SMT filename swap in a commented loader (`V_dFC_central_tendency_output.m` 117–119) |
| A5 | Age-group distribution shifts and KS | `Work/vdfc_age_group_ks_test_summary.csv`; `Work/plot_dist_final*.m`; SVGs in the manuscript folder | verified (KS values match thesis §4.1.3); n and correction method differ from thesis text |
| A6 | Subnetwork hierarchy (DMN/FPN > VN/Cerebellum) | `Work/vdfc_extraction_sub_networks.m` (windows 3:30 only), `Work/plot_subnetwork_dist.m` (rank-sum + BH-FDR), `Work/AAL2_subnet_sumanda.txt` | **unsupported by any output file in the repo** |
| A7 | Single-window (6 TR) scatter + violin | `Work/plot_vdfc_correlation_mean_and_three_groups.m` | script found; r = −0.326 / −0.399 and their p-values appear in no output |

---

## B · Event-boundary-evoked activity and connectivity in the posterior-medial network

| Field | Content |
|---|---|
| Working title | *Age differences in event-boundary-evoked activity and functional connectivity of the posterior-medial network during movie viewing* |
| Research question | "How the dorsal and ventral subnetworks of the posterior medial network change with age" (`Log_notebooks/Work_next_03122024.txt`); activity at event transitions, hippocampus-to-PMN connectivity, age-group and gender effects |
| Hypothesis | Stated as H0 (no age difference in FC at transitions; `Work_next_03122024.txt` item 8). The directional expectation is not written down: UNCERTAIN |
| Method | Cam-CAN movie "Bang! You're Dead", 543 subjects (Young 181 / Middle 180 / Old 182), TR 2.47 s; 17 ROIs (8 PMN spheres + MTL + visual regions; the label of ROI index 2 is ambiguous, `Work_part1.md` Q4); boundary windows event−4…+8 around 18 annotated boundaries vs 18 hand-picked non-boundary windows; HRF-convolved GLM of boundaries; event vs non-event FC; mixed ANOVA; group t-tests |
| Files that belong | `Work/event_evoked_activity_graph_a1.ipynb`, `…_a1_suman.ipynb` (stale), `Work/glm_events_between_events.ipynb` (+ `copy`), `Work/FC_graph1a1.ipynb`, `Work/FC_analysis_from_Young111_Oold98.ipynb`, `Work/Boundary_evoked_activity_change.ipynb` (stub), `Work/dynamics_FC_and_more.ipynb`, `Work/HMM_States_analysis.ipynb` (scaffold), `Work/Parcellation_TS_allroi.ipynb`, `Work/parcellation_ranganath.ipynb`, `Work/parcellation_PMN*.py/ipynb`, `Work/parcellation_all.py`, `Work/parcellation_all_new.py`, `Work/EventsBYDCopy.csv`, `Work/entropy_ttest_results*.csv`, `Work/data/{time_series_allroi_87869,time_series_pmn,fc_*,dynamic_fc_*}.npy`, `HPC_scripts/py_files/{boundary_evoked_psc,parcellation_PMN}.py`, `Log_notebooks/*`, `Work/dfc_speed_graph.m` event sections |
| Time span | Plan 2024-06 → 12; analyses 2025-02 → 2025-08 (git: `glm_events_between_events.ipynb` 15+ commits 2025-03-19 → 08-19); last touch 2025-12 (stale "suman" variant) |
| Status | **Partial / stalled.** First-pass results exist in notebook outputs (nothing saved as a file) but are exploratory, uncorrected, with one invalid block (spectral entropy `-inf`, identical p-values) and a half-converted notebook. The planned bridge to vdFC (`Work/event_boundary_vdfc_speeds.ipynb`) is a 0-byte file. The thesis treats this as future work |

Sub-questions:

| # | Sub-question | Code | What the outputs show (verified in `Work_part1.md` §4a unless noted) |
|---|---|---|---|
| B1 | Boundary-evoked amplitude by age | `Work/glm_events_between_events.ipynb`, `…event_evoked_activity_graph_a1.ipynb` | Large boundary effects in visual/temporal ROIs in all groups; MPFC event beta weakens with age (t = −4.73 Young, −2.71 Middle, −0.18 Old); age slopes of cuneus/lingual/MPFC betas stable across two designs; uncorrected for 17 ROIs × contrasts |
| B2 | FC at boundaries vs non-boundary by age | `Work/FC_graph1a1.ipynb`, `Work/FC_analysis_from_Young111_Oold98.ipynb` | Mixed ANOVA interaction F = 6.34, p = 0.0019, but the mean-FC values (3.3–3.5) look inflated by the diagonal (UNCERTAIN) |
| B3 | Dynamics around events | `Work/dynamics_FC_and_more.ipynb` | KS on 180 time points of group-mean curves: pseudo-replication, not interpretable as group effects |
| B4 | HMM states | `Work/HMM_States_analysis.ipynb` | scaffold; nothing fitted |
| B5 | Entropy | `Work/entropy_ttest_results*.csv`, a notebook block | invalid (−inf); CSVs mostly null (1/51 and 2/51 uncorrected p < 0.05, my count via `Work_part2.md`) |
| B6 | Hippocampus-to-PMN connectivity | planned (`Work_next_03122024.txt` items 4–5) | **no implementation found** |
| B7 | vdFC at event boundaries (bridge to A) | `Work/event_boundary_vdfc_speeds.ipynb` (0 bytes); history-only `b205d79:Work/data/images/age_vs_vDFC/{age_analysis_summary,directional_analysis_summary}.csv` | Jul 2025 attempt: |Cohen d| ≤ 0.23 (median 0.05–0.08) per group; "age" correlations computed across 3 group-level points (e.g. r = −0.99997, p = 0.0047 is the n = 3 value: inferred); 5/87 windows p < 0.05, about chance. No usable result |

---

## C · vDFC, BOLD amplitude and structural connectivity across the lifespan (GAMM)

| Field | Content |
|---|---|
| Working title | *Task-dependent lifespan trajectories of vDFC and their relation to BOLD amplitude and structural connectivity* |
| Research question | Is the vDFC–age decline independent of whole-brain BOLD amplitude? Does it differ across rest/movie/SMT, and when do the trajectories diverge? Does global SC explain vDFC beyond age and amplitude? (`gamm_slides_digest.md`) |
| Hypothesis | As written in the decks: BOLD affects vDFC differently per task; Age explains variance beyond BOLD; Age effect differs by task; SC adds beyond BOLD and age |
| Method | `mgcv` GAMMs with a random subject intercept; nested models compared by AIC, ANOVA and `itsadug::compareML`; difference smooths, derivatives, `emmeans`. Deck 1: 632 subjects, vdfc **mean**, short window, 3 SC summaries. Deck 2: 542 subjects, 3 parcellations × 3 windows × mean/median/sd |
| Files that belong | `Work/Gamm_model_codes_and_presentations/**` (scripts mapped in `gamm_script_map.md`); upstream `Work/amplitude_subject.m` (+ the unfinished orchestrator set), `Work/convert_mat_to_python.py`, `Work/matlab_to_numpy.m`, `Work/mat2py.ipynb`; data lineage `Work/V_dFC_central_tendency_output copy.m`, `Work/vdfc_extraction_v2.m`, `Work/parcellation_rest_multi.py`, `Work/aalign_subjects_TS.m`; predecessor `Work/vdfc_lme_analysis_NO_MOTION.m` (+ templates + md docs) |
| Time span | LME 2026-03-20 → 04-04; amplitude 2026-05; SC conversion 2026-06-08; GAMM scripts and decks 2026-10-21/22 |
| Status | **Partial.** Deck 1 has a complete script→figure chain, but its input CSV and all output PNGs are not in the repo. Deck 2 has only 2 short-window scripts for 84 slides. The two decks disagree on the central finding (age beyond BOLD). The SC effect is marginal. The collaborator's folder is untracked |

Sub-questions:

| # | Sub-question | Code | Output / result |
|---|---|---|---|
| C1 | BOLD × task dependence | `Analysis_by_Pratika/GAMM_vdfc_BOLD_amp.R` (deck 1); `GAMM_vDFC_mean_BOLD_relation.R` (deck 2, mean/short/one atlas) | deck 1 ΔAIC −15.78, p = 0.0044; deck 2 p < 2e-16 (mean, median) |
| C2 | Age beyond BOLD | `GAMM_vdfc_age.R` (deck 1); `GAMM_vDFC_Age_relation_Short_WL.R` (deck 2, short only) | deck 1 Δ −24.03, p = 0.0014; deck 2 HCP_360 short ANOVA 0.42 / compareML 0.022 |
| C3 | Age effect differs by task, divergence ages, rate of change | `GAMM_vdfc_age_across_tasks[_with_post_hoc_tests].R` (deck 1); **no script for deck 2 slides 56–82** | deck 1 Δ −31.6, p = 9.6e-6; rest nonlinear, movie/SMT linear |
| C4 | SC lifespan trajectories | `GAMM_global_ SC_age.R` | Mean SC ↑, density ↓, strength ↑ (all p < 0.001) |
| C5 | SC adds beyond age + BOLD | `GAMM_vdfc_SC_age_model_comparisions.R`; unused `…_interaction_models.R` | ΔAIC −0.47 / −0.47 / −1.29; ANOVA p 0.081 / 0.081 / 0.128: marginal |
| C6 | Amplitude itself vs age | `Work/run_amplitude_analysis_pipeline.m` + helpers; `Work/amplitude_subject.m` | no output in repo; orchestrator reads rest data for movie/SMT and can fall back to synthetic ages (`Work_part2.md` §2F) |

---

## D · Robustness of the age–vdFC association to preprocessing, atlas and metric

This strand is **not in the thesis or the slides**; it is the repo's most recent activity and it bears directly on A and C.

| Field | Content |
|---|---|
| Working title | *Does the age-related slowing of dFC speed survive changes in denoising, atlas and summary statistic?* (or a section of A) |
| Research question | Do different denoising choices (band-pass or none, ART thresholds, despiking), atlases (AAL-115, Desikan, Schaefer-400, Glasser-360) and metrics (mean/median/sd) change the sign and size of the vdFC–age relation? |
| Hypothesis | Not written. Implicit: it should not |
| Method | Re-run CONN on HPC (Jun–Oct 2026), new atlas extractions, same dFC-walk vdFC; 20-subject filter tests; spectra checks (`fft*.m`) |
| Files | `Work/vdfc_analysis_single_task.ipynb`, `Work/vdfc_analysis.ipynb`, `Work/v_dfc_central_tendency_add_ageSex.ipynb`, `Work/fft.m`, `Work/fft_singletask.m`, `Work/new_preprocessing_denoising.m`, `Work/conn_all_final_{rest_group16,smt_part1}_batch.m`, `Work/V_dFC_central_tendency_output copy.m` and `…_single_task.m`, `Work/vdfc_extraction_v2.m`, `Work/vdfc_age_vs_median_by_window_and_file.png`, `dFCwalk-main/vDFC_speed_vs_age_*.png`, `Work/aalign_subjects_TS.m`, `Work/parcellation_rest_multi.py`, `Work/parcellation_excluding_extreme_movement_subs.py`, `Work/data/slurm_job_outs/` |
| Time span | 2025-07-17 (first null plots) → 2026-10-22 |
| Status | **In progress, unresolved.** The same speed code (`dFC_Speeds` with lag 1) gives r ≈ 0 (Jul 2025), −0.17…−0.48 (Mar 2026), flat at rest in the dswau data (Jul 2026), and positive for Glasser mean (Aug 2026). What differs is input (data vintage, denoising) or summary: UNCERTAIN which |

Evidence behind D (all from files; see `03_evidence.md` §D):

- `Work/vdfc_age_vs_median_by_window_and_file.png` (I opened it): short-window median vdFC vs age, panel `vdfc_dswau` flat for rest (≈0.17) and movie (≈0.245), ~15 rest subjects at exactly 0; panel `vdfc_movrest` clearly declining.
- `Work/vdfc_analysis_single_task.ipynb` cell 6 (20 rest subjects, short window): r = −0.434 without band-pass, −0.197 with 0.001–0.09 Hz, −0.236 with 0.008–0.09 Hz; median vdFC ≈ 0.256 vs 0.166 (`Work_part1.md` §4b).
- `Work/v_dfc_central_tendency_add_ageSex.ipynb` cell 28: positive r ≈ +0.33…+0.35 for the Glasser mean (window not stated).
- The CONN scripts differ across tasks and dates: ART [5, 0.9] for movie vs [3, 0.5] for rest (`HPC_scripts/mat_files/conn_all_final.m:71`, `conn_all_final_resting.m:70`); band-pass `[0.008 0.1]` / none / `[0.008 0.09]` (`Work_part2.md` §2G).

---

## E · Phase-based vidFC, meta-connectivity and angular stability

| Field | Content |
|---|---|
| Working title | UNCERTAIN (no title anywhere). Candidate: *Instantaneous phase-coherence dynamics and meta-connectivity across the lifespan* |
| Research question | UNCERTAIN. The code replicates "the paper's Figure 2B" (angular distance of leading subspaces by age group × task; `Work/recreate_figure2_angular_stability.m`, probably the Saha et al. 2026 bioRxiv: UNCERTAIN), computes phase iFC speeds and MC |
| Hypothesis | None written |
| Method | Hilbert-phase iFC (band-pass 0.02–0.1 Hz), leading-eigenvector subspaces, Mahalanobis/angular temporal stability, entropy; meta-connectivity from dFC-walk |
| Files | `Work/Calculate_idFC.m` (+ `copy`), `Work/vidfc_*.m`, `Work/ivdfc_analysis.m`, `Work/vdfc_and_MC_extraction.m`, `Work/recreate_figure2_angular_stability.m`, `codeforproject2/*` (incl. `run_temporal_dynamics.m`), reference clone `insideout/` |
| Time span | 2025-12-13 → 2026-10-22 |
| Status | **Exploratory scaffolds.** No outputs, no consumer scripts; the driver uses only 30 subjects from another account's data (`codeforproject2/run_temporal_dynamics.m`) |

---

## Cross-narrative dependencies

- A, C and D share one pipeline (CONN → ROI series → dFC-walk → pooled bins → CSV). D decides whether A's headline survives; C is partly D's covariate analysis.
- B and A share the movie data and the 2025 `dfc_speed_graph.m` code; the intended join (B7) was never completed.
- Authorship/data ownership differs by strand: A uses a collaborator's AAL-115 series; C uses a collaborator's GAMM scripts and SC; B uses your own extraction (with ROI definitions from published PMN work and a third-party table `camCAN_data_final.csv`).
