import sys
sys.path.insert(0, '/tmp/astra-arch')
import re
import os
import json
from collections import defaultdict
from dartlex import ROOT, strip_comments, dart_files, rel
from decls import top_level

targets = sys.argv[1:]
classes = {r['file']: r for r in json.load(open('/tmp/astra-arch/classes.json'))}
files = dart_files('lib') + dart_files('test')
texts = {}
for f in files:
    texts[rel(f)] = strip_comments(open(f, encoding='utf-8').read())

for t in targets:
    ds = top_level(os.path.join(ROOT, t))
    print('#####', t)
    for d in ds:
        name = d['name']
        if not re.match(r'^[A-Za-z]\w*$', name) or name.startswith('_'):
            continue
        pat = re.compile(r'(?<![\w$])' + re.escape(name) + r'(?![\w$])')
        users_lib = [f for f, s in texts.items() if f != t and f.startswith('lib/') and pat.search(s)]
        users_prod = [f for f in users_lib if classes[f]['cls'] == 'uretim_main']
        users_test = [f for f, s in texts.items() if f.startswith('test/') and pat.search(s)]
        print('%5d %4d %-8s %-32s libUsers=%2d prod=%2d tests=%2d  %s' % (
            d['start'], d['len'], d['kind'], name, len(users_lib), len(users_prod), len(users_test),
            ','.join(os.path.basename(u) for u in users_prod)[:150]))
