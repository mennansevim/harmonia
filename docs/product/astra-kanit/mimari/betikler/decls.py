import sys
sys.path.insert(0, '/tmp/astra-arch')
import re
import json
from dartlex import ROOT, strip_comments


def blank_strings(nc):
    out = []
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
            seg = nc[i:j + len(q)]
            out.append(q + re.sub(r'[^\n]', ' ', seg[len(q):-len(q)] if len(seg) >= 2 * len(q) else '') + q)
            i = j + len(q)
            continue
        out.append(c)
        i += 1
    return ''.join(out)


DECL_RE = re.compile(r'^(?:(?:abstract|sealed|final|base|interface|mixin)\s+)*(class|mixin|enum|extension(?:\s+type)?|typedef)\s+(\w+)?')
EXT_RE = re.compile(r'\bextends\s+([\w<>, ?]+?)(?:\s+(?:with|implements)\b|\s*\{)')


def top_level(path):
    src = open(path, encoding='utf-8').read()
    code = blank_strings(strip_comments(src))
    lines = code.split('\n')
    decls = []
    depth = 0
    cur = None
    for idx, ln in enumerate(lines, 1):
        start_depth = depth
        if start_depth == 0 and ln and not ln[0].isspace() and not ln[0] in '})]':
            s = ln.strip()
            if not re.match(r'^(import|export|part|library)\b', s) and not s.startswith('@'):
                m = DECL_RE.match(s)
                if m:
                    kind, name = m.group(1), m.group(2) or ''
                    if kind.startswith('extension') and name in ('on', ''):
                        name = '(unnamed ext)'
                else:
                    fm = re.match(r'^(?:const|final|var|late)\s+(?:[\w<>?,\s]+\s+)?(\w+)\s*=', s)
                    if fm:
                        kind, name = 'var', fm.group(1)
                    else:
                        gm = re.match(r'^(?:[\w<>?,.\s]+\s+)?get\s+(\w+)', s)
                        fn = re.match(r'^(?:[\w<>?,.\[\]\s]+\s+)?(\w+)\s*(?:<[^>]*>)?\s*\(', s)
                        if gm:
                            kind, name = 'getter', gm.group(1)
                        elif fn:
                            kind, name = 'func', fn.group(1)
                        else:
                            kind, name = 'other', s[:40]
                cur = {'kind': kind, 'name': name, 'start': idx, 'end': idx, 'sig': s[:120]}
                decls.append(cur)
        depth += sum(ln.count(c) for c in '{([') - sum(ln.count(c) for c in '})]')
        if decls:
            decls[-1]['end'] = idx if depth > 0 or start_depth > 0 or decls[-1]['start'] == idx else decls[-1]['end']
    # extends info
    for d in decls:
        seg = '\n'.join(lines[d['start'] - 1:min(d['start'] + 3, len(lines))])
        em = EXT_RE.search(seg)
        if d['kind'] == 'class' and em:
            d['extends'] = em.group(1).strip()
        d['len'] = d['end'] - d['start'] + 1
    return decls


if __name__ == '__main__':
    for p in sys.argv[1:]:
        ds = top_level(ROOT + '/' + p)
        print('#####', p, len(ds))
        for d in ds:
            print('%5d-%-5d %4d %-8s %-40s %s' % (d['start'], d['end'], d['len'], d['kind'], d['name'], d.get('extends', '')))
