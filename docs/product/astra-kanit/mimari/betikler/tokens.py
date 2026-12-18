import sys
sys.path.insert(0, '/tmp/astra-arch')
import re
import json
import collections
from dartlex import ROOT, strip_comments, dart_files, rel
from decls import blank_strings

cls = {r['file']: r['cls'] for r in json.load(open('/tmp/astra-arch/classes.json'))}
THEME_FILES = {'lib/trainer/ui/kit.dart', 'lib/app/theme/resonia_theme.dart'}

FS = re.compile(r'\bfontSize\s*:\s*([^,)\n]+)')
BR = re.compile(r'\bBorderRadius\.circular\(\s*([^)]+?)\s*\)')
RC = re.compile(r'(?<![\w.])Radius\.circular\(\s*([^)]+?)\s*\)')
COL = re.compile(r'\bColor\(\s*0x([0-9A-Fa-f]{8})\s*\)')
EI = re.compile(r'\bEdgeInsets(?:Directional)?\.(all|symmetric|only|fromLTRB|fromSTEB)\(([^()]*)\)')


def scan(files):
    fs = collections.Counter(); fs_files = collections.Counter(); fs_num = collections.Counter()
    br = collections.Counter(); rc = collections.Counter(); col = collections.Counter(); col_files = collections.Counter()
    ei = collections.Counter(); ei_kind = collections.Counter()
    for f in files:
        r = rel(f)
        s = blank_strings(strip_comments(open(f, encoding='utf-8').read()))
        for m in FS.finditer(s):
            v = m.group(1).strip()
            fs[v] += 1; fs_files[r] += 1
            if re.fullmatch(r'\d+(\.\d+)?', v): fs_num[v] += 1
        for m in BR.finditer(s): br[m.group(1).strip()] += 1
        for m in RC.finditer(s): rc[m.group(1).strip()] += 1
        for m in COL.finditer(s):
            col[m.group(1).upper()] += 1; col_files[r] += 1
        for m in EI.finditer(s):
            ei[m.group(1) + '(' + re.sub(r'\s+', ' ', m.group(2).strip()) + ')'] += 1
            ei_kind[m.group(1)] += 1
    return dict(fs=fs, fs_files=fs_files, fs_num=fs_num, br=br, rc=rc, col=col, col_files=col_files, ei=ei, ei_kind=ei_kind)


libs = dart_files('lib')
scopes = {
    'tum_lib': libs,
    'uretim_main': [f for f in libs if cls[rel(f)] == 'uretim_main'],
}
out = {}
for name, files in scopes.items():
    r = scan(files)
    num_vals = sorted(r['fs_num'].items(), key=lambda kv: -kv[1])
    radii = r['br'] + r['rc']
    radii_num = {k: v for k, v in radii.items() if re.fullmatch(r'\d+(\.\d+)?', k)}
    print('=====', name, 'files', len(files))
    print('fontSize: total', sum(r['fs'].values()), 'numeric literal', sum(r['fs_num'].values()), 'distinct numeric', len(r['fs_num']))
    print('  numeric values:', num_vals)
    print('  non-numeric fontSize expressions (top 10):', [(k, v) for k, v in r['fs'].most_common() if k not in r['fs_num']][:10])
    print('  top files:', r['fs_files'].most_common(12))
    print('BorderRadius.circular total', sum(r['br'].values()), 'Radius.circular total', sum(r['rc'].values()))
    print('  distinct numeric radius values (both):', len(radii_num), sorted(radii_num.items(), key=lambda kv: -kv[1]))
    print('  non-numeric radius exprs:', [(k, v) for k, v in radii.most_common() if k not in radii_num][:12])
    tot_col = sum(r['col'].values())
    theme_col = sum(v for f, v in r['col_files'].items() if f in THEME_FILES)
    print('Color(0x..): total', tot_col, 'distinct', len(r['col']), 'in theme files', theme_col, 'outside', tot_col - theme_col)
    print('  outside-theme files:', [(f, v) for f, v in r['col_files'].most_common() if f not in THEME_FILES][:20])
    print('EdgeInsets: total', sum(r['ei'].values()), 'distinct', len(r['ei']), dict(r['ei_kind']))
    print('  top 15:', r['ei'].most_common(15))
    out[name] = {k: dict(v) for k, v in r.items()}
json.dump(out, open('/tmp/astra-arch/tokens.json', 'w'), indent=1)
