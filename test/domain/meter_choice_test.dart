import 'dart:math';
import 'dart:typed_data';

import 'package:flutter_test/flutter_test.dart';
import 'package:resonia/application/listen_choice_controller.dart';
import 'package:resonia/domain/learning/measured_exercise.dart';
import 'package:resonia/domain/models/score_metric.dart';
import 'package:resonia/domain/perception/meter_choice.dart';
import 'package:resonia/infrastructure/audio/pcm16_wav.dart';

void main() {
  test('balanced across matched tempi; only accents change within a pair', () {
    final round = MeterListenChoiceRound(Random(7));
    expect(round.length, 8);
    for (final spacing in [520, 600, 660, 720]) {
      expect(
        round.round.items.where((i) => i.$2 == spacing).map((i) => i.$1),
        unorderedEquals(SimpleMeter.values),
      );
      final tracks = [
        for (final meter in SimpleMeter.values)
          Pcm16Wav.decode(
            Uint8List.fromList(
              MeterListenChoiceRound.reference(meter, spacing),
            ),
          ),
      ];
      expect(tracks.first.samples.length, tracks.last.samples.length);
      for (var i = 0; i < 12; i++) {
        final sample = i * spacing * 48 + 8;
        expect(
          tracks.first.samples[sample] != tracks.last.samples[sample],
          SimpleMeter.duple.downbeats.contains(i) !=
              SimpleMeter.triple.downbeats.contains(i),
        );
      }
    }
  });

  test('7 of 8 meets draft criterion; result never reports timing', () {
    final round = MeterListenChoiceRound(Random(8));
    const exercise = MeterChoiceMeasuredExercise();
    final answers = List<int?>.generate(round.length, round.correctOf);
    final listens = List.filled(round.length, 1);
    final now = DateTime.utc(2026, 12, 11);
    answers[0] = 1 - answers[0]!;
    final seven = round.toResult(
      answers,
      listens,
      sessionId: 'seven',
      createdAt: now,
    );
    expect(exercise.isClean(seven), isTrue);
    expect(seven.measurements['correct'], 7);
    expect(seven.scores.timing.status, ScoreMetricStatus.notApplicable);
    answers[1] = 1 - answers[1]!;
    expect(
      exercise.isClean(
        round.toResult(answers, listens, sessionId: 'six', createdAt: now),
      ),
      isFalse,
    );
    listens[0] = 0;
    final unheard = round.toResult(
      answers,
      listens,
      sessionId: 'unheard',
      createdAt: now,
    );
    expect(unheard.measurements['correct'], isNull);
  });
}
