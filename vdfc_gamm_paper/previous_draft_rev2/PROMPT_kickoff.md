Session prompts for running the vDFC paper pipeline in Claude Code.
Start each session from the project root. Run /clear between sessions.

--- Session 1: inventory and decisions ---------------------------------------

We are building the analysis pipeline for the vDFC lifespan paper. The full specification is @SPEC.md. Raw data are in `data/raw/`; earlier scripts are in `reference_code/`.

Do not write analysis code in this session.
1. Check that every file in SPEC.md §3 is in `data/raw/` with the described columns. Report anything missing or different.
2. Ask me every [DECIDE] and [FILL IN] item in SPEC.md, multiple choice where possible, and record my answers in `reports/decision_log.md` and `config/config.yml`.
3. Propose the plan for M0–M9: which reference scripts you will reuse, output files, and estimated run time. Wait for my approval.

--- Session 2: M0 and M1 -------------------------------------------------------

Following @SPEC.md §6, implement M0 (data assembly and QC) and M1 (states and windows).
Show me `results/qc/qc_report.md` and stop. I will confirm the Ns before we continue. Commit after each module.

--- Session 3: M2 and M3 -------------------------------------------------------

Following @SPEC.md §6, implement M2 (raw ageing) and M3 (motion).
Then run `Rscript tests/check_reference.R` and show me the full output. The motion_linear values must pass; if any fail, stop and find out why. Do not edit reference values or tolerances. Commit after each module.

--- Session 4: M4 and M5 -------------------------------------------------------

Following @SPEC.md §6, implement M4 (decomposition, including figure F4 and the GAMM staircase) and M5 (BOLD amplitude).
Run `Rscript tests/check_reference.R` and show me the full output; everything must pass. Show me F4. Commit after each module.

--- Session 5: M6 to M8 --------------------------------------------------------

Following @SPEC.md §6, implement M6 (what survives), M7 (robustness) and M8 (cognition, only if decision_log.md says keep).
Report the confirmatory tests from SPEC.md §2 with FDR-corrected p-values. Commit after each module.

--- Session 6: report and freeze ----------------------------------------------

Following @SPEC.md §6 M9, generate all figures, tables, `results.json`, `methods.md`, `results_summary.md` and an updated `decision_log.md`.
Then run `Rscript R/run_all.R` from a clean clone and `Rscript tests/check_reference.R`, show me both outputs, and tag `results-freeze-v1`.
Finish by showing me `reports/results_summary.md` and anything unexpected. If the motion-adjusted age effect is close to zero, say so plainly.
