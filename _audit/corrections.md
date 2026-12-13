# Corrections and decisions (from your answers in `04_questions.md`)

These override my inferences in the other `_audit` files. Q-numbers refer to `04_questions.md`. Where your answer conflicts with something I verified in a file, I recorded your answer **and** the conflict, so you can decide; I did not silently drop either.

## 1. Decisions that change the plan

| # | Decision (your words, condensed) | Effect |
|---|---|---|
| D1 (Q1, Q40) | The AAL-115 "suman" data are real and were used for the **thesis**. **The paper uses the reprocessed data**, whose code is `C:\Codes\camcan-vdfc-aging` (also the chosen public code repo; README: "codes for camcan vdfc slowing down paper") | Thesis-lineage figures and numbers (March 2026 CSV, KS tables, LME) are **not** inputs to the paper. `Event_horizon_public` is superseded |
| D2 (Q4) | **The GAMM work is the main paper for now**, without the structural-connectivity component. SC would be a **separate** paper. Lead authors: Swatantra Dhara **and** Pratika. You have full access to Pratika's material | Replaces my Paper 1/Paper 3 split in `05_papers_proposal.md` (see its new §0). SC analyses (deck 1 slides 15–19) are out of the main paper |
| D3 (Q5) | **Deck 2 (542 subjects) is the trusted, final analysis.** Deck 1 (632, SC availability) has outliers. **Schaefer-400 results come from faulty code and must not be used** | Draft uses Glasser (HCP_360) and Desikan–Killiany (DK_70) only; all Schaefer slides are excluded (deck 2 slides 3, 6, 10, 13, 19–21, 29–31, 39–41, 49–51, 59–61, 69–71, 79) |
| D4 (Q3) | The event-boundary line (B) is a **separate paper**; results inconclusive and analysis incomplete | B stays out of this draft |
| D5 (Q44) | Journal-of-Neuroscience-style template for now | The draft reuses the preamble of `vdFC_vs_age_paper/…/vdfc_x_age_manuscript.tex` |
| D6 (Q6, Q10, Q24) | Authors: skip. Subject-count details: **keep placeholders**. BOLD-amplitude definition: **placeholder** (Pratika wrote it; you will check with her) | Placeholders in the draft: `[[ … ]]` |
| D7 (Q38) | Collaborators and cluster accounts (Gargi, Nisha, p24ai0201, p25ai0202, Jeet): **acknowledgements only, no names in the paper** | Acknowledgement placeholder, no names |
| D8 (Q7, Q8) | Missing inputs from Pratika's work: you do not have them. Anything else: mostly in `C:\Datasets\Main`. For specific files I cannot find: **mention them and create a partial draft** | See `drafts/gamm_main_paper/draft_notes.md` §4 (missing items) |

## 2. Answers that settle my open questions

| Q | Your answer | How I recorded it |
|---|---|---|
| Q9 | Groups are 220 / 212 / 213 (45–65) | Thesis text (215 each, 45–66) is wrong; M5 resolved |
| Q11 | You preprocessed 543 first; the whole pipeline was later rerun for three tasks and more subjects with `camcan-vdfc-aging` | 543 → 645+ explained (`root_files.md`, `00_index.md` §3) |
| Q12 | All **new** data: ART [3, 0.5]; band-pass "0.008–0.009" for all tasks; code is `camcan-vdfc-aging` | In the repo the `Denoising.filter` line is commented out with `regbp = 1`, i.e. CONN's default band-pass. I read "0.008–0.009" as a typo for **0.008–0.09 Hz** and wrote it as a placeholder to confirm. The repo has CONN batches for **movie and rest only**; the SMT batch is not in it (listed as missing) |
| Q13 | ROI 109 was dropped because of NA values | Applies to the thesis AAL series |
| Q19 | All single-window figures used the **median** | **Conflict:** the script `Work/plot_vdfc_correlation_mean_and_three_groups.m` and the captions of thesis Figs 4.5–4.6 say per-subject *mean*. Thesis-only issue; not used in the paper |
| Q20 | Bin overlap at W = 8 may not be intended, results robust to it | Noted; `camcan-vdfc-aging/vdfc_excel_out.m` still uses 3:8 / 8:30 / 31:107 (movie 3:6 / 7:24 / 25:85) |
| Q22 | GAMM decks do not back the thesis's "two-stage" claim; the thesis results were used only to choose non-linear models | M15 stands for the thesis only; deck 1 is not evidence for §5.7 |
| Q27 | Use **both** ANOVA and compareML; **ANOVA is primary**. The AIC chains are correct, not copy-paste errors | Draft reports both with ANOVA first. **Conflict kept visible:** slides 16 and 22 (HCP vs DK) show identical vDFC_sd AICs (−16988.30 / −17015.46); slide 56's median null AIC lacks a minus sign (I read it as −12229.35, matching slide 26's full model). Pratika should confirm against the R output (`draft_notes.md` §5) |
| Q29 | LME was abandoned; "state = window" was intended | M18 closed |
| Q35 | `Event_Horizon` GitHub repo is **private** | Hygiene flag downgraded; participant tables are still tracked, so consider before making it public |
| Q36, Q37 | Leida/insideout and codeforproject2 are not used / a different project | Excluded from the paper; left as is |
| Q39 | dFC-walk "[8]": both citations refer to the same toolbox | Cite both (Battaglia 2020; Arbabyazd et al.: citation details not in the thesis, placeholder) |
| Q41 | Interpretive text in `plot_tasks_groups_.ipynb`, `vdfc_fig4_aging_analysis.ipynb`, `…_a1_suman.ipynb` may be treated as unreliable | Done |
| Q42, Q43 | Do not discard the generic `.md` docs; the 543 history-only PNGs are not needed | Left as is |
| Q45 | The thesis PDF is final; the source .docx has no aims paragraph or statistics subsection | Thesis lacks them (not an export artefact) |

## 3. Skipped by you (status unchanged, still open for later)

Q2, Q6 (authors), Q14, Q15, Q21, Q23 were skipped. Q16, Q17, Q18 and Q30–Q34 have no answer; since the thesis is not an input to the main paper and strand B is a later paper, they do not block the draft.

## 4. Things your answers or the new locations let me verify

| Item | Result | Source |
|---|---|---|
| Subnetwork p-values (thesis §5.5, audit item M2) | **Now verified.** SMN/SMT Young–Middle 3.63e-6; Limbic/rest Young–Middle 2.02e-6; VN/movie Young–Middle 0.404; Cerebellum/rest 0.0501 and /SMT 0.474 (thesis 0.473); VN/movie Middle–Old 3.05e-8; Cerebellum/rest Middle–Old 7.6e-8 | `C:\Datasets\Main\results\subnet_results\grouped_distributions\fdr_stats_median_Short_06042026_1450.csv`. Files exist for **Short and Medium windows only** (no Long), 3 tasks × 7 networks, columns `P_Young_vs_Middle`, `P_Middle_vs_Old`, `P_Young_vs_Old`. A thesis-lineage result: not used in the paper |
| LME outputs (abandoned) | exist | `C:\Datasets\Main\results\Final_results_for_paper\lme_*.csv/.png` |
| New pipeline settings | ART [3, 0.5]; FWHM 6 mm; 4 scans removed; slice order descending; despiking on, detrending on, `regbp = 1`; confounds WM, CSF, realignment, scrubbing; no task-effect regressor; ROI series from `dswausub-CC*` images via `NiftiLabelsMasker` (no standardisation or detrending), images < 50 MB excluded; windows W = 3…107 TR, lag 1; bins as above | `C:\Codes\camcan-vdfc-aging\conn_{rest,movie_final}_batch.m`, `parcellation_*.py`, `vdfc_extraction.m`, `vdfc_excel_out.m` |
| Things in the new repo I would double-check | (a) `vdfc_excel_out.m` reads the **SMT subject-ID list from a Desikan file** (`subID_smt_dsk_…csv`) while loading the **Glasser** SMT vdFC (`vDFC_results_SH_…`): subject order could be misaligned. (b) `vdfc_extraction.m` sets NaN time-series values to 0 and NaN speeds to 0: a subject whose ROI series is all-NaN would get vDFC = 0, which may explain the ~15–22 zero-valued subjects in deck 2 (inference). (c) The README mentions no BOLD-amplitude code; none exists in the repo | same files |

## 5. Conflicts with your answers that I want you to see

1. **Q5, "the pipeline, parcellation and window are the same for both decks."** The data say otherwise: deck 1's task means (0.292 / 0.362 / 0.289) match the 645-subject CSV from the thesis-era (AAL-115, 30 Mar 2026) run, while deck 2's values (≈0.21 for rest and SMT, ≈0.27 for movie) belong to the reprocessed data. They cannot be the same measurement. If you meant "the same GAMM analysis pipeline", that is consistent. This does not affect the draft, which uses deck 2 only.
2. **Q27, identical sd AICs on slides 16 and 22** are surprising for two different parcellations; you say they are correct, so I report them as written and flag them for Pratika's check.
3. **Q19, median vs mean:** see §2.

## 6. New open questions raised by your answers

| # | Question | Why |
|---|---|---|
| N1 | Does the **thesis-lineage vdFC story** (AAL-115 series: strongest age effect at rest, coherent/incoherent surrogates, subnetwork hierarchy) become its own paper, or does it stay in the thesis only? Your answers make the GAMM work the main paper and the reprocessed data the paper's data, but do not say what happens to this story | `05_papers_proposal.md` §0 |
yes, the surrogates, subnetworks with vdfc becomes its own paper. and the gamm work is different paper, where you can write about the linear effects. The gamm paper should have these two questions: 1. How does BOLD effects vdFC, 2. more importantly how does age affect vdfc, after controlling for BOLD effects. if at this stage analysis doesnt support this then we need to further do this.
| N2 | In the reprocessed data (Glasser, short windows) the age effect is clear for movie but not for rest (mean: p = 0.753; median: p = 0.419), the opposite of the thesis lineage. Is "the age effect depends on task" the intended message, or should the rest result be investigated first (you chose to skip Q2)? | decides the abstract's last sentences and the Discussion |
ans: if age affect is also prominant in gamm analysis then it is intended.
| N3 | Should the main paper contain a **subnetwork** section? Subnetwork results exist only for the thesis lineage (Short and Medium windows) and would have to be recomputed on the reprocessed data | `draft_notes.md` §6 |
ans: the gamm paper should not contain subnetwork. The subnetwork results will go to a different paper where we will also look into meta connectivity and other things. The main paper should focus on the gamm analysis and the age effect on vdfc.
| N4 | Which timescales and parcellations should be featured in the main text versus supplement? The draft shows all three windows × two parcellations in tables and Glasser short-window figures only | table and figure plan |
ans: medium timescale and Glasser parcellation should be in the main text. The other parcellation and timescales can be in the supplement.
| N5 | Co-lead author's full name and affiliation, author order, target journal confirmation (JNeurosci template used) | title page placeholders |
ans: skip for now, I will do it myself. 
---

## 7. Your answers to N1–N5 (recorded verbatim in the section above) and what I did with them

| # | Decision | Effect |
|---|---|---|
| D9 (N1) | The **surrogates + subnetworks vDFC story becomes its own paper**. The GAMM work is a **different** paper. The GAMM paper has two questions: **(1) how does BOLD affect vDFC; (2), more importantly, how does age affect vDFC after controlling for BOLD**. You can write about the **linear effects** there. "If at this stage the analysis doesn't support this, then we need to further do this" | Draft re-aimed at Q1/Q2 (`drafts/gamm_main_paper/`, revision 2). I read "linear effects" as the parametric (linear) age effects, which also removes the power problem of a 10-df smooth. I checked whether the current analysis supports Q2 and ran further analysis where the data allowed (see §8) |
| D10 (N2) | "If the age effect is also prominent in the GAMM analysis, then 'the age effect depends on task' is intended" | Supported at Glasser/medium: the age smooth differs between tasks (ANOVA p = 5.9e-8 mean, 4.4e-6 median) and the effect is strong for movie (p < 2e-16) but not for rest or SMT (see §8). The draft states this with the caveats below |
| D11 (N3) | **No subnetwork section** in the GAMM paper. Subnetwork results go to a different paper that will also look at **meta-connectivity** and other analyses | Strand E (vidFC / meta-connectivity) now has a home: the second paper |
| D12 (N4) | **Medium timescale and Glasser parcellation in the main text**; Desikan–Killiany and the other timescales in the supplement | Draft restructured: main tables/figures = Glasser medium (slides 36, 37, 38, 66, 67, 68); supplement = everything else |
| D13 (N5) | Authors, affiliations, order: you will do it yourself | placeholders stay |

Open from this: the second paper (surrogates + subnetworks + meta-connectivity) is described only as "its own paper". Your Q1 answer says paper data = reprocessed data; the surrogate and subnetwork results exist only for the AAL-115 thesis lineage. **Which data should that paper use?** (see `04_questions.md` N1 follow-up in `draft_notes.md` §7).

## 8. Does the current analysis support Q2 (age after controlling for BOLD)? What I found

All numbers are Glasser, medium timescale (the main-text cell) unless stated.

| Test | Mean vDFC | Median vDFC | SD of vDFC | Source |
|---|---|---|---|---|
| Common age smooth beyond BOLD: model-comparison **ANOVA** (primary per you) | p = 0.063 | p = 0.172 | p = 0.359 | deck 2 slide 36 |
| same: compareML | p = 0.002 (null favoured by AIC, ΔAIC +1.6) | p = 3.1e-4 | p = 2.9e-7 | slide 36 |
| same: **smooth-term test** of the REML model (edf) | 7.6e-4 (1.97) | 1.4e-4 (1.86) | 7.2e-7 (2.04) | figure on slide 37 |
| Age effect differs by task: ANOVA | p = 5.9e-8 | p = 4.4e-6 | p = 0.10 | slide 66 |
| Task-specific smooth: rest / movie / SMT | 0.077 / <2e-16 / 0.963 | 0.090 / <2e-16 / 0.399 | 0.011 / 5.4e-7 / 0.0011 | figure on slide 67 |
| Unadjusted linear age correlation, rest / movie / SMT (**my check**, no BOLD, ~650 participants, reprocessed Glasser table) | −0.20 / −0.26 / −0.16 (all p ≤ 3.1e-5) | −0.17 / −0.22 / −0.18 (all p ≤ 1.0e-5) | −0.09 / −0.12 / −0.03 | `drafts/gamm_main_paper/analysis/results_linear_r_glasser_reprocessed.csv` |
| Unadjusted **common linear age term**, likelihood-ratio test (**my check**, mixed model, no BOLD) | χ²(1) = 47.3, p = 6e-12 | χ²(1) = 41.3, p = 1e-10 | χ²(1) = 8.9, p = 0.0028 | `…/analysis/results_lmm_lrt_noBOLD_glasser_reprocessed.csv` |
| Unadjusted **age × task** (linear), LRT, 2 df | p = 4.5e-5 | p = 0.018 | p = 0.032 | same file |
| Unadjusted slope per decade, rest / movie / SMT | −6.9e-4 / −1.08e-3 / −4.5e-4 (p = 2e-7 / 1.5e-15 / 7e-4) | −4.1e-4 / −5.4e-4 / −3.1e-4 | −2.4e-4 / −3.8e-4 / −7e-5 | `…/results_task_slopes_noBOLD_glasser_reprocessed.csv` |

Reading:
1. **By your primary test (model-comparison ANOVA) a common age effect beyond BOLD is not supported at Glasser/medium**; by the smooth-term test and compareML it is. The tests disagree for the same effect. The `mgcv` documentation (quoted in the deck notes) cautions about `anova.gam` for models differing in terms with penalised components, which is the situation here. This needs a decision on which test supports which statement.
2. **The "age effect differs by task" result is supported** (ANOVA, compareML and the task-specific smooths agree), and it is driven by movie viewing.
3. **Unadjusted, age effects are present in all three tasks (common linear age term p ≈ 1e-11 at the medium timescale); adjusted for BOLD amplitude, the model-comparison ANOVA for a common age effect is not significant and the task-specific smooths remain clear only for movie.** That pattern suggests BOLD amplitude accounts for most of the age effect at rest and in SMT, which would be the main message for Q2. It is an inference from two different analyses (different participants, different functional form). The matched comparison needs the amplitude column, which is not on this machine.
4. The BOLD → vDFC question (Q1) is available only for the **short** timescale in the existing outputs; the medium-timescale version has to be run.

**Further analysis prepared** (`drafts/gamm_main_paper/analysis/`): `gamm_age_beyond_bold_template.R` fits, on your co-lead author's table, the adjusted and unadjusted models side by side (linear and smooth age, common and per task), per-task linear slopes before/after BOLD adjustment, smooth-term tests, and age–BOLD–vDFC correlations. It runs end to end (smoke-tested on a dummy table with random amplitude; the numbers of that test are meaningless).


---

## 9. Verified later: thesis-lineage correlations reproduce from files on disk

Recomputed (Pearson r of age vs per-subject **median** vDFC, 645 participants) from the three CSVs in `C:\Datasets\Main\vdfc_variables\vdfc_results\vdFC_clear_run\`: `vdfc_central_tendency_all_data_120830032026.csv` (empirical), `…_PR_coherent142304042026.csv`, `…_PR_incoherent124105042026.csv`.

- **All 27 values** (empirical, coherent, incoherent × 3 tasks × 3 windows) equal the thesis values to ±0.001, using the **direct** task labels. The suspected rest/SMT swap (`V_dFC_central_tendency_output.m` lines 117–119) therefore did **not** affect these files (it is in a commented loader). Audit item M9 (swap) is closed; the other M9 points stand.
- **The coherent "consistently attenuated" claim is still false** (SMT short −0.484 vs −0.431; movie short −0.383 vs −0.373; SMT long −0.181 vs −0.173).
- **Surrogate variability:** the second incoherent run `…_PR_incoherent142604042026.csv` reproduces the 124105 run for 7 of 9 cells but differs for rest: short −0.073 (vs −0.251) and long +0.234 (vs +0.141). A single unseeded phase-randomisation draw per participant is therefore not stable for rest; the second paper should use many surrogate realisations and report their distribution.
