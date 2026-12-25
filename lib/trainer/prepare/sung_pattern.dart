import 'dart:math' as math;

import '../../domain/lang.dart';
import '../domain/trainers.dart';

/// One sung pattern: a short note shape on a syllable, moved by semitones
/// from key to key. The one model for the personal warm-up and the choir's
/// (KORO-REF-01 decision 7: no choir copy).
class SungPattern {
  const SungPattern({
    required this.id,
    required this.titleTr,
    required this.titleEn,
    required this.howTr,
    required this.howEn,
    required this.syllable,
    required this.steps,
    this.noteSeconds = 0.55,
    this.repeats = 3,
    this.syllables = const [],
    this.soundSeconds,
    this.silentStep,
    this.easierTr = '',
    this.easierEn = '',
    this.focus = const [],
    this.glide = false,
  });
  final String id;
  final String titleTr, titleEn, howTr, howEn;

  /// What is sung, shown large on the step page ("mmm", "brrr").
  final String syllable;

  /// Semitones above the starting note, in order.
  final List<int> steps;
  final double noteSeconds;
  final int repeats;

  /// What is sung on each note, when it changes ("mi", "me", ...); empty
  /// when [syllable] says it all.
  final List<String> syllables;

  /// How long each note sounds inside its [noteSeconds]; null: all of it.
  final double? soundSeconds;

  /// A step (semitones above the starting note) that is neither played nor
  /// sung, only thought. Its time passes in silence.
  final int? silentStep;

  /// What to do instead when it is hard; empty when [how] says it.
  final String easierTr, easierEn;

  /// One thing to listen for per repeat, for whoever leads (tr, en).
  final List<(String, String)> focus;

  /// Slid between its [steps] without stopping on them (a siren): the piano
  /// gives only the note it starts from.
  final bool glide;

  bool isSilent(int index) => steps[index] == silentStep;

  SungPattern withSilentStep(int step) => SungPattern(
    id: id,
    titleTr: titleTr,
    titleEn: titleEn,
    howTr: howTr,
    howEn: howEn,
    syllable: syllable,
    steps: steps,
    noteSeconds: noteSeconds,
    repeats: repeats,
    syllables: syllables,
    soundSeconds: soundSeconds,
    silentStep: step,
    easierTr: easierTr,
    easierEn: easierEn,
    focus: focus,
    glide: glide,
  );

  String get title => tr(titleTr, titleEn);
  String get how => tr(howTr, howEn);
  String get easier => tr(easierTr, easierEn);
  int get span => steps.reduce((a, b) => a > b ? a : b);

  /// What is sung on note [index].
  String syllableAt(int index) =>
      syllables.isEmpty ? syllable : syllables[index];

  /// Seconds from one note to the next.
  double get stride => noteSeconds + _noteGap;
}

/// Draft warm-up set (developer proposal; EDU-01 educator review pending).
/// Common gentle shapes only: no range-stretching, no technique diagnosis.
const warmUpPatterns = [
  SungPattern(
    id: 'hum-down',
    titleTr: 'Mırıldanma',
    titleEn: 'Humming',
    howTr:
        'Dudaklar kapalı, "mmm" diye yukarıdan aşağı in. Rahat bir sesle, '
        'bağırmadan.',
    howEn:
        'Lips closed, hum "mmm" from the top note down. Easy volume, no '
        'pushing.',
    syllable: 'mmm',
    steps: [7, 5, 4, 2, 0],
    easierTr: 'Zor gelirse yalnız son üç notayı söyle.',
    easierEn: 'If it is hard, sing only the last three notes.',
    focus: [
      ('Dişler aralık, çene serbest', 'Teeth apart, jaw loose'),
      ('Sesi küçült, titreşimi dudakta duy', 'Smaller; feel it at the lips'),
    ],
  ),
  SungPattern(
    id: 'lip-trill',
    titleTr: 'Dudak titretme',
    titleEn: 'Lip trill',
    howTr:
        'Dudakları gevşek bırakıp "brrr" diye titret; çıkıp geri in. Zor '
        'gelirse "vvv" de olur.',
    howEn:
        'Let your lips flutter on "brrr", up and back down. If it is hard, '
        '"vvv" works too.',
    syllable: 'brrr',
    steps: [0, 4, 7, 4, 0],
    focus: [
      ('Çene serbest', 'Loose jaw'),
      ('Nefes kesilmeden aksın', 'Keep the breath moving'),
      ('Omuzlar aşağıda', 'Shoulders low'),
    ],
  ),
  SungPattern(
    id: 'five-note',
    titleTr: 'Beş nota "mi-a"',
    titleEn: 'Five notes on "mee-ah"',
    howTr: '"Mi" ile çık, "a" ile in. Çene serbest, ağız rahat açık.',
    howEn: 'Go up on "mee", come down on "ah". Loose jaw, mouth easily open.',
    syllable: 'mi · a',
    steps: [0, 2, 4, 5, 7, 5, 4, 2, 0],
    noteSeconds: 0.45,
    syllables: ['mi', 'mi', 'mi', 'mi', 'mi', 'a', 'a', 'a', 'a'],
    easierTr: 'Zor gelirse 1-2-3-2-1 ile yetin.',
    easierEn: 'If it is hard, stay with 1-2-3-2-1.',
    focus: [
      ('Notalar bağlı', 'Join the notes'),
      ('"Mi"den "a"ya geçerken gürlük aynı', 'Same volume from "mee" to "ah"'),
    ],
  ),
];

/// Gap between notes and between repeats, in seconds.
const _noteGap = 0.08, _repeatGap = 1.2;

/// How many rising repeats fit inside [range] with two semitones spare at
/// each edge: at most [SungPattern.repeats], at least one.
int warmUpRepeats(SungPattern p, (int, int) range) {
  final (low, high) = range;
  final room = (high - 2) - (low + 2) - p.span + 1;
  return room.clamp(1, p.repeats);
}

/// First note of a pattern in the learner's practice range: two semitones
/// above the bottom when every repeat fits, else centred so a narrow range
/// is shared evenly above and below.
int warmUpStart(SungPattern p, (int, int) range) {
  final (low, high) = range;
  final repeats = warmUpRepeats(p, range);
  final top = high - 2 - p.span - (repeats - 1);
  final start = low + 2;
  return start <= top
      ? start
      : ((low + high) / 2 - (p.span + repeats - 1) / 2).round();
}

/// The whole guided pattern: each repeat a semitone higher than the last.
SoundSpec warmUpSpec(SungPattern p, int startMidi, {int? repeats}) {
  final events = <ToneEvent>[];
  var t = 0.0;
  for (var r = 0; r < (repeats ?? p.repeats); r++) {
    for (final s in p.steps) {
      events.add(ToneEvent(t, p.noteSeconds, [startMidi + r + s]));
      t += p.noteSeconds + _noteGap;
    }
    t += _repeatGap;
  }
  return SoundSpec(events);
}

/// Index of the note sounding at [seconds] into [spec], counting the gap
/// after a note as part of it; null before the first and after the last.
int? warmUpNoteAt(SoundSpec spec, double seconds) {
  if (seconds < 0) return null;
  for (var i = spec.events.length - 1; i >= 0; i--) {
    final e = spec.events[i];
    if (seconds >= e.startSeconds) {
      return seconds < e.startSeconds + e.durationSeconds + _noteGap ? i : null;
    }
  }
  return null;
}

/// How long a glide rests on its last note, and its given note sounds.
const _glideHold = 0.5, _glideCue = 1.0;

/// Seconds one key of [p] takes.
double sungKeySeconds(SungPattern p) => p.glide
    ? (p.steps.length - 1) * p.stride + _glideHold
    : p.steps.length * p.noteSeconds + (p.steps.length - 1) * _noteGap;

/// [p] once, from [root]: single notes only, so the piano recordings can
/// play it. A silent step is a gap, not an empty event.
SoundSpec sungKeySpec(SungPattern p, int root) => SoundSpec([
  if (p.glide)
    ToneEvent(0, _glideCue, [root + p.steps.first])
  else
    for (final (i, s) in p.steps.indexed)
      if (!p.isSilent(i))
        ToneEvent(
          i * (p.noteSeconds + _noteGap),
          p.soundSeconds ?? p.noteSeconds,
          [root + s],
        ),
]);

/// The time in which one key of [p] is sung back. Never played.
SoundSpec sungBackSpec(SungPattern p, int root) => p.glide
    ? SoundSpec([
        ToneEvent(0, sungKeySeconds(p), [root]),
      ])
    : sungKeySpec(p, root);

/// The step of [p] at [seconds] into one key, silent ones included.
int? sungStepAt(SungPattern p, double seconds) {
  if (seconds < 0) return null;
  final i = seconds ~/ (p.noteSeconds + _noteGap);
  return i < p.steps.length ? i : null;
}

/// The lowest and highest note a sung pattern may ask for. The recordings
/// begin at E1 (one semitone under it by moving it) and go on above G♯5; the
/// top stays here because it also decides how high a singer is taken.
const recordedNotes = (27, 80);

/// Whether [p] from [root] can be played from the piano recordings alone.
bool rootRecorded(SungPattern p, int root) =>
    root >= recordedNotes.$1 && root + p.span <= recordedNotes.$2;

/// The starting notes of [p] for a singer with [range]: up by semitones and
/// back to where it began. Every note stays inside both the range and
/// [recordedNotes]; empty when the pattern does not fit.
List<int> sungKeys(SungPattern p, (int, int) range) {
  final low = math.max(range.$1, recordedNotes.$1);
  final high = math.min(range.$2, recordedNotes.$2);
  if (high - low < math.max(p.span, 2)) return const [];
  final fit = (low, high);
  // One held note belongs in the middle of the voice, not near the bottom.
  final repeats = p.span == 0 ? p.repeats.clamp(1, 3) : warmUpRepeats(p, fit);
  final start = p.span == 0
      ? (low + high) ~/ 2 - repeats ~/ 2
      : warmUpStart(p, fit);
  return [
    for (var k = 0; k < repeats; k++) start + k,
    for (var k = repeats - 2; k >= 0; k--) start + k,
  ];
}
