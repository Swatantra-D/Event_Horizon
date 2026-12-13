# vDFC lifespan GAMM paper

Analysis pipeline for a paper on window-based velocity of dynamic functional connectivity (vDFC) across rest, movie and a sensorimotor task in Cam-CAN (≈650 adults, 18–88), and on how much head motion and BOLD amplitude explain its age effect. The full specification is `SPEC.md` (v2): read the relevant section before working on a module.

Primary analysis: HCP-360 (dswau pipeline), Medium window, median vDFC (SD secondary), runs with >20% ART outliers dropped. Out of scope: phase-based vDFC and structural connectivity.

# Commands
- Run everything: `Rscript R/run_all.R`
- Run one module: `Rscript R/05_decomposition.R` (scripts numbered in run order)
- Reference check (a module is not done until it passes): `Rscript tests/check_reference.R`
- Boosting comparison: `python3 python/ml_compare.py`

# Data gotchas
- `data/raw/` is read-only. Never edit or overwrite a raw file.
- Strip `sub-` from IDs before joining. FD is task-specific: pair each task's vDFC with that task's FD column.
- Sex comes from the Schaefer-400 (28 Sep) vDFC file, never from `vdfc_mean_short_with_BOLD_amp.csv`.
- Drop runs with vDFC ≤ 1e-10 and report how many.
- Do not use `vdfc_central_tendency_scf400_dswau_2026-09-18_*.csv` (corrupt export).
- BOLD amplitudes come from the old processing run unless dswau values are supplied; flag this wherever BOLD is used.
- Exclusion rule names are fixed: `all_runs`, `drop_runs_gt20pct` (primary), `drop_people_gt20pct`.

# Conventions
- All paths and analysis choices live in `config/config.yml`; scripts read them from there.
- Outcome is `log(vDFC)`; report effects as % change from age 20 to 80.
- ML fits to compare models, REML to report; simultaneous bands for "where is it significant"; bootstrap and permute participants, not runs.
- No numbers typed into figures or text: everything comes from `results/`.
- `set.seed(42)` at the top of every script. Commit after each module.

# Working rules
- Items marked [DECIDE] or [FILL IN] in SPEC.md: ask, never guess.
- If a result contradicts SPEC.md or the reference check fails, stop and report. Never change reference values or tolerances.
- Label exploratory results as exploratory. Do not tune choices to make an age effect appear or disappear.
