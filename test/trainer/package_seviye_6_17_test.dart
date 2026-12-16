import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:resonia/application/result_history.dart';
import 'package:resonia/domain/lang.dart';
import 'package:resonia/trainer/domain/learning_package.dart';
import 'package:resonia/trainer/learn/package_flow.dart';

import '../support/fake_clip_player.dart';

/// Seviye 6–17 (design doc 2026-12-04 §5.2) as package data.
void main() {
  setUp(() => Lang.en = false);

  testWidgets('leaving a playing package question closes its player', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(1200, 2400);
    addTearDown(tester.view.reset);
    final player = FakeClipPlayer();
    final history = InMemoryResultHistory();
    packagePlayerOverride = () => player;
    addTearDown(() => packagePlayerOverride = null);
    await tester.pumpWidget(
      MaterialApp(
        home: packageExercise(
          const PackageTask(
            PackageTaskKind.meterChoice,
            'draft-meter-choice-2-4-3-4',
          ),
          title: 'Ölçüyü tanı',
          history: history,
        ),
      ),
    );
    final play = find.byKey(const Key('listen_play'));
    await tester.ensureVisible(play);
    await tester.tap(play);
    await tester.pump();
    expect(player.calls, ['play']);
    await tester.pumpWidget(const SizedBox.shrink());
    expect(player.calls, ['play', 'close']);
    player.end.complete();
    await tester.pumpAndSettle();
    expect(await history.load(), isEmpty);
    expect(tester.takeException(), isNull);
  });

  test('one ladder: levels 1 to 17, the programme is complete', () {
    expect(
      [for (final l in programmeLevels) l.number],
      [for (var n = 1; n <= 17; n++) n],
    );
    expect(programmeComplete, isTrue);
    expect(comingLevelTitle, 'Bütün seviyeleri geçtin');
    expect(learningPackages.map((p) => p.id), [
      musicIntroId,
      stepsLeapsId,
      tonalCentreId,
      coloursId,
      progressionsModesId,
      mixedRehearsalId,
    ]);
    expect(packageById(mixedRehearsalId)!.moreLevelsLater, isFalse);
  });

  test('step ids are unique and every task resolves to real content', () {
    final ids = <String>{};
    for (final l in programmeLevels) {
      for (final s in l.steps) {
        expect(ids.add(s.id), isTrue, reason: s.id);
        expect(s.id, startsWith('${l.id}.'));
        final tasks = s.isCheck ? [for (final p in s.parts) p.task] : [s.task!];
        for (final t in tasks) {
          expect(t.measured.exerciseId, t.exerciseId);
        }
      }
    }
  });

  test('Seviye 6+: bounded practice plus optional metre, two check parts', () {
    for (final l in programmeLevels.where((l) => l.number >= 6)) {
      final meter = l.practice.where(
        (s) => s.task?.kind == PackageTaskKind.meterChoice,
      );
      expect(meter, hasLength(l.number == 6 ? 1 : 0));
      expect(
        l.practice.length - meter.length,
        inInclusiveRange(3, 4),
        reason: l.id,
      );
      expect(l.check.parts, hasLength(2));
      for (final part in l.check.parts) {
        expect(
          l.required.map((s) => s.id),
          contains(part.reviewStepId),
          reason: '${l.id} review',
        );
        final step = programmeLevels
            .expand((x) => x.steps)
            .firstWhere((s) => s.id == part.reviewStepId);
        expect(step.task!.exerciseId, part.task.exerciseId);
      }
    }
  });

  test('no check part is a dictation (D3)', () {
    for (final l in programmeLevels) {
      for (final p in l.check.parts) {
        expect(practiceOnlyKinds, isNot(contains(p.task.kind)), reason: l.id);
      }
    }
  });

  test('the dictation ladder starts at Seviye 6 with three notes (D1)', () {
    final dictations = [
      for (final l in programmeLevels)
        for (final s in l.practice)
          if (s.task!.kind == PackageTaskKind.melodicDictation)
            (l.number, s.task!.melodicDictationLevel.notes),
    ];
    expect(dictations, [(6, 3), (7, 4), (8, 5), (10, 6), (14, 7), (17, 7)]);
    expect(
      programmeLevels.last.practice.last.task!.melodicDictationLevel.maxListens,
      2,
    );
  });

  test('rhythm dictation: B1 at 7, B2 at 12, B3 at 15', () {
    final r = [
      for (final l in programmeLevels)
        for (final s in l.practice)
          if (s.task!.kind == PackageTaskKind.rhythmDictation)
            (l.number, s.task!.exerciseId),
    ];
    expect(r, [
      (7, 'draft-rhythm-dictation-b1'),
      (12, 'draft-rhythm-dictation-b2'),
      (15, 'draft-rhythm-dictation-b3'),
    ]);
  });

  test('K1: two-answer steps have 8 items, the others 6', () {
    for (final l in programmeLevels.where((l) => l.number >= 6)) {
      for (final s in l.practice) {
        final t = s.task!;
        switch (t.kind) {
          case PackageTaskKind.stepSize:
            expect(t.stepSizeLevel.items, 6);
          case PackageTaskKind.scaleDegree:
            expect(t.scaleDegreeLevel.items, 6);
          case PackageTaskKind.scaleChoice:
            final level = t.scaleChoiceLevel;
            expect(level.items, level.scales.length == 2 ? 8 : 6);
          case PackageTaskKind.mixed:
            expect(t.mixedLevel.items, 6);
          default:
            break;
        }
      }
    }
  });

  test('no recorded chord step is a placeholder in any level (K2a)', () {
    // Chord and progression kinds do not exist yet: every Seviye 6+ step
    // is one of the playable kinds.
    const playable = {
      PackageTaskKind.scaleDegree,
      PackageTaskKind.stepSize,
      PackageTaskKind.scaleChoice,
      PackageTaskKind.melodicDictation,
      PackageTaskKind.rhythmDictation,
      PackageTaskKind.rhythm,
      PackageTaskKind.mixed,
      PackageTaskKind.meterChoice,
    };
    for (final l in programmeLevels.where((l) => l.number >= 6)) {
      for (final s in l.practice) {
        expect(playable, contains(s.task!.kind));
        expect(
          s.optional,
          s.id.endsWith('.rhythm') || s.id.endsWith('.meter'),
          reason: s.id,
        );
      }
    }
  });

  for (final (exerciseId, kind, options, prompt) in [
    ('draft-degree-135', PackageTaskKind.scaleDegree, 3, 'kaçıncı derecesi'),
    ('draft-degree-altered', PackageTaskKind.scaleDegree, 10, 'derecesi'),
    ('draft-interval-six-down', PackageTaskKind.stepSize, 6, 'aşağıda'),
    ('draft-interval-twelve-mixed', PackageTaskKind.stepSize, 12, 'Yön'),
    ('draft-scale-nine', PackageTaskKind.scaleChoice, 9, 'Hangi dizi'),
    ('draft-degree-timed', PackageTaskKind.scaleDegree, 10, 'derecesi'),
    ('draft-scale-timed', PackageTaskKind.scaleChoice, 9, 'Hangi dizi'),
    (
      'draft-meter-choice-2-4-3-4',
      PackageTaskKind.meterChoice,
      2,
      'Tiz tıklar',
    ),
  ]) {
    testWidgets('$exerciseId opens with $options answers', (tester) async {
      tester.view.physicalSize = const Size(390 * 3, 844 * 3);
      tester.view.devicePixelRatio = 3;
      addTearDown(tester.view.reset);
      packagePlayerOverride = FakeClipPlayer.new;
      addTearDown(() => packagePlayerOverride = null);
      await tester.pumpWidget(
        MaterialApp(
          home: packageExercise(
            PackageTask(kind, exerciseId),
            title: 'x',
            history: InMemoryResultHistory(),
          ),
        ),
      );
      await tester.pump();
      expect(find.textContaining(prompt), findsOneWidget);
      for (var i = 0; i < options; i++) {
        expect(find.byKey(Key('listen_option_$i')), findsOneWidget);
      }
      expect(find.byKey(Key('listen_option_$options')), findsNothing);
      expect(tester.takeException(), isNull);
    });
  }

  test('Seviye 16–17: timed steps, the mixed round, timed checks', () {
    final l16 = programmeLevels[15], l17 = programmeLevels[16];
    expect(
      [for (final s in l16.practice) s.task!.exerciseId],
      ['draft-degree-timed', 'draft-scale-timed', 'concept-master-mixed-14'],
    );
    expect(l16.practice[0].task!.scaleDegreeLevel.secondsPerItem, 15);
    expect(l16.practice[1].task!.scaleChoiceLevel.secondsPerItem, 15);
    expect(
      [for (final s in l17.practice) s.task!.exerciseId],
      [
        'draft-mixed',
        'draft-mixed-timed',
        'concept-master-mixed-16',
        'draft-dictation-7-two-listens',
      ],
    );
    expect(l17.practice[0].task!.mixedLevel.secondsPerItem, isNull);
    expect(l17.practice[1].task!.mixedLevel.secondsPerItem, 15);
    expect(
      [for (final p in l17.check.parts) p.task.exerciseId],
      ['draft-mixed-timed', 'concept-master-mixed-16'],
    );
  });
}
