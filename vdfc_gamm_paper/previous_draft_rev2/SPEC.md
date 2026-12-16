# SPEC v2: vDFC across the adult lifespan in three cognitive states, and what explains the age effect

Pipeline document for running the paper's analysis with Claude Code. Items marked **[DECIDE]** need the author's confirmation before use; items marked **[FILL IN]** are unknown and must be asked about, never guessed.

*primary analysis* first stage analysis fixed to HCP-360, Medium window, median vDFC (check the three which parcellation you see the more steeper slowing down with age); the paper is framed as ageing + mechanisms and told as a decomposition (new module M4 and figure F4); pre-specified tests listed in §2; window-based vDFC analysis is the main, phase-based vDFC is used as proof of concept or testing of robustness; We further also do a exploratory nalysis to see which vdfc parameters explain age effects best. Additionally we also see if SD value of vdfc explain behavioural score such as fluid intelligence, emotional memory, ...


.

---

## 1. Paper, framing and scope

**Data**: Cam-CAN, ≈650 adults aged 18–88, three fMRI states per person: resting state (rest), movie watching (movie), sensorimotor task (smt). Take note to include only those subjects which has all three scans(motion exclution or missing scans).

**Measure**: window-based velocity of dynamic functional connectivity (vDFC; Battaglia et al., 2020, NeuroImage 222:117156): vDFC(t) = 1 − corr(FC(t), FC(t+τ)) between consecutive sliding-window FC matrices, summarised per run as the **median** (primary) and **SD** (secondary) of the speed distribution, for Short, Medium and Long windows. This score is calculated already. The vdfc stream and vdfc median, mean and standard deviation values are also calculated and kept here. Use these files for the main analysis now: 
1.

**Framing: ageing + mechanisms, told as a decomposition.**
1. In the full sample, vDFC changes with age in all three states (median slows, SD rises).
2. Older adults move more, and a run's own motion changes its vDFC, so motion acts on the measurement.
3. Step by step, excluding high-artifact runs, controlling FD and adding BOLD amplitude show how much of the age effect each accounts for.
4. What survives: a movie-specific slowing and a low-motion SD rise are the candidate genuine age effects.
5. Robustness across parcellations, pipelines, windows and exclusion rules.

The abstract and conclusions must report where the decomposition ends, not only the raw effect. Do not choose analysis variants to make an age effect appear or disappear.

**Questions, in paper order**
- R1. How does vdFC(median and SD) differ between states and window lengths? is the age and vdfc relation linear or nonlinear?
- R2. How does vdFC change with age in each state (raw trajectories)? Do states age differently?
- R3. How is head motion related to age and to vDFC, between and within people?
- R3. How much of the age effect does each step of the decomposition account for (central result)?
- R5. Beyond motion, does BOLD amplitude explain individual differences in vDFC or its age effect?
- R6. Which age effects survive, and are they state-specific?
- R7. Are the conclusions robust?
- (Supplement) Does vDFC relate to cognition beyond age and motion?

**Out of scope:** phase-based vDFC and phase-coupling measures (separate later analysis); structural connectivity.

---

## 2. Primary analysis and pre-specified tests

| Item | Primary choice | Secondary / sensitivity |
|---|---|---|
| Pipeline | dswau, check which parcellation has the steepest age-vdFC HCP-360 | Schaefer-400, DK (replication) |
| Window | Medium (≈15–60 s) | Short, Long (supplement) |
| Measure | median vDFC | SD vDFC |
| Exclusion | **`drop_runs_gt20pct`** [DECIDE: confirm] | `all_runs` (also step 1 of the decomposition), `drop_people_gt20pct` |
| Effect size | % change in vDFC from age 20 to 80 | |

**Confirmatory family (primary pipeline, window and measure, FDR-corrected together):**
1. Raw age effect per task (age-only model).
2. Age effect after FD control per task (decomposition step S3).
3. Movie low-motion test: age effect in movie runs with FD < 0.2 mm (model without FD).
4. Task-difference curves of the age effect (movie−rest, smt−rest, movie−smt), simultaneous bands.
5. SD low-motion test in rest and smt (secondary measure, reported separately).
6. Cognition: one test, verbal fluency against a vDFC composite [DECIDE: keep or drop].

Everything else is exploratory or robustness and is labelled as such.

**Expected values (from earlier exploratory runs, HCP-360, Medium, change from age 20 to 80):** median, all runs: rest −6.1%, movie −5.1%, smt −4.6%; after the >20% exclusion: −0.4%, −2.8%, 0.0%; then + FD: +0.8%, −0.8%, +0.7%; low-motion runs: −0.4%, −2.4% (CI excludes 0), −0.4%. SD, all runs: +4.0%, +4.2%, +4.7%; after exclusion: +1.4%, +1.7%, +1.4%; + FD: about 0. These are the reference values in `tests/reference_values.csv`.

---

## 3. Data inventory (copies in `data/raw/`, read-only, original names)

| File | Content | Keys / columns | Notes |
|---|---|---|---|
| `vdfc_central_tendency_HCP_dswau_2026-08-20_12-12-32.csv` | vDFC, HCP-360, dswau | `ID, age, sex, condition, window, vdfc_mean, vdfc_median, vdfc_sd` (long) | **Primary** |
| `Copy_of_vdfc_central_tendency_scf400_dswau_2026-09-28_12-38-43.csv` | vDFC, Schaefer-400, dswau | same | Replication; r ≥ 0.995 with HCP-360 within every task × window. Sex is taken from this file for all pipelines |
| `vdfc_central_tendency_dsk_dswau_2026-08-19_23-44-35.csv` | vDFC, Desikan–Killiany, dswau | same | Replication; r ≥ 0.97 with HCP-360 |
| `vdfc_central_tendency_all_data_120830032026.csv` | vDFC, old pipeline | same | Comparison. Parcellation and preprocessing [FILL IN]. r = 0.1–0.46 with the new pipeline |
| `vdfc_central_tendency_scf400_dswau_2026-09-18_11-23-36.csv` | older Schaefer export | same | **Do not use** (r ≈ −0.04 with every other file) |
| `mean_fd_all_subs.csv` | mean framewise displacement per run | `subject` (`sub-CC…`), `rest`, `movie`, `smt` | Task-specific: pair each task's vDFC with that task's FD |
| `excluded_subjects.csv` | runs with >20% ART outlier frames | `subject, condition, n_vols, n_outliers, pct_outliers, art_file, note, exclude` | 119 rest, 85 movie, 89 smt. n_vols: rest/smt 261, movie 193 |
| `vdfc_mean_short_with_BOLD_amp.csv` | average BOLD amplitude per task | `Subject_ID, Average_Amplitude_Rest/Movie/SMT` (+ unused columns) | From the old processing run; IDs attached by row position originally; **Sex column wrong**; definition [FILL IN]. Recomputation in dswau requested [DECIDE: use if delivered] |
| `camCAN_data_final.csv` | 546 participants: cognition, movie-only `Motion` | `SubID, Age, Sex, Group, Subgroup, Motion, Word_Mem, Fluency, Visuospatial, Log_Mem_Imm, Log_Mem_Del, …` | UTF-8 BOM. `Motion` is not FD (r ≈ 0 with FD) |
| `thesis_final_Swatantra.pdf` | background | — | Window definitions, TRs |

**Acquisition and windows:** TR = 1.97 s (rest, smt), 2.47 s (movie). Short ≈ 6–15 s (3–8 TR rest/smt, 3–6 TR movie); Medium ≈ 15–60 s (8–30 TR rest/smt, 7–24 TR movie); Long ≈ 60–210 s (TR bins [FILL IN]).

**Reference code** in `reference_code/` (reuse the logic; don't run in place): `vdfc_age_gamm_pipeline.R` (GAMM staircase, ML-score test, simultaneous bands, derivatives, attenuation, CV, permutation), `motion_linear.R` (linear decomposition, participant bootstrap, low-motion check, within/between mixed model), `bold_beyond_motion.R`, `motion_movie.R`, `dk_check.R`, `ml_compare.py`, `export_for_page.R`. Pratika's original `GAMM_vdfc_*.R` scripts are historical only (see §4).

---

## 4. Data rules and known pitfalls

1. Strip `sub-` from IDs; join on `ID` (+ `condition`).
2. Sex from the Schaefer-400 (28 Sep) vDFC file for every pipeline; never from the BOLD file.
3. Drop runs with vDFC ≤ 1e-10 (degenerate) and report counts (62 in the Schaefer file; all are on the exclusion list).
4. Exclusion rule names, used verbatim in every table: `all_runs`, `drop_runs_gt20pct`, `drop_people_gt20pct`. The last removes about half of those over 70 and <10% of those under 40: report it as a stress test with this selection bias stated.
5. Task baselines are confounded by TR and window bins: do not read movie > rest as a cognitive difference.
6. Do not: predict at `Sex = df$Sex[1]`; hold BOLD at the pooled mean across tasks; type p-values into plots; test task differences in ageing with an unordered `by = Condition`; call ages "significant" from pointwise bands; rely on `anova.gam` p-values with penalised random effects; read `concurvity(full = TRUE)` for Age with a subject random effect; present total deviance explained as the age model's explanatory power.
7. Bootstrap and permutation always resample participants.

---

## 5. Model and inference settings

| Item | Setting |
|---|---|
| Outcome | `log(vDFC)`; effects as 100·(exp(Δ) − 1) % from age 20 to 80 |
| Motion | Linear models: `log(FD)` of the same run. GAMMs: `s(FD, k = 10)` on raw FD |
| BOLD | Linear: `zBOLD = scale(log(BOLD))` within task. GAMMs: `s(BOLD, by = Condition, k = 10)` |
| Task | `Condition` (rest, movie, smt; rest = reference); `oCondition` ordered with `contr.treatment` for difference smooths |
| Random effect | `s(Subject_ID, bs = "re")`; lme4 `(1 | ID)` |
| Smooths | thin-plate, `k = 10`; `k.check()` reported |
| Fitting | `gam(method = "ML")` to compare models; `"REML"` to report; `bam(discrete = TRUE, method = "fREML")` allowed for CV and permutation refits |
| Comparison | ΔAIC + ML-score χ² (compareML logic) + permutation (499 participant-level age shuffles); anova.gam reported but not relied on |
| Bands | Simultaneous 95% from posterior simulation (`rmvn`, unconditional Vp, ≥ 2000 draws) |
| Predictions | Population level (exclude `s(Subject_ID)`), BOLD and FD at each task's own mean, averaged over sex |
| Bootstrap | 2000 participant resamples, percentile CIs |
| Validation | Participant-grouped 10-fold CV, within-task R² |
| Multiplicity | BH-FDR within the confirmatory family (§2) and within each exploratory family |
| Seed | `set.seed(42)` at the top of every script |

---

## 6. Modules (one script each, run in this order)

**M0 `R/01_data_qc.R`: assembly and QC**
- `data/processed/analysis_long.csv`: one row per pipeline × participant × task × window with `pipeline, ID, age, sex, condition, window, vdfc_median, vdfc_sd, FD, BOLD, pct_outliers, excl_run, excl_person, zero_run, motion_movie, <cognition scores>`.
- `results/qc/qc_report.md`: N after each step per task and window; age distribution of exclusions; zero-run counts; cross-pipeline correlations; sex consistency; FD by task and age decade.

**M1 `R/02_states_windows.R` (R1)**
- Table 1 (demographics, Ns per task and exclusion rule); vDFC median and SD by task × window; task main effects from a GAMM; TR caveat note. Figure F2a.

**M2 `R/03_raw_ageing.R` (R2)**
- Age-only GAMM (REML): `log y ~ Condition + Sex + s(Age, k = 10) + s(Age, by = oCondition, k = 10) + s(Subject_ID, bs = "re")`.
- Per pipeline × measure × window × exclusion: trajectories with simultaneous bands, first derivatives (significant change where the simultaneous band excludes 0), 20→80 contrasts per task.
- Outputs: `age_trajectories.csv`, `age_contrasts.csv`. Figure F2b (primary: HCP-360, Medium, median; others in the supplement).

**M3 `R/04_motion.R` (R3)**
- FD vs age: `lm(log FD ~ Age + Sex)` per task (% per decade) and a GAMM of FD on age by task.
- Per-task linear decomposition (reproduces the reference values): rows with FD and vDFC > 1e-10 under the exclusion rule; `b_raw` from `lm(log y ~ Age + Sex)`; `b_adj` from `lm(log y ~ Age + Sex + log FD)`; `a` from `lm(log FD ~ Age + Sex)`; θ = log FD coefficient (check b_raw = b_adj + a·θ); share = 1 − b_adj/b_raw with bootstrap CI; `raw_ci_has0`; commonality R² beyond sex; low-motion check (FD < 0.2 mm).
  Output `results/tables/motion_decomposition.csv` with at least `pipeline, measure, window, exclusion, task, n, fd_age_pct_decade, r_age_fd, r_fd_y, r_age_y, raw_pct, raw_lo, raw_hi, raw_p, adj_pct, adj_lo, adj_hi, adj_p, share, share_lo, share_hi, raw_ci_has0, uniq_age, uniq_fd, shared, low_n, low_pct, low_lo, low_hi`.
- Trait vs measurement: `lmer(log y ~ Age * Condition + Sex + lFD_subj + lFD_dev + (1 | ID), REML = FALSE)`.
- FD cut-off curve (age effect vs maximum FD allowed) and FD-tertile slopes. Figure F3.

**M4 `R/05_decomposition.R` (R4, central)**
- For each pipeline × measure × window × task, the age effect (20→80 %, participant-bootstrap CI) at each step:
  - S1 `all_runs`, raw (`log y ~ Age + Sex`)
  - S2 `drop_runs_gt20pct`, raw
  - S3 S2 + log FD
  - S4 S3 + zBOLD
  - S5 S2 restricted to FD < 0.2 mm, raw
  - S6 `drop_people_gt20pct`, raw
- Also report the share of the S1 effect left at each step.
- Output `results/tables/decomposition.csv` (`pipeline, measure, window, task, step, n, pct, lo, hi, p, share_of_S1`).
- GAMM version (ML) on the primary exclusion: M0 `Condition + Sex + re`; M1 `+ s(Age)`; M2 `M0 + s(BOLD, by = Condition) + s(FD)`; M3 `M2 + s(Age)`; M4 `M3 + s(Age, by = oCondition)`; M5 `M4 + ti(Age, BOLD, k = c(5, 5))`.
  Comparisons M0_vs_M1, M2_vs_M3, M3_vs_M4, M4_vs_M5 go to `results/tables/gamm_staircase.csv` (`pipeline, measure, window, exclusion, comparison, dAIC, ml_chisq, ml_df, ml_p, anova_p`), plus the permutation test of M2→M3, grouped CV of M0–M4, and attenuation.
- **Figure F4 (central):** per task, the age effect across steps S1→S5 as points with CIs joined by lines, median and SD in two rows, primary pipeline and window. The supplement repeats it for Short and Long.

**M5 `R/06_bold.R` (R5)**
- Per task: A `log y ~ Age + Sex + log FD`; B `A + zBOLD`; C `log y ~ Agec * zBOLD + Sex + log FD` (Agec = Age − 50).
- Output `results/tables/bold_beyond_motion.csv` with at least `pipeline, measure, window, exclusion, task, n, r_bold_age, r_bold_fd, r_bold_y, partial_r_bold_y, bold_pct_per_sd, bold_lo, bold_hi, bold_p, uniq_r2_bold, uniq_r2_fd, uniq_r2_age, age_adj_fd, age_adj_fd_bold, inter_p, age_at_low_bold, age_at_high_bold`.
- Every output using BOLD carries its provenance caveat. If dswau BOLD amplitudes are delivered, use them as primary and keep the old ones as a supplement. Figure F5.

**M6 `R/07_what_survives.R` (R6)**
- Movie low-motion test (confirmatory 3); SD low-motion test in rest and smt (5); FD cut-off curve for movie.
- Task-difference curves from GAMM M4 (adjusted for BOLD and FD) and from the age-only model, simultaneous bands (4).
- Negative control: the movie-only `Motion` measure in the decomposition (supplement).
- Figure F6.

**M7 `R/08_robustness.R` + `python/ml_compare.py` (R7)**
- Replications: Schaefer-400, DK, old pipeline; all windows; three exclusion rules; ML vs REML.
- Diagnostics: k.check, residual QQ and residual-vs-fitted, pairwise concurvity without the random effect, CV, permutation.
- Boosting vs GAMM out of sample (same folds).
- Output `robustness_summary.csv` (one row per check, with verdict). Figure F7: heatmap of the share explained by FD across pipelines × windows × tasks × exclusion rules.

**M8 `R/09_cognition.R` (supplement)** [DECIDE: keep or drop]
- Pre-specified: `scale(Fluency) ~ vDFC_composite + Age + Sex + mean log FD`, where the composite is the mean over tasks of z(log median vDFC), HCP-360, Medium, primary exclusion. All other scores × tasks × windows are exploratory, FDR within pipeline × exclusion.

**M9 `R/10_report.R`: figures, tables, text**
- Main figures (PDF + PNG, colour-blind safe; task colours fixed: rest blue, movie orange, smt aqua):
  - F1 design, data flow, Ns, vDFC definition
  - F2 states and windows (a), raw ageing (b)
  - F3 motion
  - F4 decomposition (central)
  - F5 BOLD amplitude
  - F6 what survives
  - F7 robustness heatmap
- Supplementary figures S1–S8: Short and Long windows, SD detail, DK and Schaefer, old pipeline, cognition, diagnostics, movie `Motion` control.
- `results/results.json` (every number cited in the text); `reports/methods.md` (parameters filled in from `config/config.yml`); `reports/results_summary.md` (each claim with its number and source file/row); `reports/decision_log.md`.

---

## 7. Engineering

- Layout: `config/config.yml` (paths and every choice in §2 and §5), `data/raw/` (read-only), `data/processed/`, `R/00_utils.R` + module scripts, `R/run_all.R`, `python/`, `results/{tables,figures,models,qc}`, `reports/`, `tests/`, `reference_code/`.
- R ≥ 4.2 with mgcv ≥ 1.9, dplyr, tidyr, ggplot2, lme4, jsonlite; Python with pandas and scikit-learn. Save `sessionInfo()` to `results/qc/sessionInfo.txt`.
- Run time: one ML GAMM with ~1,650 rows and ~610 random-effect levels takes ~35 s with OpenBLAS and ~3 min with R's reference BLAS. Cache fits in `results/models/*.rds`, use `bam` for refits, parallelise across analyses.
- Nothing typed by hand into figures or text: everything comes from `results/`.
- Git: commit after each module; tag `results-freeze-v1` when M0–M9 pass.

---

## 8. Workflow with Claude Code

Run in separate sessions, `/clear` between them, each starting from this file:
1. Inventory and decisions: check §3 files, ask every [DECIDE]/[FILL IN], propose the plan. No analysis code.
2. M0–M1. Gate: the author confirms the Ns in `qc_report.md`.
3. M2–M3. Gate: `Rscript tests/check_reference.R` passes for motion_linear.
4. M4–M5. Gate: reference check passes in full.
5. M6–M8.
6. M9, then `Rscript R/run_all.R` from a clean clone, then tag the freeze.

At every gate, show the command and its full output. If a result contradicts this spec or a check fails, stop and report; do not edit reference values or tolerances.

---

## 9. Definition of done

1. `Rscript R/run_all.R` runs end to end from a clean clone.
2. `Rscript tests/check_reference.R` exits 0.
3. F1–F7, S1–S8 and all tables in §6 exist and are generated from `results/`.
4. `results_summary.md`, `methods.md` and `decision_log.md` are complete; every [DECIDE]/[FILL IN] is resolved or listed as open.

---

## 10. Open questions for the author

1. Confirm `drop_runs_gt20pct` as the primary exclusion.
2. BOLD amplitude: definition, and whether dswau values will arrive in time.
3. Old pipeline: parcellation and preprocessing (needed to discuss why it keeps more slowing).
4. Cognition: keep the single fluency test or drop it.
5. Long-window TR bins; confirm the vDFC files' Sex labels.
6. Target journal (word and figure limits).
