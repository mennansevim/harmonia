import sys
sys.path.insert(0, '/tmp/astra-arch')
import json
import os
from collections import defaultdict
from dartlex import ROOT, directives, resolve, dart_files, rel, line_count

classes = {r['file']: r for r in json.load(open('/tmp/astra-arch/classes.json'))}
UNREACH = {'a_yalniz_test', 'b_hic_kimse', 'c_tool_it'}


def label(f):
    n = f.lower()
    if any(k in n for k in ('chord', 'triad')):
        return 'AKOR'
    if f.startswith('lib/features/') or f in (
        'lib/app/resonia_app.dart', 'lib/app/app_channel.dart',
        'lib/application/app_shell_controller.dart', 'lib/application/profile_repository.dart',
        'lib/infrastructure/storage/file_profile_repository.dart',
        'lib/application/audio_lab_controller.dart', 'lib/application/interval_controller.dart',
        'lib/application/pitch_comparison_controller.dart', 'lib/application/melody_practice_playback.dart',
        'lib/application/review_playback.dart', 'lib/application/data_export.dart',
        'lib/domain/learning/practice_resume.dart', 'lib/domain/learning/skill_report.dart',
        'lib/domain/learning/starting_check.dart', 'lib/domain/audio/live_visual_feedback.dart',
        'lib/domain/audio/visual_feedback_frame.dart'):
        return 'ESKI'
    if f.startswith('lib/domain/human_review/') or f.startswith('lib/domain/teaching/') or f in (
        'lib/domain/social/peer_comparison.dart', 'lib/domain/learning/micro_lesson_codec.dart',
        'lib/domain/learning/weekly_practice_report.dart'):
        return 'GELECEK'
    if 'mock' in n or f in ('lib/domain/audio/melody_analyzer.dart', 'lib/trainer/koro/particle_flow_demo.dart',
                           'lib/domain/audio/latency_repeat_comparison.dart') or classes[f]['cls'] == 'c_tool_it':
        return 'TEST_ARAC'
    if f in ('lib/trainer/content/did_you_know.dart', 'lib/domain/models/exercise_attempt.dart',
             'lib/domain/models/user.dart', 'lib/domain/models/skill_progress.dart',
             'lib/trainer/ui/dissolve_on_done.dart'):
        return 'OLU'
    return '??'

rows = [r for r in classes.values() if r['cls'] in UNREACH]
agg = defaultdict(lambda: [0, 0])
for r in rows:
    r['label'] = label(r['file'])
    agg[(r['cls'], r['label'])][0] += 1
    agg[(r['cls'], r['label'])][1] += r['lines']
for k in sorted(agg):
    print(k, agg[k])
lab = defaultdict(lambda: [0, 0])
for r in rows:
    lab[r['label']][0] += 1; lab[r['label']][1] += r['lines']
print(dict(lab))

# tests: which tests only touch unreachable code
test_files = dart_files('test')
tinfo = []
for t in test_files:
    libs = set()
    for kind, uri, line in directives(t):
        p = resolve(t, uri)
        if p and p.startswith(ROOT + '/lib/'):
            libs.add(rel(p))
    if not libs:
        continue
    un = [l for l in libs if classes[l]['cls'] in UNREACH]
    tinfo.append({'test': rel(t), 'lines': line_count(t), 'libs': len(libs), 'unreach': len(un),
                  'only_unreach': len(un) == len(libs), 'labels': sorted({label(l) for l in un})})
only = [t for t in tinfo if t['only_unreach']]
mixed = [t for t in tinfo if 0 < t['unreach'] < t['libs']]
print('tests touching lib:', len(tinfo), 'only-unreachable:', len(only), sum(t['lines'] for t in only),
      'mixed:', len(mixed), sum(t['lines'] for t in mixed))
with open('/tmp/astra-arch/tests_unreach.json', 'w') as fh:
    json.dump({'only': only, 'mixed': mixed}, fh, indent=1)
with open('/tmp/astra-arch/unreach_labeled.json', 'w') as fh:
    json.dump(sorted(rows, key=lambda r: (r['label'], r['file'])), fh, indent=1)
for t in mixed:
    print('MIXED', t['test'], t['lines'], t['libs'], t['unreach'], t['labels'])
for t in sorted(only, key=lambda t: t['labels']):
    print('ONLY', t['test'], t['lines'], t['labels'])
