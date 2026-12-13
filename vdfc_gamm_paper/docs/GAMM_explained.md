# Understanding Pratika's GAMM analysis of vDFC, BOLD amplitude and Age

Written for: you (Swatantra), as a learning guide plus a critique of the existing analysis.

**What I read:** the two top-level scripts (`GAMM_vDFC_mean_BOLD_relation.R`, `GAMM_vDFC_Age_relation_Short_WL.R`), the scripts in `Analysis_by_Pratika/` (`GAMM_vdfc_BOLD_amp.R`, `GAMM_vdfc_age.R`, `GAMM_vdfc_age_across_tasks*.R`, SC scripts), and the text of both PPTX files.
**What I did not do:** run any R code (R is not installed here), read the figure images inside the slides, or open the thesis PDF. Numbers quoted below are the ones typed on the slides. Anything I infer rather than read is labelled *(inference)*.

---

## 1. The big picture

**Data.** Cam-CAN participants, ages 18–88. Each subject has data from 3 brain states: **rest, movie, smt** (sensorimotor task). Per subject and state there are:

- a **vDFC** value (variability of dynamic functional connectivity), summarised as mean / median / SD, with the **Short** window length;
- an average **BOLD amplitude**;
- Age and Sex per subject;
- a resting-state structural connectivity (SC) summary (used later).

So the data are **repeated measures**: 3 rows per subject in long format, with Age and Sex constant within a subject.

Two versions of the data appear in the files:

- 632 subjects (`vDFC_SC_BOLD_merged_632.csv`, Pratika's older scripts and the first PPTX).
- 542 subjects, outliers removed (`merged_vdfc_SC_outliers_removed.csv`, the top-level scripts and the HCP-360 PPTX).

**Scientific goal.** Pratika's chain of questions is a staircase of nested model comparisons:

| Step | Question | What is added |
|---|---|---|
| 1 | Does the vDFC–BOLD relationship differ by task? | `s(BOLD)` → `s(BOLD, by=Condition)` |
| 2 | Does Age explain vDFC beyond BOLD? (vDFC declines with age independent of amplitude) | add `s(Age)` |
| 3 | Is the age effect different across tasks? | `s(Age)` → `s(Age, by=Condition)` |
| 4 | Post-hoc: where do task curves differ, where is vDFC declining, are baselines different? | difference smooths, derivatives, emmeans |
| 5 | Does SC explain extra variance beyond BOLD and Age? | add `s(SC)` (not covered in depth here) |

Each step takes the winner of the previous step as its null model. That makes it a sequential, hypothesis-driven design.

---

## 2. How a GAMM works

### 2.1 The model in words

A linear mixed model assumes a straight line between predictor and outcome. A **GAM** replaces the slope with a flexible curve, `f(x)`, learned from the data. A **GAMM** adds random effects (here, a per-subject offset).

For the age-given-BOLD model:

```
vDFC_ij = β0 + β_Condition + β_Sex
          + f_Age(Age_i)                        <- one shared curve over age
          + f_BOLD,Condition(BOLD_ij)           <- a separate curve per task
          + b_i                                 <- subject i's own offset, b_i ~ N(0, σ_b²)
          + ε_ij                                <- residual, ε ~ N(0, σ²)
```

- `i` = subject, `j` = task.
- `b_i` is the **random intercept**. In mgcv it is written `s(Subject, bs="re")`. It soaks up the fact that the 3 rows of one subject are not independent, because some people have generally higher vDFC in every task.

### 2.2 How the curve `f(x)` is built

- `s(x)` represents the curve as a weighted sum of basis functions (default: thin-plate regression splines).
- **`k`** is the maximum number of basis functions, so it is the *upper limit on wiggliness*. `k = 10` allows up to 9 degrees of freedom per smooth.
- A **penalty** shrinks the curve toward smoothness. The strength of the penalty, **λ**, is not chosen by hand. mgcv estimates it from the data by **REML or ML**.
- The result is the **EDF** (effective degrees of freedom) of each smooth:
  - EDF ≈ 1 means a straight line.
  - EDF 2–4 means a gentle curve.
  - EDF near k−1 means the curve wants more flexibility than you gave it, so check whether `k` is too small.
- The `p-value` for a smooth in `summary()` tests whether that curve is **flat (zero)**. It does not test "is it nonlinear".

### 2.3 Terms used in these scripts

| Term | Meaning |
|---|---|
| `s(BOLD, k=10)` | One BOLD → vDFC curve shared by all tasks |
| `s(BOLD, by=Condition, k=10)` | Three separate BOLD curves, one per task. Each has its own smoothing penalty and is centred around zero. |
| `+ Condition` | **Required** alongside `by=Condition`. Each by-smooth is centred at zero, so the mean level of each task has to come from the parametric term. |
| `+ Gender` / `Sex` | Parametric covariate (constant shift) |
| `s(Subject, bs="re")` | Random intercept for each subject (a ridge-penalised dummy for each person) |
| `method="ML"` | Marginal likelihood. Used for comparing models with different fixed effects. |
| `method="REML"` | Used for the final fit and reporting, because variance estimates are less biased. |
| `gam` vs `bam` | Same model. `bam` is the large-data fitter. With ~1,900 rows (632×3) `gam` is fine. The scripts mix both. |

### 2.4 The comparison tools

- **`anova(null, full, test="Chisq")`**: approximate likelihood-ratio test. It compares the deviance difference with the EDF difference.
- **`itsadug::compareML`**: compares ML scores of two nested GAMMs and reports a chi-square test and the AIC difference.
- **AIC / BIC**: lower is better. AIC differences of more than ~2 are usually seen as meaningful; more than ~10 is strong.
- **Why ML for comparison?** REML likelihoods are only comparable when the fixed effects are identical. The scripts handle this correctly: ML for the nested comparisons, REML for the final reporting fit.

---

## 3. The specific models, why they were chosen, and what they found

### 3.1 Model family A: is the BOLD → vDFC relationship task-dependent?
*(`GAMM_vDFC_mean_BOLD_relation.R`, `GAMM_vdfc_BOLD_amp.R`)*

```
Null: vDFC ~ s(BOLD)                  + Condition + Gender + s(Subject, bs="re")
Full: vDFC ~ s(BOLD, by = Condition)  + Condition + Gender + s(Subject, bs="re")
```

**Why:** Different brain states have different BOLD amplitude ranges. The question is whether "more BOLD amplitude → higher/lower vDFC" works the same way in rest, movie and the sensorimotor task. If it does not, then BOLD amplitude has to be handled per task in every later model. That is the reason the later models keep `by=Condition` on BOLD.

**Results from the slides:**

| Dataset | Measure | AIC null | AIC full | p |
|---|---|---|---|---|
| 632 subjects (first PPTX) | vDFC mean | −9987.99 | −10003.77 | 0.0044 ** |
| 542 subjects, HCP-360 atlas | vDFC mean | −12426.21 | −12579.20 | < 2e-16 |
| 542 subjects, HCP-360 atlas | vDFC median | −12089.45 | −12221.75 | < 2e-16 |
| 542 subjects, HCP-360 atlas | vDFC SD | −16988.30 | −17015.46 | 0.903 |

Reading: for mean and median vDFC the task-specific curves fit clearly better. For the SD of vDFC the p-value (0.903) says there is no evidence of task dependence, even though the AIC is lower for the full model. The AIC and p-value disagree there, so I would not lean on either alone.

**Per-task curves** (hard-coded in the plot labels of `GAMM_vdfc_BOLD_amp.R`): BOLD matters significantly for **Rest** (p < 0.001) but not for **Movie** (p = 0.187) or **SMT** (p = 0.126).

### 3.2 Model family B: does Age matter after accounting for BOLD?
*(`GAMM_vdfc_age.R`, `GAMM_vDFC_Age_relation_Short_WL.R`)*

```
Null: vDFC ~               s(BOLD, by=Condition) + Condition + Gender + s(Subject,re)
Full: vDFC ~ s(Age)      + s(BOLD, by=Condition) + Condition + Gender + s(Subject,re)
```

**Why:** Both BOLD amplitude and vDFC change with age. The worry is that "vDFC declines with age" might just be "BOLD amplitude declines with age". Including BOLD as a control and still finding an Age effect supports an age effect that is not explained by amplitude alone.

**Result (632 subjects):** AIC −10003.77 → −10027.80, p = 0.0014 **. Age adds explanatory power on top of BOLD.

The top-level `GAMM_vDFC_Age_relation_Short_WL.R` repeats this separately for mean, median and SD. Its output is not saved in the folder. Its header also mentions a "Part B" (Age × Measure interaction) that is **not implemented** in the file.

### 3.3 Model family C: is the Age effect different across tasks?
*(`GAMM_vdfc_age_across_tasks.R`)*

```
Null: ... + s(Age)               + s(BOLD, by=Condition) ...
Full: ... + s(Age, by=Condition) + s(BOLD, by=Condition) ...
```

**Result:** AIC −10027.80 → −10059.40, p = 9.56e-06 ***. Age trajectories differ between rest, movie and SMT.

### 3.4 Post-hoc analyses
*(`GAMM_vdfc_age_across_tasks_with_post_hoc_tests.R`)*

1. **FDR-corrected p-values** for each of the three age smooths (Benjamini–Hochberg).
2. **Difference smooths** (`gratia::difference_smooths`): subtract one task's age curve from another's and mark the ages where the 95% CI excludes zero. This answers "at what ages do trajectories diverge?". The output is saved to `Age_Interval_Differences.csv` (not present in the folder).
3. **First derivatives** (`gratia::derivatives`): the slope of each age curve. Where the upper CI is below 0, the script labels the age range "Significant Decline". This answers "is vDFC declining throughout adulthood or only at some ages?".
4. **Estimated marginal means** (`emmeans`) for the Condition main effect, with FDR correction. These give baseline vDFC differences between tasks, independent of Age and BOLD. Per the code labels, all three contrasts are significant: Rest–SMT FDR p = 0.002, Movie–Rest < 0.001, Movie–SMT < 0.001.

I could not read the numeric age ranges or decline rates, because they live in figures and output files I don't have.

### 3.5 Structural connectivity extensions
*(`GAMM_vdfc_SC_age_*.R`, `GAMM_global_ SC_age.R`)*

- SC measures (Mean_All_SC, Network_Density, Global_Node_Strength) are added to the Age + BOLD model, e.g. `s(SC)`, and SC × Age tensor interactions.
- A separate set of models checks how SC itself changes with Age: `SC ~ s(Age) + Sex`.

---

## 4. How the parameters were selected

Honest answer: **nothing in the code shows a tuning or selection step.** The choices look hypothesis-driven or default:

| Choice | Where it comes from |
|---|---|
| Smoother type | mgcv default (thin-plate regression spline). Not specified, so not chosen. |
| `k = 10` | Common default-like value. Not tuned. `gam.check()` is the intended check, but its k-index output is not saved anywhere I can see. |
| Smoothing parameters (λ) | **Estimated automatically** by ML or REML. This is the one genuinely data-driven part. |
| ML for comparisons, REML for reporting | Correct statistical practice. |
| Gaussian family, identity link | mgcv default (not specified). |
| Random intercept per subject | Needed because of repeated measures. |
| Gender/Sex as a linear term | Standard covariate. |
| Which BOLD/Age/Task terms | Dictated by the scientific question at each step. |
| "Short" window, `vdfc_mean` | Analyst's choice. The mean/median/SD comparison is the only robustness check. |
| Atlas (HCP-360, Schaefer-400, DK-70) and the BOLD threshold (−10 to 10) | Analyst's choice. Outlier thresholds change the sample (632 → 542). |

---

## 5. What I would flag as weaknesses

Ordered roughly from most to least important.

1. **Missing nuisance covariates.** There is no head motion (framewise displacement), temporal SNR, or scanner/site covariate. In fMRI-based dynamic connectivity, motion is strongly age-related and affects connectivity variability. An "age effect on vDFC beyond BOLD" can partly be a motion effect.

2. **"By-factor" smooths are not strictly nested.** `s(BOLD)` versus `s(BOLD, by=Condition)` (unordered factor) are different smooth bases, not the usual "one more term" nested pair. The chi-square p-values are therefore approximate. The standard remedy is an **ordered factor** with a reference smooth plus difference smooths, which gives a proper test of "does task change the curve?". It applies to both the BOLD and Age comparisons.

3. **BOLD mixes two things.** BOLD amplitude varies *between* people (some people just have a larger amplitude) and *within* a person across tasks. The model treats them as one predictor. Splitting BOLD into a subject mean and a within-subject deviation (person-mean centring) would separate the between-person from the within-person relationship.

4. **Age and BOLD overlap (concurvity).** If BOLD amplitude itself falls with age, `s(Age)` and `s(BOLD)` compete for the same variance. The top-level scripts call `concurvity()`, but Pratika's older scripts do not. A cleaner way to quantify "how much of the age effect is mediated by BOLD" is to fit Age alone and Age + BOLD, then compare the Age smooth, its EDF and its deviance explained.

5. **Gaussian errors on a bounded, probably skewed outcome.** vDFC values are ~0.3 (see the first rows of the CSV). Check residual QQ and variance-vs-fitted plots in `gam.check`. If they fail, try a scaled-t family (`family = scat()`) or a beta family. The SD measure in particular likely has non-Gaussian residuals *(inference)*.

6. **Random intercept only.** Subjects may also differ in how strongly they respond to task, i.e. a random Subject × Condition term (`s(Subject, Condition, bs="re")`), or a random slope for BOLD. Without it, standard errors for the Condition and Age-by-Condition effects can be too small.

7. **Pointwise rather than simultaneous confidence bands.** The derivative and difference-smooth "significant age ranges" use pointwise 95% CIs, and they are examined at hundreds of ages across 3 comparisons. This inflates false-positive ranges. gratia supports `interval = "simultaneous"` for both functions.

8. **Prediction plots use arbitrary reference values.**
   - `Sex = df_long$Sex[1]` takes whatever sex the first row has.
   - BOLD is held at the **pooled** mean across all tasks, but BOLD levels differ by task (e.g. movie is higher than rest in the first CSV rows). That can mean predicting at a BOLD level that is atypical for a given task. Use each task's own mean BOLD.
   - The BOLD partial-effect plot draws ±1 SE, not a 95% CI.
   - p-values in the plots are hard-coded text (e.g. `"p = 0.187"`), so they will silently go stale if the data change.

9. **Reference level and file inconsistencies.**
   - In Pratika's scripts, Condition levels are alphabetical (Movie, Rest, SMT) so Movie is the reference. In the top-level scripts, rest is first.
   - Scripts mix `gam` and `bam`, 632 and 542 subjects, and `Sex` and `Gender`.
   - Paths are hard-coded (`/media/cbdl-pratika/...`).
   - `pivot_longer(cols = matches("vDFC_|BOLD_"))` is case-insensitive in tidyselect and would also catch any other column containing those strings.

10. **Multiple comparisons across the whole project.** 3 tasks × 3 measures × 3 atlases × several SC variables. FDR is applied inside one script only. The across-script picture needs a stated correction or at least a clear primary analysis.

11. **No sex × age term, no cross-validation.** Only in-sample AIC and LRT are used. Out-of-sample prediction (e.g. subject-grouped cross-validation) would show whether the extra terms generalise.

---

## 6. How I would improve the model

### 6.1 A stronger core model

```r
library(mgcv)

df$Condition_o <- factor(df$Condition, ordered = TRUE,
                         levels = c("rest","movie","smt"))
contrasts(df$Condition_o) <- "contr.treatment"

# person-mean decomposition of BOLD
df <- df |>
  group_by(Subject) |>
  mutate(BOLD_subj = mean(BOLD),
         BOLD_dev  = BOLD - BOLD_subj) |>
  ungroup()

m_full <- bam(
  vDFC ~ Condition_o + Sex + FD_mean +                    # + motion (and other nuisance)
         s(Age, k = 10) + s(Age, by = Condition_o, k = 10) +   # reference + differences
         s(BOLD_dev, by = Condition_o, k = 10) +
         s(BOLD_subj, k = 10) +
         s(Subject, bs = "re") +
         s(Subject, Condition, bs = "re"),
  family   = scat(),        # or gaussian, after checking residuals
  data     = df,
  method   = "fREML",
  discrete = TRUE
)
```

With the ordered-factor setup, the `s(Age, by = Condition_o)` terms are *difference smooths*, so their p-values directly answer "does this task differ from rest in its age trajectory?".

### 6.2 Better checks

- Save `gam.check()` (k-index, QQ, residual-vs-fitted) for every model. If `k'` is close to EDF and the k-index is below 1 with a small p-value, increase `k`.
- Run `concurvity(m, full = FALSE)` for every model, not only the top-level scripts.
- Try `select = TRUE` or `bs = "ts"` to shrink unnecessary wiggle.
- Do a sensitivity analysis: 632 vs 542 subjects, BOLD thresholds, the three atlases, Short vs other window lengths. Report whether the conclusions are stable.

### 6.3 Better inference and plotting

- Use `gratia::derivatives(..., interval = "simultaneous")` and `difference_smooths(..., method = ...)` with simultaneous intervals.
- Generate the plot labels from `summary()` programmatically instead of typing p-values.
- Predict each task at its own mean BOLD, and average over Sex (or show both).
- Report effect sizes (deviance explained, partial R², change in predicted vDFC between ages 20 and 80), not only p-values and AIC.
- Make one clearly named **primary** analysis and treat the rest (other atlases, median/SD) as secondary.

### 6.4 Extensions worth considering

- Age × Sex interaction: `s(Age, by = Sex)`.
- Generalised additive *location-scale* model (`family = gaulss()`): lets the *variance* of vDFC change with age as well as its mean.
- If you want to claim that BOLD *mediates* the age effect, use a formal mediation framework rather than "Age stays significant after adjusting".
- Keep all code in one parameterised script with relative paths and a single data-preparation step, so every figure is reproducible.

---

## 7. A short reading guide for `summary()` output

```
Parametric coefficients:   Estimate  Std.Error  t value  Pr(>|t|)   <- Condition, Sex offsets
Approximate significance of smooth terms:
                         edf Ref.df     F  p-value
s(Age)                   3.2   4.1   8.9   <0.001   <- curve is not flat; ~3 df of wiggle
s(BOLD):ConditionRest    2.1   2.6   5.0    0.002
s(Subject)             400.3   541  ...             <- random intercept; EDF ~ #subjects with real between-person variance
R-sq.(adj) ,  Deviance explained
```

- Large `edf` for `s(Subject)` is normal, so don't be alarmed.
- `Deviance explained` includes the random-effect part, so it will look high even if the fixed effects explain little. Compare against a model with only the subject offset to see what Age and BOLD actually add.

---

## 8. Suggested next steps

1. Decide on one dataset (632 or 542) and one primary measure and atlas.
2. Re-run the existing models and save `gam.check` and `concurvity` output.
3. Add motion and other nuisance covariates.
4. Switch to the ordered-factor difference-smooth formulation.
5. Re-do the derivative and difference-smooth analysis with simultaneous intervals.
6. Compare conclusions with the original ones and report anything that changes.
