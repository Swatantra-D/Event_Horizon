# vDFC GAMM paper: working folder

Working folder for the GAMM paper on vDFC in Cam-CAN: vDFC as a measure, its age-associated slowing, and how age, head motion, sex, window length (timescale), BOLD amplitude, task and parcellation relate to it.

Everything here is a **copy**. The originals were left in place, so edits made here do not reach them. `MANIFEST.tsv` lists each file's source path and size at the time of copying (2026-12-04). Timestamps were preserved.

## Layout

| Folder | Contents | Copied from |
|---|---|---|
| `docs/` | `GAMM_explained.md` (how the GAMMs work, plus a critique and a list of improvements, including adding motion), `gamm_script_map.md` (which script produced which slide; missing inputs), `gamm_slides_digest.md`, `corrections.md` (your decisions D1 to D13 and the open conflicts) | `Work/Gamm_model_codes_and_presentations/`, `_audit/` |
| `docs/slides/` | `vDFC_HCP GAMM Analysis.pptx` (deck 2, 542 participants, the trusted analysis) and its text extraction (`.md`, read by `make_tables_from_deck2.py`) | same |
| `docs/reference/` | thesis PDF (source of the cohort and acquisition text); README of the `camcan-vdfc-aging` repo | `Analysis_by_Pratika/`, `C:\Codes\camcan-vdfc-aging` |
| `scripts/01_preprocessing/` | CONN batches for rest and movie (plus SLURM wrappers) | `camcan-vdfc-aging` |
| `scripts/02_parcellation/` | ROI time-series extraction, **Glasser and Desikan only**: `*_r_hcp`, `*_m_hcp`, `*_s_hcp` (Glasser rest/movie/SMT); `*_r_dsk`, `parcellation.py` (movie), `parcellation_s.py` (SMT) (Desikan) | `camcan-vdfc-aging` |
| `scripts/03_vdfc/` | `vdfc_extraction*.m` (R/M/S = rest/movie/SMT, H/D = Glasser/Desikan), `vdfc_excel_out.m` (Short/Medium/Long bins), the age/sex notebook, `vdfc_analysis.ipynb`, `dFC_Speeds.m` (dFC-walk definition of the speed) | `camcan-vdfc-aging`, `dFCwalk-main/` |
| `scripts/04_motion/` | `camcan_motion_qc.py`: mean framewise displacement (Power et al. 2012) per participant and task, and ART outlier percentage with a >20 % exclusion flag | `C:\Codes\camcan_motion_qc.py` |
| `scripts/05_bold_amplitude_candidate/` | RMS-amplitude pipeline from `Work/` (AAL-115, thesis era). **Not confirmed** as the source of the deck-2 BOLD amplitude (see "Gaps" below) | `Work/` |
| `scripts/06_gamm_pratika/` | the two deck-2 scripts (BOLD × task; age beyond BOLD, short window, Desikan directory). `deck1_632_templates/` holds the deck-1 scripts without the SC ones, kept as templates for the age × task, post-hoc, derivative and emmeans code | `Work/Gamm_model_codes_and_presentations/` |
| `scripts/07_exploratory_and_template/` | my exploratory linear-age analysis on the reprocessed Glasser table, with its outputs and run log; `gamm_age_beyond_bold_template.R` (adjusted vs unadjusted age models on the same rows) | `_audit/drafts/gamm_main_paper/analysis/` |
| `previous_draft_rev2/` | the existing draft (revision 2; the `.tex` was last modified on 26 Nov): `.tex`, `.pdf`, bibliography, tables, the script that builds the tables from deck 2, figures, `draft_notes.md` (sources, missing items, a 14-point checklist), the JNeurosci preamble and the full bibliography | `_audit/drafts/gamm_main_paper/`, `_audit/drafts/common/` |

LaTeX build files (`.aux`, `.log`, `.synctex.gz` and so on) were not copied. To build: `pdflatex` → `bibtex` → `pdflatex` ×2 inside `previous_draft_rev2/`.

## Data (not copied; read in place)

| Data | Path |
|---|---|
| Reprocessed vDFC summaries, Glasser (long format: ID, age, sex, condition, window, mean/median/SD) | `C:\Datasets\Main\vdfc_variables\vdfc_results\vdFC_clear_run\vdfc_central_tendency_HCP_dswau_2026-08-20_12-12-32.csv` |
| Reprocessed vDFC summaries, Desikan | same folder, `vdfc_central_tendency_dsk_dswau_2026-08-19_23-44-35.csv` |
| SPM realignment parameters (`rp_*.txt`), for framewise displacement | `C:\Datasets\Main\movement_art_all\movement_art_{rst,mv,smt}\` |
| Participant metadata | `C:\Datasets\Main\camCAN_data_final.csv`, `C:\Datasets\participant_data_all.xlsx` |

## Left out on purpose

- Schaefer-400 parcellation, extraction and result files (faulty code, your decision D3).
- Structural-connectivity scripts (`GAMM_global_ SC_age.R`, `GAMM_vdfc_SC_*`, `vdfc_SC_relation_across_tasks.R`): these belong to a later paper.
- Deck 1 (`vDFC GAMM Analysis (2).pptx`, 632 participants, with outliers): superseded by deck 2.
- Thesis-lineage (AAL-115) surrogate and subnetwork material, meta-connectivity and the abandoned LME scripts (`Work/vdfc_lme_analysis*`): these belong to other papers.

## Gaps that matter for the new scope

1. **Motion is not in any model yet.** Realignment files are on this machine (one `rp_*` file per participant: 651 rest, 647 movie, 647 SMT), but no framewise-displacement table exists here. `camcan_motion_qc.py` expects a `<root>/<task>/<sub-*>/…` layout and its default root is `F:\camcan\new_clean_data` (not mounted), so it needs a small change to read the flat `movement_art_*` folders. The ART outlier files (`art_regression_outliers_*.mat`) are not on this machine, so the >20 % exclusion cannot be computed here.
2. **The BOLD-amplitude table and the final 542-participant input** (`merged_vdfc_SC_outliers_removed.csv`) are still missing (Pratika). The amplitude definition is still a placeholder.
3. **Window as a model term.** At present each timescale (Short/Medium/Long) is modelled separately. Testing a window effect needs one long table across windows, with window as a factor or as a smooth of window length.
4. **Sex** enters only as a parametric covariate; age × sex has not been modelled.
5. **SMT:** the SMT CONN batch is not in `camcan-vdfc-aging`, and `vdfc_excel_out.m` reads the SMT subject IDs from a Desikan file while loading Glasser SMT vDFC (`draft_notes.md` §6, item 6).
6. The draft's `\includegraphics` paths say `vdFC` while the figure files are named `vdfc`. This works on Windows, which ignores case, but will fail on Linux or Overleaf.
