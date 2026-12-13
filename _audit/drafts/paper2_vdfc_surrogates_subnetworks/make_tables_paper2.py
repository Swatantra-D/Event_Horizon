"""Tables for draft 2 (vDFC: surrogates, subnetworks, meta-connectivity) -- thesis-lineage (AAL-115, 645 participants) data.

Inputs (all outside the repository):
  C:/Datasets/Main/vdfc_variables/vdfc_results/vdFC_clear_run/
      vdfc_central_tendency_all_data_120830032026.csv          (empirical)
      vdfc_central_tendency_all_data_PR_coherent142304042026.csv
      vdfc_central_tendency_all_data_PR_incoherent124105042026.csv
  Event_Horizon/Work/vdfc_age_group_ks_test_summary.csv, vdfc_ks_test_summary.csv
  C:/Datasets/Main/results/subnet_results/grouped_distributions/fdr_stats_median_{Short,Medium}_*.csv
Output: tables_paper2.tex
"""
import csv, math, glob, statistics as st

base = r'C:/Datasets/Main/vdfc_variables/vdfc_results/vdFC_clear_run/'
files = {'emp': 'vdfc_central_tendency_all_data_120830032026.csv',
         'coh': 'vdfc_central_tendency_all_data_PR_coherent142304042026.csv',
         'inc': 'vdfc_central_tendency_all_data_PR_incoherent124105042026.csv'}
W = ['Short', 'Medium', 'Long']
T = ['rest', 'smt', 'movie']
TN = {'rest': 'Rest', 'smt': 'SMT', 'movie': 'Movie'}


def pearson(x, y):
    mx, my = st.mean(x), st.mean(y)
    return sum((a - mx) * (b - my) for a, b in zip(x, y)) / math.sqrt(sum((a - mx) ** 2 for a in x) * sum((b - my) ** 2 for b in y))


def corr_cell(rows, w, t):
    xs, ys = [], []
    for r in rows:
        if r['window'] == w and r['condition'].lower() == t:
            try:
                a, v = float(r['age']), float(r['vdfc_median'])
            except ValueError:
                continue
            if not math.isnan(v):
                xs.append(a)
                ys.append(v)
    r = pearson(xs, ys)
    n = len(xs)
    z = math.atanh(r)
    se = 1 / math.sqrt(n - 3)
    return r, (math.tanh(z - 1.96 * se), math.tanh(z + 1.96 * se)), n


def sg(x):
    return f'{x:+.3f}'.replace('-', '$-$').replace('+', '$+$')


def fp(p, digits=2):
    p = float(p)
    if p == 0:
        return '$<10^{-15}$'
    if p >= 0.01:
        return f'{p:.3f}' if p >= 0.1 else f'{p:.3f}'
    m, e = f'{p:.{digits - 1}e}'.split('e')
    return f'${m}\\times10^{{{int(e)}}}$'


L = []
# ---- Table: correlations
data = {k: list(csv.DictReader(open(base + f, encoding='utf-8-sig'))) for k, f in files.items()}
L += ['\\begin{table}[ht]', '\\centering\\footnotesize\\setlength{\\tabcolsep}{4pt}', '\\begin{tabular}{@{}llccc@{}}', '\\toprule',
      'Task & Window & Empirical $r$ [95\\% CI] & Coherent surrogate $r$ & Incoherent surrogate $r$ \\\\', '\\midrule']
for t in T:
    for i, w in enumerate(W):
        cells = []
        for k in ('emp', 'coh', 'inc'):
            r, ci, n = corr_cell(data[k], w, t)
            cells.append(f'{sg(r)} [{sg(ci[0])}, {sg(ci[1])}]' if k == 'emp' else sg(r))
        L.append(f'{TN[t] if i == 0 else ""} & {w} & {cells[0]} & {cells[1]} & {cells[2]} \\\\')
    L.append('\\addlinespace')
L += ['\\bottomrule', '\\end{tabular}',
      '\\caption{\\textbf{Age-related change of median vDFC.} Pearson correlation between age and per-participant median vDFC ($n=645$) for the empirical data and for coherent and incoherent phase-randomised surrogates. Recomputed from the three summary tables listed in the notes. \\ph{Surrogate columns are single realisations (one unseeded draw per participant and window); a second incoherent run gave $-0.073$ instead of $-0.251$ for rest/short. Replace by the mean and spread over many surrogate realisations.}}',
      '\\label{tab:r}', '\\end{table}', '']

# ---- Table: KS between age groups
ks = list(csv.DictReader(open(r'C:/Codes/Event_Horizon/Work/vdfc_age_group_ks_test_summary.csv')))
L += ['\\begin{table}[ht]', '\\centering\\footnotesize\\setlength{\\tabcolsep}{4pt}', '\\begin{tabular}{@{}llccc@{}}', '\\toprule',
      'Task & Window & Young vs Middle & Middle vs Old & Young vs Old \\\\', '\\midrule']
for t in T:
    for i, w in enumerate(W):
        def get(cmp):
            for r in ks:
                if r['Condition'] == t and r['Window'] == w and r['Age Comparison'].startswith(cmp):
                    return f"{float(r['KS Statistic']):.3f} ({fp(r['P-value'])})"
        L.append(f"{TN[t] if i == 0 else ''} & {w} & {get('Young(18-44) vs Middle')} & {get('Middle(45-65) vs Old')} & {get('Young(18-44) vs Old')} \\\\")
    L.append('\\addlinespace')
L += ['\\bottomrule', '\\end{tabular}',
      '\\caption{\\textbf{Two-sample Kolmogorov--Smirnov tests between age groups} (statistic and $p$-value) for median vDFC; groups Young 18--44 ($n=220$), Middle 45--65 ($n=212$), Old 66--88 ($n=213$). Source: Work/vdfc\\_age\\_group\\_ks\\_test\\_summary.csv. \\ph{State the multiple-comparison correction: the analysis notebook used Bonferroni ($\\alpha=0.05/27=0.001852$); the thesis text mentions both Bonferroni and Benjamini--Hochberg.}}',
      '\\label{tab:ks}', '\\end{table}', '']


# ---- Tables: subnetworks
def subnet_table(window, label, supp):
    f = glob.glob(rf'C:/Datasets/Main/results/subnet_results/grouped_distributions/fdr_stats_median_{window}_*.csv')[0]
    rows = list(csv.DictReader(open(f)))
    order = ['DMN', 'FPN', 'SMN', 'Limbic', 'Subcort', 'VN', 'Cerebellum']
    out = ['\\begin{table}[ht]', '\\centering\\footnotesize\\setlength{\\tabcolsep}{4pt}', '\\begin{tabular}{@{}llccc@{}}', '\\toprule',
           'Task & Network & Young vs Middle & Middle vs Old & Young vs Old \\\\', '\\midrule']
    for t in T:
        for i, n in enumerate(order):
            r = [x for x in rows if x['Condition'] == t and x['Subnetwork'] == n][0]
            out.append(f"{TN[t] if i == 0 else ''} & {n} & {fp(r['P_Young_vs_Middle'])} & {fp(r['P_Middle_vs_Old'])} & {fp(r['P_Young_vs_Old'])} \\\\")
        out.append('\\addlinespace')
    cap = ('\\caption{\\textbf{PREFIXAge-group differences of median vDFC in seven networks, WINDOW windows.} '
           'Pairwise $p$-values from the files fdr\\_stats\\_median\\_WINNAME\\_*.csv (thesis-lineage AAL-115 series). '
           '\\ph{State the test (the plotting script uses pairwise rank-sum tests with Benjamini--Hochberg FDR; the thesis text says '
           'Kolmogorov--Smirnov) and whether the values are already adjusted. Network ROI lists overlap (DMN/Limbic; DMN/FPN) and must be reported or corrected.}}')
    cap = cap.replace('PREFIX', 'Supplementary Table: ' if supp else '').replace('WINDOW', window.lower()).replace('WINNAME', window)
    out += ['\\bottomrule', '\\end{tabular}', cap, '\\label{' + label + '}', '\\end{table}', '']
    return out


L += subnet_table('Short', 'tab:subnet', False)
L += subnet_table('Medium', 'tab:ssubnet', True)

# ---- Supplementary: between-task KS
tk = list(csv.DictReader(open(r'C:/Codes/Event_Horizon/Work/vdfc_ks_test_summary.csv')))
L += ['\\begin{table}[ht]', '\\centering\\footnotesize\\setlength{\\tabcolsep}{4pt}', '\\begin{tabular}{@{}llccc@{}}', '\\toprule',
      'Window & Age group & Rest vs SMT & Rest vs Movie & SMT vs Movie \\\\', '\\midrule']
for w in W:
    for i, g in enumerate(['Young(18-44)', 'Middle(45-65)', 'Old(66-88)']):
        def gt(c):
            for r in tk:
                if r['Window'] == w and r['Age Group'] == g and r['Comparison'] == c:
                    return f"{float(r['KS Statistic']):.3f} ({fp(r['P-value'])})"
        L.append(f"{w if i == 0 else ''} & {g.split('(')[0]} & {gt('rest vs smt')} & {gt('rest vs movie')} & {gt('smt vs movie')} \\\\")
    L.append('\\addlinespace')
L += ['\\bottomrule', '\\end{tabular}',
      '\\caption{\\textbf{Supplementary Table: Differences between tasks within age groups} (KS statistic and $p$-value) for median vDFC. Source: Work/vdfc\\_ks\\_test\\_summary.csv. \\ph{Movie differs from rest and SMT in TR, multi-echo acquisition, artefact thresholds and TR-defined window bins; do not interpret the large movie differences as a state effect without a control.}}',
      '\\label{tab:stask}', '\\end{table}', '']

open(r'C:/Codes/Event_Horizon/_audit/drafts/paper2_vdfc_surrogates_subnetworks/tables_paper2.tex', 'w', encoding='utf-8', newline='\n').write('\n'.join(L))
print('wrote tables_paper2.tex', len(L), 'lines')
