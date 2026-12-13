"""Build the results tables of the draft from the text of the 542-subject GAMM deck.

Input : _audit/converted/vDFC_HCP_GAMM_Analysis.md  (text extraction of 'vDFC_HCP GAMM Analysis.pptx')
Output: tables_main.tex   (Glasser, medium window: main text)
        tables_supp.tex   (all Glasser/Desikan-Killiany rows, all windows: supplement)
        _parsed_deck2_values.json
Schaefer-400 slides are deliberately not read (author's instruction: faulty code).
Prints an AIC-chain consistency check (full model of one comparison == null model of the next).
"""
import re, os, json

src = r'C:/Codes/Event_Horizon/_audit/converted/vDFC_HCP_GAMM_Analysis.md'
outdir = r'C:/Codes/Event_Horizon/_audit/drafts/gamm_main_paper'
txt = open(src, encoding='utf-8').read().replace('\u2212', '-')

G, D = 'Glasser (HCP\\_360)', 'Desikan--Killiany (DK\\_70)'
SL = {
    16: ('bold', G, 'Short'), 22: ('bold', D, 'Short'),
    26: ('age', G, 'Short'), 36: ('age', G, 'Medium'), 46: ('age', G, 'Long'),
    32: ('age', D, 'Short'), 42: ('age', D, 'Medium'), 52: ('age', D, 'Long'),
    56: ('agetask', G, 'Short'), 66: ('agetask', G, 'Medium'), 76: ('agetask', G, 'Long'),
    62: ('agetask', D, 'Short'), 72: ('agetask', D, 'Medium'), 80: ('agetask', D, 'Long'),
}


def slide_block(n):
    m = re.search(r'^## Slide %d\s+\(.*?\n(.*?)(?=^## Slide \d+\s+\()' % n, txt, re.S | re.M)
    return m.group(1).split('NOTES:')[0] if m else ''


def num(s):
    try:
        return float(s.strip().replace(',', ''))
    except (ValueError, AttributeError):
        return None


data = {}
for n, (kind, parc, win) in SL.items():
    meas, cur = {}, None
    for line in slide_block(n).splitlines():
        line = line.strip().lstrip('- ').strip()
        m = re.match(r'vDFC_(mean|median|sd)\s*$', line)
        if m:
            cur = m.group(1)
            meas[cur] = {}
            continue
        if cur is None:
            continue
        m = re.match(r'AIC \((Null|Full)\)\s*=\s*(.*)$', line)
        if m:
            meas[cur]['aic_' + m.group(1).lower()] = m.group(2).strip()
        m = re.match(r'P \((Anova|compareML)\)', line)
        if m:
            meas[cur]['p_' + m.group(1).lower()] = line.split(')', 1)[1].strip().lstrip('= ').strip()
    data[n] = {'kind': kind, 'parc': parc, 'win': win, 'meas': meas}

fixes = []
for n, d in data.items():
    for m, v in d['meas'].items():
        v['aic_null_f'], v['aic_full_f'] = num(v.get('aic_null')), num(v.get('aic_full'))
        if v['aic_null_f'] is not None and v['aic_null_f'] > 0 and v['aic_full_f'] is not None and v['aic_full_f'] < 0:
            fixes.append((n, m, v['aic_null_f']))
            v['aic_null_f'] = -v['aic_null_f']
        v['dAIC'] = v['aic_full_f'] - v['aic_null_f']
print('sign fixes applied:', fixes)

print('\nAIC chain checks (full of A == null of B):')
for a, b in [(16, 26), (26, 56), (36, 66), (46, 76), (22, 32), (32, 62), (42, 72), (52, 80)]:
    for m in ('mean', 'median', 'sd'):
        fa, nb = data[a]['meas'][m]['aic_full_f'], data[b]['meas'][m]['aic_null_f']
        if abs(fa - nb) >= 0.011:
            print(f'  MISMATCH slide {a} full -> slide {b} null  {m}: {fa} vs {nb}')
print('  (only mismatches are listed)')


def fmt_aic(x):
    return f'{x:.2f}'.replace('-', '$-$')


def pretty_p(raw):
    if raw is None:
        return '--'
    r = raw.strip()
    dag = '$^{\\dagger}$' if 'Null favoured' in r else ''
    r = r.replace('Null favoured', '').strip()
    lt = r.startswith('<')
    r = r.lstrip('=<').strip().rstrip('*').strip()
    if r.lower() in ('n/a', 'na'):
        return 'n/a'
    m = re.match(r'^([0-9.]+)\s*e-?(\d+)$', r, re.I)
    if m:
        return ('$<' if lt else '$') + f'{m.group(1)}\\times10^{{-{int(m.group(2))}}}$' + dag
    return ('$<$' if lt else '') + r + dag


NAMES = {
    'bold': 'BOLD amplitude $\\times$ task (short windows only)',
    'age': 'Age effect beyond condition-specific BOLD amplitude',
    'agetask': 'Age effect differs across tasks',
}


def build(kinds, keep, supp):
    lines = []
    for kind in kinds:
        cap = NAMES[kind]
        lab = ('tab:s' + kind) if supp else ('tab:' + kind)
        title = ('Supplementary Table: ' if supp else '') + cap
        lines += ['\\begin{table}[ht]', '\\centering\\footnotesize\\setlength{\\tabcolsep}{3pt}',
                  '\\begin{tabular}{@{}lllrrrcc@{}}', '\\toprule',
                  'Parcellation & Window & vDFC & AIC null & AIC full & $\\Delta$AIC & $p$ (ANOVA) & $p$ (compareML) \\\\', '\\midrule']
        order = sorted([n for n, d in data.items() if d['kind'] == kind and keep(d)],
                       key=lambda n: (0 if 'HCP' in data[n]['parc'] else 1, ['Short', 'Medium', 'Long'].index(data[n]['win'])))
        for n in order:
            d = data[n]
            for i, m in enumerate(('mean', 'median', 'sd')):
                v = d['meas'][m]
                mark = ''
                if n == 56 and m == 'median':
                    mark = '$^{\\ddagger}$'
                if kind == 'bold' and n == 22 and m == 'sd':
                    mark = '$^{\\S}$'
                lines.append(f"{d['parc'] if i == 0 else ''} & {d['win'] if i == 0 else ''} & {m} & {fmt_aic(v['aic_null_f'])}{mark} & "
                             f"{fmt_aic(v['aic_full_f'])} & {fmt_aic(v['dAIC'])} & {pretty_p(v.get('p_anova'))} & {pretty_p(v.get('p_compareml'))} \\\\")
            lines.append('\\addlinespace')
        lines += ['\\bottomrule', '\\end{tabular}']
        note = '$^{\\dagger}$ compareML flags the null model as favoured by AIC. ' if kind == 'age' else ''
        if kind == 'bold':
            note += ('$^{\\S}$ \\ph{CHECK: the Desikan--Killiany vDFC\\_sd AICs are identical to the Glasser vDFC\\_sd row and do not equal the null-model AIC '
                     'of the corresponding age comparison ($-16705.08$); confirm with the R output.} ')
        if kind == 'agetask' and 56 in order:
            note += '$^{\\ddagger}$ sign restored (printed without a minus sign on the source slide; equals the full-model AIC of the preceding comparison). '
        lines.append('\\caption{\\textbf{%s.} \\ph{DRAFT: transcribed programmatically from the 542-subject analysis slides (Schaefer-400 excluded); verify against the R console output.} %s}' % (title, note))
        lines += ['\\label{%s}' % lab, '\\end{table}', '']
    return lines


main_lines = build(('age', 'agetask'), lambda d: d['parc'] == G and d['win'] == 'Medium', supp=False)
supp_lines = build(('bold', 'age', 'agetask'), lambda d: True, supp=True)
open(outdir + '/tables_main.tex', 'w', encoding='utf-8', newline='\n').write('\n'.join(main_lines))
open(outdir + '/tables_supp.tex', 'w', encoding='utf-8', newline='\n').write('\n'.join(supp_lines))
json.dump({str(k): v for k, v in data.items()}, open(outdir + '/_parsed_deck2_values.json', 'w', encoding='utf-8'), indent=1, default=str)
print('\nwrote tables_main.tex (%d lines) and tables_supp.tex (%d lines)' % (len(main_lines), len(supp_lines)))
