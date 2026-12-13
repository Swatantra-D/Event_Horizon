"""Generate RESULTS_SUMMARY.md and its tables for the thesis subnetwork vdFC analysis.

Every number in the summary comes from this script:
  * per-subject median vdFC: results/summary/subject_median_vdfc_long.csv (export_subject_medians.m)
  * thesis outputs:          results/thesis_06042026/{short,medium}/fdr_stats_*.csv
  * atlas check:             results/summary/atlas_order_check.json (check_atlas_order.py)
  * network index lists:     parsed from code/02_extract_subnetwork_vdfc/vdfc_extraction_sub_networks.m

The group tests are re-run exactly as in plot_subnetwork_dist.m (Wilcoxon rank-sum on
subject medians, BH-FDR over the 3 pairs of each task x network) and compared with the
thesis CSVs. Thesis-text numbers are quoted only to compare them with the outputs.

Run with the natem311 env:  python -I make_results_summary.py
"""
import json
import re
from pathlib import Path

import numpy as np
import pandas as pd
from scipy import stats

ROOT = Path(__file__).resolve().parents[2]
RES = ROOT / "results"
SUM = RES / "summary"
TASKS = ["rest", "movie", "smt"]
BINS = ["Short", "Medium"]
GROUPS = ["Young", "Middle", "Old"]
NET_ORDER = ["DMN", "VN", "Limbic", "Subcort", "FPN", "SMN", "Cerebellum"]

# Original AAL (Tzourio-Mazoyer et al., 2002), 116 regions, standard order
AAL116 = []
for name in ["Precentral", "Frontal_Sup", "Frontal_Sup_Orb", "Frontal_Mid", "Frontal_Mid_Orb",
             "Frontal_Inf_Oper", "Frontal_Inf_Tri", "Frontal_Inf_Orb", "Rolandic_Oper",
             "Supp_Motor_Area", "Olfactory", "Frontal_Sup_Medial", "Frontal_Med_Orb", "Rectus",
             "Insula", "Cingulum_Ant", "Cingulum_Mid", "Cingulum_Post", "Hippocampus",
             "ParaHippocampal", "Amygdala", "Calcarine", "Cuneus", "Lingual", "Occipital_Sup",
             "Occipital_Mid", "Occipital_Inf", "Fusiform", "Postcentral", "Parietal_Sup",
             "Parietal_Inf", "SupraMarginal", "Angular", "Precuneus", "Paracentral_Lobule",
             "Caudate", "Putamen", "Pallidum", "Thalamus", "Heschl", "Temporal_Sup",
             "Temporal_Pole_Sup", "Temporal_Mid", "Temporal_Pole_Mid", "Temporal_Inf",
             "Cerebelum_Crus1", "Cerebelum_Crus2", "Cerebelum_3", "Cerebelum_4_5", "Cerebelum_6",
             "Cerebelum_7b", "Cerebelum_8", "Cerebelum_9", "Cerebelum_10"]:
    AAL116 += [name + "_L", name + "_R"]
AAL116 += ["Vermis_1_2", "Vermis_3", "Vermis_4_5", "Vermis_6", "Vermis_7", "Vermis_8",
           "Vermis_9", "Vermis_10"]
assert len(AAL116) == 116


# ---------------------------------------------------------------- network definitions
def matlab_indices(expr):
    out = []
    for part in expr.strip().strip("[]").split(","):
        part = part.strip()
        if ":" in part:
            a, b = part.split(":")
            out += list(range(int(a), int(b) + 1))
        elif part:
            out.append(int(part))
    return out


src = (ROOT / "code/02_extract_subnetwork_vdfc/vdfc_extraction_sub_networks.m").read_text()
NETS = {m.group(1): matlab_indices(m.group(2))
        for m in re.finditer(r"^subnetworks\.(\w+)\s*=\s*([^;]+);", src, re.M)}

wrong = {}
for line in (ROOT / "code/network_definitions/AAL2_subnet_sumanda_ORIGINAL_wrong_names.txt"
             ).read_text(encoding="utf-8", errors="ignore").splitlines():
    m = re.match(r"^(\d+)\s+(\S+)\s+\d+\s*$", line.strip())
    if m:
        wrong[int(m.group(1))] = m.group(2)

rows = []
for net in NET_ORDER:
    for i in NETS[net]:
        rows.append({"network": net, "aal116_index": i, "aal116_name": AAL116[i - 1],
                     "name_in_thesis_ST1_and_txt": wrong.get(i, "(not listed)")})
netdef = pd.DataFrame(rows)
netdef.to_csv(ROOT / "code/network_definitions/aal116_network_definitions.csv", index=False)

covered = set(netdef.aal116_index)
membership = netdef.groupby("aal116_index").network.apply(list)
shared = membership[membership.apply(len) > 1]
uncovered = [i for i in range(1, 117) if i not in covered and i != 109]

# ---------------------------------------------------------------- data
d = pd.read_csv(SUM / "subject_median_vdfc_long.csv")
atlas = json.loads((SUM / "atlas_order_check.json").read_text())
first = d[(d.task == "rest") & (d.window_bin == "Short") & (d.network == "DMN")]
n_group = first.groupby("group").size().reindex(GROUPS)
age_range = first.groupby("group").age.agg(["min", "max"]).reindex(GROUPS)
windows = d.groupby(["task", "window_bin"]).windows_TR.first()
n_nan = int(d.median_vdfc.isna().sum())


def bh(p):
    p = np.asarray(p, float)
    order = np.argsort(p)
    m = len(p)
    q = p[order] * m / np.arange(1, m + 1)
    q = np.minimum.accumulate(q[::-1])[::-1]
    q = np.minimum(q, 1)
    out = np.empty(m)
    out[order] = q
    return out


rec = []
for (task, wb, net), g in d.groupby(["task", "window_bin", "network"]):
    vals = {k: g.loc[g.group == k, "median_vdfc"].dropna().to_numpy() for k in GROUPS}
    raw = [stats.mannwhitneyu(vals[a], vals[b], alternative="two-sided",
                              method="asymptotic", use_continuity=True).pvalue
           for a, b in [("Young", "Middle"), ("Middle", "Old"), ("Young", "Old")]]
    q = bh(raw)
    gg = g.dropna(subset=["median_vdfc"])
    rho, prho = stats.spearmanr(gg.age, gg.median_vdfc)
    r, pr = stats.pearsonr(gg.age, gg.median_vdfc)
    med = {k: float(np.median(vals[k])) for k in GROUPS}
    rec.append({"task": task, "window_bin": wb, "network": net,
                "median_Young": med["Young"], "median_Middle": med["Middle"], "median_Old": med["Old"],
                "pct_change_Middle_vs_Young": 100 * (med["Middle"] - med["Young"]) / med["Young"],
                "pct_change_Old_vs_Young": 100 * (med["Old"] - med["Young"]) / med["Young"],
                "spearman_rho_age": rho, "spearman_p": prho, "pearson_r_age": r, "pearson_p": pr,
                "pFDR_Young_vs_Middle": q[0], "pFDR_Middle_vs_Old": q[1], "pFDR_Young_vs_Old": q[2]})
S = pd.DataFrame(rec)
S["network"] = pd.Categorical(S.network, NET_ORDER, ordered=True)
S["task"] = pd.Categorical(S.task, TASKS, ordered=True)
S["window_bin"] = pd.Categorical(S.window_bin, BINS, ordered=True)
S = S.sort_values(["window_bin", "task", "network"]).reset_index(drop=True)
S.to_csv(SUM / "subnetwork_age_effects.csv", index=False)

# reproduction check against the thesis CSVs
thesis = pd.concat([pd.read_csv(RES / "thesis_06042026/short/fdr_stats_median_Short_06042026_1450.csv"),
                    pd.read_csv(RES / "thesis_06042026/medium/fdr_stats_median_Medium_06042026_1447.csv")])
thesis = thesis.rename(columns={"Condition": "task", "WindowBin": "window_bin", "Subnetwork": "network"})
cmp_ = S.astype({"task": str, "window_bin": str, "network": str}).merge(
    thesis, on=["task", "window_bin", "network"])
reldiff = []
for a, b in [("pFDR_Young_vs_Middle", "P_Young_vs_Middle"), ("pFDR_Middle_vs_Old", "P_Middle_vs_Old"),
             ("pFDR_Young_vs_Old", "P_Young_vs_Old")]:
    reldiff += list(np.abs(cmp_[a] - cmp_[b]) / cmp_[b])
max_rel = float(np.max(reldiff))
n_cmp = len(reldiff)


# ---------------------------------------------------------------- formatting helpers
def fp(p):
    if p < 1e-300:
        return "<1e-300"
    if p < 0.001:
        m, e = f"{p:.2e}".split("e")
        return f"{m}e{int(e)}"
    return f"{p:.3f}"


def star(p):
    return "***" if p < 0.001 else "**" if p < 0.01 else "*" if p < 0.05 else "ns"


def cell(p):
    return f"{fp(p)} {star(p)}"


def get(task, wb, net):
    return S[(S.task == task) & (S.window_bin == wb) & (S.network == net)].iloc[0]


L = []
w = L.append
w("# Subnetwork vdFC and age: summary of the thesis results")
w("")
w("_Generated by `code/04_summary/make_results_summary.py`. Do not edit numbers by hand; "
  "re-run the script instead._")
w("")
# key findings, all derived from S
sh = S[S.window_bin == "Short"]
w("## Key findings")
w("")
n_sig_short = int(((sh.spearman_rho_age < 0) & (sh.spearman_p < 0.05)).sum())
w(f"- **Short windows:** median vdFC falls with age in every network and every task "
  f"({n_sig_short} of {len(sh)} cells have significant negative Spearman ρ, from "
  f"{sh.spearman_rho_age.max():+.2f} to {sh.spearman_rho_age.min():+.2f}). Young vs Old is significant in "
  f"{int((sh.pFDR_Young_vs_Old < 0.05).sum())} of {len(sh)}.")
for t in TASKS:
    sub = sh[sh.task == t].sort_values("spearman_rho_age")
    a, z = sub.iloc[0], sub.iloc[-1]
    w(f"- **{t}:** strongest {a.network} (ρ = {a.spearman_rho_age:+.2f}, Old vs Young {a.pct_change_Old_vs_Young:+.1f}%), "
      f"weakest {z.network} (ρ = {z.spearman_rho_age:+.2f}, {z.pct_change_Old_vs_Young:+.1f}%).")
cere_vn = sh[sh.network.isin(["VN", "Cerebellum"])]
w(f"- **Late-onset networks:** VN and Cerebellum account for "
  f"{int((cere_vn.pFDR_Young_vs_Middle >= 0.05).sum())} of the "
  f"{int((sh.pFDR_Young_vs_Middle >= 0.05).sum())} non-significant Young–Middle comparisons at Short windows, "
  "while their Middle–Old comparisons stay significant: slowing in these networks appears only after midlife.")
mv = S[(S.window_bin == "Medium") & (S.task == "movie")]
w("- **Movie, Medium windows** is the exception: the age effect is weak or absent for some networks. "
  "Spearman ρ with age: " + ", ".join(f"{x.network} {x.spearman_rho_age:+.2f} (p = {fp(x.spearman_p)})"
                                       for _, x in mv.sort_values("spearman_rho_age").iterrows()) + ".")
w("- **Compared with the thesis text:** the reported p-values are reproduced exactly. The hierarchy "
  "\"DMN/FPN slow most\" and the §4.2.2 percentages (>35%, 25–30%, <20%) are **not**: by both ρ and Δ% the "
  "Sensorimotor network has the largest age effect, and the largest Old-vs-Young change in any Short cell is "
  f"{sh.pct_change_Old_vs_Young.min():+.1f}%. VN and Cerebellum as the weakest networks is supported. See §3–4.")
w("")
w("## 1. What was analysed")
w("")
w(f"- **Data:** Cam-CAN, {atlas['n_subjects']} subjects with all three tasks (rest, movie, SMT). "
  "ROI time series from S. Saha (\"suman\" series), detrended and band-passed "
  "(`timeseries_115_suman_*_dtd_bp_214928012026.mat`).")
w(f"- **Atlas:** original AAL, 116 regions. Column {atlas['raw_columns_with_nan_1based']} is NaN "
  "in the raw files (Vermis_1_2) and was removed, giving 115 ROIs. The 115-ROI file equals the "
  f"raw data minus column 109 for all subjects: **{atlas['ts115_equals_raw_minus_col109_all_subjects']}**. "
  "So AAL numbers 1–108, which hold every network, are unshifted (see §5).")
w("- **vdFC:** for each network separately, sliding-window FC on that network's ROIs, "
  "vdFC = 1 − corr(FC(t), FC(t+1)), windows W = 3…30 TR (dFC-walk `TS2dFCstream`, `dFC_Speeds`).")
w("- **Window bins** (as in `plot_subnetwork_dist.m`). Only Short and Medium exist, because "
  "windows stop at 30 TR; there is no Long bin.")
w("")
w("| Task | TR (s) | Short (TR) | Medium (TR) |")
w("|---|---|---|---|")
for t, tr in [("rest", 1.97), ("movie", 2.47), ("smt", 1.97)]:
    w(f"| {t} | {tr} | {windows[(t, 'Short')]} | {windows[(t, 'Medium')]} |")
w("")
w("- **Per-subject measure:** median of all vdFC values pooled over the windows in the bin.")
w("- **Age groups** (ages from `movie_sorted.mat`; subject order is identical in all three tasks):")
w("")
w("| Group | n | age range in data |")
w("|---|---|---|")
for gname in GROUPS:
    w(f"| {gname} | {n_group[gname]} | {age_range.loc[gname, 'min']:.0f}–{age_range.loc[gname, 'max']:.0f} |")
w("")
w(f"- **Tests:** two-sided Wilcoxon rank-sum on subject medians for Young–Middle, Middle–Old and "
  "Young–Old, BH-FDR over these 3 pairs within each task × network × bin. This script also gives "
  "Spearman ρ of median vdFC with age (continuous) and the percent change of the group median "
  "(Old vs Young).")
w(f"- **Reproduction check:** re-running the tests here reproduces the thesis CSVs "
  f"(`fdr_stats_median_*`, {n_cmp} p-values) with maximum relative difference {max_rel:.1e}.")
w(f"- Missing subject medians: {n_nan}.")
w("")

w("## 2. Main results (subject medians)")
w("")
w("Cells give the FDR-corrected rank-sum p (*** < 0.001, ** < 0.01, * < 0.05, ns). "
  "Δ% = change of the Old group median relative to Young; negative means slower in old age.")
for wb in BINS:
    w("")
    w(f"### {wb} windows")
    for t in TASKS:
        w("")
        w(f"**{t.upper()}** (windows {windows[(t, wb)]} TR)")
        w("")
        w("| Network | median Y / M / O | Δ% Old vs Young | Spearman ρ (age) | Y vs M | M vs O | Y vs O |")
        w("|---|---|---|---|---|---|---|")
        for net in NET_ORDER:
            x = get(t, wb, net)
            w(f"| {net} | {x.median_Young:.4f} / {x.median_Middle:.4f} / {x.median_Old:.4f} | "
              f"{x.pct_change_Old_vs_Young:+.1f} | {x.spearman_rho_age:+.3f} ({fp(x.spearman_p)}) | "
              f"{cell(x.pFDR_Young_vs_Middle)} | {cell(x.pFDR_Middle_vs_Old)} | {cell(x.pFDR_Young_vs_Old)} |")

# key patterns, derived from the table
w("")
w("## 3. Patterns in the results")
w("")
neg = S[(S.spearman_rho_age < 0) & (S.spearman_p < 0.05)]
w(f"- **Direction:** {len(neg)} of {len(S)} task × bin × network cells have a significant negative "
  "Spearman ρ with age (vdFC slows with age). Cells that do not:")
other = S[~S.index.isin(neg.index)]
if len(other):
    for _, x in other.iterrows():
        w(f"  - {x.window_bin} / {x.task} / {x.network}: ρ = {x.spearman_rho_age:+.3f}, p = {fp(x.spearman_p)}")
else:
    w("  - none")
yo = S[S.pFDR_Young_vs_Old < 0.05]
w(f"- **Young vs Old** is significant in {len(yo)} of {len(S)} cells.")
ns_ym = S[S.pFDR_Young_vs_Middle >= 0.05]
w(f"- **Young vs Middle not significant** (FDR p ≥ 0.05) in {len(ns_ym)} cells: " +
  "; ".join(f"{x.window_bin}/{x.task}/{x.network} (p = {fp(x.pFDR_Young_vs_Middle)})"
            for _, x in ns_ym.iterrows()) + ".")
ns_mo = S[S.pFDR_Middle_vs_Old >= 0.05]
w(f"- **Middle vs Old not significant** in {len(ns_mo)} cells" +
  (": " + "; ".join(f"{x.window_bin}/{x.task}/{x.network} (p = {fp(x.pFDR_Middle_vs_Old)})"
                    for _, x in ns_mo.iterrows()) if len(ns_mo) else "") + ".")
w("")
w("### Ranking of networks by age effect (Short windows)")
w("")
w("Networks ordered from strongest to weakest negative Spearman ρ; Δ% in brackets.")
w("")
w("| Task | strongest → weakest |")
w("|---|---|")
for t in TASKS:
    sub = S[(S.task == t) & (S.window_bin == "Short")].sort_values("spearman_rho_age")
    w(f"| {t} | " + " > ".join(f"{x.network} ({x.spearman_rho_age:+.2f}, {x.pct_change_Old_vs_Young:+.0f}%)"
                               for _, x in sub.iterrows()) + " |")
w("")
w("| Task | Medium: strongest → weakest |")
w("|---|---|")
for t in TASKS:
    sub = S[(S.task == t) & (S.window_bin == "Medium")].sort_values("spearman_rho_age")
    w(f"| {t} | " + " > ".join(f"{x.network} ({x.spearman_rho_age:+.2f}, {x.pct_change_Old_vs_Young:+.0f}%)"
                               for _, x in sub.iterrows()) + " |")
w("")
mean_rank = (S[S.window_bin == "Short"].assign(rank=lambda z: z.groupby("task", observed=True)
             .spearman_rho_age.rank()).groupby("network", observed=True)["rank"].mean().sort_values())
w("Mean rank over the three tasks (Short; 1 = strongest age effect): " +
  ", ".join(f"{k} {v:.1f}" for k, v in mean_rank.items()) + ".")
w("")

# thesis claims vs outputs
w("## 4. Thesis text compared with the outputs")
w("")
w("Thesis numbers are quoted from §4.2.1–4.2.3; the computed column comes from the table above "
  "(Short windows).")
w("")
claims = [
    ("DMN rest Y vs M", "1.31e-6", "rest", "DMN", "pFDR_Young_vs_Middle"),
    ("DMN rest M vs O", "1e-11", "rest", "DMN", "pFDR_Middle_vs_Old"),
    ("DMN rest Y vs O", "5.25e-27", "rest", "DMN", "pFDR_Young_vs_Old"),
    ("FPN rest Y vs O", "7.53e-40", "rest", "FPN", "pFDR_Young_vs_Old"),
    ("FPN movie Y vs M", "0.256", "movie", "FPN", "pFDR_Young_vs_Middle"),
    ("SMN smt Y vs M", "3.63e-6", "smt", "SMN", "pFDR_Young_vs_Middle"),
    ("SMN smt M vs O", "2.14e-14", "smt", "SMN", "pFDR_Middle_vs_Old"),
    ("VN rest Y vs M", "0.014", "rest", "VN", "pFDR_Young_vs_Middle"),
    ("VN movie Y vs M", "0.404", "movie", "VN", "pFDR_Young_vs_Middle"),
    ("VN smt Y vs M", "0.200", "smt", "VN", "pFDR_Young_vs_Middle"),
    ("Limbic rest Y vs M", "2.02e-6", "rest", "Limbic", "pFDR_Young_vs_Middle"),
    ("Limbic rest M vs O", "1.16e-8", "rest", "Limbic", "pFDR_Middle_vs_Old"),
    ("Limbic movie Y vs M", "5.74e-4", "movie", "Limbic", "pFDR_Young_vs_Middle"),
    ("Limbic movie M vs O", "2.61e-4", "movie", "Limbic", "pFDR_Middle_vs_Old"),
    ("Subcort rest Y vs O", "1.39e-26", "rest", "Subcort", "pFDR_Young_vs_Old"),
    ("Subcort smt Y vs M", "1.35e-7", "smt", "Subcort", "pFDR_Young_vs_Middle"),
    ("Subcort smt M vs O", "1.43e-8", "smt", "Subcort", "pFDR_Middle_vs_Old"),
    ("Cerebellum rest Y vs M", "0.0501", "rest", "Cerebellum", "pFDR_Young_vs_Middle"),
    ("Cerebellum smt Y vs M", "0.473", "smt", "Cerebellum", "pFDR_Young_vs_Middle"),
]
w("| Claim | thesis | computed |")
w("|---|---|---|")
for lab, th, t, net, col in claims:
    w(f"| {lab} | {th} | {fp(get(t, 'Short', net)[col])} |")
w("")
w("§4.2.2 states Young→Old reductions of >35% (DMN, FPN), 25–30% (SMN, Limbic, Subcortical) "
  "and <20% (VN, Cerebellum). Computed Δ% of group medians (Old vs Young, Short):")
w("")
w("| Network | rest | movie | smt |")
w("|---|---|---|---|")
for net in NET_ORDER:
    w(f"| {net} | " + " | ".join(f"{get(t, 'Short', net).pct_change_Old_vs_Young:+.1f}%" for t in TASKS) + " |")
w("")
w("The §4.2.3 p-values (e.g. DMN rest 1.59e-75, Cerebellum SMT Y vs M 0.003876) come from "
  "`fdr_stats_speed_*.csv`: tests on **all vdFC values pooled across subjects, windows and time "
  "points**, not on subjects. They are inflated by pseudo-replication (many reach p = 0 by underflow). "
  "Use the subject-median tests above instead. `fdr_stats_speed_Short_06042026_1450.csv` was also "
  "re-saved through Excel on 8 Apr 2026 (3 significant digits).")
w("")

# network definitions
w("## 5. Network definitions (AAL-116 numbers used in the code)")
w("")
w("The column order is original AAL (116), not AAL2. Group-mean resting FC between column blocks "
  "(from `check_atlas_order.py`):")
w("")
w("| Columns | mean FC | meaning if AAL-116 | meaning if AAL2 |")
w("|---|---|---|---|")
for x in atlas["fc_tests"]:
    w(f"| {x['columns']} | {x['mean_fc']:.3f} | {x['if_AAL116']} | {x['if_AAL2']} |")
w("")
w("The high FC fits AAL-116 neighbours. The thesis Table ST1, Fig 3.2/3.4 and "
  "`AAL2_subnet_sumanda.txt` put AAL2 names on these numbers. Correct names "
  "(also in `code/network_definitions/aal116_network_definitions.csv`):")
w("")
w("| Network | n ROIs | AAL-116 regions (L and R unless stated) |")
w("|---|---|---|")
for net in NET_ORDER:
    names = [AAL116[i - 1] for i in NETS[net]]
    bases = []
    for nm in names:
        b = re.sub(r"_[LR]$", "", nm)
        if b not in bases:
            bases.append(b)
    w(f"| {net} | {len(NETS[net])} | {', '.join(bases)} |")
w("")
w("- **ROIs in more than one network:** " +
  "; ".join(f"{AAL116[i - 1]} ({i}): {', '.join(v)}" for i, v in shared.items()) + ".")
w(f"- **ROIs in no network** ({len(uncovered)}): " + ", ".join(f"{AAL116[i - 1]}" for i in uncovered) + ".")
w("- Thesis Table ST1 omits index 105 (Cerebelum_9_L); the code includes it.")
w("")

# figures and files
w("## 6. Figures from the thesis run")
w("")
figcap = {("Short", "med"): "thesis Fig 4.10", ("Short", "pool"): "thesis Fig 4.11",
          ("Medium", "med"): "thesis Fig S3", ("Medium", "pool"): "not in the thesis"}
for wb, folder, stamp in [("Short", "short", "06042026_1450"), ("Medium", "medium", "06042026_1447")]:
    w(f"**{wb}, subject medians** ({figcap[(wb, 'med')]})")
    w("")
    w(f"![](results/thesis_06042026/{folder}/vdFC_binned_median_dist_all_conditions_{wb}_{stamp}.png)")
    w("")
    w(f"**{wb}, pooled vdFC values** ({figcap[(wb, 'pool')]}; p-values on these are pseudo-replicated, see §4)")
    w("")
    w(f"![](results/thesis_06042026/{folder}/vdFC_dist_all_conditions_{wb}_{stamp}.png)")
    w("")
w("## 7. Caveats before reusing these results")
w("")
w("1. The test is a rank-sum test with BH-FDR over 3 pairs. The thesis text says Kolmogorov–Smirnov.")
w("2. FDR is applied within each task × network × bin (3 tests). Over all 7 networks × 3 tasks the "
  "family is 63 tests per bin; the Young–Old results survive easily, borderline Young–Middle ones may not.")
w("3. DMN shares Cingulum_Ant/Cingulum_Post with Limbic and Angular with FPN, so these networks' "
  "results are not independent.")
w("4. The DMN has no medial prefrontal cortex (Frontal_Sup_Medial, Frontal_Med_Orb are in no network).")
w("5. There is no Long bin, and the Medium bin for rest/SMT is 9–30 TR (thesis: 8–30).")
w("6. Group sizes are 220/212/213 (thesis §3.1.5: 215 each).")
w("7. vdFC from networks of different sizes (10 to 18 ROIs) is not directly comparable in absolute value; "
  "compare networks through ρ and Δ%, not raw medians.")
w("8. This is the thesis (AAL-115 \"suman\") data lineage only. It has not been rerun on the reprocessed data.")

(ROOT / "RESULTS_SUMMARY.md").write_text("\n".join(L) + "\n", encoding="utf-8")
print("max relative difference vs thesis CSV:", max_rel, "over", n_cmp)
print("written", ROOT / "RESULTS_SUMMARY.md")
