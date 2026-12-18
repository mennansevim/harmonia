import sys
sys.path.insert(0, '/tmp/astra-arch')
import json
import re
from collections import Counter
from dartlex import strip_comments, dart_files, rel

TR_CH = re.compile(r'[çğıöşüÇĞİÖŞÜ]')
classes = {r['file']: r['cls'] for r in json.load(open('/tmp/astra-arch/classes.json'))}


def strings_with_pos(nc):
    i, n = 0, len(nc)
    while i < n:
        c = nc[i]
        if c in ('"', "'"):
            raw = i > 0 and nc[i - 1] == 'r'
            triple = nc.startswith(c * 3, i)
            q = c * 3 if triple else c
            j = i + len(q)
            while j < n:
                if not raw and nc[j] == '\\':
                    j += 2
                    continue
                if nc.startswith(q, j):
                    break
                if nc[j] == '\n' and not triple:
                    break
                j += 1
            yield i, nc[i + len(q):j]
            i = j + len(q)
            continue
        i += 1


outside = Counter()
examples = {}
ctx = Counter()
for f in dart_files('lib'):
    r = rel(f)
    nc = strip_comments(open(f, encoding='utf-8').read())
    for pos, body in strings_with_pos(nc):
        if not TR_CH.search(body):
            continue
        before = nc[max(0, pos - 40):pos]
        b = before.rstrip()
        if re.search(r'(?<![A-Za-z0-9_$.])(tr|_)\(\s*$', before):
            continue  # first arg of a pair
        # adjacent string concatenation continuing a pair's first arg
        if b.endswith("'") or b.endswith('"'):
            continue
        outside[r] += 1
        line = nc.count('\n', 0, pos) + 1
        examples.setdefault(r, []).append((line, body[:60]))
        m = re.search(r'([A-Za-z_]\w*)\s*:\s*$', before)
        ctx['named_arg:' + m.group(1) if m else 'other'] += 1

tot = sum(outside.values())
prod = sum(v for k, v in outside.items() if classes.get(k) == 'uretim_main')
print('outside_pairs_total', tot, 'files', len(outside), 'uretim_main', prod)
for k, v in outside.most_common(15):
    print(v, k, classes.get(k), examples[k][:3])
print(ctx.most_common(20))
from collections import defaultdict
bycls = defaultdict(int)
for k, v in outside.items():
    bycls[classes.get(k)] += v
print(dict(bycls))
print('--- uretim_main outside-pair files')
for k, v in outside.most_common():
    if classes.get(k) == 'uretim_main':
        print(v, k, examples[k][:2])
