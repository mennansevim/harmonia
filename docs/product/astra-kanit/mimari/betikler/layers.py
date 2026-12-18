import sys
sys.path.insert(0, '/tmp/astra-arch')
import json
import re
import collections
from dartlex import ROOT, directives, resolve, dart_files, rel, line_count

cls = {r['file']: r['cls'] for r in json.load(open('/tmp/astra-arch/classes.json'))}


def layer(r):
    p = r.split('/')
    if p[1] in ('trainer', 'choir'):
        return p[1] + '/' + (p[2] if len(p) > 3 else '(root)')
    return p[1] if len(p) > 2 else '(lib root)'


files = dart_files('lib')
# folder sizes
sizes = collections.defaultdict(lambda: [0, 0, 0, 0])
for f in files:
    r = rel(f)
    lc = line_count(f)
    L = layer(r)
    sizes[L][0] += 1; sizes[L][1] += lc
    if cls[r] == 'uretim_main':
        sizes[L][2] += 1; sizes[L][3] += lc
print('Katman/klasör  dosya  satır  üretim_dosya  üretim_satır')
for k, v in sorted(sizes.items(), key=lambda kv: -kv[1][1]):
    print('%-26s %4d %7d %4d %7d' % (k, *v))

matrix = collections.Counter()
viol = collections.defaultdict(list)
DOMAIN_LIKE = ('domain', 'trainer/domain', 'choir/domain')
UI_LIKE = ('features', 'trainer/home', 'trainer/learn', 'trainer/koro', 'trainer/quiz', 'trainer/ui', 'trainer/stats',
           'trainer/settings', 'trainer/onboarding', 'trainer/prepare', 'trainer/practice', 'trainer/exam',
           'trainer/ranking', 'choir/app', 'trainer/app', 'teacher_review')
for f in files:
    r = rel(f)
    Ls = layer(r)
    for kind, uri, line in directives(f):
        if kind == 'part':
            continue
        if uri.startswith('package:flutter/') or uri.startswith('package:flutter_test'):
            if Ls in DOMAIN_LIKE:
                viol['domain -> flutter'].append((r, line, uri, cls[r]))
            if Ls == 'application':
                viol['application -> flutter (bilgi)'].append((r, line, uri, cls[r]))
            continue
        if uri.startswith('package:') and not uri.startswith('package:resonia/'):
            pkg = uri.split('/')[0]
            if Ls in DOMAIN_LIKE and pkg not in ('package:meta', 'package:collection', 'package:crypto'):
                viol['domain -> 3. parti paket'].append((r, line, uri, cls[r]))
            continue
        t = resolve(f, uri)
        if t is None:
            continue
        tr = rel(t)
        Lt = layer(tr)
        matrix[(Ls, Lt)] += 1
        if Ls in DOMAIN_LIKE and Lt not in DOMAIN_LIKE and Lt != 'domain':
            viol['domain -> ' + Lt].append((r, line, tr, cls[r]))
        if Ls in UI_LIKE and Lt == 'infrastructure':
            viol['UI -> infrastructure'].append((r, line, tr, cls[r]))
        if Ls == 'application' and (Lt in UI_LIKE):
            viol['application -> UI'].append((r, line, tr, cls[r]))
        if Ls == 'application' and Lt == 'infrastructure':
            viol['application -> infrastructure'].append((r, line, tr, cls[r]))
        if Ls == 'infrastructure' and (Lt in UI_LIKE or Lt == 'application'):
            viol['infrastructure -> ' + ('UI' if Lt in UI_LIKE else 'application')].append((r, line, tr, cls[r]))
        if Ls == 'trainer/state' and Lt in UI_LIKE:
            viol['trainer/state -> UI'].append((r, line, tr, cls[r]))
        if Ls in ('features',) and Lt.startswith('trainer/'):
            viol['features (eski) -> trainer'].append((r, line, tr, cls[r]))
        if Ls.startswith('trainer/') and Lt == 'features':
            viol['trainer -> features (eski klasör)'].append((r, line, tr, cls[r]))

print()
for k, v in sorted(viol.items()):
    prod = [x for x in v if x[3] == 'uretim_main']
    print('##', k, 'toplam', len(v), 'üretim', len(prod), 'dosya(üretim)', len({x[0] for x in prod}))
    for x in prod[:60]:
        print('   %s:%d -> %s' % (x[0], x[1], x[2]))
json.dump({k: v for k, v in viol.items()}, open('/tmp/astra-arch/layers.json', 'w'), indent=1)
