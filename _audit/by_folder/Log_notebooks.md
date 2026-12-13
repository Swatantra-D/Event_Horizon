# Log_notebooks/ (written by the main session)

## 1. Overview
6 small plan/log files, all git-tracked (first commit 2024-05-29, last 2025-02-24; mtimes 2024-06-28 … 2025-02-25). Together they are the **only written statement of the researcher's original research plan** in the repo. Content read in full.

## 2. File table
| path | mtime / git | what it says | tag |
|---|---|---|---|
| `Log_notebooks/First_set_of_tasks_June.md` | 2024-06-28 / 2024-05-29→09-28 | Initial tasks: (1) translate the R code (Cooper's memory-lab code, cf. `cam-cann_memolab.R`) to Python; (2) go through a Dartmouth naturalistic-data-analysis course to get the tools. Observes that the accompanying code includes preprocessing pipelines for .nii data. | SUPPORT (onboarding) |
| `Log_notebooks/Work_list1.md` | 2024-09-28 / 2024-09-28 | "Work for the first meeting": (1) `GetBOLD.ipynb` with the posterior-medial (PM) network regions "given by Rose A. Cooper 2021 paper"; (2) `NiftiSpheresMasker` with 2-voxel radius, 40 subjects old vs young, "plotted the boundaries" (event boundaries). Text cuts off mid-sentence. | N-EVENT |
| `Log_notebooks/Work_list_2.md` | 2024-12-06 / 2024-09-28→12-03 | Analysis list: event names on plots (Done); amplitude of old vs young per region (Done); boundary vs away-from-boundary FC (Done "but modify it"); within-group and between-group analysis; split into young / mid / old; rest vs movie. Preprocessing: merge all 189 TRs per subject for ~200 subjects of "Gargi's preprocessed data" (Done); preprocess ~650 movie subjects using subject IDs from "ranganath's 2020 paper". | N-EVENT (+ SUPPORT) |
| `Log_notebooks/Work_next_03122024.txt` | 2025-02-03 / 2024-12-03→2025-02-03 | **"The fundamental research question now: How the dorsal and ventral subnetworks of the posterior medial network change with age."** Plan: FC at event-transition points, correlation of FC matrices across transitions, individual differences within/between groups, hippocampus connectivity to the PM network and PM subnetworks, age-group and gender effects (H0: no age difference in FC); from 08.01.2025: global-signal change with age, amplitude changes at different regions, add Ranganath-suggested regions (amygdala, temporal pole, aPHC, PRC, PMC/precuneus-isthmus, MTG, visual cortex). | N-EVENT |
| `Log_notebooks/Important_brain_regions.md` | 2024-09-28 / same | One line: "MTL: Ie Hippocampus". | N-EVENT |
| `Log_notebooks/Preprocessing_logs.txt` | 2025-02-25 / 2025-02-24 | Empty (2 bytes). | orphan |

## 3. Reading
- The repo begins (2024-05→2025-05) as a **PM-network / hippocampus × event-boundary × ageing** project on Cam-CAN movie data, which matches the repo name and README ("Codes for Event Boundary Activity of BOLD signals").
- There is **no note anywhere in this folder** about vdFC, dFC speed, GAMM or BOLD amplitude. The pivot to vdFC (dFC-walk code first committed 2025-06-19, see `00_index.md` timeline) is undocumented here. UNCERTAIN: why and when the research question changed.

## 4. Links to thesis / GAMM
- The thesis lit review §2.2 and discussion §5.6/§5.9 carry the event-boundary framing but state event-boundary analysis as *future work* (see `thesis_digest.md`). This log shows it was the *original, worked* question: the thesis therefore leaves out the first ~12 months of work.
- Nothing here supports or contradicts the GAMM decks.

## 5. Questions for the researcher
- Is the PM-network event-boundary question (Work_next_03122024) abandoned, or planned as a separate paper? What did you conclude from it?
- Whose "preprocessed data" is "Gargi's" (~200 subjects) and are the thesis results based on it or on the "suman" data?
