# vdFC_vs_age_paper/ (by-folder report)

Indexer: read-only subagent, 2026-10-23. All paths are repo-relative. Base dir for the table below: `vdFC_vs_age_paper/science_template/` (abbrev. `ST/`), manuscript dir `ST/vdfc_manuscript/` (abbrev. `MS/`).

## 1. Slice overview

- A LaTeX manuscript **skeleton** for a paper titled "Age associated slowing down of state transitions of brain states", plus the unmodified AAAS "Science" LaTeX template it started from, plus 8 figure files. 34 files, about 8 MB (two 3.4 MB scatter PNGs dominate). All tracked in git.
- Dates. mtime: figures 2026-04-04/05, template + compiled PDFs 2026-04-23, `MS/vdfc_x_age_manuscript.tex` 2026-06-03. Git: everything first committed in ONE batch 2026-05-25 (`1172722` "paper manuscript tex"); the only later change is a 4-line edit of the .tex on 2026-06-25 (`82eea71` "added scripts"). So git dates are 1-2 months later than the creation dates (mtime), and the .tex mtime (06-03) is later than the compiled PDF (04-23).
- **Bottom line: this is not a draft with results in it.** The only authored prose is the title, author block, the abstract (verbatim copy of the thesis abstract) and one unfinished sentence in the Introduction. Everything else is JNeurosci template boilerplate (including placeholders for "Animals", "Surgical Procedures", "Histology and Immunohistochemistry", an example table with fake data). No figure is `\includegraphics`-ed; the figure files in `MS/figures/` are loose.
- Narrative: **N-VDFC** only (identical to the thesis abstract). No GAMM, BOLD amplitude, structural connectivity, event boundary, or surrogate text anywhere in the .tex (grep for gamm|amplitude|boundar|surrogate|phase|event|coher|hmm|leida returned only a template `\includegraphics` comment line).

## 2. File table

| path | type | mtime / git first-last | what it does | main inputs -> outputs | tag | status |
|---|---|---|---|---|---|---|
| `MS/vdfc_x_age_manuscript.tex` | LaTeX, 473 lines, 25.5 KB | 2026-06-03 / 2026-05-25 .. 2026-06-25 | JNeurosci-style (12 pt, double spaced, line numbers, running head "JNS Manuscript") manuscript skeleton. Authored: title, authors, affiliations, abstract, 2 Intro stub lines | `references.bib` -> `.pdf` | N-VDFC | skeleton; unfinished |
| `MS/vdfc_x_age_manuscript.pdf` (+ .aux .log .fls .fdb_latexmk .synctex.gz; .bbl and .out are 0 bytes) | compiled artefacts | 2026-04-23 / 2026-05-25 | 8-page compile of an EARLIER .tex (does not contain the 06-25 Intro lines). Log: `LaTeX Error: There's no line here to end` at .tex line 125; natbib "Citation `Author2020' undefined" | | | stale build; build junk tracked |
| `MS/references.bib` | BibTeX, 441 B | 2026-04-23 / 2026-05-25 | two DUMMY entries (`Author2018`, `Author2020`, "Journal Name"). No real reference exists | | | placeholder |
| `MS/figures/vdfc_calc.JPG` | JPG 370 KB | 2026-04-23 | Schematic: PSC time series (x axis to ~190 TR) with two sliding windows W, FC(t1), FC(t2), formula `vdFC = 1 - corr[FC(t1),FC(t2)]`. Viewed. Same as thesis Fig 3.4 (the caption, line 867 of `_audit/converted/thesis_final_Swatantra.md`, says 193 TRs, 115 regions, AAL2) | manual composite; the Plotly-style traces have no producing script in the repo | N-VDFC | used in thesis; source UNCERTAIN |
| `MS/figures/vdfc_correlation_age_scatter_empirical_20260404175103.png` and `..._175117.png` | PNG 3.39 MB each, different md5 | 2026-04-04 / 2026-05-25 | 3x3 scatter, median vdFC vs age; rows REST/SMT/MOVIE, cols Short/Medium/Long, red linear fit, "r = ..., p < 0.0001" boxes. Viewed both: identical data and r values, differ only in axis-label font size (second has larger bold axis labels). Corresponds to thesis Fig 4.1 | probable script: `Work/plot_tasks_groups_.ipynb` (see section 3) | N-VDFC | verified (visual) |
| `MS/figures/vdfc_correlation_comparison_InCohEmpir_20260405124726.png` | PNG 148 KB | 2026-04-05 / 2026-05-25 | Bar chart of Spearman rho (age) by window x task x data type (Incoherent / Coherent / Empirical). Viewed. Corresponds to thesis Fig 4.2 | filename stem equals a `savefig` in `Work/plot_tasks_groups_.ipynb` | N-VDFC | verified (visual) |
| `MS/figures/AgeGroupHistograms_movie_short20260405_161758.svg`, `..._movie_long20260405_161954.svg` | SVG (MATLAB, "Qt SVG Document") 58 / 53 KB | 2026-04-05 / 2026-05-25 | vdFC distributions per age group (Young 18-44, Middle 45-65, Old 66-88); rows Empirical / Coherent / Incoherent (movie). SVG text labels read, image not rendered. Thesis Fig 4.8-type figure | `Work/plot_dist_final.m` (writes `AgeGroupHistograms_movie_long<timestamp>.svg`; the `short` variant is the same script with window edited) | N-VDFC | inferred |
| `MS/figures/AgeGroupHistograms_all_tasks_short20260405_162533.svg`, `..._all_tasks_medium20260405_162629.svg` | SVG 60 / 54 KB | 2026-04-05 / 2026-05-25 | same age-group distributions, rows Rest / Movie / SMT, short and medium window. Thesis Fig 4.9 (short) and Supp. S1/S3 (medium) | `Work/plot_dist_final copy.m` (writes `AgeGroupHistograms_all_tasks_long<timestamp>.svg`) | N-VDFC | inferred |
| `ST/science_template.tex/.pdf/.bib/.bbl/.aux/.log/.fls/.fdb_latexmk/.synctex.gz`, `scicite.sty`, `sciencemag.bst`, `example_figure.{eps,ps,png}`, `readme.txt` | AAAS "Science" template v1.0 (2024) | 2026-04-23 / 2026-05-25 | Third-party template. Only edit: first author set to "Swatantra" (line 87). Title still "A simple Science LaTeX template". Unused by the manuscript (the manuscript uses a different, JNeurosci-style preamble) | | SUPPORT | unmodified; delete candidate |

## 3. Pipelines: where each figure comes from

1. **Scatter + Spearman figures (Fig 4.1/4.2):** data CSVs named in `Work/plot_tasks_groups_.ipynb` (read with nbsum, 30 cells, 11 embedded images): `vdfc_central_tendency_all_data_120830032026.csv` (empirical; name decodes to 12:08, 30-03-2026), `..._PR_coherent142304042026.csv` (14:23, 04-04-2026), `..._PR_incoherent124105042026.csv` (12:41, 05-04-2026), all under `C:\Datasets\Main\vdfc_variables\vdfc_results\vdFC_clear_run\` (NOT in repo). The notebook saves `vdfc_correlation_age_scatter_cohrPR_{timestamp}.png` and `vdfc_correlation_comparison_InCohEmpir_{timestamp}.png`. The exact manuscript filename `..._scatter_empirical_<ts>` is not in the current notebook (names were changed later), so the generating cell was overwritten. Notebook git: first 2026-05-25, last 2026-10-22 (mtime 2026-09-14). The PNG dates (04-04/05) precede the CSV-run dates by 1-5 days, consistent.
2. **Age-group distribution SVGs (Fig 4.8/4.9, S1-S3):** MATLAB `Work/plot_dist_final.m` (git 2026-04-05 `76d173f`, last 2026-05-25) and `Work/plot_dist_final copy.m`, which call `dFCwalk-main/BuildAgeGroupHistograms_3Groups.m` (researcher-written, hard-codes Middle = 45-65). Timestamps in the SVG file names (20260405_16xxxx) fall on the commit day.
3. **Schematic:** no script.
4. Upstream of all numbers: `Work/vdfc_extraction_*.m` / `Work/V_dFC_central_tendency_output.m` (other slices).

## 4. Results present (and absent) in this folder

Present (all viewed or label-read by me):
- Fig "age scatter": r(age, median vdFC), Pearson as labelled, p < 0.0001 in all 9 panels. Rest S/M/L = -0.479 / -0.232 / -0.188; SMT = -0.431 / -0.331 / -0.173; Movie = -0.373 / -0.315 / -0.223 (read off `MS/figures/vdfc_correlation_age_scatter_empirical_20260404175117.png`). These equal the numbers in thesis Fig 4.1's caption (r = -0.479 .. -0.173) and the thesis Discussion values (-0.479 rest short, -0.373 movie short, -0.431 SMT short, per `_audit/thesis_digest.md` section 2).
- Fig "Spearman bars": Empirical rho negative in all 9 cells (about -0.48 .. -0.17, read by eye); Coherent negative in all 9 cells (about -0.15 .. -0.48); Incoherent negative in short window (about -0.20 .. -0.25) and POSITIVE in medium and long windows (about +0.14 .. +0.27). This is exactly the pattern in thesis section 5.4 claim 4 (`_audit/thesis_digest.md`).
- Age-group distributions (labels only): Young (18-44), Middle (45-65), Old (66-88).

Absent from this folder although the abstract (and thesis) depend on them: any subnetwork figure (thesis Fig 4.10/4.11), the KS-test group figures (thesis Fig 4.3/4.4), single-window figures (4.5-4.7), the long-window all-tasks distribution (S2). The scripts exist in `Work/` (`plot_vdfc_all_subnetworks*.m`, `plot_subnetwork_dist.m`; ROI-to-network list `Work/AAL2_subnet_sumanda.txt`) but I found no subnetwork result image/CSV anywhere in the repo inventory (outputs go to `C:\Datasets\...`).

## 5. Narrative assignment

- N-VDFC: 100 % (abstract + all figures). No cluster serves GAMM or EVENT.
- The title says "state transitions of brain states", the thesis title says "Characterizing Age-Associated Slowing Down of Speed of Transitions in Brain States" (`_audit/converted/thesis_final_Swatantra.md` lines 1-3). Same study, retitled.

## 6. Comparison with the thesis digest

| Item | Manuscript | Thesis (per `_audit/thesis_digest.md`) | Verdict |
|---|---|---|---|
| Abstract | text lines 170-178 | thesis abstract (lines 13-26 of the converted thesis) | IDENTICAL word for word (including the typo "raised up", "vdFC)" with no space) |
| Narrative | vdFC slows with age across rest/movie/SMT; DMN+FPN more than VN | N-A + N-B | SAME |
| Surrogates | not in text; coherent/incoherent appear in 3 of 8 figure files | section 3.3, 4.1.2, 5.4 | thesis has it, manuscript text does not yet |
| Window definitions, atlas, n, preprocessing | none written (Methods = boilerplate) | section 3.1-3.4 | manuscript missing |
| Event boundaries / segmentation | absent | framed in lit review 2.2 and 5.6, called future work in 5.9 | absent in both as analysis |
| GAMM, BOLD amplitude, SC | absent | absent | absent in both |
| Figure set | 1 schematic + 2 result figs + 4 distribution SVGs | Figs 3.4, 4.1-4.11, S1-S3 | manuscript covers about 1/3 of the thesis figure set; no subnetwork figure |
| Cohort n | not stated | 215 / 215 / 215 | see mismatch below |

Mismatch found while checking (not in the manuscript but relevant to its figures): the KS summary `Work/vdfc_age_group_ks_test_summary.csv` (git 2026-04-08 vintage) lists group sizes n = 220 (Young 18-44), 212 (Middle 45-65), 213 (Old 66-88) for every condition/window (total 645), whereas the thesis says 215 each (section 3.1.5) and the middle range "45-66" there vs "45-65" in the SVG legends and the thesis Fig 4.8/4.9 captions. UNCERTAIN which is right.

Other thesis-vs-figure mismatch: thesis Fig 4.2 caption says "Incoherent (green), Coherent (blue), Empirical (pink)" and "y-axis ranges from -0.6 to 0.2"; the PNG legend is Incoherent = blue, Coherent = green, Empirical = pink, y range about -0.6 to +0.35. The caption colours are swapped relative to the figure in this folder.

## 7. Quantitative / substantive claims in the manuscript and their support

The manuscript abstract contains NO numbers. Results section is empty template text. The only numbers anywhere in the Results/Tables part are template examples ("t(28) = 3.42, p = 0.002", table "Control 100.0 +/- 5.2") and must not be mistaken for findings. Qualitative abstract claims:

| # | Claim (abstract) | Supporting file in repo | Status |
|---|---|---|---|
| 1 | "global, steady slow down of vdFC values with age across all tasks" (rest, movie, SMT) | `MS/figures/vdfc_correlation_age_scatter_empirical_*.png` (9/9 negative, p < 0.0001); thesis Fig 4.1 | **verified** for "slow down across tasks" (linear fits). "Steady" is untested here: GAMM deck 1 slide 8 (`_audit/gamm_slides_digest.md`) reports a NONLINEAR rest trajectory (EDF 2.58, steeper after about 50) vs linear movie/SMT, which tensions with "steady" |
| 2 | "even for movie watching where naturalistic stimuli synchronize brain activity" | same figure, Movie row (r = -0.373 / -0.315 / -0.223) | **verified** (slowing present); the "stimuli synchronize" part is interpretation (thesis 5.3) |
| 3 | "whole brain parcellation" | atlas named nowhere in the manuscript; thesis section 3.1.4 says AAL 115 ROIs but Fig 3.2/3.4 say AAL2 | **inferred**; atlas inconsistency inherited from thesis (UNCERTAIN) |
| 4 | "further zoomed into subnetwork specific dynamics" | scripts exist (`Work/plot_vdfc_all_subnetworks*.m`) but no subnetwork output in repo | **unsupported by outputs in repo** (inferred from scripts + thesis only) |
| 5 | "DMN and FPN show higher levels of slowing than lower-order networks such as VN" | no figure/table in this folder; thesis 4.2 / 5.5 only; thesis p-values (e.g. SMN Y-M SMT p = 3.63e-6) have no output file | **unsupported** (no output file located) |
| 6 | "brain's active network reconstruction changes with age" | interpretation | not a testable claim |
| 7 | Intro stub: "vdFC/dFC has been useful in charactersing in these diseases:" | none; no diseases listed | unfinished sentence |

Not in the abstract/results but implicit in the figure files: coherent/incoherent surrogates reproduce/do-not-reproduce the age effect (verified visually in the Spearman bar chart, see section 4).

## 8. Authorship text

- Authors as typed (.tex lines 113-116): `Swatantra Dhara^{1*}, Suman Saha^{2}, ^{1,3}, Dipanjan Roy^{1,3*}`. The third slot is an EMPTY author (just affiliation markers "1,3") that causes the LaTeX error at line 125. Looks like a deleted/pending third author (UNCERTAIN who).
- Affiliations: (1) School of Artificial Intelligence and Data Science, IIT Jodhpur; (2) School of Electronics Engineering, Vellore Institute of Technology Chennai. Affiliation 3 is commented out, but "3" is still used for Roy.
- Correspondence: Dipanjan Roy, droyr@iitj.ac.in, "Phone: +1-000-000-0000" (placeholder). Dipanjan Roy is the thesis supervisor (`_audit/converted/thesis_final_Swatantra.md` lines 42, 62, 71). Suman Saha is thanked in the thesis acknowledgements (line 90), and "Saha et al., 2026, bioRxiv" is the source of the network figure (line 850).
- Author-contributions text is template ("F.A. and S.A. ..."), funding/acknowledgements are placeholders.
- The GAMM collaborator (Pratika, `Work/Gamm_model_codes_and_presentations/Analysis_by_Pratika/`) and Demian Battaglia (thanked in thesis for explaining vdFC; author of the dFCwalk toolbox used) are NOT in the author list.

## 9. Orphans / dead ends

- `ST/` the whole Science template (unused; manuscript uses JNeurosci-style preamble). `ST/science_template.*` build files are noise.
- `MS/vdfc_x_age_manuscript.bbl` and `.out` (0 bytes), `.fdb_latexmk`, `.fls`, `.synctex.gz`, `.log`, `.aux`: build artefacts tracked in git.
- Two near-duplicate scatter PNGs (3.4 MB each): keep the second (larger axis labels).
- `MS/references.bib`: dummy entries only.
- Journal target ambiguity: folder name says "science_template", the manuscript header comments, running head and checklist say JNeurosci.

## 10. Links to thesis / GAMM

- Supports thesis claims 1, 3 (partly), 4 (surrogates) via the two result figures. Does not touch thesis claims 5-7 (subnetworks, dedifferentiation, biomarker) with any output.
- GAMM: nothing here. The nearest tension is the "steady" wording (deck 1 shows rest is nonlinear) and deck 1/2 disagreement on whether age adds beyond BOLD (see `_audit/gamm_slides_digest.md`). A paper built on this manuscript would not currently address amplitude as a confound, which is the obvious reviewer question.
- Event boundary: thesis 5.6 interprets vdFC as "temporal dedifferentiation and blurring of event structure"; the manuscript does not include this.

## 11. Questions for the researcher

- Is this the intended second paper (the abstract is the thesis abstract)? Target journal: Science-family or JNeurosci?
- Who is the empty third author slot? Should Pratika/Battaglia be authors? Is Suman Saha the data provider (the thesis cites Saha et al. 2026 bioRxiv for the network figure)?
- Which exact data version produced the manuscript figures (CSV `...120830032026` of 30-03-2026 = n 645)? The GAMM decks use n = 632 and 542. Is the paper meant to use 645?
- Cohort sizes: 215/215/215 (thesis) vs 220/212/213 (KS CSV); middle range 45-65 or 45-66?
- Where are the subnetwork result files behind the "DMN/FPN > VN" claim?
- Will GAMM/BOLD-amplitude control be merged into this paper or kept separate?
- Is the Intro stub ("these diseases") meant to motivate a clinical angle (vdFC as biomarker, thesis 5.7)?
