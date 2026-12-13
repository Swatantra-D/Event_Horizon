"""Check abstract.tex against the OHBM 2027 limits and against the analysis outputs.

* title <= 150 characters, plain text
* Introduction + Methods + Results + Conclusion + figure captions <= 650 words
* <= 2 figures, each <= 1000 px per side and <= 2 MB; <= 5 references
* every claim in the text that is not a printed number is checked against the result CSVs
Writes abstract_plaintext.txt (macros expanded) for pasting into the submission form.

Run with the natem311 env:  python -I check_abstract.py
"""
import re
import sys
from pathlib import Path

import pandas as pd
from PIL import Image

HERE = Path(__file__).resolve().parent
ROOT = HERE.parent
NC = ROOT / "results" / "network_comparison"
tex = (HERE / "abstract.tex").read_text(encoding="utf-8")
macros = {}
for _f in ["numbers.tex", "numbers_wholebrain.tex"]:
    macros.update(re.findall(r"\\newcommand\{\\(\w+)\}\{(.*)\}\s*$", (HERE / _f).read_text(encoding="utf-8"), re.M))
macros["pending"] = "[[pending]]"
SUP = str.maketrans("0123456789,", "⁰¹²³⁴⁵⁶⁷⁸⁹˒")


def plain(s):
    s = re.sub(r"(?<!\\)%.*", "", s)                                  # comments
    for _ in range(3):
        s = re.sub(r"\\([A-Za-z]+)(\{\})?", lambda m: macros.get(m.group(1), m.group(0)), s)
    s = re.sub(r"\$([0-9.]+)\\times10\^\{(-?\d+)\}\$", lambda m: f"{m.group(1)}×10^{m.group(2)}", s)
    s = re.sub(r"\$<10\^\{(-?\d+)\}\$", lambda m: f"<10^{m.group(1)}", s)
    rep = {r"$-$": "−", r"$\rho$": "ρ", r"$\chi^2$": "χ²", r"$\times$": "×", r"$\Delta\rho$": "Δρ",
           r"$p \le$": "p ≤", r"$q \le$": "q ≤", r"$p$": "p", r"$q$": "q", "``": "“", "''": "”", "--": "–", r"\%": "%", "~": " "}
    for a, b in rep.items():
        s = s.replace(a, b)
    s = re.sub(r"\\textsuperscript\{([^}]*)\}", lambda m: m.group(1).translate(SUP), s)
    s = re.sub(r"\\(textbf|textit|verify|caption\*)\{", "", s)
    s = re.sub(r"\\section\*\{([^}]*)\}", r"\n\1\n", s)
    s = re.sub(r"\\begin\{figure\}(\[h\])?|\\end\{figure\}|\\centering|\\includegraphics\[[^]]*\]\{[^}]*\}", "", s)
    s = s.replace("{", "").replace("}", "")
    return re.sub(r"[ \t]+", " ", s)


title = plain(re.search(r"%% TITLE\n\{\\Large\\bfseries (.*)\\par\}", tex).group(1)).strip()
body_tex = re.search(r"%% BEGIN-COUNT(.*)%% END-COUNT", tex, re.S).group(1)
sections = {}
for name in ["Introduction", "Methods", "Results", "Conclusion"]:
    m = re.search(r"\\section\*\{" + name + r"\}(.*?)(?=\\section\*|\\begin\{figure\})", body_tex, re.S)
    sections[name] = plain(m.group(1)).strip()
captions = [plain(c).strip() for c in re.findall(r"%% BEGIN-CAPTION(.*?)%% END-CAPTION", body_tex, re.S)]
refs = re.findall(r"\\item (.*)", re.search(r"%% BEGIN-REFS(.*)%% END-REFS", tex, re.S).group(1))
figs = re.findall(r"\\includegraphics\[[^]]*\]\{([^}]*)\}", tex)

counts = {k: len(v.split()) for k, v in sections.items()}
counts["Figure captions"] = sum(len(c.split()) for c in captions)
total = sum(counts.values())
problems = []
if len(title) > 150:
    problems.append(f"title has {len(title)} characters (> 150)")
if re.search(r"[^A-Za-z0-9 ,.:;()'\-]", title) or title.isupper():
    problems.append("title has special characters or is all caps")
if total > 650:
    problems.append(f"{total} words (> 650)")
if len(refs) > 5:
    problems.append(f"{len(refs)} references (> 5)")
if len(figs) > 2:
    problems.append(f"{len(figs)} figures (> 2)")
for f in figs:
    fp = (HERE / f).resolve()
    w, h = Image.open(fp).size
    mb = fp.stat().st_size / 2 ** 20
    if max(w, h) > 1000 or mb > 2:
        problems.append(f"{fp.name}: {w}x{h} px, {mb:.2f} MB (limit 1000 px, 2 MB)")
cited = [int(x) for x in re.findall(r"\\textsuperscript\{(\d+)\}", body_tex)]
first_cites = list(dict.fromkeys(cited))
if first_cites != sorted(first_cites) or set(first_cites) != set(range(1, len(refs) + 1)):
    problems.append(f"references not cited in order 1..{len(refs)}: {first_cites}")
pending = sum(v.count("[[pending]]") for v in sections.values()) + sum(c.count("[[pending]]") for c in captions)

# ---- claims made in words, checked against the outputs (main bin = Medium; Short/Long robustness)
MAIN = "Medium"
rho_all = pd.read_csv(NC / "network_age_rho_bootstrap.csv")
omni = pd.read_csv(NC / "omnibus_heterogeneity_wald.csv")
tmod = pd.read_csv(NC / "task_modulation.csv")
lmm = pd.read_csv(NC / "lmm_age_by_network.csv")
conc = pd.read_csv(NC / "rank_concordance_kendall_w.csv").set_index("window_bin")
pairs = pd.read_csv(NC / "pairwise_network_differences.csv")
rho = rho_all[rho_all.window_bin == MAIN]
claims = []
rank = rho.assign(r=rho.groupby("task").rho.rank()).set_index(["task", "network"]).r
nonneg = set(map(tuple, rho[rho.rho_ci_high >= 0][["task", "network"]].to_numpy()))
claims.append(("exceptions to slowing = FPN and visual in movie, FPN in SMT",
               nonneg == {("movie", "FPN"), ("movie", "VN"), ("smt", "FPN")}))
claims.append(("networks differ in every task", bool((omni[omni.window_bin == MAIN].p < 0.05).all())))
claims.append(("SMN slows most at rest and in SMT", rank[("rest", "SMN")] == 1 and rank[("smt", "SMN")] == 1))
mvr = rho[rho.task == "movie"].set_index("network").rho
pm = pairs[(pairs.window_bin == MAIN) & (pairs.task == "movie")
           & (pairs.network_a.isin(["SMN", "Subcort"])) & (pairs.network_b.isin(["SMN", "Subcort"]))]
claims.append(("SMN tied with subcortical in movie (top two, |delta rho| < 0.01, pairwise q >= 0.05)",
               set(mvr.nsmallest(2).index) == {"SMN", "Subcort"} and abs(mvr["SMN"] - mvr["Subcort"]) < 0.01
               and bool((pm.p_fdr >= 0.05).all())))
pct = rho.set_index(["task", "network"]).pct_change_old_vs_young
claims.append(("network ranking consistent across tasks", conc.loc[MAIN, "p_perm"] < 0.05))
tm = tmod[tmod.window_bin == MAIN]
mv = tm[tm.contrast == "movie-rest"].set_index("network")
sm = tm[tm.contrast == "smt-rest"].set_index("network")
claims.append(("movie removes FPN and visual age effect", all(mv.loc[n, "delta_rho"] > 0 and mv.loc[n, "p_fdr"] < 0.05
                                                              and ("movie", n) in nonneg for n in ["FPN", "VN"])))
claims.append(("SMN effect does not weaken in movie", mv.loc["SMN", "p_fdr"] >= 0.05))
claims.append(("SMN effect grows in SMT", sm.loc["SMN", "delta_rho"] < 0 and sm.loc["SMN", "p_fdr"] < 0.05))
for b in ["Short", "Long"]:
    rb = rho_all[rho_all.window_bin == b]
    mr = rb.assign(r=rb.groupby("task").rho.rank()).groupby("network").r.mean()
    claims.append((f"{b}: networks differ in every task", bool((omni[omni.window_bin == b].p < 0.05).all())))
    claims.append((f"{b}: SMN ranks first on average", mr.idxmin() == "SMN" and (mr == mr.min()).sum() == 1))
mr = rho.assign(r=rho.groupby("task").rho.rank()).groupby("network").r.mean()
claims.append(("Medium: SMN ranks first on average (conclusion: every window length)", mr.idxmin() == "SMN"))
wb = pd.read_csv(ROOT / "results" / "whole_brain" / "whole_brain_age_effects.csv")
wbm = wb[wb.window_bin == MAIN]
claims.append(("whole brain slows with age in every task (CI below 0)", bool((wbm.rho_ci_high < 0).all())))
claims.append(("whole brain young vs old significant in every task", bool((wbm.pFDR_Young_vs_Old < 0.05).all())))
claims.append(("older adults shifted to lower vdFC (Old median < Young median, every task)",
               bool((wbm.median_Old < wbm.median_Young).all())))
null_csv = NC / "size_null_summary.csv"
if null_csv.exists():
    ns = pd.read_csv(null_csv)
    if MAIN not in set(ns.window_bin):
        problems.append(f"size-matched null for {MAIN} not available yet")
    else:
        real = ns[(ns.kind == "real_vs_null") & (ns.window_bin == MAIN)].set_index(["task", "network"])
        sizes = real.xs("rest", level="task")["size"]
        claims.append(("SMN is one of the smallest networks", sizes["SMN"] == sizes.min()))
        claims.append(("SMN slows more than >= 97.5% of equal-size random sets in every task",
                       bool((real.xs("SMN", level="network").frac_null_more_negative <= 0.025).all())))
else:
    problems.append("size_null_summary.csv missing")
for c, ok in claims:
    if not ok:
        problems.append(f"claim not supported: {c}")

# ---- plain-text export
out = [title, "", "[[Authors: enter in form]]", ""]
for k, v in sections.items():
    out += [k.upper(), re.sub(r"\s*\n\s*", " ", v), ""]
for c in captions:
    out += ["FIGURE CAPTION", re.sub(r"\s*\n\s*", " ", c), ""]
out += ["REFERENCES"] + [f"{i}. {plain(r).strip()}" for i, r in enumerate(refs, 1)]
(HERE / "abstract_plaintext.txt").write_text("\n".join(out) + "\n", encoding="utf-8")

print(f"Title ({len(title)} chars): {title}")
for k, v in counts.items():
    print(f"  {k:16s} {v:4d} words")
print(f"  {'TOTAL':16s} {total:4d} / 650")
print(f"References: {len(refs)} / 5 | Figures: {len(figs)} / 2 | pending placeholders in counted text: {pending}")
for c, ok in claims:
    print(f"  [{'ok' if ok else 'FAIL'}] {c}")
print("PROBLEMS:" if problems else "All checks passed.")
for p in problems:
    print("  -", p)
sys.exit(1 if problems else 0)
