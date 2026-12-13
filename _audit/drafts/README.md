# Drafts: index

Four partial drafts in JNeurosci style (shared preamble `common/jn_preamble.tex`, shared bibliography `common/references_all.bib`). **Red `[[ … ]]` text in every file says what should be written, decided or verified.** Each folder holds the `.tex`, the compiled `.pdf`, its figures, and the script that generates its tables where applicable. Build: `pdflatex` → `bibtex` → `pdflatex` ×2 inside the folder.

| # | Draft | Folder | PDF | State | Evidence base |
|---|---|---|---|---|---|
| 1 | **GAMM paper**: how BOLD amplitude and age relate to vDFC (Glasser, medium timescale in the main text) | `gamm_main_paper/` | 26 pp | **most complete**: Introduction, Methods, Results, Discussion, Limitations written; placeholders for Question 1 at the medium timescale, BOLD-amplitude definition, subject counts, hypotheses, authors | deck-2 slides (542 participants, reprocessed data), `camcan-vdfc-aging` code, my linear-effect check |
| 2 | **vDFC: surrogates, networks, meta-connectivity** | `paper2_vdfc_surrogates_subnetworks/` | 18 pp | Introduction, Methods, Results (correlations, surrogates, KS, seven networks) and Discussion framework written from **verified outputs**; meta-connectivity is empty | thesis-lineage (AAL-115, 645 participants); all numbers reproduce from files in `C:\Datasets\Main` and `Work/` |
| 3 | **Structural connectivity extension** | `paper3_sc_extension/` | 8 pp | **skeleton**: guidance for every section; preliminary (outdated) results and figures from the 632-participant analysis, clearly marked | deck-1 slides 16–19; Pratika's scripts |
| 4 | **Event boundaries / posterior-medial network** | `paper4_event_boundary/` | 10 pp | Introduction, Methods written; Results = preliminary notebook numbers plus a box of issues that must be fixed; no figures exist | notebooks in `Work/`, lab notes in `Log_notebooks/`, thesis literature review |

## What each draft still needs (the first things to write)

**1. GAMM paper** (`gamm_main_paper/draft_notes.md` has the full list and a 14-point checklist)
- BOLD → vDFC at the **medium** timescale (only the short timescale exists); run `analysis/gamm_age_beyond_bold_template.R` on the co-lead author's table: it also gives adjusted vs unadjusted age effects on the same participants, which decides the Question-2 message.
- BOLD-amplitude definition, final subject counts and exclusions, SMT preprocessing, hypotheses, authors, figures regenerated in publication style.
- Decide which test supports which sentence (model-comparison ANOVA vs smooth-term test vs compareML; they disagree for the common age effect).

**2. Surrogates / networks / meta-connectivity**
- **Data decision**: thesis-lineage (as drafted) or the reprocessed data (surrogates and subnetwork vDFC would be recomputed).
- Surrogates: many realisations with a seed (a second incoherent run changed the rest result: −0.073 vs −0.251 at the short timescale).
- Networks: fix the overlapping ROI assignments, add effect sizes, state the test and the correction (Bonferroni vs BH-FDR; rank-sum vs KS).
- Meta-connectivity: define, analyse, write (no results exist).

**3. Structural connectivity**: SC provenance and processing, definitions of the three summaries, re-run on the final participants, then write Results and Discussion at the strength the data support (the preliminary effect was marginal: ΔAIC ≤ 1.3).

**4. Event boundaries**: correct for multiple comparisons, replace the hand-picked non-boundary windows, drop or redo the invalid entropy and time-course analyses, resolve region index 2, save outputs, implement the hippocampus–PM-network analysis if wanted.

## Rules followed

- Numbers come from files (cited in each folder) or were recomputed by me from files; none were invented.
- References come only from your thesis reference list and the GAMM deck notes, with **author initials exactly as printed there**. *Correction made during this session:* my first bibliography had full first names, which were not in your list and came from memory; I replaced them with the printed initials in `common/references_all.bib` and `gamm_main_paper/references.bib`. References not in the list (Glasser, Desikan–Killiany, Arbabyazd et al., Hindriks et al., the 2021 PM-network paper, structure–function literature) are `[[CITE]]` placeholders.
- Statements about what cited papers show were carried over from your thesis literature review and are flagged as **unverified**.
- Drafts 2 and 4 adapt text from your thesis; check your institution's policy on reusing thesis text in papers.
- Figures are the existing images (dark-theme slide panels, thesis-era panels); they must be regenerated in publication style.
- Sensitive items: none of the drafts contains participant-level data; they contain aggregate statistics only.
