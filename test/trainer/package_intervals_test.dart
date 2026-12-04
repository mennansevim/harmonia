import 'dart:math';

import 'package:flutter_test/flutter_test.dart';
import 'package:resonia/application/listen_choice_controller.dart';
import 'package:resonia/domain/perception/step_size.dart';
import 'package:resonia/trainer/domain/learning_package.dart';

/// PKG-02 levels 4–5: wider interval choice, 5 of 6 (user decision
/// 2026-12-04), and the levels built from existing content.
void main() {
  final steps = packageById(stepsLeapsId)!;

  test('Adımlar ve Atlamalar has three levels, numbered on from 3', () {
    expect([for (final l in steps.levels) l.number], [3, 4, 5]);
    expect(steps.levels[1].title, "Üçlüler");
    expect(steps.levels[2].title, 'Beşli ve dörtlü');
    // Seviye 6–15 follow in later packages (2026-12-04).
    expect(comingLevelNumber, 18);
  });

  test('every step resolves to playable content', () {
    for (final level in steps.levels) {
      for (final s in level.steps) {
        final tasks = s.isCheck ? [for (final p in s.parts) p.task] : [s.task!];
        for (final t in tasks) {
          expect(() => t.measured, returnsNormally, reason: s.id);
        }
      }
      for (final p in level.check.parts) {
        expect(level.steps.map((s) => s.id), contains(p.reviewStepId));
      }
    }
  });

  test('the wider levels keep the smaller steps among the answers', () {
    expect(draftIntervalThirdsLevel.steps, [
      StepSize.semitone,
      StepSize.wholeTone,
      StepSize.minorThird,
      StepSize.majorThird,
    ]);
    expect(draftIntervalFourthLevel.steps.length, 6);
    expect(draftIntervalFourthLevel.steps.map((s) => s.semitones), [
      1,
      2,
      3,
      4,
      5,
      7,
    ]);
    expect(draftIntervalThirdsLevel.exampleSteps, [
      StepSize.minorThird,
      StepSize.majorThird,
    ]);
    expect(draftStepSizeLevel.items, 4, reason: 'level 3 unchanged');
  });

  test('a round has 6 items, each answer at least once', () {
    for (final level in [
      draftIntervalThirdsLevel,
      draftIntervalFifthLevel,
      draftIntervalFourthLevel,
    ]) {
      final round = StepSizeChoiceRound(level, Random(3));
      expect(round.length, 6);
      expect(round.round.items.map((i) => i.step).toSet(), level.steps.toSet());
      for (final item in round.round.items) {
        expect(item.secondHz, lessThanOrEqualTo(1200));
      }
    }
  });

  ({bool clean, bool valid}) judge(int correct) {
    final level = draftIntervalThirdsLevel;
    final round = StepSizeChoiceRound(level, Random(7));
    final answers = <int?>[
      for (var i = 0; i < round.length; i++)
        i < correct
            ? round.correctOf(i)
            : (round.correctOf(i) + 1) % level.steps.length,
    ];
    final r = round.toResult(
      answers,
      List.filled(round.length, 1),
      sessionId: 's',
      createdAt: DateTime.utc(2026, 12, 4),
    );
    final task = const PackageTask(
      PackageTaskKind.stepSize,
      'draft-interval-thirds',
    );
    return (clean: task.isClean(r), valid: r.isValid);
  }

  test('5 of 6 is clean, 4 of 6 is not', () {
    expect(judge(6).clean, isTrue);
    expect(judge(5).clean, isTrue);
    expect(judge(4).clean, isFalse);
    expect(judge(4).valid, isTrue);
  });
}
