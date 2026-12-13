# insideout/ (written by the main session)

## 1. Overview
12 files outside `.git` (about 210 KB), mtimes 2026-08-28. The main repo records it only as an embedded-repo gitlink (mode 160000, commit `cee0b59`, added in `9c7f62a` 2026-10-22) with **no `.gitmodules` entry**, so its files are not part of the main repo. A **clone of a third-party repo**: `origin https://github.com/decolab/insideout.git` (5 commits, all by Gustavo Deco, 2022-04-14). No local modifications (`git diff` and untracked-file list empty). README: "Matlab code for Deco et al paper in Communications Biology" (non-reversibility / arrow of time of ECoG in non-human primates; supplementary human HCP and sleep data). Files: `FCchronosBlock_Monkey1.m`, `FCchronosBlock_Monkey_FCtau_Hierarchy.m`, `FCchronosBlock_HCP.m`, `FCchronosBlock_SleepAAL.m`, `GCchronos_Monkey.m`, `FCcomparisons_sig.m`, `Violin.m`, `violinplot.m`, `granger.m`, `logdet.m`, `LICENSE`, `README.md`.

## 2. Reading
- No script of the researcher references it (grep for insideout / FCchronos / reversibility / arrow of time outside `insideout/` and `Leida/` returns nothing).
- Tag: SUPPORT (reference code), possibly a **planned future direction**: time-irreversibility of dFC across age/tasks. Status: cloned 2026-08-28, no use yet.

## 3. Links to thesis / GAMM
None. The thesis does not mention it. UNCERTAIN whether the Aug 2026 clone relates to the `codeforproject2/run_temporal_dynamics.m` or `Work/recreate_figure2_angular_stability.m` work from Sep 2026.

## 4. Questions for the researcher
- Why was this cloned: planned analysis, or reading?
