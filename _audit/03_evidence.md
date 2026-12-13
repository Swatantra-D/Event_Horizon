# 03 · Evidence: result → script → output → confidence

**Confidence levels.** *Verified in outputs* = the number is in a saved file in the repo (CSV, figure, notebook output) or I recomputed it from an in-repo data file. *Inferred* = script/caption/name/date match, but no output file confirms it. *Unsupported* = no script or output found that could produce it.
Mismatches are **flagged and numbered (M1…M20, §8), not resolved.** Paths are repo-relative.

## 0. Recomputations I ran (read-only, aggregates only)

| # | What | Input | Result |
|---|---|---|---|
| R1 | Pearson r of age vs per-subject **median** vdFC, 9 cells | `Work/Gamm_model_codes_and_presentations/Analysis_by_Pratika/vdfc_central_tendency_wide_format.csv` (645 subjects) | Rest S/M/L **−0.479 / −0.232 / −0.188**; SMT **−0.431 / −0.331 / −0.173**; Movie **−0.373 / −0.315 / −0.223**; all p < 1e-5. **Exactly the thesis values (Fig 4.1 caption, §4.1.1), so the thesis headline numbers are reproducible from this in-repo file** |
| R2 | Age bins 18–44 / 45–65 / 66–88 | same | n = **220 / 212 / 213** (matches KS CSV `n1/n2`), not 215/215/215 |
| R3 | Spearman rho, same 9 cells | same | rest S/M/L −0.500 / −0.212 / −0.168; SMT −0.436 / −0.339 / −0.183; movie −0.362 / −0.305 / −0.235. **The thesis Fig 4.2 "Spearman rho" values are the Pearson values (M3)** |
| R4 | Other summaries of the same file | same | **mean** vdFC r: rest −0.522 / −0.284 / −0.131; SMT −0.476 / −0.300 / −0.128; movie −0.394 / −0.280 / −0.214 (all p < 0.002). **sd**: rest short −0.436, long +0.049 (ns); movie short −0.100. Group means (short median): Rest 0.262 / 0.252 / 0.230; SMT 0.255 / 0.248 / 0.231; Movie 0.343 / 0.333 / 0.315 (Young / Middle / Old) |
| R5 | Task means of short-window vdFC mean | same | rest 0.292, movie 0.362, SMT 0.289 = GAMM deck 1 slide 12 baselines (≈0.293 / 0.36 / 0.289): **deck 1 is built on this file** |
| R6 | Linear sanity check of "age beyond BOLD amplitude" | `…/Analysis_by_Pratika/vdfc_mean_short_with_BOLD_amp.csv` (645) | r(age, amplitude) = +0.018 rest, +0.148 movie, +0.092 SMT; r(vdFC, amplitude) = +0.052 / −0.177 / −0.139; **partial r(age, vdFC | amplitude) = −0.524 / −0.378 / −0.469** (unchanged from −0.522 / −0.394 / −0.476). A rough linear check, not the GAMM; the amplitude variable's origin is UNCERTAIN |

---

## 1. Narrative A: vdFC ageing (thesis)

| # | Apparent result | Producing script | Output file(s) | Confidence |
|---|---|---|---|---|
| A1 | Median vdFC falls with age in all 9 state × window cells, p < 1e-4 | `Work/vdfc_lme_analysis_NO_MOTION.m` lines 186–252 (prints r, p per cell) | `vdFC_vs_age_paper/science_template/vdfc_manuscript/figures/vdfc_correlation_age_scatter_empirical_20260404175117.png` (viewed by the paper agent; values read off); dictionary in `Work/plot_tasks_groups_.ipynb` cell 22; R1 | **Verified in outputs** (figure + dictionary + my recomputation). Script link inferred (code-to-caption) |
| A2 | Window dependence: mean |r| 0.43 / 0.29 / 0.19 | dictionary / R1 | same | **Verified** (my means: 0.428 / 0.293 / 0.195). The "≈52%" attenuation is **not reproduced** (54.2% from 0.428 → 0.196, 53.6% as mean of per-task attenuations): M3 |
| A3 | Rest strongest; Young–Old KS 0.5456 (rest short) | `Work/V_dFC_central_tendency_output.m` → CSV; KS from Python notebooks | `Work/vdfc_age_group_ks_test_summary.csv` (27 rows) | **Verified** (rest/SMT/movie short Y–O KS = 0.5456 / 0.4623 / 0.3826) |
| A4 | Movie has the most sustained Young–Old differences at long windows | same | same CSV: Y–O KS movie long 0.2892 (p ≈ 0) vs rest long 0.2119 (p = 9.3e-5), SMT long 0.2126 (p = 8.8e-5) | **Verified**, but movie differs in TR, echoes, ART thresholds and bin definitions from rest/SMT (M20) |
| A5 | Between-task differences (movie ≫ rest, SMT; rest ≈ SMT only in Old at short/medium) | notebooks `Work/plot_tasks_groups_.ipynb`, `Work/Untitled-3.ipynb` | `Work/vdfc_ks_test_summary.csv` (KS rest vs movie 0.65–0.96, rest vs SMT Old short 0.0657 p = 0.748) | **Verified** |
| A6 | Incoherent surrogate: negative at short (−0.206 / −0.251 / −0.215 movie/rest/SMT), positive at medium (+0.232 / +0.237 / +0.274) and long (+0.239 / +0.141 / +0.250) | `Work/vdfc_extraction_local.m` (manual toggle lines 82–84) → `Work/V_dFC_central_tendency_output.m` | dictionary (cell 22); figure `…/vdfc_correlation_comparison_InCohEmpir_20260405124726.png` | **Verified** (pattern); run provenance not recorded (M9) |
| A7 | Coherent surrogate reproduces the age effect "somewhat attenuated" | same | dictionary: coherent short −0.443 / −0.484 / −0.383 (rest/SMT/movie) | **Verified numerically, but the "consistently attenuated" wording is false in 3/9 cells** (M4) |
| A8 | Age-group distributions shift left with age (Figs 4.8, 4.9, S1–S3) | `Work/plot_dist_final.m` (+ `copy`), `dFCwalk-main/BuildAgeGroupHistograms_3Groups.m` | `Work/data/vdfc_raincloud_combined_all_windows.png`, `…improved_between_age_groups_20260404172750.png` (viewed by `Work_part1`: empirical medians fall with age in all panels); SVGs in the manuscript figures folder (labels read only) | **Verified** (visual) |
| A9 | Subnetworks: DMN/FPN slow most, VN/Cerebellum least; specific p-values | `Work/vdfc_extraction_sub_networks.m` → `Work/plot_subnetwork_dist.m` | **none in repo** (my scan of all text files finds 3.63e-6, 2.02e-6, 0.0501, 0.473 nowhere; 0.404 only in unrelated event notebooks, context not checked) | **Unsupported** (M2) |
| A10 | Single-window (6 TR) figures: r = −0.326 (movie), −0.399 (SMT), p = 1.9e-17 / 4.2e-26 | `Work/plot_vdfc_correlation_mean_and_three_groups.m` (`window = 6`) | **no output**; numbers appear in no file | **Inferred** (script exists), outputs missing (M10) |
| A11 | Cohort n = 645 (215 per group) | `Work/V_dFC_central_tendency_output.m` (`n_subj = 645`) | `Work/plot_tasks_groups_.ipynb` cell 5 (5805 rows = 645 × 9); R2 | 645 **verified**; 215/215/215 **contradicted** (M5) |
| A12 | Preprocessing as described in thesis §3.1.3 | `HPC_scripts/mat_files/conn_all_final.m`, `conn_all_final_resting.m` | logs missing | **Partly contradicted** (M7) |
| A13 | The manuscript's abstract claims | `vdFC_vs_age_paper/…/vdfc_x_age_manuscript.tex` | only 2 result figures | claims 1–2 verified (A1); claims 4–5 unsupported (A9) |

Caution (observation, not a verdict): the speed code calls `dFC_Speeds(stream, 1)` on lag-1 streams, so consecutive windows overlap by W−1 TRs, which `dFCwalk-main/dFC_Speeds.m` says needs `vstep = W` for non-overlapping comparison; and vdFC magnitude shrinks roughly tenfold per window bin (R4 group means vs `Work_part1.md` §4b). Part of the window-length dependence of |r| could therefore be a scale/overlap effect: UNCERTAIN (`Work_part2.md` §7d).

---

## 2. Claim-to-evidence check: thesis Discussion (Chapter 5)

| § | Claim | Support in repo | Confidence | Flag |
|---|---|---|---|---|
| 5.1 | vdFC falls with age across all conditions and scales | A1, R1 | **Verified** (vintage C) | Not reproduced in vintages B, D (M1) |
| 5.1 | Mechanisms: white-matter conduction, GABAergic precision, processing speed | none (no DTI/neurochemical analysis; the SC data in `Work/` feed GAMM deck 1 where SC adds ΔAIC ≤ 1.3) | **Unsupported** (interpretation) | |
| 5.2 | Short > Medium > Long attenuation, ≈52%; "short-window vdFC is a more sensitive biomarker than static FC or long-window dFC" | A2 | numbers **verified**; 52% **not reproduced**; the static-FC comparison **unsupported** (no static-FC–age analysis found for this cohort) | M3; overlap/scale caution |
| 5.3.1 | Rest most sensitive (r = −0.479; KS 0.5456) | A1, A3 | **Verified** | strongest for the *mean* metric too (R4) |
| 5.3.2 | Movie attenuated (−0.373) but most sustained Y–O differences | A1, A4 | **Verified** | TR 2.47 vs 1.97, ART [5, 0.9], different bins (M20, M7) |
| 5.3.3 | SMT intermediate (−0.431); interpretation: low event rate resembles rest | A1 | numbers **verified**; interpretation untested | SMT preprocessing scripts in the repo date from Aug 2026 (`by_folder/HPC_scripts.md` §3) |
| 5.4 | Coherent surrogates preserve effect, "consistently somewhat attenuated"; incoherent turn positive | A6, A7 | pattern **verified**; "consistently attenuated" **false** (M4) | provenance M9 |
| 5.5 | DMN/FPN earliest/most; SMN, Limbic, Subcortical intermediate; VN/Cerebellum resilient; p-values quoted | A9 | **Unsupported** | M2 |
| 5.6 | Temporal dedifferentiation: vdFC "captures" blurred state boundaries | no state-duration or boundary analysis in thesis; the only event-locked vdFC attempt (history-only, `b205d79`) found negligible effects (|d| ≤ 0.23) | **Unsupported** (interpretation) | M16 |
| 5.7 | "Two-stage lifespan pattern": middle-aged hold vdFC in driven tasks but lose it at rest | GAMM deck 1 slides 8, 10, 14 (rest nonlinear, steeper after ~50; Movie–Rest differ 25.8–55.5 and 65.4–88 y). Thesis KS CSV: Young–Middle significant at **short** windows in all three tasks (rest 7.2e-5, SMT 4.3e-4, movie 2.8e-5) | **Weak indirect support** from deck 1 (not tested in the thesis); thesis statistics do not show it | M15 |
| 5.7 | vdFC as lifespan/preclinical biomarker | no behavioural or clinical variable in any file I saw (`participant_data_CanCANall.csv` columns: age, hand, gender, TIV, ids) | **Unsupported** | |
| 5.8 | Limitations: cross-sectional; TR differs for movie; AAL-115 only | consistent with repo | stated limitations incomplete (preprocessing differences, M7; surrogate provenance, M9) | |
| 3.1–3.4 | Methods as described | see A11–A12 | partly contradicted | M5, M7, M8 |

---

## 3. Narrative B: event-boundary / PM network (all in notebook outputs; **nothing saved as a file**)

| # | Result | Script | Output | Confidence |
|---|---|---|---|---|
| B1 | MPFC event beta: t = −4.73 (p = 4.5e-6, Young), −2.71 (p = 0.0073, Middle), −0.18 (p = 0.85, Old); pHipp p = 0.018 / 0.076 / 0.94 | `Work/glm_events_between_events.ipynb` cell 77 | inline | **Verified in notebook output**; uncorrected for 17 ROIs × 3 groups |
| B2 | Age slopes of event betas: L cuneus 0.204 (p < 1e-5), L lingual 0.162 (p = 0.00016), MPFC 0.106 (p = 0.0136); similar in the older two-regressor copy (0.220, 0.165, 0.164) | same + `…copy.ipynb` | inline | **Verified**; stable across two designs. The event-minus-between-event contrast is mostly null (cell 66 comment: "unable to find any significance in the diff values") |
| B3 | Group ANOVA of mean signal: Prec p = 0.0226, aAG p = 0.0430 only (of 17) | `Work/event_evoked_activity_graph_a1.ipynb` cell 58 | inline | **Verified**; nothing survives 17-region correction by eye |
| B4 | Mixed ANOVA Group × Condition (event vs non-event FC): interaction F = 6.34, p = 0.0019; Tukey Young > Middle p = 0.011, Young > Old 0.0056 | `Work/FC_graph1a1.ipynb` cell 29 | inline | **Verified**, but "mean FC" 3.3–3.5 looks inflated by the Fisher-z diagonal: UNCERTAIN |
| B5 | dFC time-course ANOVA F = 80.9, KS D = 0.539 (Young vs Old) | `Work/dynamics_FC_and_more.ipynb` | inline | Verified numbers, **invalid inference** (180 autocorrelated time points per group) |
| B6 | Entropy age differences | `Work/event_evoked_activity_graph_a1.ipynb` cells 54–57 | inline; `Work/entropy_ttest_results*.csv` (producer unknown) | **Invalid** (−inf values; identical p-values per region); CSVs mostly null |
| B7 | HMM states, hippocampus–PMN connectivity | scaffold only / not implemented | none | **Unsupported** |
| B8 | vdFC at vs between events, age | history-only: `git show b205d79:Work/data/images/age_vs_vDFC/{directional,age}_analysis_summary.csv` | CSVs in git history | **Verified (negative)**: per group |Cohen d| max 0.17 / 0.23 / 0.15 (Young / Middle / Old), medians 0.05–0.08; 5 of 87 age-correlation windows p < 0.05, correlations computed over n = 3 group points (inferred from p = 0.0047 at r = −0.99997) |

---

## 4. Narrative C: GAMM slides, claim-to-evidence

**Deck 1** (`vDFC GAMM Analysis (2).pptx`, 632 subjects, vdfc mean, short window). Script→figure matches by subtitle string; **none of the output PNGs or the input CSV are in the repo**, so "verified in slide" means I read the number off the embedded image.

| Slide | Claim | Script | Output file | Confidence |
|---|---|---|---|---|
| 3–4 | BOLD effect on vDFC is task-dependent (ΔAIC −15.78, p = 0.0044; Rest p < 0.001, Movie 0.187, SMT 0.126) | `Analysis_by_Pratika/GAMM_vdfc_BOLD_amp.R` | `BOLD_vDFC_Predictions_Transparent.png` (missing) | **Verified in slide**; script **matched**. R6 shows weak linear amplitude–vDFC links (r +0.05 / −0.18 / −0.14) |
| 5–6 | Age adds beyond BOLD (Δ −24.03, p = 0.0014; EDF 2.76) | `GAMM_vdfc_age.R` | `GAMM_vDFC_vs_age.png` (missing) | **Verified in slide**; plausible given R6 |
| 7–8 | Age effect differs by task (Δ −31.60, p = 9.56e-6; movie/SMT EDF 1.00, rest EDF 2.58) | `GAMM_vdfc_age_across_tasks[_with_post_hoc_tests].R` | `Predicted_vDFC_Trajectories_by_Age.png` (missing) | **Verified in slide**; the FDR labels come only from the post-hoc script |
| 9–10 | Movie–Rest differ at 25.8–55.5 and 65.4–88 y; Rest–SMT at 28.6–55.5 and 66.1–88 y; Movie–SMT never | post-hoc script (`difference_smooths`) | `Difference_Smooths_DarkTheme.png`, `Age_Interval_Differences.csv` (both missing) | **Verified in slide**; script **inferred** |
| 11–12 | Baseline Movie ≈ 0.36 > Rest ≈ 0.293 > SMT ≈ 0.289 (FDR p < 0.001, < 0.001, 0.002) | post-hoc script (`emmeans`) | `Baseline_vDFC_Differences_across_tasks.png` (missing) | **Verified** (R5 reproduces the means) |
| 13–14 | Max decline rate: Movie −0.00060, Rest −0.00103, SMT −0.00064 | post-hoc script (`derivatives`) | `Rate_of_change_of_vDFC_across_lifespan.png` (missing) | **Verified in slide** |
| 15–16 | SC changes with age (mean SC ↑, density ↓, strength ↑) | `GAMM_global_ SC_age.R` | `SC_Lifespan_Trajectories_Dark_Plots.png` (missing) | **Verified in slide**; SC summaries not computed in repo |
| 17–18 | SC adds beyond BOLD and Age | `GAMM_vdfc_SC_age_model_comparisions.R` | `GAMM_vDFC_SC_Model_Comparison_Dark.png` (missing) | **Verified in slide**: effect is marginal (ΔAIC −0.47 / −0.47 / −1.29; ANOVA p 0.081 / 0.081 / 0.128). Slide text null (`s(Age)`) ≠ script baseline (`s(Age, by=Condition)`) (M14) |

**Deck 2** (`vDFC_HCP GAMM Analysis.pptx`, 542 subjects; Glasser "HCP_360", Schaefer-400, DK-70). Support in repo: 2 short-window scripts (mean; DK dir) and 4 histogram PNGs.

| Slides | Claim | Script | Confidence |
|---|---|---|---|
| 2–14 | distributions before/after outlier removal (BOLD < 1e-10) | none; 4 PNGs in `Analysis_by_Pratika/vdfc_HCP/` | PNGs present; the BOLD file with zeros is **not in repo** (the repo's amplitude CSV has none, R-check in `gamm_script_map.md` §3) |
| 16–24 | BOLD × task dependence, three parcellations | `GAMM_vDFC_mean_BOLD_relation.R` (mean, short) | **Inferred** for mean; median/sd rows and other parcellations: no script |
| 26–54 | Age beyond BOLD, short/medium/long | `GAMM_vDFC_Age_relation_Short_WL.R` (short only) | short **inferred**; medium/long: **no script** |
| 56–82 | Age effect differs by task, short/medium/long | none | **Unsupported by repo scripts** |
| (figures seen) | HCP_360 short: age given BOLD is an inverted-U within ±0.002; rest p = 0.753, SMT 0.095, movie < 2e-16 | none | **Verified in slide** (2 figures read) |

Numerical consistency inside deck 2: several AIC chains do not match (slides 16 / 19 / 22 sd rows identical; slide 39 duplicates slide 29; slide 56 missing minus sign) (M12).

---

## 5. Narrative D: robustness of the age–vdFC association

| # | Result | Where | Confidence |
|---|---|---|---|
| D1 | July 2025: vdFC speed vs age r = −0.020 (W=12, p = 0.639), 0.007 (W=40, p = 0.877), NaN (W=3) | `dFCwalk-main/vDFC_speed_vs_age_all_windows.png` (I viewed it) | **Verified** (figure) |
| D2 | July 2026: re-preprocessed ("dswau") short-window median vdFC is flat across age for rest (≈0.17) and movie (≈0.245), ~15 rest subjects at exactly 0; the older ("movrest") panel declines | `Work/vdfc_age_vs_median_by_window_and_file.png` (I viewed it) | **Verified** (figure); the generating notebook is not in the repo |
| D3 | 20 rest subjects, short window: r = −0.434 (no band-pass), −0.197 (0.001–0.09 Hz), −0.236 (0.008–0.09 Hz); median vdFC 0.256 vs 0.166 | `Work/vdfc_analysis_single_task.ipynb` cells 5–6 | **Verified in notebook output** (agent-read); tiny n |
| D4 | Glasser run (2026-08-21): vdfc_mean vs age r = +0.329 (rest, N = 573), +0.354 (movie, N = 579), +0.343 (SMT, N = 595); window not stated | `Work/v_dfc_central_tendency_add_ageSex.ipynb` cell 28 | **Verified in output**; sign opposite to thesis; window UNCERTAIN |
| D5 | Deck 2 on the same lineage: rest age effect after BOLD p = 0.753 (HCP_360 short mean) | deck 2 slide 57 figure | **Verified in slide** |
| D6 | Preprocessing differences: ART movie [5, 0.9] vs rest [3, 0.5]; band-pass [0.008 0.1] / none / [0.008 0.09] | `HPC_scripts/mat_files/conn_all_final.m:71`, `conn_all_final_resting.m:70`, `Work/new_preprocessing_denoising.m:88,96` | **Verified in code** |
| D7 | The thesis-vintage input series' preprocessing is not documented in the repo: `Work/detrend_data.ipynb` applies detrend + `high_pass = 0.008` to the collaborator's AAL-115 series, with raw-looking values (~700–800) and no confound regression in the call | `Work/detrend_data.ipynb` | **Verified** (notebook); consequence UNCERTAIN |

Reading: what differs between D1/D2/D4 and R1 (vintage C) is the input (data vintage/denoising/atlas) or the summary, not `dFC_Speeds`; the repo does not settle which (M1).

---

## 6. Narrative E

| Result | Script | Output | Confidence |
|---|---|---|---|
| angular stability / vidFC / MC across age and task | `Work/recreate_figure2_angular_stability.m`, `Calculate_idFC copy.m`, `vidfc_*.m`, `codeforproject2/run_temporal_dynamics.m` | none | **Unsupported** (no output exists) |

---

## 7. What the wide CSV also says about the GAMM direction (R-checks)

- On vintage C, whole-brain BOLD amplitude is unrelated to age and weakly to vDFC (R6), so amplitude is **not a confound** there; deck 1's "independent of BOLD" is plausible. A standalone "age-related amplitude dampening" result is **not visible at the whole-brain level** in this file (r(age, amplitude) = +0.02…+0.15, positive not negative).
- The "only vdfc_mean_short showed significant decline" comment in `Analysis_by_Pratika/vdfc_mean_short_with_BOLD_amp.R` is **contradicted** by R4 (all nine mean cells p < 0.002) (M13).

---

## 8. Mismatch register (thesis ↔ slides ↔ code ↔ manuscript)

Severity: **H** = could change a headline claim; **M** = must be fixed before submission; **L** = wording.

| ID | Sev | Mismatch | Where |
|---|---|---|---|
| M1 | **H** | Age–vdFC effect differs by data vintage: r ≈ 0 (Jul 2025), −0.17…−0.48 (Mar 2026), flat at rest in dswau (Jul 2026), positive in Glasser mean (Aug 2026). Same speed function | D1–D5; `01_narratives.md` D |
| M2 | **H** | Subnetwork claims have no output; script uses windows ≤ 30 so no "Long" bin; thesis says KS but script uses rank-sum + BH-FDR; networks share ROIs (DMN/Limbic: 31, 32, 35, 36; DMN/FPN: 65, 66); `AAL2_subnet_sumanda.txt` places Parahippocampal/Amygdala in VN and Heschl in Limbic | A9; `Work/vdfc_extraction_sub_networks.m`, `plot_subnetwork_dist.m`, `AAL2_subnet_sumanda.txt` |
| M3 | M | Fig 4.2 says Spearman rho but values are Pearson (R3); §4.1.1 lists long-window values as "Rest, Movie and SMT" = −0.188, −0.173, −0.223 whereas Fig 4.1 caption and R1 give SMT = −0.173, Movie = −0.223; "52.21%" attenuation not reproduced (54.2%) | thesis lines 897–918, 944–953 |
| M4 | M | "Coherent surrogates consistently somewhat attenuated" fails for SMT short (−0.484 vs −0.431), movie short (−0.383 vs −0.373), SMT long (−0.181 vs −0.173); short-window mean |r| coherent 0.437 vs empirical 0.428 | thesis §5.4 vs §4.1.2 numbers |
| M5 | M | Groups: thesis 215/215/215, Middle 45–66 (§3.1.5) vs analysis 220/212/213 with 45–65 (R2, KS CSV, `dFCwalk-main/BuildAgeGroupHistograms_3Groups.m`); Fig 4.8/4.9 captions say 45–65 | thesis §3.1.5 |
| M6 | M | Multiple comparison: thesis text "Bonferroni α = 0.001852 for 27 tests" (line 958) **and** "post FDR" (lines 967–981) and captions "BH-FDR"; the notebook computed Bonferroni | thesis lines 266, 958–981; `Work/plot_tasks_groups_.ipynb` cell 14 |
| M7 | M | Preprocessing text vs scripts: ART "3 SD / 0.5 mm" for all tasks, but movie scripts use [5, 0.9] (relaxed because some subjects had 25 scrubbed volumes, `HPC_scripts/logs/log_notebook.txt`); thesis "high-pass 0.008 Hz" vs band-pass 0.008–0.1; no SMT preprocessing script before Aug 2026 | `HPC_scripts/…`, `Event_horizon_public/conn_preproc_denoise.m` |
| M8 | M | Atlas: AAL 116 → 115 (§3.1.4) vs "AAL2" (Fig 3.2, 3.4, `AAL2_subnet_sumanda.txt`); AAL2 has a different ROI count; ROI 109 dropped as NaN in older scripts | thesis; `Work/AAL2_subnet_sumanda.txt` |
| M9 | M | Surrogate provenance: manual toggle; one unseeded surrogate per window × subject (`Work/vdfc_extraction_local.m`); commented loader assigns the `smt` coherent file to `rest` and vice versa (`Work/V_dFC_central_tendency_output.m` 117–119, verified by me); `Work/plot_dist_final.m` 216–217 prints "incoherent shows even stronger age separation", opposite to thesis §4.1.5; `Work/plot_tasks_groups_.ipynb` cell 20's printed values are the incoherent ones | `Work_part2.md` §7b; `Work_part1.md` §4b |
| M10 | L–M | Captions vs figures: Fig 4.5 says median (script plots mean); Fig 4.7 caption "variance of dFC"; S1–S3 "voxel level" and window labels; Fig 4.2 colours swapped relative to the figure; Fig 4.10/4.11 captions near-identical; single-window numbers have no output | thesis; `Work_part2.md` §7a |
| M11 | **H** | GAMM decks disagree: age beyond BOLD p = 0.0014 (deck 1) vs ANOVA 0.42 / rest p = 0.753 (deck 2, HCP_360 short); N 632 vs 542 vs 645; different BOLD-amplitude quantity (2–5 vs 0.04–0.14, zeros) | `gamm_slides_digest.md` |
| M12 | M | Deck 2 internal AIC inconsistencies (slides 16/19/22 sd rows; 29 vs 39; 56 minus sign; 36 "Null favoured" at p = 0.002); ANOVA vs compareML disagree on many slides | `gamm_slides_digest.md` |
| M13 | M | Script comment "only vdfc_mean_short showed significant decline" vs recomputation (all mean cells p < 0.002) | `vdfc_mean_short_with_BOLD_amp.R`; R4 |
| M14 | M | Deck 1 slide 17 text vs script baseline (`s(Age)` vs `s(Age, by=Condition)`) | `GAMM_vdfc_SC_age_model_comparisions.R:47–53` |
| M15 | M | "Steady" slow-down (thesis/abstract) vs deck 1 rest EDF 2.58 (nonlinear) vs movie/SMT linear; HCP_360 deck 2 inverted-U | thesis Abstract; deck 1 slide 8 |
| M16 | M | Thesis frames event-boundary analysis as future work; the repo holds a first-pass 543-subject event analysis (B1–B6); event-locked vdFC attempted in Jul 2025 with no effect | thesis §5.9; `01_narratives.md` B |
| M17 | L | Manuscript: abstract copied word-for-word from thesis, no results text, empty third author slot, dummy bibliography, mixed template targets (Science files, JNeurosci header) | `vdFC_vs_age_paper/…` |
| M18 | M | LME "state" = window in `plot_tasks_groups_` cell 27 (71.6% variance) vs thesis/slides "state" = rest/movie/SMT; outcome scale shrinks ~10× per window bin | `Work_part1.md` §4b |
| M19 | L | Thesis `[8]` citation for dFC-walk cannot be resolved in the author-year reference list; toolbox README asks to cite Arbabyazd et al. | `dFCwalk-main.md` §1 |
| M20 | M | Movie vs rest/SMT comparability: TR 2.47 vs 1.97 (acknowledged), multi-echo, ART [5, 0.9] vs [3, 0.5], bins defined in TR (3:6 / 7:24 / 25:85 vs 3:8 / 8:30 / 31:107); KS rest-vs-movie 0.65–0.97 and baseline 0.36 vs 0.29 | `Work/vdfc_ks_test_summary.csv`; deck 1 slide 12 |

---

## 9. Updates after your answers (see `corrections.md`)

| Item | Status now |
|---|---|
| **A9 / M2 (subnetwork claims)** | **Verified in outputs, thesis lineage only.** All thesis §5.5 p-values match `C:\Datasets\Main\results\subnet_results\grouped_distributions\fdr_stats_median_Short_06042026_1450.csv` (SMN/SMT Young–Middle 3.63e-6; Limbic/rest 2.02e-6; VN/movie 0.404; Cerebellum/rest 0.0501 and /SMT 0.474; VN/movie Middle–Old 3.05e-8; Cerebellum/rest Middle–Old 7.6e-8). The files exist for **Short and Medium windows only**, 3 tasks × 7 networks. The method mismatch in M2 (thesis text says KS; script uses rank-sum + BH-FDR) and the ROI-overlap points stand. Not used in the main paper |
| M5 (group sizes) | **Resolved by you:** 220 / 212 / 213, age 45–65 |
| M18 (LME "state = window") | Closed: LME abandoned, decomposition intended |
| M12 (deck-2 AIC chains) | You state the chains are correct. My parse finds 23 of 24 chain links exact; the one exception is DK vDFC_sd (slide 22 → 32), and slide 22's sd row duplicates slide 16's. Kept visible as a footnote in the draft; slide 56's missing minus sign restored |
| M11 (deck 1 vs deck 2) | You trust deck 2 (542). Your statement that both use the same pipeline conflicts with the data (task means 0.29 vs 0.21); recorded in `corrections.md` §5 |
| M7 (preprocessing) | New pipeline (`camcan-vdfc-aging`): ART [3, 0.5] for all new data, CONN default band-pass; the thesis-lineage movie data used [5, 0.9] |
| M1 (replication) | Reprocessed data are now the primary analysis. In them: Glasser short windows, age × task significant for mean and median in all 12 comparisons (ANOVA); age beyond BOLD significant by ANOVA in 2 of 18 and by compareML in 16 of 18 (`drafts/gamm_main_paper/draft_notes.md`) |
| M3, M4, M6, M9, M10, M13–M17, M19, M20 | Thesis- or deck-1-specific; not inputs to the main paper. Still open if the thesis lineage is ever published |
