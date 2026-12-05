import '../../domain/lang.dart';

/// P4 "short phrase lessons": three lessons that join pitch, breath and
/// rhythm work in short musical phrases. Built only from existing exercises
/// (echo melodies, the breath guide, clap rhythms); no new audio, songs or
/// lyrics. Developer drafts awaiting educator approval, like the echo
/// melodies and aksak patterns they use. A step is "done" when it was gone
/// through (a round finished), never when it was scored right: lessons give
/// no mark, XP, level or daily-route credit.
enum PhraseStepKind { breath, echo, drill, clap }

class PhraseStep {
  const PhraseStep._(this.kind, this.contentId, this._title, this._cue);

  /// A breath guide of [seconds].
  const PhraseStep.breath(int seconds, String title, String cue)
    : this._(PhraseStepKind.breath, '$seconds', title, cue);

  /// Hear and sing back echo melody [melodyId].
  const PhraseStep.echo(String melodyId, String title, String cue)
    : this._(PhraseStepKind.echo, melodyId, title, cue);

  /// The two-note rehearsal of [melodyId], then the whole melody.
  const PhraseStep.drill(String melodyId, String title, String cue)
    : this._(PhraseStepKind.drill, melodyId, title, cue);

  /// Clap back clap rhythm [rhythmId].
  const PhraseStep.clap(String rhythmId, String title, String cue)
    : this._(PhraseStepKind.clap, rhythmId, title, cue);

  final PhraseStepKind kind;

  /// Melody id, rhythm id, or the breath guide's seconds.
  final String contentId;

  /// "TR|EN" pairs, read through [tr].
  final String _title, _cue;
  String get title => _pick(_title);

  /// What to do and what to listen for in this step.
  String get cue => _pick(_cue);

  int get breathSeconds => int.parse(contentId);
}

String _pick(String pair) {
  final i = pair.indexOf('|');
  return i < 0 ? pair : tr(pair.substring(0, i), pair.substring(i + 1));
}

class PhraseLesson {
  const PhraseLesson({
    required this.id,
    required this._title,
    required this._outcome,
    required this._success,
    required this.steps,
    required this.returnStep,
  });

  final String id;
  final String _title, _outcome, _success;
  String get title => _pick(_title);

  /// The lesson's one musical outcome (kazanım).
  String get outcome => _pick(_outcome);

  /// When the lesson counts as gone through; never a score.
  String get success => _pick(_success);
  final List<PhraseStep> steps;

  /// The step "back to the phrase" returns to after work on a detail.
  final int returnStep;
}

/// Content version of the lesson drafts; bump when a lesson changes.
const phraseLessonsVersion = 'draft-phrase-1';

const phraseLessons = [
  PhraseLesson(
    id: 'phrase-rise-fall',
    title: 'Çıkış ve iniş|Rising and falling',
    outcome:
        'İki ses arasında temiz çıkıp inmek.|Moving cleanly up and down '
        'between notes.',
    success:
        'Her adımda bir turu bitirmen yeter. Ders puan vermez; renkli '
        'notalar yalnız o turu gösterir.|Finishing one round per step is '
        'enough. The lesson gives no mark; the coloured notes show that '
        'round only.',
    returnStep: 4,
    steps: [
      PhraseStep.echo(
        'l1-up',
        'Çıkan üç ses|Three rising notes',
        'Dinle, sonra aynı sırayla söyle. Her ses bir öncekinden biraz '
            'yukarıda.|Listen, then sing them in order. Each note sits a '
            'little above the last.',
      ),
      PhraseStep.echo(
        'l1-down',
        'İnen üç ses|Three falling notes',
        'Şimdi aşağı. İnerken sesi düşürme; her basamağı ayrı duy.|Now '
            'down. Do not let the voice sag; hear each step on its own.',
      ),
      PhraseStep.echo(
        'l5-hill',
        'Tepe|Hill',
        'Beş ses: çık, dön, in. Hangi geçişin zor geldiğine dikkat et.|Five '
            'notes: up, turn, down. Notice which step feels hard.',
      ),
      PhraseStep.drill(
        'l5-hill',
        'Zor geçişi çalış|Practise the hard step',
        'Az önce söylediğin “Tepe”den seni zorlayan iki notayı seç, yavaş '
            'dinle ve söyle.|Pick the two notes of the “Hill” you just sang '
            'that were hard for you, listen slowly and sing them.',
      ),
      PhraseStep.echo(
        'l5-hill',
        'Cümleye dön|Back to the phrase',
        'Tepe’yi baştan sona söyle: çık, dön, in.|Sing Hill from start to '
            'end: up, turn, down.',
      ),
    ],
  ),
  PhraseLesson(
    id: 'phrase-breath',
    title: 'Cümle sonunda nefes|Breathing at the phrase end',
    outcome:
        'Cümleyi bitirip sakin bir nefesle yenisine başlamak.|Ending a '
        'phrase and starting the next on a calm breath.',
    success:
        'Nefes rehberini bitir ve iki cümleyi birer kez söyle. Nefes '
        'ölçülmez; işaretler yalnız yönlendirmedir.|Finish the breath '
        'guide and sing each phrase once. Breathing is not measured; the '
        'cues are guidance only.',
    returnStep: 1,
    steps: [
      PhraseStep.breath(
        60,
        'Nefesi hazırla|Set up the breath',
        'Bir dakika: burundan al, yavaşça ver. Omuzlar aşağıda.|One '
            'minute: in through the nose, out slowly. Shoulders down.',
      ),
      PhraseStep.echo(
        'l11-wave',
        'Uzun dalga|Long wave',
        'Altı sesi tek nefeste söyle. Cümle bitince ağzını kapat, burundan '
            'sessizce nefes al.|Sing the six notes on one breath. When the '
            'phrase ends, close your mouth and breathe in quietly.',
      ),
      PhraseStep.echo(
        'l13-turn',
        'Çık ve dön|Up and turn',
        'Yedi ses daha uzun bir cümle. Başlamadan önce nefesi al; '
            'cümlenin ortasında nefes alma.|Seven notes, a longer phrase. '
            'Breathe before you start; do not breathe mid-phrase.',
      ),
    ],
  ),
  PhraseLesson(
    id: 'phrase-groups',
    title: 'Ritmi gruplamak|Grouping the rhythm',
    outcome:
        'Kısa ve uzun grupları hissederek ritmi taşımak.|Carrying a rhythm '
        'by feeling its short and long groups.',
    success:
        'Her ritmi bir kez alkışla ve ezgiyi bir kez söyle. Ezgide '
        'zamanlama ölçülmez; yalnız notaların sırası karşılaştırılır.|Clap '
        'each rhythm once and sing the melody once. Timing is not measured '
        'in the melody; only note order is compared.',
    returnStep: 3,
    steps: [
      PhraseStep.clap(
        'draft-aksak-5-8',
        '5/8: kısa–uzun|5/8: short–long',
        'İki ölçü dinle, grup başlarında alkışla: iki, üç.|Hear two bars, '
            'clap at the start of each group: two, three.',
      ),
      PhraseStep.clap(
        'draft-aksak-7-8',
        '7/8: kısa–kısa–uzun|7/8: short–short–long',
        'Şimdi iki, iki, üç. Uzun grubun sonunu acele etme.|Now two, two, '
            'three. Do not rush the end of the long group.',
      ),
      PhraseStep.echo(
        'l5-scale',
        'Beş ses|Five notes',
        'Ritimden sonra perdeye dön: beş sesi dinle ve aynı sırayla söyle. '
            'Bu adımda zamanlama ölçülmez; eğitimci, ezginin aksak '
            'ritimle söylenip söylenmeyeceğine karar verecek.|After the '
            'rhythm, back to pitch: hear five notes and sing them in order. '
            'Timing is not measured here; an educator will decide whether '
            'the melody should be sung in the odd metre.',
      ),
      PhraseStep.clap(
        'draft-aksak-7-8',
        'Ritme dön|Back to the rhythm',
        '7/8’i bir kez daha alkışla; gruplar şimdi daha tanıdık.|Clap 7/8 '
            'once more; the groups are familiar now.',
      ),
    ],
  ),
];

/// Answers-map key: lesson id → day key it was last gone through.
const phraseLessonsKey = 'phraseLessons';

/// Day key the lesson was last fully gone through, or null.
String? phraseLessonDoneDay(Map<String, Object?> answers, String id) {
  final m = answers[phraseLessonsKey];
  if (m is! Map) return null;
  final v = m[id];
  return v is String ? v : null;
}

void markPhraseLessonDone(Map<String, Object?> answers, String id, String day) {
  final m = answers[phraseLessonsKey];
  answers[phraseLessonsKey] = {if (m is Map) ...m, id: day};
}
