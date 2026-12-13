# Event_horizon_public/ (by-folder report)

Indexer: read-only subagent, 2026-10-23. Paths repo-relative.

## 1. Slice overview

- A **git submodule** (gitlink mode 160000, commit `ad6b6ca679c42f5346d31fd6c537bc17da762805`) declared in `.gitmodules`: `path = Event_horizon_public`, `url = https://github.com/Swatantra-D/Event_horizon_public`. Working tree has 4 files, about 17 KB: `.git` (45 B pointer `gitdir: ../.git/modules/Event_horizon_public`), `LICENSE` (Apache 2.0), `README.md` (67 B), `conn_preproc_denoise.m` (5.4 KB). mtime of all 4 files: 2025-03-07.
- Git. Submodule history (read with `git log` inside it): `9398b18` 2025-03-07 "Initial commit" (Swatantra Dhara) and `ad6b6ca` 2025-03-07 "added conn_preproc_denoise_file" (Swatantra-D); the submodule HEAD equals the commit recorded in the main repo's tree (`git ls-tree HEAD Event_horizon_public`), so it is in sync with what the main repo pins. Main-repo commits touching the gitlink: `51a745c` 2025-03-07 "updates" (added) and `fdc3124` 2025-03-09 "changes" (pointer bump). I did not fetch, so I cannot say whether the GitHub remote has newer content.
- Purpose, from the README: "public code for event segmentation research". The only code is the CONN preprocessing/denoising batch script for the **movie** task.

## 2. File table

| path | type | mtime / git | what it does | tag | status |
|---|---|---|---|---|---|
| `Event_horizon_public/conn_preproc_denoise.m` | MATLAB, 5373 B | 2025-03-07 / submodule `ad6b6ca` 2025-03-07 | CONN (SPM12) batch for Cam-CAN movie: realign&unwarp, center, slice-time (descending), ART, structural center, segment&normalize (indirect), smooth FWHM 6 mm; remove 4 scans; **ART [5, 0.9] ("Intermediate")**; denoising despike + detrend + band-pass [0.008 0.1] (`regbp = 1`); confounds WM, CSF, realignment, scrubbing, "Effect of Movie"; TR 2.47; QA plots; `Analysis/Results = 0` | SUPPORT (preprocessing) | present, public |
| `Event_horizon_public/README.md` | Markdown | same | title + one line "public code for event segmentation research" | | stub |
| `Event_horizon_public/LICENSE` | Apache-2.0 text | same | licence for the submodule repo | | |
| `Event_horizon_public/.git` | gitdir pointer | same | links to `.git/modules/Event_horizon_public` | | |

## 3. Relation to the main repo's CONN scripts

`diff Event_horizon_public/conn_preproc_denoise.m HPC_scripts/mat_files/conn_all_final.m` shows that the public file is a **path-sanitised copy of `HPC_scripts/mat_files/conn_all_final.m`** (the final movie script, git 2025-03-07). Differences only: header comment ("all subjects" vs "all middleage subjects"), cluster paths replaced by generic ones (`addpath("/spm12")`, `addpath('conn')`, `data_folder = 'young_mov_BIDS/group1'`), a few comments removed, trailing semicolon on `batch.QA.plots`. Same CONN options, same ART thresholds.
- It does NOT include the rest script (`conn_all_final_resting.m`, ART [3, 0.5]), the SMT scripts, the age-group splitting, the parcellation, vdFC or any analysis code. It also does not contain the boundary-PSC work (`HPC_scripts/py_files/boundary_evoked_psc.py`, a non-working stub).
- Main-repo scripts that supersede it: `Work/new_preprocessing_denoising.m` (2026-10-22; ART [3, 0.5], band-pass removed `[0 inf]`), `Work/conn_all_final_rest_group16_batch.m`, `Work/conn_all_final_smt_part1_batch.m` (2026-08-24).

## 4. Narrative assignment

- SUPPORT. The repo name and README frame it as "event segmentation research" (N-EVENT) but the content is only generic preprocessing; there is no event-boundary code in it.

## 5. Flags / links to thesis

- The public script documents the **movie ART threshold [5, 0.9]**, whereas thesis section 3.1.3 states "3 SD global-signal and 0.5 mm motion thresholds" for all tasks (`_audit/converted/thesis_final_Swatantra.md` lines 795-804). Anyone who reproduces the thesis from the public repo would get the more permissive setting for movie. Same discrepancy as in `by_folder/HPC_scripts.md` section 4.
- Thesis says "high-pass 0.008 Hz (regbp = 1)"; this script band-passes at 0.008-0.1 Hz.
- Anything published from this repo carries Apache-2.0; the upstream CONN/SPM are separate licences.

## 6. Orphans / dead ends

- The submodule is tiny and covers one preprocessing step; its README promises "event segmentation research" code that does not exist in it.
- The gitlink means the working copy appears as a nested repo; the main repo's own `Event_horizon_public/` content is not tracked directly (only the pinned commit).

## 7. Questions for the researcher

- Is the public repo intended to host the eventual paper code (event segmentation / vdFC), or was it only a sanitised copy of the movie preprocessing for sharing with collaborators in March 2025?
- Should the public script be updated to the final ART thresholds / filter used for the thesis data, or is [5, 0.9] the true movie setting?
- Does the GitHub remote hold anything newer than commit `ad6b6ca`?
