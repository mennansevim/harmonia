import sys
sys.path.insert(0, '/tmp/astra-arch')
import json
import re
from collections import Counter, defaultdict
from dartlex import ROOT, strip_comments, iter_strings, dart_files, rel

TR_CH = re.compile(r'[çğıöşüÇĞİÖŞÜ]')
classes = {r['file']: r['cls'] for r in json.load(open('/tmp/astra-arch/classes.json'))}
CATALOG = {'lib/l10n/catalogs.dart', 'lib/choir/app/choir_text.dart', 'lib/domain/lang.dart'}

per_file = Counter()
per_file_all_str = Counter()
tr_calls = Counter()
ct_calls = Counter()
ternary = []
total_tr_literals = 0
rows = []
for f in dart_files('lib'):
    r = rel(f)
    src = open(f, encoding='utf-8').read()
    nc = strip_comments(src)
    n = 0
    for line, body, q in iter_strings(nc):
        per_file_all_str[r] += 1
        if TR_CH.search(body):
            n += 1
    per_file[r] = n
    # tr( calls (same regex as tool/extract_strings.dart for tr)
    tr_calls[r] = len(re.findall(r'(?<![A-Za-z0-9_$.])tr\(', nc))
    ct_calls[r] = len(re.findall(r'(?<![A-Za-z0-9_$.])_\(\s*\n?\s*[\'"]', nc))
    for m in re.finditer(r'(Lang\.en|\ben|isTr|isEnglish)\s*\?\s*[\'"]', nc):
        ternary.append((r, nc.count('\n', 0, m.start()) + 1, m.group(0)))

def agg(pred):
    fs = [r for r in per_file if pred(r)]
    return {'files_with_tr': sum(1 for r in fs if per_file[r]), 'tr_literals': sum(per_file[r] for r in fs),
            'tr_calls': sum(tr_calls[r] for r in fs), 'ct_calls': sum(ct_calls[r] for r in fs)}

out = {
    'all_lib': agg(lambda r: True),
    'lib_minus_catalog': agg(lambda r: r not in CATALOG),
    'uretim_main': agg(lambda r: classes.get(r) == 'uretim_main'),
    'uretim_main_minus_catalog': agg(lambda r: classes.get(r) == 'uretim_main' and r not in CATALOG),
    'top15': per_file.most_common(15),
    'top15_trcalls': tr_calls.most_common(15),
    'ct_calls_choir_text': ct_calls['lib/choir/app/choir_text.dart'],
    'ternary_literal': ternary,
}
print(json.dumps(out, indent=1, ensure_ascii=False))
