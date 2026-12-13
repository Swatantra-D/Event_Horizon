# GAMM slides digest

Slides are your statement of intent, not proof. Text/notes were extracted with a standard-library script (copies in `_audit/converted/vDFC_GAMM_Analysis_2.md` and `_audit/converted/vDFC_HCP_GAMM_Analysis.md`). Images are not OCRed. I opened the 9 figures of deck 1 and 7 sample figures of deck 2 by eye (slides 2, 5, 9, 12, 17, 27, 57 of deck 2). **Every figure in deck 2 not listed here was not inspected.** Where I quote a number from a figure, it is what I read off the image.

**Naming alert.** The deck called "HCP GAMM Analysis" is NOT about Human Connectome Project data. "HCP_360" is the Glasser/HCP-MMP parcellation (`Work/parcellation_rest_multi.py:50` loads `MNI_Glasser_HCP_v1.0.nii.gz`), and slide 15 says the participants are still "542 CamCAN participants". Suggest renaming it before anyone external sees it.

Both decks live in `Work/Gamm_model_codes_and_presentations/`. They were made by or with a collaborator: the R scripts `setwd` into `/media/cbdl-pratika/CBDL/Pratika/Postdoc_Project/vDFC analysis/...` (a lab-server path), and the subfolder is `Analysis_by_Pratika/`. UNCERTAIN: who produced which analysis and what authorship is planned. See `04_questions.md`.

---

## Deck 1: `vDFC GAMM Analysis (2).pptx` (19 slides, saved 2026-10-21)

**Research question (implicit, a chain of 4 + 2 questions).** Is the vDFC–age decline independent of whole-brain BOLD amplitude, does it differ between rest/movie/SMT, and does global structural connectivity (SC) explain extra variance?

**Data (slide 2).** 632 Cam-CAN participants (18–88), vDFC "Short" window for 3 tasks, Age, BOLD amplitude (3 tasks), SC matrices (rest only).

**Model definition.** A GAMM (mgcv) with a random intercept for Subject. Null/full pairs are compared by AIC and an ANOVA test. Base form: `vDFC ~ s(Age) + s(BOLD|Condition) + Condition + Gender + s(Subject, bs="re")`.

| Slide | Question | Null → Full | Reported result | Figure (what I saw) |
|---|---|---|---|---|
| 3-4 | Is the BOLD–vDFC relation task dependent? | `s(BOLD)` → `s(BOLD\|Condition)` | AIC −9987.99 → −10003.77 (ΔAIC −15.78); ANOVA p = 0.0044 | s4: BOLD amplitude on x (about 1.5–5). Rest rises with BOLD (p<0.001); Movie p=0.187; SMT p=0.126. Movie sits far higher (~0.35) than Rest/SMT (~0.29) |
| 5-6 | Does Age add to vDFC beyond BOLD? | + `s(Age)` | −10003.77 → −10027.80 (Δ −24.03); p = 0.0014 | s6: vDFC falls from ~0.31 (age 18) to ~0.265 (age 88); EDF 2.76; p<0.001 |
| 7-8 | Does the Age effect differ by task? | `s(Age)` → `s(Age\|Condition)` | −10027.80 → −10059.40 (Δ −31.60); p = 9.56e-06 | s8: Movie linear (EDF 1.00), Rest nonlinear (EDF 2.58, steeper after ~50), SMT linear (EDF 1.00); each FDR p<0.001 |
| 9-10 | When do task trajectories diverge? | difference smooths | no table | s10: Movie−Rest differ at 25.8–55.5 y and 65.4–88 y; Rest−SMT at 28.6–55.5 y and 66.1–88 y; Movie−SMT never |
| 11-12 | Baseline difference between tasks? | estimated marginal means | no table | s12: Movie ≈0.36 > Rest ≈0.293 > SMT ≈0.289; FDR p<0.001, <0.001 and 0.002 (Rest vs SMT) |
| 13-14 | Is vDFC declining throughout adulthood? | first derivative | no table | s14: max decline rate Movie −0.00060 (flat), Rest −0.00103 (peaks ~age 62), SMT −0.00064 (flat). Rest decline CI<0 from about age 22 on |
| 15-16 | How does global SC change over the lifespan? | `SC ~ s(Age) + Gender` | no table | s16: Mean SC rises (EDF 4.15), Network density falls (EDF 2.54), Node strength rises (EDF 4.15); all p<0.001 |
| 17-18 | Does SC add beyond BOLD and Age? | + `s(SC)` | not in slide text. s18 shows ΔAIC: Mean SC −0.47, Node strength −0.47, Network density −1.29; p(smooth) 0.036 / 0.036 / <0.001; p(ANOVA) 0.081 / 0.081 / 0.128 | s18 title says "Network Density provides the best overall fit" |
| 19 | Raw SC–vDFC relation | none (descriptive) | none | s19: nonlinear smooths by task; no inference |

Things I notice in deck 1 (flagged, not resolved):
- The SC "independent effect" is small. ΔAIC ≤ 1.3 and ANOVA p > 0.05 for all three metrics. Only the smooth-term p-values are significant. Mean SC and Node strength give identical ΔAIC/p/EDF, so they look like the same quantity up to scaling.
- The nested AICs chain correctly (slide 3 full = slide 5 null; slide 5 full = slide 7 null).
- Slide 17's question text says "beyond BOLD amplitude" but the formula also includes `s(Age)`. The plotted comparison uses `s(Age, by=Condition)` (`Analysis_by_Pratika/GAMM_vdfc_SC_age_model_comparisions.R:63`), not `s(Age)`. UNCERTAIN: which is the null on slide 17.

## Deck 2: `vDFC_HCP GAMM Analysis.pptx` (84 slides, 17 MB, saved 2026-10-21)

**Research question.** Repeat of the deck-1 chain for three parcellations (Glasser "HCP_360", "Schaefer's-400", "DK_70"), three vDFC summaries (mean / median / sd) and three window lengths (Short / Medium / Long).

**Data.** 542 Cam-CAN participants (slide 15), after "Outliers removed, BOLD threshold < 10^-10" (slide 8). Slides 2-7 show the pre-removal histograms, 9-14 the post-removal ones. Slide 2 shows a spike of ~20 subjects at exactly vDFC = 0, and slide 5 a spike at BOLD = 0.

**Structure of the deck.**

| Slides | Content |
|---|---|
| 2-14 | Distributions of vDFC mean/median/sd and BOLD amplitude before and after outlier removal, per parcellation |
| 16-24 | BOLD × task dependence (null `s(BOLD)` vs full `s(BOLD\|Condition)`), short window, per parcellation |
| 26-54 | "Does Age add beyond BOLD" per parcellation × short/medium/long window |
| 56-82 | "Does the Age effect differ by task" per parcellation × short/medium/long window |
| 84 | Reference list supporting use of `compareML` over `anova.gam` (also in slide notes) |

**Headline numbers (as written on the slides).**

- BOLD × task, short window: highly significant for vDFC mean/median in all three parcellations (e.g. HCP_360 mean: AIC −12426.21 → −12579.20, ANOVA and compareML p < 2e-16, slide 16). For vDFC sd it is mixed: HCP_360 ANOVA p = 0.903 (slide 16), Schaefer compareML p = 7.1e-05 (slide 19), DK compareML p = 0.101 (slide 22).
- Age beyond BOLD, short window (HCP_360 mean, slide 26): AIC −12579.20 → −12582.17; ANOVA p = 0.421 but compareML p = 0.022. The two tests disagree on many slides, and the deck argues for compareML (notes on slide 26 and slide 84). Slide 36 (HCP medium mean) reads "compareML p = 0.002*, Null favoured" (AIC null −17528.65 vs full −17527.05).
- Age × task, HCP_360 short (slide 56): mean ΔAIC −32.9, p = 9.4e-06 (ANOVA); Schaefer-400 short (slide 59): not significant by compareML (p = 0.085); DK_70 short (slide 62): p ~1e-6.
- Figures I inspected (slides 27, 57): HCP_360 short, age effect given BOLD is an inverted-U with a very small range (vdfc_mean ≈ 0.2095–0.2118, p = 0.0039). Age × task: only Movie shows a clear age effect (mean: movie p<2e-16; rest p=0.753; SMT p=0.095).

**Internal consistency flags (deck 2).**
1. Slide 56: vDFC_median null AIC is written "12229.35" (missing minus sign; slide 26 full is −12229.35).
2. Slides 16, 19, 22: the vDFC_sd AICs are identical across three parcellations (−16988.30 / −17015.46). Slide 29 then gives a different Schaefer sd null (−14653.97), and slide 32 a different DK sd null (−16705.08). Slides 19 and 22 sd rows look copy-pasted from slide 16.
3. Slide 39 (Schaefer medium, "Age beyond BOLD") has AIC values identical to slide 29 (Schaefer short) for all three measures (−10259.20/−10291.91, −10040.05/−10073.18, −14653.97/−14683.11), but different p-values. Slide 69 (Schaefer medium age×task) has a null AIC of −15374.97, which does not chain from slide 39's full model. Slide 39's AICs are probably stale.
4. Other chains do match (e.g. slide 36 full = slide 66 null; slide 46 full = slide 76 null; slide 52 full = slide 80 null; slide 42 full = slide 72 null).
5. Slides 79 and 80 (Schaefer long, DK long age×task) are two text slides in a row with no plot slides between them and 81/82; I could not tell which parcellation 81-82 belong to. UNCERTAIN.
6. Several comparisons have tiny ΔAIC (e.g. 1.8–3) with very different p-values from the two tests, so the "significant" label depends on the test chosen.

## Cross-deck mismatches

| Item | Deck 1 | Deck 2 | Thesis |
|---|---|---|---|
| N | 632 | 542 | 645 |
| Mean vDFC, short window | ≈0.29 rest, 0.36 movie, 0.29 SMT (slide 12) | ≈0.21 rest, ≈0.27 movie, ≈0.21 SMT (slide 9 histograms) | not tabulated in what I read |
| BOLD amplitude scale | about 2–5 (slide 4 x-axis) | ~0.04–0.14 (slide 12) | not used |
| vDFC data source | the 645-subject `vdfc_central_tendency_wide_format.csv` (rest/short mean 0.292, matching slide 12), derived from `…all_data_120830032026.csv`, i.e. the 30-03-2026 run (verified by value) | scale matches `…scf400_dswau_2026-09-18…csv` (rest/short mean 0.210); DK and Glasser files not in repo | main run is dated March 2026 by the filenames in `Work/V_dFC_central_tendency_output.m` |
| Age effect on rest (short) | EDF 2.58, p<0.001 after BOLD | HCP_360: p = 0.753 after BOLD | strongest effect of the three tasks (r = −0.479) without BOLD control |
| Age shape | monotone decline | HCP_360 inverted-U, tiny range | monotone decline |

Deck 1 and deck 2 therefore disagree on whether age adds to vDFC after BOLD control. This may be due to parcellation, N, outlier removal or BOLD-amplitude definition. UNCERTAIN, and probably the most consequential open question for the GAMM direction.

## Script and file names the slides mention

None directly. The decks name no script, CSV or output file; only the figure titles and the histogram source label "Source: merged_vdfc_SC.csv". The mapping to scripts was inferred and is in `gamm_script_map.md`.
