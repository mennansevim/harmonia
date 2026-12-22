import sys
sys.path.insert(0, '/tmp/astra-arch')
import re, os
from dartlex import ROOT, strip_comments
from decls import top_level
for t in sys.argv[1:]:
    src = strip_comments(open(os.path.join(ROOT, t), encoding='utf-8').read())
    for d in top_level(os.path.join(ROOT, t)):
        n = d['name']
        if not re.match(r'^[A-Za-z_]\w*$', n): continue
        c = len(re.findall(r'(?<![\w$])' + re.escape(n) + r'(?![\w$])', src))
        if c <= 1:
            print(t, d['start'], d['kind'], n, 'occurrences_in_file=', c)
