# Thesis digest

Source: `Work/Gamm_model_codes_and_presentations/Analysis_by_Pratika/thesis_final_Swatantra.pdf`
(49 pp; PDF title "MSR_Thesis_SWAT_final.docx"; PDF created 2026-10-21 via "Microsoft Print to PDF"; cover says April 2026).
Text copy for reading: `_audit/converted/thesis_final_Swatantra.md` (made with `pdftotext -layout`; 18 unmappable glyphs replaced by U+FFFD; the original PDF was not touched).

**Provenance assumption.** Your brief had the placeholder `[path]` for the thesis. This PDF is the only thesis-named file in the repo, it carries your name, and it matches `R23AB0003`. I assumed it is the thesis. It sits inside a folder named `Analysis_by_Pratika`, so it was probably a copy shared with a collaborator for context. UNCERTAIN: confirm that this is the final thesis and not an intermediate version.

**What I read** (line numbers refer to the converted copy):
- Title, abstract, declaration, certificate (1-65)
- Contents + List of Figures + List of Tables (114-460)
- Tail of §1.5 (593-622)
- Chapter 5 Discussion in full (1262-1536, including the supplementary captions)
- Targeted greps over the whole file (aims/hypothesis words, dataset/code names, collaborator names)

**What I opened outside the allowed set, and why:** Chapter 3 Methods §3.1-3.4 (768-893). I needed the window definitions, TRs, atlas, cohort sizes and surrogate procedure to cross-check the code and slides later.

**Not read:** Chapter 1 body, Chapter 2 body, Chapter 4 body text (I used the figure captions and section titles instead), acknowledgements and references (only grep hits).

**Gaps in the PDF itself.** The text contains lone "…" lines at 33, 614, 889 and 1501. These are the abstract tail, the end of §1.5, the end of §3.4 and the end of §5.9. This copy looks abbreviated or elided. In particular, **the Introduction has no explicit statement of aims** in this copy (it ends after §1.5 and a "…"), and the Methods has no §3.5 for statistics even though the figure captions use KS tests, BH-FDR, Pearson and Spearman. UNCERTAIN: whether the elision is in the source `.docx` or only in this export.

## 1. Chapter list (from the Contents page)

| Ch | Title | Sections |
|---|---|---|
| front | Abstract, Declaration, Certificate, Acknowledgements, Contents, Lists of Figures/Tables/Symbols/Abbreviations | |
| 1 | Introduction | 1.1 Brain as a predictive machine · 1.2 Brain states and transitions · 1.3 Functional connectivity · 1.4 dFC and its speed · 1.5 Age-associated cognitive change |
| 2 | Literature Review | 2.1 Static to dynamic FC · 2.2 Event segmentation dynamics and boundary-triggered neural reconfiguration with age · 2.3 Subnetwork-specific dynamics |
| 3 | Methods | 3.1 Data and preprocessing (3.1.1 participants, 3.1.2 acquisition/paradigm, 3.1.3 preprocessing/denoising, 3.1.4 parcellation/time series, 3.1.5 cohort division) · 3.2 vdFC calculation · 3.3 vdFC from phase-randomized surrogates · 3.4 median vdFC from binned vdFC distributions |
| 4 | Results | 4.1 Global vdFC slowing with age (4.1.1 across timescales · 4.1.2 empirical + coherent vs incoherent surrogates · 4.1.3 Young/Middle/Old groups · 4.1.4 single-window result · 4.1.5 old-group significance for empirical/coherent but not incoherent · 4.1.6 significant across all tasks and windows) · 4.2 Subnetwork results (4.2.1 median vdFC, three age groups · 4.2.2 hierarchical sensitivity · 4.2.3 network-based slowing of distributions) |
| 5 | Discussions | 5.1 Chronnectomics convergence · 5.2 Scale-dependent attenuation (short windows) · 5.3 Task-dependent modulation (rest / movie / SMT) · 5.4 Phase-randomized surrogate validation · 5.5 Network-specific hierarchical sensitivity (DMN+FPN; SMN+Limbic+Subcortical; VN+Cerebellum) · 5.6 Temporal dedifferentiation and blurring of event structure · 5.7 vdFC as a lifespan biomarker · 5.8 Limitations · 5.9 Future directions |
| back | Supplementary (S1-S3 figures, ST1 ROI table), References | |

Result figures: 4.1 age × vdFC median scatter (3 states × 3 windows) · 4.2 Spearman rho bars (incoherent / coherent / empirical) · 4.3 KS group comparisons (empirical) · 4.4 KS group comparisons (incoherent surrogate) · 4.5 single-window rest · 4.6 single-window movie · 4.7 single-window SMT · 4.8 PDFs empirical vs coherent vs incoherent · 4.9 short-window distributions · 4.10 / 4.11 subnetwork violins (median vdFC / vdFC). Supplementary S1-S3 are medium- and long-window distributions.

## 2. Research questions and claimed contributions

No explicit RQ or aims paragraph exists in this copy (see gap above). Questions implied by the title, abstract and discussion:

- **RQ-T1.** Does the speed of whole-brain FC reconfiguration (vdFC) decline with age in a lifespan cohort, and is it consistent across rest, naturalistic movie and a sensorimotor task? (Abstract; §5.1)
- **RQ-T2.** How does the effect depend on window length (short ~6-15 s, medium ~15-60 s, long ~60-210 s)? (§5.2)
- **RQ-T3.** Is the effect genuine dynamics rather than static-FC or autocorrelation artefact? (coherent vs incoherent phase-randomized surrogates; §3.3, §5.4)
- **RQ-T4.** Is the slowing network-specific, with higher-order networks (DMN, FPN) more affected than sensory ones (VN, Cerebellum)? (§5.5)

Claimed contributions, in the thesis's own words (§5.1-5.7, Abstract):
1. "Fundamental finding": vdFC decreases with age across all conditions and temporal scales, including movie watching (§5.1).
2. Age-vdFC correlation attenuates with window length: |r| ≈ 0.43 / 0.29 / 0.19 for short / medium / long, "approximately 52%" attenuation (§5.2).
3. Rest is the most sensitive condition: r = −0.479 at short windows. Movie is attenuated: r = −0.373. SMT is intermediate: r = −0.431 (§5.3). Movie shows the most sustained Young-Old differences across window sizes.
4. Coherent surrogates reproduce the age effect, slightly attenuated. Incoherent surrogates give moderate negative correlations at short windows that reverse to positive at medium and long windows (§5.4).
5. DMN and FPN show the earliest, strongest slowing. SMN, Limbic and Subcortical are intermediate. VN and Cerebellum are resilient, with a "middle-age-specific compensation" in VN during movie and a cerebellar "threshold effect" (§5.5).
6. Interpretation as temporal dedifferentiation and blurring of event boundaries (§5.6).
7. A "two-stage lifespan pattern" (middle-aged adults keep vdFC better during driven tasks but lose it at rest) and vdFC as a preclinical biomarker (§5.7).

## 3. Narratives the discussion implies

- **N-A (main, fully developed): vdFC slowing with age across rest / movie / SMT and window scales, with surrogate validation.**
- **N-B (subnetwork specificity, developed): hierarchical, network-specific slowing.** It could be folded into N-A or stand alone.
- **N-C (framed but NOT done): event-segmentation / event-boundary link.** Literature review §2.2 and Discussion §5.6 build on it. §5.9 says "How dynamically event segmentation changes with ageing can also be tested with event boundary annotations". So the thesis explicitly treats event-boundary analysis as future work. The repo is named "Event_Horizon: Codes for Event Boundary Activity of BOLD signals" (`README.md`), so this is probably the repo's original direction.
- **N-D (future, not done): link vdFC to behaviour** (MoCA, fluid intelligence, working memory, episodic memory; §5.9).
- **Not in the thesis at all:** GAMM models, BOLD amplitude, structural connectivity, HCP data, LEiDA, HMM. See the other digests.

## 4. Datasets, tools, code and file names the thesis mentions

- **Dataset:** Cam-CAN Stage 2 (Shafto et al., 2014); ~700 screened, n = 645 analysed, ages 18-88. Tasks: rest (8 min 40 s, TR 1.97 s, eyes closed), movie (8 min, Hitchcock "Bang! You're Dead", multi-echo, TR 2.47 s), SMT (button press to checkerboard/tone, TR 1.97 s). Cohorts: Young 18-44 (n=215), Middle 45-66 (n=215), Old 66-88 (n=215).
- **Preprocessing:** CONN toolbox (SPM12 engine) via a MATLAB batch script; ART outlier detection (3 SD global signal, 0.5 mm); denoising with WM, CSF, 6 motion parameters, scrubbing, task boxcar; high-pass 0.008 Hz.
- **Atlas:** AAL, 116 regions with one cerebellar NaN ROI removed, giving 115 (§3.1.4). Figures call it "AAL2" (Fig 3.2, 3.4).
- **vdFC:** sliding-window FC, vdFC = 1 − corr(FC(t1), FC(t2)), lag 1. Extraction "completed with the dFC-walk toolbox [8]". The repo has `dFCwalk-main/`.
- **Windows:** short 3-8 TR (movie 3-6), medium 8-30 TR (movie 7-24), long 31-107 TR (movie 25-85). The captions give seconds: ~6-15 / ~15-60 / ~60-210 s.
- **Surrogates:** coherent (shared random phase across regions) and incoherent (independent per region), by FFT phase randomization.
- **Statistics named in captions:** Pearson r, Spearman rho, two-sample Kolmogorov-Smirnov with Benjamini-Hochberg FDR. No LME/GAMM is mentioned.
- **Networks:** 7 networks (DMN, FPN, SMN, VN, Limbic, Subcortical, Cerebellum), figure "taken from Saha et al., 2026, bioRxiv, doi:10.1101/2026.01.16.699865". The acknowledgements thank Dr. Suman Saha, and Dr. Demian Battaglia for explaining vdFC.
- **No script, notebook or output file names are cited anywhere in the thesis.**

## 5. Internal inconsistencies noticed in the thesis (flagged, not resolved)

1. Atlas: §3.1.4 says AAL 116 → 115; Fig 3.2/3.4 say AAL2 (AAL2 normally has 120 regions). UNCERTAIN which atlas was used.
2. Middle age range: "45-66" in §3.1.5 vs "45-65" in the Fig 4.8/4.9 captions; Old "66-88" in both.
3. Window labels: S1 says "medium window (W~15-60s)", S3 says "medium window (W~15-30s)", and S2 long is "W~60-210s". S3 duplicates S1's title, so one is probably mislabelled.
4. Fig 4.7 caption says "mean vdFC" and also "variance of dynamic functional connectivity"; S1-S3 say vdFC "quantifies the temporal variability of FC at the voxel level" although the analysis is ROI-based (115 ROIs).
5. Fig 4.5 uses TR 1.97 s and Fig 4.6 uses TR 2.47 s ("6 TRs ≈ 14.82 s" for movie). UNCERTAIN: Fig 4.5 says "W = 6TR" while §3.4 gives short windows as 3-8 TR.
6. §5.2 "approximately 52%" attenuation: from the rounded |r| values (0.43 → 0.19) I compute ≈ 56%. This may reflect unrounded values; check against outputs.
7. Fig 4.10 vs 4.11 captions are near-identical, and 4.10 is titled "Median dynamic functional connectivity (vDFC)".
8. §5.7 "two-stage lifespan pattern" and §5.5's specific p-values (SMN Y-M SMT p = 3.63e-6; Limbic Y-M rest p = 2.02e-6; VN Y-M movie p = 0.404; Cerebellum Y-M rest p = 0.0501, SMT p = 0.473) need a source output file. Checked in `03_evidence.md`.
9. §5.6 asserts that vdFC "captures [state-boundary blurring] directly" but no analysis in the thesis measures state durations or boundaries. This is interpretation, not a result.
