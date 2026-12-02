import 'dart:math' as math;

import 'package:flutter_test/flutter_test.dart';
import 'package:resonia/trainer/domain/music.dart';
import 'package:resonia/trainer/domain/trainers.dart';
import 'package:resonia/trainer/quiz/quiz.dart';

void main() {
  test('degree labels are movable-do degrees, never note names', () {
    expect(degreeLabel(0), '1 · Do');
    expect(degreeLabel(4), '3 · Mi');
    expect(degreeLabel(7), '5 · Sol');
    expect(degreeLabel(10), '♭7 · Te');
    expect(degreeLabel(12), '1 · Do');
  });

  test('a cadence is I–IV–V–I in the key, then the degree note', () {
    final sounds = SoundFactory(math.Random(1));
    final spec = sounds.pitch(4, Register.medium, tonalKey: 2);
    final tonic = Register.medium.rootC + 2;
    expect(spec.events, hasLength(5));
    final roots = [for (final e in spec.events.take(4)) e.midiNotes.first + 12];
    expect(roots, [tonic, tonic + 5, tonic + 7, tonic]);
    expect(spec.events.last.midiNotes, [tonic + 4]);
    expect(
      spec.events.last.startSeconds,
      greaterThan(spec.events[3].startSeconds + spec.events[3].durationSeconds),
    );
  });

  test('tonal questions are marked tonal and a find shares one key', () {
    final generator = QuizGenerator(
      const QuizConfig(
        trainer: TrainerKind.pitch,
        pool: ['0', '4', '7'],
        tonal: true,
      ),
      random: math.Random(3),
    );
    expect(generator.identify().tonal, isTrue);
    final find = generator.find(choices: 3);
    expect(find.tonal, isTrue);
    // Each sound starts with the same cadence: one key per question.
    final firstChords = {
      for (final s in find.sounds) s.events.first.midiNotes.join(','),
    };
    expect(firstChords, hasLength(1));
  });

  test('tonal is ignored outside the note trainer', () {
    final generator = QuizGenerator(
      const QuizConfig(
        trainer: TrainerKind.interval,
        pool: ['P4', 'P5'],
        tonal: true,
      ),
      random: math.Random(3),
    );
    expect(generator.identify().tonal, isFalse);
  });
}
