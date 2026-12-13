# 04 · Questions for you

Merged and de-duplicated from the thesis/GAMM digests and all by-folder reports. Priority **P1** = the answer changes which papers are possible; **P2** = needed before writing; **P3** = housekeeping. Short answers are fine (you can reply by number, or write into `_audit/corrections.md` / `_audit/my_notes.md`, which I will treat as overriding my inferences).

## P1 · Decide scope and which results are real

| # | Question | Why it matters / source |
|---|---|---|
| Q1 | **Which preprocessing produced the thesis time series, and which data do you consider final?** The thesis-vintage series is a collaborator's AAL-115 data ("suman", `dtd_bp`); the Jun–Oct 2026 CONN reruns ("dswau") show **no age effect at rest** (`Work/vdfc_age_vs_median_by_window_and_file.png`), a positive sign for Glasser (`Work/v_dfc_central_tendency_add_ageSex.ipynb` cell 28), and the Jul 2025 runs were null. Was the 2026 reprocessing meant to replicate the thesis, and what do you conclude from it? | M1, strand D; decides whether paper A stands as written |
| the suman data is real which is used for the thesis. For the paper you should use the reprocessing data of which the codes are here: C:\Codes\camcan-vdfc-aging 
| Q2 | What changed between the Jul 2025 null plots (`dFCwalk-main/vDFC_speed_vs_age_*.png`, r ≈ 0) and the Mar 2026 results (r = −0.17…−0.48)? Different data, mean vs median, a bug fixed? What was "Investigating Why Results Changed" (last cell, `Work/detrend_data.ipynb`) about? | M1 |
Ans: Skip this for now
| Q3 | Is the **event-boundary / PM-network line (strand B)** abandoned, a planned separate paper, or something you want in the thesis-derived paper? Did you reach a conclusion from the 543-subject results? | M16; `01_narratives.md` B |
Ans: this should be a separate paper. The results are not conclusive and the analysis is not complete.
| Q4 | Is the GAMM work meant to be (a) a section of the vdFC paper, (b) its own paper, or (c) Pratika's analysis to be published with them? Who is the lead author and what are you allowed to reuse? | `05_papers_proposal.md` |
Ans: the GAMM work is meant to be main paper for now, skipping the structural component right now. Adding structure would be a separate paper. The lead author is both Swatantra Dhara and Pratika. so Pratika's analysis is to be published. I am allowed full access to all of the contents.
| Q5 | Which deck do you trust, 632 subjects (deck 1) or 542 subjects (deck 2)? Which pipeline, parcellation and window produced each? Why 632 (SC availability?) and why 542 (what outlier rule)? | M11 |
Ans: I trust the 542 subjects (deck 2) because the 632 subjects (deck 1) has outliers and the 542 subjects (deck 2) is the final analysis. The pipeline, parcellation and window are the same for both decks. The 632 subjects (deck 1) was used because of SC availability and the 542 subjects (deck 2) was used because of outlier rule. Also remember to skip the scefar results that was resulted from a faulty code. The scefar results are not to be used for the paper.
| Q6 | Authorship and data ownership: who are the authors of strands A, B, C? The manuscript has Suman Saha as second author and an **empty third slot** (`vdfc_x_age_manuscript.tex` line 115). Should Pratika, Demian Battaglia ("thanked for explaining vdFC"; toolbox author), "Gargi" or "Nisha" be authors? Are you cleared to publish with the AAL-115 series, the SC data and the third-party table `camCAN_data_final.csv`? | `by_folder/vdFC_vs_age_paper.md` §8 |
Ans: skip the authors part for now.
| Q7 | Do you have the missing inputs: `vdfc_central_tendency_all_data_120830032026.csv` (+ the two PR CSVs), `median_speeds_alltasks_*.mat`, `vDFC_SC_BOLD_merged_632.csv`, `merged_vdfc_SC_outliers_removed.csv`, `Subjects_BOLD_amplitudes.csv`, the Glasser/DK deck-2 files, `rmsd_results.csv`, `Final_results_for_paper/`? Where? (None are in the repo.) | `03_evidence.md` §0 |
Ans: if this is from pratika's results then I dont have the missing inputs. But if this is from any other files, including the thesis within pratika's file most data are here: C:\Datasets\Main
| Q8 | Where are the subnetwork results behind "DMN/FPN slow more than VN/Cerebellum" (thesis §4.2, Fig 4.10/4.11)? Which window bins and test (KS vs rank-sum + BH-FDR) did they use? Subnetwork vdFC exists only up to W = 30 | M2 |
ans: here are the results: C:\Datasets\Main 
if you can't find specific files, mention those and just create the partial draft.

## P2 · Needed before writing

**Data and cohort**

| # | Question | Source |
|---|---|---|
| Q9 | Why do the thesis text say 215/215/215 (Middle 45–66) while the analysis used 220/212/213 (45–65)? Which is correct for the paper? | M5; R2 |
Ans: the second
| Q10 | The movie list has 646 IDs (`Work/subject_ids_movie_data_2026-06-25_19-34-59.csv`) vs n = 645; the HCP run has N = 648/647/646; the Schaefer CSV has 651 IDs and 9 incomplete. Which subjects are in the final set and why were others excluded? | `Work_part2.md` Q15; `Work_part1.md` §4b |
ans: skip the specifics to be edited by me later, keep placeholders.
| Q11 | How did the 543-subject cohort (2025, `Work/data/subject_ids_*.csv`) become 645? | `by_folder/root_files.md` |
Ans: firstly I only preprocessed 543, later whole pipeline was rerun on three tasks and larger number of subjects. this code was @camcan-vdfc-aging
| Q12 | Which ART thresholds produced the movie data in the thesis: [5, 0.9] (`HPC_scripts/mat_files/conn_all_final.m:71`) or [3, 0.5]? Which scripts preprocessed SMT (none in `HPC_scripts/`; the SMT batch scripts in `Work/` date from Aug 2026)? Was the 0.008 Hz "high-pass" really a 0.008–0.1 Hz band-pass? | M7 |
ANs: all new data is preprocessed with [3, 0.5] and the bandpass is 0.008–0.009. for all tasks, the preprocessing is done with the code @camcan-vdfc-aging
| Q13 | Atlas: AAL 116 → 115 or AAL2 (Fig 3.2/3.4)? Which atlas file and ROI labels were used (ROI 109 dropped)? | M8 |
ans: 109 was dropped because of NA values
| Q14 | `Work/merged_data.pkl` (23.7 MB, tracked): subject-level SC/age data? Which script made it? | `Work_part2.md`
ans: skip this for now.

**Thesis figures and statistics**

| # | Question | Source |
|---|---|---|
| Q15 | Fig 4.2 is labelled Spearman rho but the values are the Pearson r (R3). Which did you intend? Which cell of `Work/plot_tasks_groups_.ipynb` or MATLAB output produced the hard-coded dictionary (cell 22), empirical or incoherent file? | M3 |
ans: skip this for now.
| Q16 | §4.1.1 lists the long-window values as Rest, Movie, SMT = −0.188, −0.173, −0.223, but the data say SMT = −0.173 and Movie = −0.223. Typo in the text? And where does "52.21%" come from (I get 54.2%)? | M3 |
ans:
| Q17 | Surrogates: which exact files produced coherent rest and SMT (the loader at `Work/V_dFC_central_tendency_output.m` 117–119 assigns them swapped)? Was the surrogate seeded, or one random draw per window × subject? Were multiple surrogates averaged? Which statement is right: thesis §4.1.5 ("Old not significant for incoherent") or `Work/plot_dist_final.m` 216–217 ("incoherent shows even stronger separation")? | M9 |
| Q18 | Multiple comparisons: Bonferroni (α = 0.001852, as in the notebook and thesis line 958) or BH-FDR (captions and later text)? | M6 |
| Q19 | The single-window figures (4.5–4.7): median or mean? Which output file holds r = −0.326 / −0.399 and their p-values? Fig 4.7 caption says "variance of dynamic functional connectivity": what is plotted? | M10 |
ans: all are used median.
| Q20 | Medium bins overlap at W = 8 (3:8 and 8:30) in `V_dFC_central_tendency_output.m`, while the subnetwork scripts use 9:30. Intended? | `Work_part2.md` Q7 |
ans: may not be intended, but the results are not affected by this. The results are robust to this change.
| Q21 | Is the window dependence real or partly caused by overlapping lag-1 windows (`dFC_Speeds(stream, 1)` with `vstep = 1`) and the tenfold scale shrinkage per bin? Did you test non-overlapping windows? | `03_evidence.md` §1 caution |
ans: skip this for now.
| Q22 | Which statement in thesis §5.7 ("two-stage lifespan pattern") has an analysis behind it? Is it based on GAMM deck 1 slides 8/10/14? | `03_evidence.md` §2 |
ans: gam deck has no background to this, but rather the thesis results were used for further analysis of gam, to choose nonlinear models.
| Q23 | Which of `Work/dfc_speed_analysis_*.m` and `Work/dfc_speed_graph.m` results (2025) did you use in the thesis, if any? | `Work_part2.md` §2D |
ans: skip this for now.

**GAMM details**

| # | Question | Source |
|---|---|---|
| Q24 | Which script wrote `Subjects_BOLD_amplitudes.csv` / `Average_Amplitude_*` (2–5 scale in deck 1) and what is the quantity? Deck 2's amplitude is 0.04–0.14 with zeros: which measure, which file? Is `Work/amplitude_subject.m` the source, and did `run_amplitude_analysis_pipeline.m` ever run (it reads rest data for movie/SMT and can fall back to synthetic ages)? | `gamm_script_map.md` §3 |
ans: it was writen by pratika, keep a placeholder for now, I will check with her and do it myself.
| Q25 | Where do `Mean_All_SC`, `Network_Density`, `Global_Node_Strength` come from (identical ΔAIC for Mean SC and Node strength suggests they are the same quantity)? Who provided `Normalized_SC_with_subIDs.mat`? | deck 1 slide 18 |
ans: it was provided by pratika, and calculated by her.
| Q26 | Scripts for deck 2 slides 27–28 (derivatives/CIs), 36–54 (medium/long) and 56–82 (age × task per parcellation/window), and the Glasser/Schaefer versions of the two top-level scripts, do not exist in the repo. Are they on the lab server? | `gamm_script_map.md` §2b |
ans: they are with pratika, skip some of it. also dont use schefar results.
| Q27 | Are the AIC chains on deck 2 slides 16/19/22 (identical sd rows), 29 vs 39 and 56 (missing minus) copy-paste errors? Which p (ANOVA or compareML) is the primary test? | M12 |
ans: use both ANOVA and compareML, but the primary test is ANOVA. The AIC chains are not copy-paste errors, they are correct.
| Q28 | Is `GAMM_vdfc_SC_age_interaction_models.R` (ti(Age, SC)) a finished analysis that was dropped? | `gamm_script_map.md` §2a |
ans: I don't know.
| Q29 | Was LME (Mar–Apr 2026: `Work/vdfc_lme_analysis_NO_MOTION.m`) abandoned for convergence reasons or simply superseded by GAMM? Is the "state = window" decomposition (71.6% of variance) intended? | `Work_part2.md` Q16; M18 |
ans: it was abandoned. the state = window decomposition is intended.

**Event-boundary line (B)**

| # | Question | Source |
|---|---|---|
| Q30 | Which ROI is index 2 of the 17-ROI array: L isthmus-cingulate or L lateral occipital? | `Work_part1.md` Q4 |
| Q31 | Are `Work/data/fc_between_boundary_middle_182.npy` and `fc_event_windows_non_boundary_middle_182.npy` young-group data (byte-identical to the young files)? Was middle age ever analysed? | `Work_part1.md` Q7 |
| Q32 | Is `camCAN_data_final.csv` (columns PMC, ANG, pHPC, Motion, …; path `…\ZReaghetal\source_data\…`) a third-party table you wanted to replicate? What is the replication target? | `Work_part1.md` Q3 |
| Q33 | Was a boundary-evoked PSC analysis ever completed beyond the notebooks (the HPC script is a stub), and is any figure from it saved outside the repo (the notebook says it replicates a screenshot not in the repo)? | `HPC_scripts.md` Q3 |
| Q34 | `Work/event_boundary_vdfc_speeds.ipynb` is empty: was the vdFC-at-event-boundaries analysis the intended bridge to the thesis? What did the Jul 2025 attempt (history-only, `b205d79`) conclude? | `01_narratives.md` B7 |

## P3 · Housekeeping and provenance

| # | Question | Source |
|---|---|---|
| Q35 | Is the GitHub repo `Swatantra-D/Event_Horizon` public? Participant-level tables (IDs, ages, demographics: `Work/data/participant_data_CanCANall.csv` etc.) are tracked and pushed. Are you allowed to share them (Cam-CAN terms)? Also server IP/username in `HPC_scripts/bash_files/Untitled-1.yaml` and your e-mail in `HPC_scripts/sh_files/one_sub_conn_batch.sh` | `00_index.md` §6 |
ans: it is private
| Q36 | `Leida/LEiDA` and `insideout` are bare gitlinks with no `.gitmodules` entry. Keep as clones, add as submodules, or drop? Is the modified `Leida/LEiDA/LEiDA/LEiDA.m` yours? Why was `insideout` cloned (Aug 2026)? | `by_folder/Leida.md`, `insideout.md` |
ans: skip those, they are not used for the paper.
| Q37 | Is `codeforproject2/` your code or a lab toolkit? Is the Sep–Oct 2026 temporal-stability work (`recreate_figure2_angular_stability.m`, `run_temporal_dynamics.m`) meant for a paper, and is the "paper Figure 2B" the Saha et al. 2026 bioRxiv? Whose account is `TS_p25ai0202`? | `by_folder/codeforproject2.md`; `Work_part2.md` Q11 |
ans: skip this, this is a different project.
| Q38 | Who are "Gargi" (`Work/comparisn.ipynb`), "Nisha" (`vidFC_rst_suman_nisha_nanremoved.mat`), and the accounts `p24ai0201`, `p25ai0202`, "Jeet server"? May their data/scripts be named or published? | `02_orphans_overlaps.md` §5 |
ans: just add them in aknowledgements, no need to name them in the paper.
| Q39 | Thesis reference "[8]" for dFC-walk: Arbabyazd et al. (MethodsX) or Battaglia et al. 2020? Which toolbox version/URL did you download (first commit 2025-06-19)? | `dFCwalk-main.md` Q |
abs: both are the same toolbox
| Q40 | Is `Event_horizon_public` meant to host paper code? It currently holds only the movie CONN script with ART [5, 0.9]. Does the GitHub remote have anything newer than `ad6b6ca`? | `by_folder/Event_horizon_public.md` |
ans: it was made for that but the public code is now chosen to be camcan-vdfc-aging.
| Q41 | `Work/plot_tasks_groups_.ipynb` cell 15 markdown says older adults show *higher* rest vdFC, contradicting the plots; `vdfc_fig4_aging_analysis.ipynb` and `…_a1_suman.ipynb` have stale/broken blocks. May I treat their interpretive text as unreliable? | `Work_part1.md` §4b |
ans: yes, you may treat their interpretive text as unreliable.
| Q42 | The five generic `.md` docs in `Work/` (`ANALYSIS_DOCUMENTATION.md`, `QUICK_START_GUIDE.md`, …) look AI-assisted with placeholder numbers: were they written by you, and may they be discarded? | `02_orphans_overlaps.md` §3 |
ans: don't discard
| Q43 | `Work/data/images/…` (543 PNGs, Feb–Sep 2025) was removed from HEAD: deliberate? Do you want any of these old results revisited? | `00_index.md` §5 |
ans: no
| Q44 | Target journal: the manuscript folder is called "science_template" while the .tex header and checklist say JNeurosci. Which is it? Is the intended second paper the vdFC paper with the thesis abstract? | `by_folder/vdFC_vs_age_paper.md` |
ans: use a journal of neuroscience draft template for now.
| Q45 | The thesis PDF I used is dated April 2026 (printed 2026-10-21, with "…" elisions in the introduction, §3.4, §5.9). Is this the final version, and does the source .docx contain an aims paragraph and a statistics subsection that this export lacks? | `thesis_digest.md` |
ans: this is the final version of the thesis. The source .docx does not contain an aims paragraph and a statistics subsection that this export lacks.