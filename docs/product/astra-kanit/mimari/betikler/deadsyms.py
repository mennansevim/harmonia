import sys
sys.path.insert(0,'/tmp/astra-arch')
import re, json, os, collections
from dartlex import ROOT, strip_comments, dart_files, rel
from decls import top_level, blank_strings
cls={r['file']:r['cls'] for r in json.load(open('/tmp/astra-arch/classes.json'))}
texts={rel(f): blank_strings(strip_comments(open(f).read())) for f in dart_files('lib')+dart_files('test')+dart_files('tool')+dart_files('integration_test')}
# token index
tok=collections.defaultdict(lambda: collections.Counter())
for f,s in texts.items():
    for m in re.finditer(r'[A-Za-z_$][\w$]*', s): tok[m.group(0)][f]+=1
res=[]
for f in sorted(texts):
    if not f.startswith('lib/') or cls[f]!='uretim_main': continue
    for d in top_level(os.path.join(ROOT,f)):
        n=d['name']
        if not re.fullmatch(r'[A-Za-z]\w*', n) or n in ('main','build'): continue
        if d['kind'] not in ('class','func','enum','var','getter','mixin','extension','typedef'): continue
        uses=tok[n]
        own=uses.get(f,0)
        others={k:v for k,v in uses.items() if k!=f}
        others_lib={k:v for k,v in others.items() if k.startswith('lib/')}
        selfexpected = 2 if d['kind']=='class' else 1
        if not others and own<=selfexpected:
            res.append(('HIC', f, d['start'], d['kind'], n, d['len']))
        elif not others_lib and own<=selfexpected and others:
            res.append(('YALNIZ_TEST', f, d['start'], d['kind'], n, d['len']))
for r in res: print('%-11s %s:%d %s %s (%d satır)'%r)
print(len(res), sum(r[5] for r in res))
