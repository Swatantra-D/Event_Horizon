# dFCwalk-main/ (by-folder report)

Indexer: read-only subagent, 2026-10-23. Paths repo-relative.

## 1. Slice overview

- A vendored copy of the third-party **dFCwalk MATLAB toolbox** (Battaglia and Arbabyazd, README credits Demian Battaglia and Lukas M. Arbabyazd as code contributors, Battaglia and Jirsa as project responsibles; LICENSE = CC0 1.0), plus **researcher-added** MATLAB plotting/histogram helpers and 3 PNGs. 34 files, about 0.4 MB. All tracked; the working tree equals HEAD for this folder (`git diff --stat` empty).
- Dates. mtime: original files 2025-06-18 11:41 (one batch, i.e. unzipped toolbox); additions 2025-06-24 .. 2026-04-05. Git: first commit 2025-06-19 (`3035565` "New changes and dFC walk codes matlab"), last 2026-04-05 (`76d173f` "added plotting scripts"). All commits are by Swatantra-D, so git cannot separate upstream from local work. The first commit is probably the near-pristine toolbox (19 files with identical mtime, README/LICENSE unmodified).
- The thesis cites "the dFC-walk toolbox [8]" (`_audit/converted/thesis_final_Swatantra.md` line 840). The thesis reference list is author-year and has no "[8]"; I found no Arbabyazd entry (the toolbox README asks users to cite Arbabyazd, Lombardo, Blin, Didic, Battaglia, Jirsa, MethodsX, "in press"). Citation needs fixing before any paper.

## 2. File table (provenance)

| path(s) | type | mtime / git first-last | provenance | what it does | tag | status |
|---|---|---|---|---|---|---|
| `Matrix2Vec.m`, `PhaseRand_surrogates.m`, `TS2eFC.m`, `dFCstream2dFC.m`, `dFCstream2MC.m`, `DFA_fun.m`, `ExtractTrimerStrengths.m`, `Mutual_Information_Labels.m`, `Pick_MCModuleStream.m`, `Pick_StarStream.m`, `Pick_SubgraphStream.m`, `Which_Link_ThisMCIndex.m`, `Which_MCIndex_ThisLink.m`, `Which_StreamIndex_ThisLink.m`, `Which_StreamIndices_ThisMCmodule.m`, `PlotSpeedHisto.m`, `README.md`, `LICENSE` | 16 .m + README + LICENSE | 2025-06-18 / one commit 2025-06-19, never changed | **ORIGINAL toolbox**, untouched | speed, MC, DFA, surrogate functions | SUPPORT | unmodified |
| `community_louvain.m` | .m | same | ORIGINAL toolbox, itself the Brain Connectivity Toolbox Louvain function (third-party inside third-party) | modularity | SUPPORT | unused by researcher |
| `TS2FC.m`, `TS2dFCstream.m`, `dFC_Speeds.m`, `BuildSpeedHistogram.m` | .m | mtime 2025-11-03 (TS2FC, TS2dFCstream, dFC_Speeds) and 2025-11-12 (BuildSpeedHistogram) / commits 2025-06-19, 2025-10-31, 2025-11-10 | ORIGINAL, **locally edited** (see section 3) | core of vdFC | N-VDFC | in use |
| `reshapedFCstream.m` | .m, 357 B | 2025-06-24 / 2025-06-30 `e9b15fd` "updates" | **RESEARCHER-ADDED** wrapper: calls `Matrix2Vec` to turn a 3D stream into 2D; needed because `dFC_Speeds.m` calls it for 3D input (so the speed function depends on this file; mtime 06-24 is later than the toolbox batch) | | N-VDFC | in use |
| `BuildMultiSpeedHistogram.m` | .m | 2025-11-06 / 2025-10-31 | RESEARCHER-ADDED: overlay several speed histograms (age groups) | N-VDFC | used by `Work/dfc_speed_analysis_*.m` |
| `BuildAgeGroupHistograms.m` | .m | 2025-12-08 / 2025-12-13 | RESEARCHER-ADDED: 4 age groups (18-35, 36-50, 51-65, 66-88), copy of `BuildSpeedHistogram` internals | N-VDFC | used by `Work/ivdfc_analysis.m`, `Work/vdfc_fit_graph.m` |
| `BuildAgeGroupHistograms_3Groups.m` | .m | 2026-01-21 / 2026-02-05 | RESEARCHER-ADDED: 3 groups hard-coded Young 18-44, Middle 45-65, Old 66-88; returns KS statistic. This file defines the cohort boundaries used for the thesis/manuscript distribution figures | N-VDFC | used by 9 `Work/plot_*` scripts |
| `PlotAgeGroupDistributions.m`, `PlotAllAgeGroupsHistograms.m`, `PlotAllThreeAgeGroupsHistograms.m`, `PlotAgeGroupsHistograms_3Groups.m` | .m | 2025-10-08 .. 2026-04-05 / 2025-10-31 .. 2026-04-05 | RESEARCHER-ADDED plotting; the last one is 3 revisions (02-05, 04-04, 04-05) | N-VDFC | plotting only |
| `vDFC_speed_vs_age_all_windows.png`, `vDFC_speed_vs_age_combined.png`, `significance.png` | PNG | 2025-07-17 / 2025-07-31 `b205d79` "updates" | RESEARCHER OUTPUT (July 2025 exploratory run) | see section 5 | N-VDFC | early/null result |

Counts: 19 original untouched (incl. README, LICENSE, community_louvain), 4 original edited, 11 researcher-added (8 .m + 3 PNG) = 34.

Caveat: "original vs added" is inferred from mtime batch (06-18 11:41), README, header style and diffs against the first commit; I could not compare with upstream (no web access). `BuildSpeedHistogram.m` and `PlotSpeedHisto.m` look upstream (toolbox-style headers).

## 3. Local edits to original toolbox files (diff: first commit `3035565` -> working tree)

All four edits are NaN-handling or cosmetic. None changes the core vdFC definition.
- `TS2FC.m`: adds a block after line 25, **entirely commented out** (`if any(isnan(FCm(:))) ... FCm(isnan(FCm)) = 0`). No effect.
- `TS2dFCstream.m`: line 68 `% dFCstream(isnan(dFCstream)) = 0;` commented (in the '3D' branch); line 82 `dFCstream(isnan(dFCstream)) = 0;` **active, but only in the '2D' branch** (FC vectors).
- `dFC_Speeds.m`: line 66 `% Speeds(isnan(Speeds)) = 0;` commented. No effect.
- `BuildSpeedHistogram.m`: a commented `% hold on`. No effect.
- Consequence: every researcher script I grepped sets `lag = 1; format = '3D';` (e.g. `Work/vdfc_extraction_local.m:45-46`, `Work/dfc_speed_analysis_resting_all.m:93-94`, `Work/movie_vdfc.m:9-10`, `Work/vdfc_valuescalculation.m:15-16`), so the one active NaN edit is NOT exercised on the 3D path. NaNs in the 3D path propagate to `Speeds` (and `median` returns NaN). This matches the thesis remark that a NaN cerebellar ROI was removed (116 -> 115). The July-2025 PNG with r = NaN at W = 3 (section 5) shows NaN handling was a live problem then.

## 4. Functions that compute vdFC / speed and who calls them

Chain (all in this folder): `TS2FC` (windowed Pearson FC) -> `TS2dFCstream(TS, W, lag, format)` (stack of FC over windows; toolbox default is lag = W non-overlapping) -> `dFC_Speeds(dFCstream, vstep)` : `Speeds(h) = 1 - corr(FC(:,s), FC(:,s+vstep))`, `typSpeed = median(Speeds)` (default `vstep = 1`; `dFC_Speeds.m:60-67, 69`). The researcher calls it with overlapping windows `lag = 1`, `vstep = 1`, i.e. vdFC = 1 - corr(FC(t), FC(t+1)), identical to the thesis definition (section 3.2) and `MS/figures/vdfc_calc.JPG`. The 3D -> 2D conversion goes through `reshapedFCstream` -> `Matrix2Vec` (lower-triangle vectorisation).
- Surrogates: `PhaseRand_surrogates(TS, value)` (value 1 = coherent, 0 = incoherent; after Hindriks et al. 2016; has an internal `odd` helper). It is called only inside commented lines "Uncomment" in `Work/vdfc_and_MC_extraction.m:75-76` and `Work/vdfc_extraction_local.m:83-84`. So the surrogate runs were produced by manually toggling these lines (files named `..._PR_coherent...`, `..._PR_incoherent...` in the notebook inputs). No script in the repo runs both automatically; the run configuration for each surrogate CSV is therefore not recorded.
- Meta-connectivity (`dFCstream2MC`, `TS2eFC`): used in `Work/vidfc_to_MC.m`, `Work/vidfc_compact_MC.m`, `Work/vidfc_server.m`, `Work/dfc_speed_graph*.m`, `Work/dfc_speed_analysis_*.m`: an MC / iFC side line, not in the thesis.

## 5. Results present

- `vDFC_speed_vs_age_all_windows.png` (viewed): scatter of vDFC speed vs age (about 600 points) for W = 3, 12, 40 TR with fit lines. Printed stats: W = 3 `r = NaN, p = NaN`; W = 12 `r = -0.020, p = 0.639`; W = 40 `r = 0.007, p = 0.877`. Dark theme. Values about 0.49 (W=3), 0.05 (W=12), 0.007 (W=40).
- `vDFC_speed_vs_age_combined.png` (viewed): same data, three windows on one axis, flat with age.
- `significance.png` (viewed): KS test significance (0/1) by window size 2-90 for Young-vs-Middle, Young-vs-Old, Middle-vs-Old; only a handful of window sizes (around 2-9) significant, rest "Not Significant".
- **Important:** these July-2025 outputs show NO age effect on vDFC (|r| < 0.03) at the window sizes tested, whereas the March-2026 median-vdFC results (`vdFC_vs_age_paper/.../vdfc_correlation_age_scatter_*.png`) show r = -0.17 .. -0.48 for 9/9 cells. The code path (`TS2dFCstream` + `dFC_Speeds`) is the same, so what changed between July 2025 and March 2026 is the INPUT or the SUMMARY, not the speed function: UNCERTAIN which (candidates: data preprocessing e.g. ART thresholds and denoising `dswau` vs `swau` time series; atlas / ROI set; mean vs median across windows; subject set 645; the "suman" time-series from a collaborator). This is the single most important provenance question for the vdFC narrative. Related: git `b205d79` (2025-07-31) also committed `Work/data/images/age_vs_vDFC/age_analysis_summary.csv` (columns Window, EventAge_r/p, BetweenAge_r/p, DiffAge_r/p, i.e. a vdFC-at-event-boundary vs between-boundary analysis against age) and `directional_analysis_summary.csv`; these files are no longer in HEAD (`git ls-files` finds neither) but are retrievable with `git show b205d79:<path>`. This is early N-EVENT-style work and is worth a look by whoever indexes `Work/`.

## 6. Which researcher scripts use the toolbox (addpath grep)

`addpath(...dFCwalk-main...)` appears in 35 .m files outside the folder (34 in `Work/` plus `untitled.m` in the repo root): extraction `Work/vdfc_extraction_local.m`, `vdfc_extraction_v2.m`, `vdfc_extraction_sub_networks.m`, `vdfc_and_MC_extraction.m` (HPC path `/scratch/data/p25ai0202/swat/mat_softs/dFCwalk-main`), `vidfc_server.m` (HPC path `/iitjhome/r23ab0003/event_horizon/Event_Horizon/dFCwalk-main`), `vidfc_extraction*.m`, `vidfc_to_MC.m`, `vidfc_compact_MC.m`, `dfc_speed_analysis_{resting_all,movie_all,movie_all_sumansdata}.m`, `dfc_speed_graph*.m`, `dfc_speeds_server_extract.m`, `dFC_walk_group_analysis.m`, `Calculate_idFC.m`, `ivdfc_analysis.m`, `vdfc_fit_graph.m`; plotting `plot_dist_final*.m`, `plot_vdfc_all_subnetworks*.m`, `plot_subnetwork_dist.m`, `plot_vdfc_between_tasks_comparisn*.m`, `plot_vdfc_correlation_*`; and `amplitude_subject.m` (BOLD amplitude pipeline, addpath only; not a vdFC use). Functions called outside the folder: `TS2dFCstream` (14 scripts), `dFC_Speeds` (20), `PhaseRand_surrogates` (2, commented), `BuildSpeedHistogram` (2), `BuildMultiSpeedHistogram` (3), `BuildAgeGroupHistograms_3Groups` (9), `BuildAgeGroupHistograms` (2), `dFCstream2MC` (10). Hard-coded absolute paths: local `C:\Codes\Event_Horizon\dFCwalk-main`, HPC (two spellings), so the code runs only on the researcher's machines.

## 7. Narrative assignment

- N-VDFC: the whole folder is the computational core of the thesis (cited as [8]) and of the manuscript.
- SUPPORT: the 19 untouched toolbox files.
- Serves GAMM only indirectly (vdFC values come from it).
- N-EVENT: not here (but see the `b205d79` pointer above).

## 8. Orphans / dead ends

- Unused toolbox parts (MC modules, DFA, trimer, mutual information, Louvain, `Pick_*`, `Which_*`): only `dFCstream2MC`/`TS2eFC` are called (MC side line).
- `BuildAgeGroupHistograms.m` / `PlotAllAgeGroupsHistograms.m` / `PlotAgeGroupDistributions.m`: 4-group (18-35 / 36-50 / 51-65 / 66-88) scheme superseded by the 3-group scheme in Feb 2026.
- `PlotAgeGroupsHistograms_3Groups.m` and `PlotAllThreeAgeGroupsHistograms.m`: contain commented example calls only.
- The three PNGs are July-2025 exploratory outputs that contradict later results (section 5).

## 9. Links to thesis / GAMM

- Thesis section 3.2 vdFC = 1 - corr(FC(t1), FC(t2)), lag 1: matches `dFC_Speeds.m` + `lag = 1` calls (verified in code).
- Thesis section 3.3 surrogates: matches `PhaseRand_surrogates.m` (coherent = shared phases, incoherent = independent), but call sites are commented toggles.
- Thesis cohort boundaries (45-66 vs 45-65): code hard-codes 45-65 (`BuildAgeGroupHistograms_3Groups.m` lines 3 and 10).
- Thesis says "dFC-walk toolbox [8]": citation not resolvable (section 1).
- GAMM decks use vDFC mean/median/sd of the same speeds; nothing here distinguishes them.

## 10. Questions for the researcher

- Was the first commit (2025-06-19) the untouched toolbox zip, and which version/URL of dFCwalk was downloaded (README says MethodsX paper "in press")?
- Why do the July-2025 plots (r = -0.02, 0.007) disagree with the March-2026 median-vdFC results (r = -0.17 .. -0.48)? Different data, different summary (mean vs median), or a bug fixed since?
- Which toggling of `PhaseRand_surrogates` lines produced the coherent / incoherent CSVs?
- Is "reshapedFCstream.m" the only toolbox-dependency you wrote (the 3D path of `dFC_Speeds` needs it)? Is the upstream toolbox missing it?
- Thesis reference "[8]" = Arbabyazd et al. (MethodsX) or Battaglia et al. 2020?
