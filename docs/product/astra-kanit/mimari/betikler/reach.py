import sys
sys.path.insert(0, '/tmp/astra-arch')
import json
import os
from collections import defaultdict, deque
from dartlex import ROOT, directives, resolve, dart_files, rel, line_count

lib_files = dart_files('lib')
test_files = dart_files('test')
tool_files = dart_files('tool')
it_files = dart_files('integration_test')
all_files = lib_files + test_files + tool_files + it_files

edges = defaultdict(list)  # file -> [(kind, target, line)]
importers = defaultdict(list)  # target -> [(src, kind, line)]
missing = []
for f in all_files:
    for kind, uri, line in directives(f):
        t = resolve(f, uri)
        if t is None:
            continue
        if not os.path.exists(t):
            missing.append((rel(f), line, uri))
            continue
        edges[f].append((kind, t, line))
        importers[t].append((f, kind, line))


def reach(roots):
    seen = set()
    dq = deque(roots)
    while dq:
        x = dq.popleft()
        if x in seen:
            continue
        seen.add(x)
        for _, t, _ in edges.get(x, []):
            if t not in seen:
                dq.append(t)
    return seen

P = lambda p: os.path.join(ROOT, p)
main_only = reach([P('lib/main.dart')])
prod_entries = [P('lib/main.dart'), P('lib/main_starter_triad_qa.dart'), P('lib/main_teacher_dashboard.dart')]
dev_entries = [P('lib/clap_gallery.dart'), P('lib/exercise_gallery.dart'), P('lib/dev/mascot_preview.dart')]
r_prod = reach(prod_entries)
r_all_entries = reach(prod_entries + dev_entries)
r_per_entry = {rel(e): reach([e]) for e in prod_entries + dev_entries}
r_test = reach(test_files)
r_tool = reach(tool_files)
r_it = reach(it_files)

lib_set = set(lib_files)
loc = {f: line_count(f) for f in lib_files}

def summarize(name, s):
    fs = [f for f in lib_files if f in s]
    return {'name': name, 'files': len(fs), 'lines': sum(loc[f] for f in fs)}

out = {
    'lib_total': {'files': len(lib_files), 'lines': sum(loc.values())},
    'test_files': len(test_files), 'tool_files': len(tool_files), 'it_files': len(it_files),
    'reach': [summarize('main.dart', main_only), summarize('3 main*', r_prod),
              summarize('main* + dev girişleri', r_all_entries)]
              + [summarize(k, v) for k, v in r_per_entry.items()],
    'missing_targets': missing,
}

# Unreachable from main.dart only
unreach_main = [f for f in lib_files if f not in main_only]
rows = []
for f in unreach_main:
    imp = importers.get(f, [])
    direct_test = sorted({rel(s) for s, _, _ in imp if s.startswith(P('test/'))})
    direct_lib = sorted({rel(s) for s, _, _ in imp if s.startswith(P('lib/'))})
    direct_tool = sorted({rel(s) for s, _, _ in imp if s.startswith(P('tool/')) or s.startswith(P('integration_test/'))})
    rows.append({
        'file': rel(f), 'lines': loc[f],
        'other_main': sorted(rel(e) for e, s in ((e, r_per_entry[rel(e)]) for e in prod_entries[1:] + dev_entries) if f in s),
        'reach_test': f in r_test, 'reach_tool': f in r_tool, 'reach_it': f in r_it,
        'direct_test_importers': direct_test, 'direct_lib_importers': direct_lib,
        'direct_tool_it_importers': direct_tool,
    })
out['unreachable_from_main'] = rows
with open('/tmp/astra-arch/reach.json', 'w') as fh:
    json.dump(out, fh, indent=1, ensure_ascii=False)

# Fan-in for reachable lib files
fanin = {rel(f): len({s for s, _, _ in importers.get(f, []) if s.startswith(P('lib/'))}) for f in lib_files}
with open('/tmp/astra-arch/fanin.json', 'w') as fh:
    json.dump(fanin, fh, indent=1)

print(json.dumps({k: out[k] for k in ('lib_total', 'test_files', 'tool_files', 'it_files', 'reach', 'missing_targets')}, indent=1, ensure_ascii=False))

# categories
cat = defaultdict(list)
for r in rows:
    if r['other_main']:
        k = 'baska_giris'
    elif r['reach_tool'] or r['reach_it']:
        k = 'tool_it'
    elif r['reach_test']:
        k = 'yalniz_test'
    else:
        k = 'hic_kimse'
    r['cat'] = k
    cat[k].append(r)
for k, v in cat.items():
    print(k, len(v), sum(x['lines'] for x in v))
with open('/tmp/astra-arch/reach.json', 'w') as fh:
    json.dump(out, fh, indent=1, ensure_ascii=False)

# ---- classification relative to ALL 6 entries (main + main_* + dev galleries)
def classify(f):
    if f in main_only: return 'uretim_main'
    if f in r_prod: return 'diger_main'
    if f in r_all_entries: return 'dev_vitrin'
    if f in r_tool or f in r_it: return 'c_tool_it'
    if f in r_test: return 'a_yalniz_test'
    return 'b_hic_kimse'

full = []
for f in lib_files:
    imp = importers.get(f, [])
    full.append({
        'file': rel(f), 'lines': loc[f], 'cls': classify(f),
        'entries': sorted(k for k, s in r_per_entry.items() if f in s),
        'reach_test': f in r_test, 'reach_tool': f in r_tool, 'reach_it': f in r_it,
        'imp_test': sorted({(rel(s), ln) for s, _, ln in imp if s.startswith(P('test/'))}),
        'imp_lib': sorted({(rel(s), ln) for s, _, ln in imp if s.startswith(P('lib/'))}),
        'imp_tool_it': sorted({(rel(s), ln) for s, _, ln in imp if s.startswith(P('tool/')) or s.startswith(P('integration_test/'))}),
    })
with open('/tmp/astra-arch/classes.json', 'w') as fh:
    json.dump(full, fh, indent=1, ensure_ascii=False)
agg = defaultdict(lambda: [0, 0])
for r in full:
    agg[r['cls']][0] += 1; agg[r['cls']][1] += r['lines']
print(dict(agg))
