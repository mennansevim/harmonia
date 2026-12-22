import sys
sys.path.insert(0, '/tmp/astra-arch')
import re
import os
from dartlex import ROOT, strip_comments
from decls import blank_strings, top_level

path, cls = sys.argv[1], sys.argv[2]
src = open(os.path.join(ROOT, path), encoding='utf-8').read()
code = blank_strings(strip_comments(src))
lines = code.split('\n')
d = [x for x in top_level(os.path.join(ROOT, path)) if x['name'] == cls][0]
start, end = d['start'], d['end']

members = []
depth = 0
in_stmt = False
for idx in range(start, end + 1):
    ln = lines[idx - 1]
    sd = depth
    st_ = ln.strip()
    is_member = sd == 1 and st_ and not in_stmt and not st_.startswith('@') and not st_[0] in '})]'
    if is_member:
        members.append((idx, st_))
    depth += sum(ln.count(c) for c in '{([') - sum(ln.count(c) for c in '})]')
    if sd >= 1 and st_ and not (sd == 1 and st_.startswith('@') and not in_stmt):
        in_stmt = not (depth == 1 and (st_.endswith(';') or st_.endswith('}')))

out = []
for idx, s in members:
    st = re.sub(r'^(static|late|final|const|external|covariant|abstract|override)\s+', '', s)
    static = s.startswith('static')
    if re.match(r'^(factory\s+)?' + cls + r'\b', s):
        kind = 'ctor'; name = cls
    elif re.search(r'\bget\s+(\w+)', s) and not re.search(r'\(.*\bget\b', s.split('get')[0]):
        kind = 'getter'; name = re.search(r'\bget\s+(\w+)', s).group(1)
    elif re.search(r'\bset\s+(\w+)\s*\(', s):
        kind = 'setter'; name = re.search(r'\bset\s+(\w+)', s).group(1)
    elif re.search(r'\boperator\b', s):
        kind = 'method'; name = 'operator'
    else:
        m = re.match(r'^(?:static\s+|late\s+|final\s+|const\s+|var\s+)*(?:[\w<>?,.\s\[\]\(\)]+?\s+)?(\w+)\s*(?:<[^>]*>)?\s*\(', s)
        f = re.match(r'^(?:static\s+|late\s+|final\s+|const\s+|var\s+)*(?:[\w<>?,.\s\[\]]+?\s+)?(\w+)\s*(=|;|,)', s)
        if m and not re.match(r'^(static\s+)?(late\s+)?(final|const|var)\b', s):
            kind = 'method'; name = m.group(1)
        elif f:
            kind = 'field'; name = f.group(1)
        elif m:
            kind = 'field'; name = m.group(1)
        else:
            kind = '?'; name = s[:40]
    out.append((idx, kind, name, static, s[:100]))

from collections import Counter
cnt = Counter((k, n.startswith('_')) for _, k, n, _, _ in out)
print('members:', len(out))
for k in ('field', 'getter', 'setter', 'method', 'ctor', '?'):
    print(k, 'public=', cnt[(k, False)], 'private=', cnt[(k, True)])
for idx, k, n, st, s in out:
    print('%5d %-7s %-6s %-34s %s' % (idx, k, 'static' if st else '', n, s))
