import sys, re, json, os
sys.path.insert(0, '/tmp/astra-arch')
from dartlex import ROOT, strip_comments
cls = {r['file']: r['cls'] for r in json.load(open('/tmp/astra-arch/classes.json'))}
pat = re.compile(r'Scaffold\(\s*backgroundColor:\s*TC\.canvas,\s*body:\s*SafeArea\(\s*child:\s*Column\(', re.S)
pat_any = re.compile(r'\bScaffold\(')
tot = {}
for f, c in cls.items():
    if c != 'uretim_main':
        continue
    src = strip_comments(open(os.path.join(ROOT, f), encoding='utf-8').read())
    a = len(pat.findall(src)); b = len(pat_any.findall(src))
    if b:
        tot[f] = (a, b)
print('uretim dosyasi Scaffold iceren:', len(tot), 'Scaffold(:', sum(v[1] for v in tot.values()), 'canvas+SafeArea+Column kalibi:', sum(v[0] for v in tot.values()), 'dosya:', sum(1 for v in tot.values() if v[0]))
# bottom action bar padding patterns
bar = re.compile(r'Padding\(\s*padding:\s*const EdgeInsets\.fromLTRB\((\d+),\s*(\d+),\s*(\d+),\s*(\d+)\),\s*child:\s*(BigButton|Column\(children:\s*_buttons|_actions|SizedBox\(\s*height:\s*56|marks == null|ConstrainedBox)', re.S)
for f, c in sorted(cls.items()):
    if c != 'uretim_main': continue
    src = strip_comments(open(os.path.join(ROOT, f), encoding='utf-8').read())
    for m in bar.finditer(src):
        ln = src.count('\n', 0, m.start()) + 1
        print('bar', f + ':' + str(ln), m.group(1,2,3,4), m.group(5)[:30].replace('\n',' '))
