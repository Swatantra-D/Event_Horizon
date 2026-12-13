# 05 · How the narratives could be grouped into papers

## 0. Update after your answers (this supersedes §2 and §3 below where they differ)

Your answers in `04_questions.md` (recorded in `corrections.md`) fix the plan:

| Paper | Content | Data | Status |
|---|---|---|---|
| **GAMM paper (now)** | Two questions: (1) how BOLD amplitude relates to vDFC; (2), more importantly, how age relates to vDFC after controlling for BOLD, with linear effects reported. **Without** structural connectivity and subnetworks. Main text: Glasser, medium timescale. Co-lead authors: you and Pratika | **Reprocessed** Cam-CAN data (`C:\Codes\camcan-vdfc-aging`), 542-subject final analysis (deck 2), Glasser and Desikan–Killiany only, **no Schaefer** | **Partial draft written**: `drafts/gamm_main_paper/` (see `draft_notes.md`) |
| Later paper | Structural connectivity added to the GAMM work | same plus SC from Pratika | not started |
| Later paper | Event-boundary / posterior-medial network (strand B) | 543-subject event cohort | not started; results inconclusive, analysis incomplete (your answer) |
| **Second paper** (your answer N1/N3) | vDFC with **phase-randomised surrogates and subnetworks**, plus **meta-connectivity** and other analyses (strand A + E) | thesis-lineage results exist only for the AAL-115 "suman" data; **which data the paper will use is open** (`corrections.md` §7) | own paper; not started; not part of the GAMM paper |

**Drafts now exist for all four papers** (`drafts/README.md`): GAMM paper (most complete), surrogates/networks/meta-connectivity, structural connectivity (skeleton), event boundaries (partial).

What this changes in the analysis below: the main risk I named for Paper 1 (replication across preprocessing, M1) is now partly absorbed by your choice of the reprocessed pipeline as primary. It shows up in the draft as a result, not a risk: in the reprocessed data a clear age effect is present for movie but not for rest (Glasser, short windows), and age adds little beyond BOLD amplitude by ANOVA. The risks that remain are listed in `drafts/gamm_main_paper/draft_notes.md` §5.

---

Phase 1 proposal only. It rests on `01_narratives.md` and `03_evidence.md`, and it will change with your answers in `04_questions.md`. No paper has been drafted.

## 1. Facts that constrain the grouping

1. **The thesis headline is reproducible from an in-repo file** (R1: all nine r values, from `Analysis_by_Pratika/vdfc_central_tendency_wide_format.csv`). It is reproducible *for one data vintage and one preprocessing*; Jul 2025, Jul 2026 (dswau) and Aug 2026 (Glasser) results do not agree (M1). Until Q1/Q2 are answered, "age slows vdFC" is a claim about one pipeline.
2. **On that vintage, BOLD amplitude is not a confound** (R6: partial r unchanged). This supports GAMM deck 1's "independent of BOLD" and makes the amplitude control a short robustness section, not a paper. Whole-brain amplitude is unrelated to age there (r = +0.02…+0.15), so an "age-related amplitude dampening" paper has no support at that level.
3. **The GAMM material is two inconsistent tracks** (deck 1: 632 subjects, thesis-vintage data; deck 2: 542 subjects, re-preprocessed data, weak/no age effect after BOLD), with about 60 of deck 2's 84 slides lacking a producing script and an SC effect of ΔAIC ≤ 1.3.
4. **The event-boundary work (B) is real, separate and unfinished**: different cohort (543) and ROIs (17), results only in notebook outputs, uncorrected, no saved figures.
5. **The manuscript folder is a skeleton** (thesis abstract, no results, empty author slot).

## 2. Recommended grouping: two core papers, one conditional

### Paper 1 (core): vdFC slowing with age, with robustness and confound control
**Narratives:** A + D (as the robustness section) + the useful part of C (amplitude control, task-specific lifespan trajectories; SC only as a supplementary exploratory analysis).

| | |
|---|---|
| Core claim | vdFC declines with age across rest, movie and SMT, is window-dependent, is not explained by static FC (coherent vs incoherent surrogates) or by BOLD amplitude, and is task-specific in shape (rest nonlinear, movie/SMT linear: deck 1) |
| Why group these | The thesis already carries A. The GAMM deck-1 results answer the first reviewer question the thesis leaves open (amplitude) and replace the thesis's unsupported word "steady" (M15). D is a precondition: a reviewer will ask the same replication question the repo itself raised |
| What is already there | Whole-brain figures and KS CSVs (A1–A5, A8); surrogate pattern (A6); GAMM deck-1 chain (C1–C3); manuscript skeleton and 2 result figures |
| What must be true first | Q1/Q2 answered with a clear statement of which preprocessing is primary and what the other pipelines show; subnetwork outputs found or regenerated (A9); surrogate runs documented (M9); input CSVs recovered (Q7); thesis mismatches M3–M10 fixed; cohort n settled (M5) |
| **Main risk** | **Replication across preprocessing (M1).** If the re-preprocessed lineage cannot be reconciled, the main result depends on a single, collaborator-supplied and undocumented denoising pipeline. Second risk: the two most distinctive thesis claims (network hierarchy; "two-stage" pattern) currently have no output or only indirect support |

### Paper 2 (core): event-boundary activity and connectivity in the posterior-medial network across age
**Narrative:** B (optionally with an event-locked vdFC analysis if it can be made to work).

| | |
|---|---|
| Core claim (candidate) | Boundary-evoked responses and FC changes in PMN/MTL regions differ with age (MPFC response weakens, visual regions' event betas change with age: B1–B2) |
| Why separate | Different cohort, ROI set, metric, original research question (`Log_notebooks/Work_next_03122024.txt`); the thesis explicitly defers it (§5.9), and it needs different literature (Event Segmentation Theory, PMN) than Paper 1 |
| What is already there | GLM, event-evoked and FC analyses (B1–B4); parcellation scripts; event annotation `Work/EventsBYDCopy.csv`; the lit-review text of thesis §2.2 |
| What must be true first | Decide the cohort (543 vs the 645 of Paper 1; the Suman-series variant is stale); fix ROI definitions (Q30); replace uncorrected tests with corrected ones; drop or redo the invalid entropy and pseudo-replicated dFC blocks; implement or drop HMM and hippocampus-PMN connectivity (B7); save outputs as files |
| **Main risk** | **Weak and exploratory evidence**: 17 hand-picked ROIs, uncorrected p-values, most contrasts null (event minus between-event), no saved outputs, and the one event-locked vdFC attempt (Jul 2025) showed negligible effects. It is an earlier-stage project than Paper 1; it may need re-analysis rather than writing up |

### Paper 3 (conditional): GAMM lifespan model of vDFC, BOLD amplitude and structural connectivity
**Narrative:** the remainder of C (everything not folded into Paper 1).

| | |
|---|---|
| Possible claim | Global SC and BOLD amplitude relate to vDFC differently across tasks and the lifespan |
| Why it is conditional | At present it is a *missing piece of Paper 1* more than a standalone paper (`gamm_script_map.md` §4): it uses Paper 1's vdFC, the amplitude effect is weak (R6), and SC adds ΔAIC ≤ 1.3 (deck 1 slide 18) |
| Promote it only if | Deck 1 and deck 2 are reconciled (Q5, Q24–Q27); the missing scripts and inputs exist (Q7, Q26); a non-trivial SC result survives (e.g. network-level SC rather than three global summaries); authorship with the collaborator is settled (Q4, Q6) |
| **Main risk** | Contradictory decks, unsupported slides (≥ 60), external SC data with unknown processing, marginal SC effects, and heavy overlap with Paper 1 (reviewers would see it as a salami slice) |

## 3. Alternatives

| Option | Papers | When it is better |
|---|---|---|
| **Two papers** | P1 = A + C + D merged, P2 = B | If Q4/Q5 show the GAMM work is a robustness section by design, or if SC stays marginal |
| **Three papers** | P1 = A (+ amplitude control), P2 = B, P3 = D as a methods paper ("age effects on dFC speed depend on denoising and atlas") | If the reprocessing really shows large, systematic preprocessing dependence and you can extend it beyond 20 subjects and a few files. The repo's current evidence for D is fragmentary (D2, D3, D4) |
| **Four papers** | P1 = A, P2 = B, P3 = C, P4 = D | Not recommended on current evidence: C and D are not independent of A, and four papers would multiply the data-provenance work |

## 4. Strands I do not propose, and why

| Strand | Reason |
|---|---|
| E (phase vidFC / MC / angular stability) | No outputs, no consumer scripts, no stated question; the driver uses 30 subjects from another account's data (`codeforproject2/run_temporal_dynamics.m`). Park until a question and result exist |
| State-based (HMM, LEiDA, t-SNE) | Nothing was executed on Cam-CAN (HMM scaffold, t-SNE imports only; the LEiDA clone runs on its own example data) |
| vdFC–behaviour link (thesis §5.9) | No cognitive or clinical variable appears in any file I saw |
| Amplitude-dampening paper | `r(age, amplitude)` is +0.02…+0.15 in the thesis-vintage data (R6), and the amplitude pipeline is unfinished |

## 5. Dependencies that cut across the proposal

- **One shared preprocessing story.** All of P1, P3 and D depend on settling Q1/Q2/Q12 (which denoising, which ART thresholds for movie/SMT). The movie and rest/SMT acquisitions also differ in TR and echoes, so every task comparison carries M20.
- **Shared data provenance.** Inputs for the main figures are outside the repo (`.mat`/CSVs are git-ignored), so reproducibility needs a retained data bundle or documented regeneration before submission of any paper.
- **Authorship map.** A uses a collaborator's AAL-115 series (manuscript lists Suman Saha as second author); C uses Pratika's scripts and external SC; B uses third-party PMN coordinates and a third-party table. The author list should be decided per paper before work continues.
- **Shared sensitive-data issue.** Participant-level tables are tracked in a repo with a GitHub remote (Q35); this must be handled before any code release.

## 6. What I would need from you to finalise this

Answers to Q1–Q8 (P1 in `04_questions.md`) decide the grouping; the rest determine effort. I have **stopped here and am waiting for your corrections**; nothing further will be written until you reply.
