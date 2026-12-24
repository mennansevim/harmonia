import 'dart:math' as math;

import '../../trainer/prepare/sung_pattern.dart';
import 'choir.dart';
import 'guided_blocks.dart';

/// The part lessons with sound (KORO-JOLE-01 J1): each step of [partBlock]
/// and the pattern the piano plays for it. Developer draft like the texts:
/// every pattern waits for an educator (EDU-01).
class PartExercise {
  const PartExercise(this.step, this.pattern, this.place);
  final GuidedStep step;
  final SungPattern pattern;

  /// Semitones from the part's easy root to where the pattern starts.
  /// Below zero the second key goes down instead of up.
  final int place;
}

const _five = [7, 5, 4, 2, 0];

SungPattern _pattern(
  GuidedStep s,
  String syllable,
  List<int> steps, {
  double noteSeconds = 0.6,
  List<String> syllables = const [],
  bool glide = false,
}) => SungPattern(
  id: s.id,
  titleTr: s.titleTr,
  titleEn: s.titleEn,
  howTr: s.howTr,
  howEn: s.howEn,
  syllable: syllable,
  steps: steps,
  noteSeconds: noteSeconds,
  syllables: syllables,
  glide: glide,
);

PartExercise _exercise(GuidedStep s) {
  const vowels = ['i', 'e', 'a', 'o', 'u'];
  PartExercise five(String on, int place) =>
      PartExercise(s, _pattern(s, on, _five), place);
  PartExercise held(int place) => PartExercise(
    s,
    _pattern(
      s,
      'i e a o u',
      const [0, 0, 0, 0, 0],
      noteSeconds: 0.8,
      syllables: vowels,
    ),
    place,
  );
  return switch (s.id) {
    'sop-vowels' => held(0),
    'sop-higher' => held(3),
    'sop-fall' => five('a', 0),
    'alto-fall' => five('mi', 2),
    'alto-siren' => PartExercise(
      s,
      _pattern(s, 'u', const [0, 9, 0], noteSeconds: 1.6, glide: true),
      0,
    ),
    'alto-top' => PartExercise(s, _pattern(s, 'u', const [0, 2, 4, 2, 0]), 5),
    'ten-light' => PartExercise(
      s,
      _pattern(s, 'u', const [0, 0, 0], noteSeconds: 0.9),
      9,
    ),
    'ten-down' => PartExercise(
      s,
      _pattern(s, 'u', const [10, 5, 0], noteSeconds: 1.5, glide: true),
      0,
    ),
    'ten-part' => five('u', 3),
    'bass-fall' => five('o', 0),
    'bass-count' => PartExercise(
      s,
      _pattern(
        s,
        '1 2 3 4',
        const [0, 0, 4, 2, 0, 0],
        noteSeconds: 0.5,
        syllables: const ['1', '2', '3', '4', '1', '2'],
      ),
      0,
    ),
    'bass-small' => PartExercise(
      s,
      _pattern(s, 'o', const [4, 2, 0, 0], noteSeconds: 0.8),
      -2,
    ),
    _ => throw ArgumentError('No sound for ${s.id}'),
  };
}

List<PartExercise> partExercises(ChoirPart part) => [
  for (final s in partBlock(part).steps) _exercise(s),
];

/// Where [part] sings easily: a little under the middle of [range], so five
/// notes up stay comfortable.
int easyRoot((int, int) range) => (range.$1 + range.$2) ~/ 2 - 3;

/// The two starting notes of [e] for a singer with [range]. When a narrow
/// measured range has no room for it, the part's own range is used, as the
/// lesson is about the part.
List<int> partKeys(PartExercise e, ChoirPart part, (int, int) range) {
  final own = (part.voice.low, part.voice.high);
  for (final r in {range, own}) {
    final low = math.max(r.$1, recordedNotes.$1);
    final high = math.min(r.$2, recordedNotes.$2) - e.pattern.span;
    if (high <= low) continue;
    final next = e.place < 0 ? -1 : 1;
    final start = (easyRoot(r) + e.place).clamp(
      next < 0 ? low + 1 : low,
      next < 0 ? high : high - 1,
    );
    return [start, start + next];
  }
  return const [];
}
