import 'dart:async';
import 'dart:convert';
import 'dart:math';

import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:resonia/trainer/koro/koro_hub.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:resonia/application/listen_choice_controller.dart';
import 'package:resonia/application/result_history.dart';
import 'package:resonia/domain/audio/rhythm_imitation.dart';
import 'package:resonia/domain/content/rhythm_concepts.dart';
import 'package:resonia/domain/content/rhythm_patterns.dart';
import 'package:resonia/domain/models/exercise.dart';
import 'package:resonia/domain/models/exercise_protocol_fingerprint.dart';
import 'package:resonia/domain/models/exercise_result.dart';
import 'package:resonia/domain/models/measurement_provenance.dart';
import 'package:resonia/domain/perception/melodic_contour.dart';
import 'package:resonia/domain/perception/melodic_dictation.dart';
import 'package:resonia/domain/perception/pitch_comparison.dart';
import 'package:resonia/domain/perception/rhythm_dictation.dart';
import 'package:resonia/domain/perception/step_size.dart';
import 'package:resonia/trainer/domain/curriculum.dart';
import 'package:resonia/trainer/domain/learning_package.dart';
import 'package:resonia/trainer/domain/pro_plan.dart';
import 'package:resonia/trainer/domain/step_review.dart';
import 'package:resonia/domain/ranking/daily_challenge.dart';
import 'package:resonia/trainer/ranking/daily_challenge_view.dart';
import 'package:resonia/trainer/domain/trainers.dart';
import 'package:resonia/trainer/home/daily_route.dart';
import 'package:resonia/trainer/home/home_shell.dart';
import 'package:resonia/trainer/learn/lesson_flow.dart';
import 'package:resonia/trainer/learn/listen_choice_screen.dart';
import 'package:resonia/trainer/prepare/breath_screen.dart';
import 'package:resonia/trainer/learn/package_flow.dart';
import 'package:resonia/trainer/state/trainer_store.dart';
import 'package:resonia/trainer/ui/kit.dart' show BigButton;
import 'package:resonia/trainer/ui/note_scene.dart';

import '../support/fake_clip_player.dart';
import 'trainer_app_test.dart' show app, packageStore, settle, tapKey;

// ---- Result builders (the same shapes the real screens record) ----

var _n = 0;
String _id() => 'attempt-${(++_n).toString().padLeft(4, '0')}';

ResultHistoryEntry _pitch(String exerciseId, {bool clean = true}) {
  final level = draftPitchLevels.firstWhere((l) => l.exerciseId == exerciseId);
  final round = PitchPairRound(level, Random(_n));
  final id = _id();
  return ResultHistoryEntry(
    attemptId: id,
    result: round.toResult(
      [
        for (var i = 0; i < round.length; i++)
          clean || i > 1 ? round.correctOf(i) : 1 - round.correctOf(i),
      ],
      List.filled(round.length, 1),
      sessionId: id,
      createdAt: DateTime.utc(2026, 10, 29, 8),
    ),
  );
}

ResultHistoryEntry _contour(String exerciseId, {bool clean = true}) {
  final round = ContourChoiceRound(contourLevel(exerciseId), Random(_n));
  final id = _id();
  final shapes = round.round.level.shapes.length;
  return ResultHistoryEntry(
    attemptId: id,
    result: round.toResult(
      [
        for (var i = 0; i < round.length; i++)
          clean || i > 1
              ? round.correctOf(i)
              : (round.correctOf(i) + 1) % shapes,
      ],
      List.filled(round.length, 1),
      sessionId: id,
      createdAt: DateTime.utc(2026, 10, 29, 8),
    ),
  );
}

ResultHistoryEntry _rhythm(String exerciseId, {bool clean = true}) {
  final p = [
    ...draftRhythmPatterns,
    ...rhythmLadderPatterns,
    ...rhythmConceptPatterns,
  ].firstWhere((p) => p.exercise.exercise.id == exerciseId);
  final id = _id();
  return ResultHistoryEntry(
    attemptId: id,
    result: ExerciseResult(
      sessionId: id,
      exerciseId: exerciseId,
      skill: Skill.rhythm,
      target: const {},
      measurements: {
        ExerciseProtocolFingerprint.measurementKey:
            ExerciseProtocolFingerprint.compute(p.exercise.protocol),
        'missed': clean ? 0 : 2,
        'extra': 0,
        'meanAbsoluteOffsetMs': 30.0,
      },
      scores: const ExerciseScores(),
      createdAt: DateTime.utc(2026, 10, 29, 8),
      difficulty: p.exercise.exercise.difficulty,
      contentVersion: p.exercise.exercise.contentVersion,
      provenance: const MeasurementProvenance(
        source: MeasurementSource.touch,
        analyzerVersion: RhythmImitationOutcome.version,
      ),
    ),
  );
}

/// A valid result for [task], clean or not.
ResultHistoryEntry _resultFor(PackageTask task, {bool clean = true}) =>
    switch (task.kind) {
      PackageTaskKind.pitchPair => _pitch(task.exerciseId, clean: clean),
      PackageTaskKind.contour => _contour(task.exerciseId, clean: clean),
      PackageTaskKind.rhythm => _rhythm(task.exerciseId, clean: clean),
      PackageTaskKind.stepSize => _stepSize(task.exerciseId, clean: clean),
      PackageTaskKind.scaleDegree => _choice(
        ScaleDegreeChoiceRound(task.scaleDegreeLevel, Random(_n)),
        task.scaleDegreeLevel.degrees.length,
        clean: clean,
      ),
      PackageTaskKind.scaleChoice => _choice(
        ScaleChoiceChoiceRound(task.scaleChoiceLevel, Random(_n)),
        task.scaleChoiceLevel.scales.length,
        clean: clean,
      ),
      PackageTaskKind.melodicDictation => _melodic(task, clean: clean),
      PackageTaskKind.rhythmDictation => _rhythmDictation(task, clean: clean),
      PackageTaskKind.mixed => _mixed(task, clean: clean),
      PackageTaskKind.meterChoice => _choice(
        MeterListenChoiceRound(Random(_n)),
        2,
        clean: clean,
      ),
      // The singing line writes no package result (2026-12-09 revision).
      PackageTaskKind.sing => throw StateError('singing steps are unscored'),
    };

/// A finished choice round, two answers wrong unless [clean].
ResultHistoryEntry _choice(
  ListenChoiceRound round,
  int options, {
  bool clean = true,
}) {
  final id = _id();
  return ResultHistoryEntry(
    attemptId: id,
    result: round.toResult(
      [
        for (var i = 0; i < round.length; i++)
          clean || i > 1
              ? round.correctOf(i)
              : (round.correctOf(i) + 1) % options,
      ],
      List.filled(round.length, 1),
      sessionId: id,
      createdAt: DateTime.utc(2026, 10, 29, 8),
    ),
  );
}

ResultHistoryEntry _mixed(PackageTask task, {bool clean = true}) {
  final round = MixedChoiceRound(task.mixedLevel, Random(_n));
  final id = _id();
  return ResultHistoryEntry(
    attemptId: id,
    result: round.toResult(
      [
        for (var i = 0; i < round.length; i++)
          clean || i > 1
              ? round.correctOf(i)
              : (round.correctOf(i) + 1) %
                    task.mixedLevel.optionCount(round.kindOf(i)),
      ],
      List.filled(round.length, 1),
      sessionId: id,
      createdAt: DateTime.utc(2026, 10, 29, 8),
    ),
  );
}

ResultHistoryEntry _melodic(PackageTask task, {bool clean = true}) {
  final round = MelodicDictationRound.generate(
    task.melodicDictationLevel,
    Random(_n),
  );
  final id = _id();
  return ResultHistoryEntry(
    attemptId: id,
    result: MelodicDictationOutcome(
      round: round,
      answers: [
        for (final (i, m) in round.melodies.indexed)
          clean || i > 1 ? m : [m.first],
      ],
      plays: List.filled(round.melodies.length, 1),
    ).toResult(sessionId: id, createdAt: DateTime.utc(2026, 10, 29, 8)),
  );
}

ResultHistoryEntry _rhythmDictation(PackageTask task, {bool clean = true}) {
  final round = RhythmDictationRound.generate(
    task.rhythmDictationLevel,
    Random(_n),
  );
  final id = _id();
  return ResultHistoryEntry(
    attemptId: id,
    result: RhythmDictationOutcome(
      round: round,
      answers: [
        for (final (i, item) in round.items.indexed)
          clean || i > 1 ? item.measure : const [RhythmBox.quarterRest],
      ],
      plays: List.filled(round.items.length, 1),
    ).toResult(sessionId: id, createdAt: DateTime.utc(2026, 10, 29, 8)),
  );
}

ResultHistoryEntry _stepSize(String exerciseId, {bool clean = true}) {
  final level = stepSizeLevels.firstWhere((l) => l.exerciseId == exerciseId);
  final round = StepSizeChoiceRound(level, Random(_n));
  final id = _id();
  return ResultHistoryEntry(
    attemptId: id,
    result: round.toResult(
      [
        for (var i = 0; i < round.length; i++)
          clean || i > 1
              ? round.correctOf(i)
              : (round.correctOf(i) + 1) % level.steps.length,
      ],
      List.filled(round.length, 1),
      sessionId: id,
      createdAt: DateTime.utc(2026, 10, 29, 8),
    ),
  );
}

/// An incomplete (invalid) pitch round: unanswered items.
ResultHistoryEntry _invalidPitch(String exerciseId) {
  final level = draftPitchLevels.firstWhere((l) => l.exerciseId == exerciseId);
  final round = PitchPairRound(level, Random(3));
  final id = _id();
  return ResultHistoryEntry(
    attemptId: id,
    result: round.toResult(
      [for (var i = 0; i < round.length; i++) i < 3 ? 1 : null],
      List.filled(round.length, 1),
      sessionId: id,
      createdAt: DateTime.utc(2026, 10, 29, 8),
    ),
  );
}

Map<String, Object?> _beginner({int minutes = 3, String goal = 'beginner'}) => {
  'onboardingDone': true,
  'setupDone': true,
  'dailyMinutes': minutes,
  'answers': {
    'goals': [goal],
    'goal': goal,
    'goalsDay': '2026-10-29',
  },
};

Future<TrainerStore> _store([Map<String, Object?>? doc]) async {
  final s = packageStore(doc ?? _beginner());
  await s.load();
  return s;
}

/// K9: the check opens once two required steps are clean on a second day.
/// The store's clock is fixed, so the earlier day is written straight into
/// the ledger.
void _masterTwo(TrainerStore s, PackageLevel level) {
  final ledger = s.ledgerOf(packageOfLevel(level).id);
  for (final (i, step) in level.required.take(2).indexed) {
    for (final day in ['2026-10-27', '2026-10-28']) {
      ledger.addPractice(
        step.id,
        attemptId: 'earlier-${level.id}-$i-$day',
        day: day,
        clean: true,
      );
    }
  }
}

void _practiceAll(TrainerStore s, PackageLevel level) {
  for (final step in level.practice) {
    s.recordPackagePractice(musicIntro, step, _resultFor(step.task!));
  }
}

/// [levels] learned, finished and passed nine days before the store's
/// 2026-10-29: their consolidation re-checks are due.
void _passEarly(TrainerStore s, Iterable<PackageLevel> levels) {
  for (final l in levels) {
    final ledger = s.ledgerOf(packageOfLevel(l).id);
    for (final step in l.required) {
      for (final day in ['2026-10-19', '2026-10-20']) {
        ledger.addPractice(
          step.id,
          attemptId: 'early-${step.id}-$day',
          day: day,
          clean: true,
        );
      }
    }
    ledger.addCheck(
      l.check.id,
      attemptIds: [
        for (final p in l.check.parts) 'early-${l.id}-${p.reviewStepId}',
      ],
      day: '2026-10-20',
      partsPassed: [for (final _ in l.check.parts) true],
    );
  }
}

CheckMark? _check(TrainerStore s, PackageLevel level, {List<bool>? clean}) =>
    s.recordPackageCheck(packageOfLevel(level), level.check, [
      for (final (i, p) in level.check.parts.indexed)
        _resultFor(p.task, clean: clean?[i] ?? true),
    ]);

void main() {
  group('Müziğe Başlangıç content', () {
    test('two levels of five practice steps and one check, stable ids', () {
      final p = musicIntro;
      expect(p.id, 'music-intro');
      expect(p.premium, isFalse);
      expect(p.levels, hasLength(2));
      final ids = <String>{};
      for (final l in p.levels) {
        expect(l.practice, hasLength(5));
        // Five scored steps, the optional singing step, the check.
        expect(l.steps, hasLength(7));
        expect(l.singStep!.optional, isTrue);
        expect(l.steps.last.isCheck, isTrue);
        expect(l.check.parts, hasLength(2));
        for (final s in l.steps) {
          expect(ids.add(s.id), isTrue, reason: 'duplicate id ${s.id}');
          expect(s.id, startsWith('${l.id}.'));
        }
      }
      expect(
        [for (final s in p.levels.first.steps) s.id],
        [
          'music-intro.l1.s1',
          'music-intro.l1.s2',
          'music-intro.l1.s3',
          'music-intro.l1.s4',
          'music-intro.l1.s5',
          'music-intro.l1.sing',
          'music-intro.l1.check',
        ],
      );
    });

    test('every step is one concrete playable exercise of shipped content', () {
      for (final l in musicIntro.levels) {
        for (final s in [...l.practice, l.check]) {
          final tasks = s.isCheck
              ? [for (final part in s.parts) part.task]
              : [s.task!];
          for (final t in tasks) {
            // Resolves to real content and to the app's own criterion.
            expect(t.measured.exerciseId, t.exerciseId);
            expect(t.matches(_resultFor(t).result), isTrue);
          }
        }
        // Each check measures direction and beat, nothing else.
        expect(
          [for (final part in l.check.parts) part.task.skill],
          [PackageSkill.direction, PackageSkill.beat],
        );
        for (final part in l.check.parts) {
          expect(l.practice.map((s) => s.id), contains(part.reviewStepId));
        }
      }
    });

    test('a result of another exercise never matches a step', () {
      final s1 = musicIntro.levels.first.steps.first.task!;
      expect(s1.matches(_pitch('draft-perc-highlow-100').result), isFalse);
      expect(s1.matches(_rhythm('draft-rhythm-quarters').result), isFalse);
    });

    test('empty packages are never listed', () {
      expect(learningPackages.every((p) => !p.isEmpty), isTrue);
      expect(packageById('nope'), isNull);
    });
  });

  group('cursor and ledger', () {
    test('a new learner starts at the first step of level 1', () async {
      final s = await _store();
      final c = s.packageCursor!;
      expect(c.level.number, 1);
      expect(c.step!.id, 'music-intro.l1.s1');
      expect(c.finished, isFalse);
      expect(c.isUnlocked(musicIntro.levels[1]), isFalse);
    });

    test('normal order: five steps, then the check', () async {
      final s = await _store();
      final l1 = musicIntro.levels.first;
      for (final (i, step) in l1.practice.indexed) {
        expect(s.packageCursor!.step!.id, step.id, reason: 'step $i');
        s.recordPackagePractice(musicIntro, step, _resultFor(step.task!));
      }
      // K9: all learned today, but the check waits for a second day.
      var c = s.packageCursor!;
      expect(c.checkWaiting, isTrue);
      expect(c.checkOpen, isFalse);
      expect(c.step!.isCheck, isFalse);
      expect(c.finished, isFalse);
      _masterTwo(s, l1);
      c = s.packageCursor!;
      expect(c.checkOpen, isTrue);
      expect(c.step!.isCheck, isTrue);
    });

    test('Seviye 6–17: every required step passes through the store; '
        'a round below the criterion is recorded but does not pass', () async {
      final s = await _store();
      for (final l in programmeLevels.take(5)) {
        _check(s, l);
      }
      for (final l in programmeLevels.skip(5)) {
        final p = packageOfLevel(l);
        for (final step in l.required) {
          final miss = _resultFor(step.task!, clean: false);
          expect(
            s.recordPackagePractice(p, step, miss),
            isTrue,
            reason: step.id,
          );
          expect(s.ledgerOf(p.id).passed(step.id), isFalse, reason: step.id);
          final hit = _resultFor(step.task!);
          expect(
            s.recordPackagePractice(p, step, hit),
            isTrue,
            reason: step.id,
          );
          expect(s.ledgerOf(p.id).passed(step.id), isTrue, reason: step.id);
          // The production history keeps every new result shape.
          final back = ResultHistoryEntry.fromJson(
            jsonDecode(jsonEncode(hit.toJson())) as Map<String, Object?>,
          );
          expect(jsonEncode(back.toJson()), jsonEncode(hit.toJson()));
          expect(step.task!.isClean(back.result), isTrue, reason: step.id);
        }
      }
    });

    test(
      'Seviye 6 on the real path: steps, the K9 wait, then the check',
      () async {
        final s = await _store();
        for (final l in programmeLevels.take(5)) {
          _check(s, l);
        }
        final l6 = programmeLevels[5];
        var c = s.packageCursor!;
        expect(c.level, l6);
        for (var i = 0; i < l6.required.length; i++) {
          final step = c.step!;
          expect(step.isCheck, isFalse);
          s.recordPackagePractice(c.package, step, _resultFor(step.task!));
          c = s.packageCursor!;
        }
        expect(c.checkWaiting, isTrue);
        expect(c.level, l6);
        _masterTwo(s, l6);
        c = s.packageCursor!;
        expect(c.step, l6.check);
        expect(_check(s, l6)!.passed, isTrue);
        expect(s.packageCursor!.level.number, 7);
      },
    );

    test('the same attempt delivered twice counts once', () async {
      final s = await _store();
      final step = musicIntro.levels.first.steps.first;
      final e = _resultFor(step.task!);
      expect(s.recordPackagePractice(musicIntro, step, e), isTrue);
      expect(s.recordPackagePractice(musicIntro, step, e), isFalse);
      expect(s.ledgerOf(musicIntroId).practice[step.id], hasLength(1));
      // Nor can it be reused as a check part.
      final l1 = musicIntro.levels.first;
      expect(
        s.recordPackageCheck(musicIntro, l1.check, [
          e,
          _resultFor(l1.check.parts[1].task),
        ]),
        isNull,
      );
    });

    test('invalid or unrelated results write nothing', () async {
      final s = await _store();
      final l1 = musicIntro.levels.first;
      final s1 = l1.steps.first;
      expect(
        s.recordPackagePractice(
          musicIntro,
          s1,
          _invalidPitch('draft-perc-highlow-200'),
        ),
        isFalse,
      );
      // Free practice of another exercise is not this step.
      expect(
        s.recordPackagePractice(musicIntro, s1, _rhythm('ladder-rhythm-7')),
        isFalse,
      );
      expect(s.packageCursor!.step!.id, s1.id);
      expect(s.packageDoneToday, isFalse);
    });

    test(
      'an early passed check opens level 2 and marks no practice step',
      () async {
        final s = await _store();
        final l1 = musicIntro.levels.first;
        final mark = _check(s, l1);
        expect(mark!.passed, isTrue);
        final c = s.packageCursor!;
        expect(c.level.number, 2);
        expect(c.step!.id, 'music-intro.l2.s1');
        expect(c.isUnlocked(l1), isTrue);
        // Skipped steps stay not done; skill-path progress is untouched.
        for (final step in l1.practice) {
          expect(s.ledgerOf(musicIntroId).practiced(step.id), isFalse);
        }
        expect(s.nodes, isEmpty);
        // The check's rounds count for the day (streak, XP), nothing more.
        expect(s.xp, s.todayXp);
        expect(s.xp, greaterThan(0));
      },
    );

    test('level 2 cannot open without a passed level 1 check', () async {
      final s = await _store();
      final l1 = musicIntro.levels.first;
      final l2 = musicIntro.levels[1];
      _practiceAll(s, l1);
      // Practising level 2 content first does not open level 2 either.
      _practiceAll(s, l2);
      expect(s.packageCursor!.level.number, 1);
      expect(s.packageCursor!.isUnlocked(l2), isFalse);
      // A level 2 check is refused as a level 1 check.
      expect(
        s.recordPackageCheck(musicIntro, l1.check, [
          _resultFor(l2.check.parts[0].task),
          _resultFor(l2.check.parts[1].task),
        ]),
        isNull,
      );
      expect(s.packageCursor!.level.number, 1);
    });

    test('a failed check suggests the related review, then a retry', () async {
      final s = await _store();
      final l1 = musicIntro.levels.first;
      _practiceAll(s, l1);
      _masterTwo(s, l1);
      final mark = _check(s, l1, clean: [true, false]);
      expect(mark!.passed, isFalse);
      var c = s.packageCursor!;
      expect(c.level.number, 1);
      expect(c.failedParts.single.task.skill, PackageSkill.beat);
      expect(c.review!.id, 'music-intro.l1.s4');
      expect(c.step, c.review);
      // After the review the check is next again.
      s.recordPackagePractice(
        musicIntro,
        c.review!,
        _resultFor(c.review!.task!),
      );
      c = s.packageCursor!;
      expect(c.review, isNull);
      expect(c.step!.isCheck, isTrue);
      expect(_check(s, l1)!.passed, isTrue);
      expect(s.packageCursor!.level.number, 2);
    });

    test('a check with a missing part records nothing', () async {
      final s = await _store();
      final l1 = musicIntro.levels.first;
      expect(
        s.recordPackageCheck(musicIntro, l1.check, [
          _resultFor(l1.check.parts[0].task),
        ]),
        isNull,
      );
      expect(s.ledgerOf(musicIntroId).checks, isEmpty);
      expect(s.packageDoneToday, isFalse);
    });

    test('one ladder: level numbers run on across packages', () {
      expect(
        [for (final l in programmeLevels) l.number],
        [for (var n = 1; n <= 17; n++) n],
      );
      expect(packageById(stepsLeapsId)!.levels.first.number, 3);
      expect(
        packageById(stepsLeapsId)!.levels.first.check.title,
        'Seviye 3 kontrolü',
      );
      expect(comingLevelNumber, 18);
    });

    test('passing Seviye 2 moves on to Seviye 3 by itself', () async {
      final s = await _store();
      for (final l in musicIntro.levels) {
        _check(s, l);
      }
      final c = s.packageCursor!;
      expect(c.finished, isFalse);
      expect(c.package.id, stepsLeapsId);
      expect(c.level.number, 3);
      expect(s.activePackage!.id, stepsLeapsId);
      expect(musicIntro.levels.every(c.isUnlocked), isFalse);
    });

    test(
      'every built level passed: finished, the next one is coming',
      () async {
        final s = await _store();
        for (final l in programmeLevels) {
          _check(s, l);
        }
        // The ladder is finished; today's cursor offers the day's review
        // rounds (spaced review, 2026-12-05).
        final c = programmeCursor(s.ledgerOf);
        expect(c.finished, isTrue);
        expect(c.step, isNull);
        expect(c.level.number, 17);
        final today = s.packageCursor!;
        expect(today.programmeDone, isTrue);
        expect(today.spaced, SpacedKind.weakest);
      },
    );

    test('the ladder never goes back below the highest passed level', () async {
      final s = await _store();
      // A save that passed the top level but not Seviye 1 (e.g. the PKG-02
      // pilot chosen by hand) stays at the top, not back at Seviye 1.
      final top = programmeLevels.last;
      _check(s, top);
      final c = programmeCursor(s.ledgerOf);
      expect(c.finished, isTrue);
      expect(c.level.number, 17);
    });

    test('the ledger survives a restart: same next step', () async {
      final persistence = MemoryTrainerPersistence(_beginner());
      final a = TrainerStore(
        persistence,
        clock: () => DateTime(2026, 10, 29, 9),
      );
      await a.load();
      final l1 = musicIntro.levels.first;
      a.recordPackagePractice(
        musicIntro,
        l1.steps[0],
        _resultFor(l1.steps[0].task!),
      );
      _check(a, l1, clean: [false, true]);
      await a.flush();
      final b = TrainerStore(
        persistence,
        clock: () => DateTime(2026, 10, 30, 9),
      );
      await b.load();
      expect(b.packageChoice, musicIntroId);
      expect(b.packageCursor!.step!.id, a.packageCursor!.step!.id);
      expect(b.packageCursor!.review!.id, 'music-intro.l1.s2');
      // A new day: yesterday's attempt does not tick today's lesson.
      expect(b.packageDoneToday, isFalse);
      expect(a.packageDoneToday, isTrue);
    });
  });

  group('existing learners', () {
    test(
      'earlier results of exactly a step count once; checks never',
      () async {
        final s = await _store();
        final old = [
          _rhythm('ladder-rhythm-6'),
          _rhythm('concept-rest-b'),
          // Seviye 2's old length-ladder exercise: the step moved to the
          // rest concept (2026-12-09), so this no longer counts for it.
          _rhythm('ladder-rhythm-7'),
          _invalidPitch('draft-perc-highlow-100'),
          _pitch('draft-perc-highlow-50'), // not a package step
        ];
        s.importPackageHistory(old);
        final ledger = s.ledgerOf(musicIntroId);
        expect(ledger.imported, isTrue);
        expect(ledger.practiced('music-intro.l1.s5'), isTrue);
        expect(ledger.practiced('music-intro.l2.s4'), isTrue);
        expect(ledger.practiced('music-intro.l2.s2'), isFalse);
        expect(ledger.practiced('music-intro.l1.s2'), isFalse);
        expect(ledger.checks, isEmpty);
        expect(s.packageCursor!.level.number, 1);
        // Old results dated today do not tick today's package lesson.
        expect(s.packageDoneToday, isFalse);
        // Nor today's XP or streak: imported rounds are not today's practice.
        expect(s.todayXp, 0);
        expect(s.practicedToday, isFalse);
        // Importing again changes nothing.
        s.importPackageHistory([...old, _rhythm('draft-rhythm-quarters')]);
        expect(ledger.practiced('music-intro.l1.s3'), isFalse);
      },
    );

    test('an old save without packages still loads', () async {
      final s = await _store({
        ..._beginner(),
        'nodes': {
          'pitch-intro': {'stars': 3, 'review': false},
        },
        'xp': 900,
      });
      // Earlier lessons do not keep the package away.
      expect(s.activePackage?.id, musicIntroId);
      // XP or lesson progress never becomes package progress.
      expect(s.packageCursor!.step!.id, 'music-intro.l1.s1');
    });

    test('an automatic start is kept after a free-practice lesson', () async {
      final s = await _store();
      expect(s.packageChoice, isNull);
      expect(s.activePackage, isNotNull);
      final intro = trainerPaths[TrainerKind.pitch]!.nodes.first;
      s.completeNode(intro, 1);
      expect(s.activePackage?.id, musicIntroId);
    });

    for (final goal in ['choir', 'exam', 'voice', 'ear', 'stage']) {
      test('$goal learners get the package as their lesson', () async {
        final s = await _store(_beginner(minutes: 10, goal: goal));
        expect(s.activePackage?.id, musicIntroId);
        final steps = todaySteps(s, liveAudio: false);
        final route = s.route;
        expect(route.goal, PracticeGoalInfo.fromId(goal));
        expect(s.packageInToday, route.lesson);
        if (route.lesson) {
          final lesson = steps.singleWhere((t) => t.id == 'lesson');
          expect(lesson.title, 'İki sesin yönünü bul');
        } else {
          expect(steps.where((t) => t.id == 'lesson'), isEmpty);
        }
        // Leaving the package gives the route its own lesson back.
        s.choosePackage(null);
        expect(s.packageInToday, isFalse);
      });
    }

    test('Premium switches and lesson locks are unchanged', () {
      expect(ProPlan.gateEnabled, isFalse);
      expect(ProPlan.salesEnabled, isFalse);
      final pitch = trainerPaths[TrainerKind.pitch]!.nodes;
      final late = pitch.lastWhere((n) => n.kind == NodeKind.lesson);
      expect(ProPlan.isProLesson(late), isTrue);
      expect(ProPlan.isLocked(ProFeature.lessonPath, level: 3), isFalse);
      expect(
        ProPlan.isLocked(ProFeature.lessonPath, level: 3, gate: true),
        isTrue,
      );
      expect(ProPlan.isLocked(ProFeature.chordEcho, gate: false), isFalse);
    });
  });

  group('spaced review in the store (2026-12-05)', () {
    /// S1 learned, finished and passed in September, consolidated a week
    /// later: its steps are due on the store's 2026-10-29.
    void firmS1(TrainerStore s) {
      final s1 = programmeLevels.first;
      final ledger = s.ledgerOf(musicIntroId);
      for (final step in s1.required) {
        for (final day in ['2026-09-01', '2026-09-02']) {
          ledger.addPractice(
            step.id,
            attemptId: 'old-${step.id}-$day',
            day: day,
            clean: true,
          );
        }
      }
      ledger.addCheck(
        s1.check.id,
        attemptIds: ['c1', 'c2'],
        day: '2026-09-02',
        partsPassed: [true, true],
      );
      ledger.addCheck(
        consolidationOf(s1).id,
        attemptIds: ['f1', 'f2'],
        day: '2026-09-09',
        partsPassed: [true, true],
      );
    }

    test('a due review comes before new work once a day, is recorded and '
        'read back', () async {
      final persistence = MemoryTrainerPersistence(_beginner());
      final store = TrainerStore(
        persistence,
        clock: () => DateTime(2026, 10, 29, 9),
      );
      await store.load();
      firmS1(store);
      final c = store.packageCursor!;
      expect(c.spaced, SpacedKind.due);
      expect(c.step, programmeLevels.first.required.first);
      expect(
        store.recordPackagePractice(
          musicIntro,
          c.step!,
          _resultFor(c.step!.task!),
        ),
        isTrue,
      );
      final st = store.stepReviews.states[c.step!.id]!;
      expect((st.box, st.due, st.lastClean), (1, '2026-11-28', '2026-10-29'));
      expect(store.stepReviews.doneOn('2026-10-29'), 1);
      final after = store.packageCursor!;
      expect(after.spaced, isNull, reason: 'one review a day');
      expect(after.level, programmeLevels[1]);
      await store.flush();
      final again = TrainerStore(
        MemoryTrainerPersistence(persistence.document),
        clock: () => DateTime(2026, 10, 29, 9),
      );
      await again.load();
      expect(again.stepReviews.states[c.step!.id]!.due, '2026-11-28');
      expect(again.stepReviews.doneOn('2026-10-29'), 1);
      expect(
        levelStars(
          programmeLevels.first,
          again.ledgerOf(musicIntroId),
          again.stepReviews,
        ),
        2,
      );
    });

    test(
      'on a review day the lesson is the review plus one new round',
      () async {
        final store = await _store();
        firmS1(store);
        expect(store.packageDoneToday, isFalse);
        final review = store.packageCursor!.step!;
        store.recordPackagePractice(
          musicIntro,
          review,
          _resultFor(review.task!),
        );
        expect(
          store.packageDoneToday,
          isFalse,
          reason: 'a review never takes the place of new work',
        );
        final fresh = store.packageCursor!;
        expect(fresh.spaced, isNull);
        expect(fresh.level, programmeLevels[1]);
        store.recordPackagePractice(
          fresh.package,
          fresh.step!,
          _resultFor(fresh.step!.task!),
        );
        expect(store.packageDoneToday, isTrue);
      },
    );

    test('after the programme the lesson is three review rounds', () async {
      final store = await _store();
      for (final l in programmeLevels) {
        final ledger = store.ledgerOf(packageOfLevel(l).id);
        for (final step in l.required) {
          for (final day in ['2026-09-01', '2026-09-02']) {
            ledger.addPractice(
              step.id,
              attemptId: 'old-${step.id}-$day',
              day: day,
              clean: true,
            );
          }
        }
        for (final (id, day) in [
          (l.check.id, '2026-09-02'),
          (consolidationOf(l).id, '2026-10-20'),
        ]) {
          ledger.addCheck(
            id,
            attemptIds: [
              for (final p in l.check.parts) '$id-${p.reviewStepId}',
            ],
            day: day,
            partsPassed: [for (final _ in l.check.parts) true],
          );
        }
      }
      // Consolidated nine days ago: nothing due yet, the weakest fill in.
      for (var i = 0; i < spacedPerDayAfterProgramme; i++) {
        final c = store.packageCursor!;
        expect(c.programmeDone, isTrue);
        expect(c.spaced, SpacedKind.weakest);
        expect(store.packageDoneToday, isFalse);
        expect(
          store.recordPackagePractice(
            c.package,
            c.step!,
            _resultFor(c.step!.task!),
          ),
          isTrue,
        );
      }
      expect(store.packageCursor!.finished, isTrue);
      expect(store.packageDoneToday, isTrue);
      expect(
        store.stepReviews.doneOn('2026-10-29'),
        spacedPerDayAfterProgramme,
      );
      final stars = programmeStars(store.ledgerOf, store.stepReviews);
      expect(stars.earned, programmeLevels.length * 2);
    });

    test(
      'a re-check day keeps the ladder level for the challenge tier',
      () async {
        final store = await _store();
        _passEarly(store, programmeLevels.take(5));
        final today = store.packageCursor!;
        expect(today.consolidation, isTrue);
        expect(today.level.number, 1);
        expect(programmeCursor(store.ledgerOf).level.number, 6);
        expect(challengeTierOf(store), ChallengeTier.middle);
      },
    );

    /// Plays up to [rounds] rounds of today's cursor (fewer once nothing is
    /// left) and returns the lesson tick after each one.
    List<bool> playDay(TrainerStore store, int rounds) {
      final ticks = <bool>[];
      for (var i = 0; i < rounds; i++) {
        final c = store.packageCursor!;
        final step = c.step;
        if (step == null) break;
        if (step.isCheck) {
          store.recordPackageCheck(c.package, step, [
            for (final p in step.parts) _resultFor(p.task),
          ]);
        } else {
          store.recordPackagePractice(c.package, step, _resultFor(step.task!));
        }
        ticks.add(store.packageDoneToday);
      }
      return ticks;
    }

    test('the lesson tick never goes back: two-day reviews, then the '
        'review, then done', () async {
      final store = await _store();
      firmS1(store);
      // Two S2 steps learned yesterday: their two-day reviews come first.
      final s2 = programmeLevels[1];
      for (final step in s2.required.take(2)) {
        store
            .ledgerOf(musicIntroId)
            .addPractice(
              step.id,
              attemptId: 'y-${step.id}',
              day: '2026-10-28',
              clean: true,
            );
      }
      expect(store.packageDoneToday, isFalse);
      final ticks = playDay(store, 4);
      expect(ticks, [false, false, true, true]);
      expect(store.stepReviews.doneOn('2026-10-29'), 1);
    });

    test(
      'the day the last level is passed counts, reviews may follow',
      () async {
        final store = await _store();
        final last = programmeLevels.last;
        for (final l in programmeLevels) {
          final ledger = store.ledgerOf(packageOfLevel(l).id);
          for (final step in l.required) {
            for (final day in ['2026-09-01', '2026-09-02']) {
              ledger.addPractice(
                step.id,
                attemptId: 'old-${step.id}-$day',
                day: day,
                clean: true,
              );
            }
          }
          if (l == last) continue;
          for (final (id, day) in [
            (l.check.id, '2026-09-02'),
            (consolidationOf(l).id, '2026-09-09'),
          ]) {
            ledger.addCheck(
              id,
              attemptIds: [
                for (final p in l.check.parts) '$id-${p.reviewStepId}',
              ],
              day: day,
              partsPassed: [for (final _ in l.check.parts) true],
            );
          }
        }
        // A review is due first, then the S17 check, then today's other
        // review rounds; the tick holds once set.
        final ticks = playDay(store, 8);
        expect(ticks, [false, true, true, true]);
        expect(
          store.ledgerOf(packageOfLevel(last).id).checkPassed(last.check.id),
          isTrue,
        );
        expect(ticks.skipWhile((t) => !t).every((t) => t), isTrue);
        expect(ticks.last, isTrue);
        expect(
          store.packageCursor!.programmeDone || store.packageCursor!.finished,
          isTrue,
        );
      },
    );

    test('a missed review comes back the next day', () async {
      final store = await _store();
      firmS1(store);
      final step = store.packageCursor!.step!;
      store.recordPackagePractice(
        musicIntro,
        step,
        _resultFor(step.task!, clean: false),
      );
      final st = store.stepReviews.states[step.id]!;
      expect((st.box, st.relearn, st.due), (0, true, '2026-10-30'));
    });
  });

  group('screens', () {
    late FakeClipPlayer player;
    // The fake player is made inside each test's fake clock, or its
    // playback never completes there.
    // Seeded rounds: the test knows each item's answer.
    const seed = 7;
    setUp(() {
      packagePlayerOverride = () => player;
      packageRandomOverride = () => Random(seed);
    });
    tearDown(() {
      packagePlayerOverride = null;
      packageRandomOverride = null;
    });

    /// Answers a pitch round of [exerciseId]: all correct ([clean]) or
    /// always option 1 (about chance).
    Future<void> answerRound(
      WidgetTester tester, {
      String exerciseId = 'draft-perc-highlow-200',
      bool clean = true,
    }) async {
      // Completed inside the test's fake clock, as the other screen tests do.
      if (!player.end.isCompleted) player.end.complete();
      final level = draftPitchLevels.firstWhere(
        (l) => l.exerciseId == exerciseId,
      );
      final expected = PitchPairRound(level, Random(seed));
      for (var i = 0; i < PitchPairRound.items; i++) {
        await tapKey(tester, 'listen_play', settleMs: 200);
        final pick = clean ? expected.correctOf(i) : 1;
        await tapKey(tester, 'listen_option_$pick', settleMs: 200);
        await tapKey(tester, 'listen_next', settleMs: 300);
      }
    }

    testWidgets('the practice ladder sits on Progress, not on Today', (
      tester,
    ) async {
      player = FakeClipPlayer();
      final store = await _store();
      await tester.pumpWidget(app(store));
      await settle(tester);
      // User decision 2026-12-22: Today keeps the streak only; XP (total
      // practice, never a voice score) has one home, on Progress.
      expect(find.byKey(const Key('today_streak')), findsOneWidget);
      expect(find.byKey(const Key('today_xp')), findsNothing);
      expect(find.byKey(const Key('today_goal_ring')), findsNothing);
      expect(find.textContaining('XP'), findsNothing);
      store.recordPackagePractice(
        musicIntro,
        musicIntro.levels.first.practice.first,
        _pitch('draft-perc-highlow-200'),
      );
      await tapKey(tester, 'tab_2');
      final card = find.byKey(const Key('level_card'));
      await tester.scrollUntilVisible(
        card,
        200,
        scrollable: find.byType(Scrollable).first,
      );
      expect(card, findsOneWidget);
      expect(
        find.descendant(of: card, matching: find.text('Maestro')),
        findsOneWidget,
      );
    });

    testWidgets('a new beginner reaches step 1 with one action from Today', (
      tester,
    ) async {
      player = FakeClipPlayer();
      final store = await _store();
      final history = InMemoryResultHistory();
      await tester.pumpWidget(app(store, history: history));
      await settle(tester);

      expect(find.text('İki sesin yönünü bul'), findsWidgets);
      expect(find.text('Seviye 1 · Yön ve vuruş'), findsWidgets);
      expect(find.text('Başla'), findsOneWidget);
      await tapKey(tester, 'today_begin');
      expect(find.byType(ListenChoiceScreen), findsOneWidget);
      expect(
        find.text('İkinci nota daha tiz mi, daha pes mi?'),
        findsOneWidget,
      );
      // Teach, then ask: unscored examples come first.
      expect(find.byKey(const Key('listen_examples')), findsOneWidget);
      expect(find.text('Daha tiz'), findsOneWidget);
      expect(find.text('Daha pes'), findsOneWidget);

      // Leaving half way records nothing.
      await tapKey(tester, 'listen_play', settleMs: 200);
      await tapKey(tester, 'listen_option_1', settleMs: 200);
      await tester.tap(find.byTooltip('Geri').first);
      await settle(tester);
      expect(await history.load(), isEmpty);
      expect(store.packageDoneToday, isFalse);
      expect(store.packageCursor!.step!.id, 'music-intro.l1.s1');
    });

    testWidgets('a step finished from Today moves Exercises on at once', (
      tester,
    ) async {
      player = FakeClipPlayer();
      final store = await _store();
      final history = InMemoryResultHistory();
      await tester.pumpWidget(app(store, history: history));
      await settle(tester);

      await tapKey(tester, 'today_begin');
      await answerRound(tester);
      expect(find.byKey(const Key('listen_score')), findsOneWidget);
      await tapKey(tester, 'listen_done');
      await settle(tester);

      expect(store.packageDoneToday, isTrue);
      expect(store.packageCursor!.step!.id, 'music-intro.l1.s2');
      expect(
        (await history.load()).single.result.exerciseId,
        'draft-perc-highlow-200',
      );

      await tapKey(tester, 'tab_1');
      expect(find.byKey(const Key('pkg_hero')), findsOneWidget);
      expect(
        find.descendant(
          of: find.byKey(const Key('pkg_hero')),
          matching: find.text('Daha yakın iki ses'),
        ),
        findsOneWidget,
      );
      expect(find.text('Devam et'), findsOneWidget);
      // The level's steps are listed under the swipeable levels, each with
      // how far it is: one clean day is half way (two-day rule).
      expect(find.byKey(const Key('pkg_levels_pager')), findsOneWidget);
      expect(find.text('Seviye 1 çalışmaları'), findsOneWidget);
      await tester.scrollUntilVisible(
        find.byKey(const Key('pkg_ex_music-intro.l1.s2')),
        200,
        scrollable: find.byType(Scrollable).first,
      );
      expect(find.text('Bir gün daha temiz yap · %50'), findsOneWidget);
      expect(find.text('Sıradaki · %0'), findsOneWidget);
      expect(
        find.text('Bu seviyedeki 5 çalışmayı ve kontrolü gör'),
        findsNothing,
      );
      expect(find.byKey(const Key('pkg_free_practice')), findsNothing);
      expect(find.byKey(const Key('lib_categories')), findsNothing);
      // SERBEST-01: free practice is one tap away, the programme waits.
      await tapKey(tester, 'side_free');
      expect(find.byKey(const Key('lib_categories')), findsOneWidget);
      expect(find.byKey(const Key('pkg_start_card')), findsNothing);
      await tapKey(tester, 'cat_exam');
      expect(find.byKey(const Key('lib_mock_exam')), findsOneWidget);
      await tester.tap(find.byTooltip('Geri').last);
      await settle(tester);
      await tapKey(tester, 'side_programme');
      expect(find.byKey(const Key('pkg_hero')), findsOneWidget);
      expect(store.packageCursor!.step!.id, 'music-intro.l1.s2');
    });

    testWidgets('a step finished from Exercises ticks Today', (tester) async {
      player = FakeClipPlayer();
      final store = await _store();
      await tester.pumpWidget(app(store));
      await settle(tester);

      await tapKey(tester, 'tab_1');
      await tapKey(tester, 'pkg_continue');
      expect(find.byType(ListenChoiceScreen), findsOneWidget);
      await answerRound(tester);
      await tapKey(tester, 'listen_done');
      expect(
        find.descendant(
          of: find.byKey(const Key('pkg_hero')),
          matching: find.text('Daha yakın iki ses'),
        ),
        findsOneWidget,
      );

      await tapKey(tester, 'tab_0');
      expect(store.packageDoneToday, isTrue);
      expect(find.text('Bugünlük tamam'), findsOneWidget);
      // The ticked row says what is true: a round was done today (not that
      // it passed); the step that opens tomorrow is named, not as done.
      expect(
        find.descendant(
          of: find.byKey(const Key('daily_plan')),
          matching: find.text('Bugünkü tur yapıldı'),
        ),
        findsOneWidget,
      );
      // The two-day rule: the step learned today comes back tomorrow, so
      // the next new step is never promised (2026-12-22).
      expect(find.text('Yarın: İki sesin yönünü bul · 2. gün'), findsOneWidget);
      expect(find.text('Daha yakın iki ses'), findsNothing);
    });

    testWidgets(
      'free practice keeps the catalog; unrelated work does not count',
      (tester) async {
        final store = await _store();
        await tester.pumpWidget(app(store));
        await settle(tester);

        await tapKey(tester, 'tab_1');
        Navigator.of(tester.element(find.byKey(const Key('pkg_hero')))).push(
          MaterialPageRoute<void>(
            builder: (_) => const KoroHub(freePractice: true),
          ),
        );
        await settle(tester);
        expect(find.byKey(const Key('lib_categories')), findsOneWidget);
        expect(find.text('Serbest çalışma'), findsWidgets);
        expect(find.byKey(const Key('pkg_start_card')), findsNothing);
        expect(store.packageCursor!.step!.id, 'music-intro.l1.s1');
      },
    );

    testWidgets('the level list offers "I know this" and the locked line', (
      tester,
    ) async {
      player = FakeClipPlayer();
      final store = await _store();
      await tester.pumpWidget(app(store));
      await settle(tester);

      // K9: the check is closed and there is no way round it yet.
      await tapKey(tester, 'tab_1');
      await tapKey(tester, 'pkg_path');
      expect(find.byKey(const Key('pkg_know_1')), findsNothing);
      await tester.tap(
        find.byKey(const Key('pkg_step_music-intro.l1.check')),
        warnIfMissed: false,
      );
      await settle(tester);
      expect(find.byKey(const Key('check_start')), findsNothing);
      await tester.tap(find.byTooltip('Geri').first);
      await settle(tester);

      _masterTwo(store, musicIntro.levels.first);
      await tester.pumpWidget(app(store));
      await settle(tester);
      await tapKey(tester, 'tab_1');
      await tapKey(tester, 'pkg_path');
      expect(
        find.byKey(const Key('pkg_step_music-intro.l1.s1')),
        findsOneWidget,
      );
      await tester.scrollUntilVisible(
        find.byKey(const Key('pkg_locked_2')),
        200,
        scrollable: find.byType(Scrollable).last,
      );
      expect(find.byKey(const Key('pkg_locked_2')), findsOneWidget);
      await tester.drag(find.byType(Scrollable).last, const Offset(0, 900));
      await settle(tester);
      expect(find.byKey(const Key('pkg_step_music-intro.l2.s1')), findsNothing);
      await tapKey(tester, 'pkg_know_1');
      expect(find.byKey(const Key('check_start')), findsOneWidget);

      // Leaving the first part without a round: nothing is recorded.
      await tapKey(tester, 'check_start');
      expect(find.byType(ListenChoiceScreen), findsOneWidget);
      await tester.tap(find.byTooltip('Geri').first);
      await settle(tester);
      expect(find.byKey(const Key('check_aborted')), findsOneWidget);
      expect(store.ledgerOf(musicIntroId).checks, isEmpty);
    });

    testWidgets('review and consolidation days say how the day starts', (
      tester,
    ) async {
      player = FakeClipPlayer();
      String next() =>
          tester.widget<Text>(find.byKey(const Key('today_next_step'))).data!;

      // A level passed nine days ago: today opens with its re-check.
      final firm = await _store(_beginner(minutes: 10));
      _passEarly(firm, programmeLevels.take(5));
      expect(firm.packageCursor!.consolidation, isTrue);
      await tester.pumpWidget(app(firm));
      await settle(tester);
      // The package row opens the day; its time is not known, so none shows.
      expect(next(), 'Pekiştirmeyle başla');
      expect(
        tester.widget<Text>(find.byKey(const Key('today_plan_total'))).data,
        '2 adım, yaklaşık 10 dk',
      );

      // The whole programme passed yesterday: today is spaced review.
      final persistence = MemoryTrainerPersistence(_beginner(minutes: 10));
      final day1 = TrainerStore(
        persistence,
        clock: () => DateTime(2026, 10, 29, 9),
      );
      await day1.load();
      for (final l in programmeLevels) {
        _check(day1, l);
      }
      await day1.flush();
      final day2 = TrainerStore(
        persistence,
        clock: () => DateTime(2026, 10, 30, 9),
      );
      await day2.load();
      expect(day2.packageCursor!.spaced, isNotNull);
      await tester.pumpWidget(const SizedBox());
      await tester.pumpWidget(app(day2));
      await settle(tester);
      expect(next(), 'Aralıklı tekrarla başla');
    });

    testWidgets('the end of the built ladder says the next level is coming', (
      tester,
    ) async {
      player = FakeClipPlayer();
      final store = await _store();
      for (final l in programmeLevels) {
        _check(store, l);
      }
      // Today's three review rounds first (spaced review, 2026-12-05).
      for (var i = 0; i < spacedPerDayAfterProgramme; i++) {
        final c = store.packageCursor!;
        store.recordPackagePractice(
          c.package,
          c.step!,
          _resultFor(c.step!.task!),
        );
      }
      await tester.pumpWidget(app(store));
      await settle(tester);

      await tapKey(tester, 'tab_1');
      // Every level is built: the end says so, nothing is "on the way".
      expect(find.text('Bütün seviyeleri geçtin'), findsOneWidget);
      expect(find.textContaining('hazırlanıyor'), findsNothing);
      expect(find.textContaining('tamamlandı'), findsNothing);
      await tapKey(tester, 'pkg_continue');
      await tester.scrollUntilVisible(
        find.byKey(const Key('pkg_coming')),
        300,
        scrollable: find.byType(Scrollable).last,
      );
      expect(find.text('Programın sonu'), findsOneWidget);
      // Fifteen levels: scroll back up to the first one.
      await tester.scrollUntilVisible(
        find.byKey(const Key('pkg_step_music-intro.l1.s1')),
        -400,
        scrollable: find.byType(Scrollable).last,
      );
      expect(
        find.byKey(const Key('pkg_step_music-intro.l1.s1')),
        findsOneWidget,
      );
      await tester.scrollUntilVisible(
        find.byKey(const Key('pkg_step_music-intro.l2.s5')),
        200,
        scrollable: find.byType(Scrollable).last,
      );
      expect(
        find.byKey(const Key('pkg_step_music-intro.l2.s5')),
        findsOneWidget,
      );
    });

    testWidgets('after the programme: today\'s review, the stars and the '
        'challenge', (tester) async {
      player = FakeClipPlayer();
      final store = await _store();
      for (final l in programmeLevels) {
        _check(store, l);
      }
      await tester.pumpWidget(app(store));
      await settle(tester);
      await tapKey(tester, 'tab_1');
      expect(find.textContaining('Günün tekrarı 1/3'), findsOneWidget);
      expect(find.text('Bütün seviyeleri geçtin'), findsNothing);
      // Passed, not consolidated yet: one star a level.
      expect(find.textContaining('Yıldızlar 17/51'), findsOneWidget);
      expect(find.byKey(const Key('pkg_daily_challenge')), findsOneWidget);
      expect(find.byKey(const Key('pkg_know')), findsNothing);
      // The last check was passed today: the day's lesson already counts.
      expect(store.packageDoneToday, isTrue);
    });

    testWidgets('a due review leads the hero before new work, no shortcut '
        'to the check', (tester) async {
      player = FakeClipPlayer();
      final store = await _store();
      final s1 = programmeLevels.first;
      final ledger = store.ledgerOf(musicIntroId);
      for (final step in s1.required) {
        for (final day in ['2026-09-01', '2026-09-02']) {
          ledger.addPractice(
            step.id,
            attemptId: 'sep-${step.id}-$day',
            day: day,
            clean: true,
          );
        }
      }
      for (final (id, day) in [
        (s1.check.id, '2026-09-02'),
        (consolidationOf(s1).id, '2026-09-09'),
      ]) {
        ledger.addCheck(
          id,
          attemptIds: [for (final p in s1.check.parts) '$id-${p.reviewStepId}'],
          day: day,
          partsPassed: [true, true],
        );
      }
      await tester.pumpWidget(app(store));
      await settle(tester);
      await tapKey(tester, 'tab_1');
      expect(find.text('SEVİYE 1 · TEKRAR'), findsOneWidget);
      expect(find.textContaining('Aralıklı tekrar'), findsOneWidget);
      expect(find.byKey(const Key('pkg_know')), findsNothing);
      expect(find.byKey(const Key('pkg_daily_challenge')), findsNothing);
      // Two stars: passed and consolidated.
      await tapKey(tester, 'pkg_path');
      expect(find.byKey(const Key('pkg_stars_1')), findsOneWidget);
      expect(
        tester.widget<LevelStars>(find.byKey(const Key('pkg_stars_1'))).stars,
        2,
      );
    });

    testWidgets('a re-check day keeps the path on the ladder level', (
      tester,
    ) async {
      player = FakeClipPlayer();
      final store = await _store();
      _passEarly(store, programmeLevels.take(5));
      expect(store.packageCursor!.consolidation, isTrue);
      final handle = tester.ensureSemantics();
      await tester.pumpWidget(app(store));
      await settle(tester);
      await tapKey(tester, 'tab_1');
      // The re-check opens on its own level; adjusting forward reaches
      // level 6, which reads as the current one, not locked.
      final total = programmeLevels.length;
      final path = find.byKey(const Key('pkg_path'));
      var guard = 0;
      while (!tester
              .getSemantics(path)
              .getSemanticsData()
              .value
              .startsWith('Seviye 6/') &&
          guard++ < total) {
        final node = tester.getSemantics(path);
        node.owner!.performAction(node.id, SemanticsAction.increase);
        await settle(tester);
      }
      expect(
        tester.getSemantics(path).getSemanticsData().value,
        'Seviye 6/$total: Şu an',
      );
      handle.dispose();
    });

    testWidgets('dogfood 2026-12-07: the level browser is one adjustable '
        'control, not every level in one label', (tester) async {
      player = FakeClipPlayer();
      final store = await _store();
      final handle = tester.ensureSemantics();
      await tester.pumpWidget(app(store));
      await settle(tester);
      await tapKey(tester, 'tab_1');
      final total = programmeLevels.length;
      SemanticsData path() => tester
          .getSemantics(find.byKey(const Key('pkg_path')))
          .getSemanticsData();
      expect(path().label, 'Seviyeler');
      expect(path().value, startsWith('Seviye 1/$total: '));
      expect(path().increasedValue, startsWith('Seviye 2/$total: '));
      expect(path().hasAction(SemanticsAction.increase), isTrue);
      expect(path().hasAction(SemanticsAction.decrease), isFalse);
      // The shown card is a button of its own.
      final card = tester
          .getSemantics(find.byKey(const Key('pkg_level_1')))
          .getSemanticsData();
      expect(card.flagsCollection.isButton, isTrue);
      expect(card.hasAction(SemanticsAction.tap), isTrue);
      expect(card.label, contains('SEVİYE 1'));

      final node = tester.getSemantics(find.byKey(const Key('pkg_path')));
      node.owner!.performAction(node.id, SemanticsAction.increase);
      await settle(tester);
      expect(path().value, startsWith('Seviye 2/$total: '));
      expect(path().hasAction(SemanticsAction.decrease), isTrue);
      handle.dispose();
    });

    testWidgets('PKG-02: after Müziğe Başlangıç the hero starts whole and '
        'half steps, and a clean round passes that step', (tester) async {
      player = FakeClipPlayer();
      final store = await _store();
      for (final l in musicIntro.levels) {
        _check(store, l);
      }
      final history = InMemoryResultHistory();
      await tester.pumpWidget(app(store, history: history));
      await settle(tester);

      await tapKey(tester, 'tab_1');
      // One ladder: no "start the next package" step, Seviye 3 is next.
      expect(find.text('SEVİYE 3 · TAM SES, YARIM SES'), findsOneWidget);
      await tapKey(tester, 'pkg_continue');
      expect(store.activePackage!.id, stepsLeapsId);
      // The optional warm-up is skipped: the first step is the new one.
      expect(find.byType(ListenChoiceScreen), findsOneWidget);
      expect(
        find.text('İkinci ses tam ses mi, yarım ses mi yukarıda?'),
        findsOneWidget,
      );
      expect(
        find.bySemanticsLabel('Örnek: Do–Re♭ (yarım ses)'),
        findsOneWidget,
      );
      expect(find.bySemanticsLabel('Örnek: Do–Re (tam ses)'), findsOneWidget);

      if (!player.end.isCompleted) player.end.complete();
      final expected = StepSizeChoiceRound(draftStepSizeLevel, Random(seed));
      for (var i = 0; i < ListenChoiceRound.items; i++) {
        await tapKey(tester, 'listen_play', settleMs: 200);
        await tapKey(
          tester,
          'listen_option_${expected.correctOf(i)}',
          settleMs: 200,
        );
        await tapKey(tester, 'listen_next', settleMs: 300);
      }
      final ledger = store.ledgerOf(stepsLeapsId);
      expect(ledger.passed('steps-leaps.l1.s2'), isTrue);
      expect(ledger.practiced('steps-leaps.l1.s1'), isFalse);
      final cursor = store.packageCursor!;
      expect(cursor.step!.id, 'steps-leaps.l1.s3');
      // Music basics stays as it was.
      expect(
        store.ledgerOf(musicIntroId).checkPassed('music-intro.l2.check'),
        isTrue,
      );
    });

    testWidgets('Seviye 5: six interval answers, two examples, 5 of 6 '
        'passes the step', (tester) async {
      player = FakeClipPlayer();
      final store = await _store();
      for (final l in programmeLevels.take(4)) {
        _check(store, l);
      }
      final history = InMemoryResultHistory();
      await tester.pumpWidget(app(store, history: history));
      await settle(tester);
      await tapKey(tester, 'tab_1');
      expect(store.packageCursor!.level.number, 5);
      await tapKey(tester, 'pkg_continue');
      expect(find.text('İkinci ses ne kadar yukarıda?'), findsOneWidget);
      expect(find.bySemanticsLabel("Örnek: Do–Sol (tam 5'li)"), findsOneWidget);
      expect(find.byKey(const Key('listen_option_4')), findsOneWidget);

      if (!player.end.isCompleted) player.end.complete();
      final expected = StepSizeChoiceRound(
        draftIntervalFifthLevel,
        Random(seed),
      );
      expect(expected.length, 6);
      for (var i = 0; i < expected.length; i++) {
        await tapKey(tester, 'listen_play', settleMs: 200);
        final answer = i == 0
            ? (expected.correctOf(i) + 1) % 5
            : expected.correctOf(i);
        await tapKey(tester, 'listen_option_$answer', settleMs: 200);
        await tapKey(tester, 'listen_next', settleMs: 300);
      }
      expect(find.textContaining('6 sorudan en az 5 doğru'), findsOneWidget);
      final ledger = store.ledgerOf(stepsLeapsId);
      expect(ledger.passed('steps-leaps.l3.s1'), isTrue);
      expect(ledger.mastered('steps-leaps.l3.s1'), isFalse);
    });

    testWidgets('PKG-02: passing Seviye 3 opens Seviye 4, the thirds', (
      tester,
    ) async {
      player = FakeClipPlayer();
      final store = await _store();
      store.choosePackage(stepsLeapsId, everyDay: true);
      final p2 = packageById(stepsLeapsId)!;
      final l1 = p2.levels.first;
      final mark = store.recordPackageCheck(p2, l1.check, [
        for (final part in l1.check.parts) _resultFor(part.task),
      ]);
      expect(mark!.passed, isTrue);
      await tester.pumpWidget(app(store));
      await settle(tester);
      await tapKey(tester, 'tab_1');
      expect(find.textContaining('tamamlandı'), findsNothing);
      expect(store.packageCursor!.level.number, 4);
      expect(
        find.descendant(
          of: find.byKey(const Key('pkg_hero')),
          matching: find.text("Yeni: büyük ve küçük 3'lü"),
        ),
        findsOneWidget,
      );
    });

    testWidgets('default 10 minutes: the package step first, then breath', (
      tester,
    ) async {
      player = FakeClipPlayer();
      final store = await _store(_beginner(minutes: 10));
      await tester.pumpWidget(app(store));
      await settle(tester);

      expect(find.text('2 adım, yaklaşık 10 dk'), findsOneWidget);
      // The music comes first; the breathing guide follows.
      await tapKey(tester, 'today_begin');
      expect(find.byType(ListenChoiceScreen), findsOneWidget);
      expect(find.textContaining('ADIM 1/2'), findsOneWidget);
      await tapKey(tester, 'today_step_skip');
      expect(find.byType(BreathScreen), findsOneWidget);
    });

    testWidgets('after placement a package day opens the package step', (
      tester,
    ) async {
      player = FakeClipPlayer();
      final store = await _store();
      // Placement passed a pitch checkpoint: skill-path nodes exist.
      final cp = trainerPaths[TrainerKind.pitch]!.nodes.firstWhere(
        (n) => n.kind == NodeKind.checkpoint,
      );
      store.completeNode(cp, 1);
      expect(store.activePackage?.id, musicIntroId);
      await tester.pumpWidget(app(store));
      await settle(tester);
      final nav = tester.state<NavigatorState>(find.byType(Navigator).first);
      unawaited(startTodaySession(store, nav));
      await settle(tester);
      expect(find.byType(ListenChoiceScreen), findsOneWidget);
      expect(find.byType(LessonFlow), findsNothing);
    });

    testWidgets('"I know this" on the Exercises card opens the check', (
      tester,
    ) async {
      player = FakeClipPlayer();
      final store = await _store();
      await tester.pumpWidget(app(store));
      await settle(tester);
      await tapKey(tester, 'tab_1');
      // K9: hidden until two steps are mastered.
      expect(find.byKey(const Key('pkg_know')), findsNothing);
      _masterTwo(store, musicIntro.levels.first);
      await tester.pumpWidget(app(store));
      await settle(tester);
      await tapKey(tester, 'tab_1');
      await tapKey(tester, 'pkg_know');
      expect(find.byKey(const Key('check_start')), findsOneWidget);
      expect(find.text('Seviye 1 kontrolü'), findsOneWidget);
    });

    testWidgets('a round below the criterion does not pass the step', (
      tester,
    ) async {
      player = FakeClipPlayer();
      final store = await _store();
      await tester.pumpWidget(app(store));
      await settle(tester);

      await tapKey(tester, 'today_begin');
      // Examples play without counting as a listen.
      player.end.complete();
      await tapKey(tester, 'listen_example_0', settleMs: 200);
      // Still the first listen ahead: the example was not counted.
      expect(find.byKey(const Key('listen_volume_hint')), findsOneWidget);
      await answerRound(tester, clean: false);
      expect(find.byKey(const Key('listen_score')), findsOneWidget);
      // "One more round" is the main action now.
      expect(
        tester.widget(find.byKey(const Key('listen_again'))),
        isA<BigButton>(),
      );
      await tapKey(tester, 'listen_done');
      // Practised today, but the step is not passed: it stays next.
      expect(store.packageDoneToday, isTrue);
      expect(store.packageCursor!.step!.id, 'music-intro.l1.s1');
      expect(
        store.ledgerOf(musicIntroId).practiced('music-intro.l1.s1'),
        isTrue,
      );
      expect(store.ledgerOf(musicIntroId).passed('music-intro.l1.s1'), isFalse);
    });

    testWidgets('after answering, the item can be heard again uncounted', (
      tester,
    ) async {
      player = FakeClipPlayer();
      final store = await _store();
      await tester.pumpWidget(app(store));
      await settle(tester);
      await tapKey(tester, 'today_begin');
      player.end.complete();
      await tapKey(tester, 'listen_play', settleMs: 200);
      await tapKey(tester, 'listen_option_0', settleMs: 200);
      // Once ever: where the auto-play switch lives now.
      expect(find.byKey(const Key('listen_autoplay_tip')), findsOneWidget);
      expect(store.listenAutoPlayTold, isFalse);
      // The notes have risen to their pitches.
      NoteScene scene() => tester.widget(find.byType(NoteScene));
      expect(scene().heights, hasLength(2));
      final before = player.calls.where((c) => c == 'play').length;
      await tapKey(tester, 'listen_play', settleMs: 200);
      expect(player.calls.where((c) => c == 'play').length, before + 1);
      // Still on the feedback of the same item.
      await tapKey(tester, 'listen_next', settleMs: 200);
      expect(store.listenAutoPlayTold, isTrue);
      expect(scene().heights, isNull);
      await tapKey(tester, 'listen_play', settleMs: 200);
      await tapKey(tester, 'listen_option_0', settleMs: 200);
      expect(find.byKey(const Key('listen_autoplay_tip')), findsNothing);
      expect(find.text('Yeniden dinleyebilirsin, sayılmaz.'), findsOneWidget);
    });

    testWidgets('"Otomatik çal" makes Sonraki start the next sound', (
      tester,
    ) async {
      player = FakeClipPlayer();
      final store = await _store();
      await tester.pumpWidget(app(store));
      await settle(tester);
      await tapKey(tester, 'today_begin');
      player.end.complete();
      int plays() => player.calls.where((c) => c == 'play').length;
      Future<void> answer() async {
        await tapKey(tester, 'listen_option_0', settleMs: 200);
      }

      // Off until ticked: Sonraki only moves on.
      expect(store.listenAutoPlay, isFalse);
      await tapKey(tester, 'listen_play', settleMs: 200);
      await answer();
      await tapKey(tester, 'listen_next', settleMs: 300);
      expect(plays(), 1);

      await tapKey(tester, 'exercise_info', settleMs: 400);
      await tapKey(tester, 'listen_autoplay', settleMs: 200);
      await tester.tapAt(const Offset(10, 10));
      await tester.pump(const Duration(milliseconds: 400));
      await tester.pump(const Duration(milliseconds: 400));
      expect(store.listenAutoPlay, isTrue);
      // Ticking plays nothing by itself.
      expect(plays(), 1);
      await tapKey(tester, 'listen_play', settleMs: 200);
      await answer();
      await tapKey(tester, 'listen_next', settleMs: 300);
      // The third item sounded and can be answered without a disc tap.
      expect(plays(), 3);
      await answer();
      expect(find.byKey(const Key('listen_next')), findsOneWidget);
    });

    testWidgets('picking the package again asks first, then leads Today', (
      tester,
    ) async {
      player = FakeClipPlayer();
      final store = await _store({
        ..._beginner(minutes: 10, goal: 'choir'),
        'package': TrainerStore.noPackage,
      });
      await tester.pumpWidget(app(store));
      await settle(tester);
      await tapKey(tester, 'tab_1');
      await tapKey(tester, 'pkg_start');
      await tapKey(tester, 'pkg_start_cancel');
      expect(store.activePackage, isNull);
      await tapKey(tester, 'pkg_start');
      await tapKey(tester, 'pkg_start_confirm');
      expect(store.activePackage?.id, musicIntroId);
      expect(store.packageInToday, isTrue);
      final lesson = todaySteps(
        store,
        liveAudio: false,
      ).singleWhere((s) => s.id == 'lesson');
      expect(lesson.title, 'İki sesin yönünü bul');
      // Leaving the package gives the choir route its own lesson back.
      store.choosePackage(null);
      expect(store.packageInToday, isFalse);
    });

    testWidgets('learners who know music get the package too', (tester) async {
      player = FakeClipPlayer();
      final store = await _store({
        ..._beginner(minutes: 10, goal: 'ear'),
        'answers': {
          'goals': ['ear'],
          'goal': 'ear',
          'goalsDay': '2026-10-29',
          'level': 'experienced',
        },
      });
      await tester.pumpWidget(app(store));
      await settle(tester);
      expect(store.activePackage?.id, musicIntroId);
      expect(store.packageInToday, store.route.lesson);
      await tapKey(tester, 'tab_1');
      expect(find.byKey(const Key('pkg_start_card')), findsNothing);
    });

    testWidgets('a rhythm step shows no level picker or BPM', (tester) async {
      player = FakeClipPlayer();
      final store = await _store();
      final l1 = musicIntro.levels.first;
      store.recordPackagePractice(
        musicIntro,
        l1.steps[0],
        _resultFor(l1.steps[0].task!),
      );
      store.recordPackagePractice(
        musicIntro,
        l1.steps[1],
        _resultFor(l1.steps[1].task!),
      );
      await tester.pumpWidget(app(store));
      await settle(tester);
      await tapKey(tester, 'tab_1');
      expect(
        find.descendant(
          of: find.byKey(const Key('pkg_hero')),
          matching: find.text('Vuruşu duy ve dokun'),
        ),
        findsOneWidget,
      );
      await tapKey(tester, 'pkg_continue');
      expect(find.textContaining('SEVİYE'), findsNothing);
      expect(find.byKey(const Key('rhythm_level_picker')), findsNothing);
      expect(find.textContaining('BPM'), findsNothing);
      expect(find.textContaining('yavaş tempo'), findsOneWidget);
    });

    testWidgets('large text: the main action sits above the step list', (
      tester,
    ) async {
      player = FakeClipPlayer();
      tester.platformDispatcher.textScaleFactorTestValue = 2.0;
      addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
      final store = await _store(_beginner(minutes: 10));
      await tester.pumpWidget(app(store));
      await settle(tester);
      // HOME-DECK-01: the start button sits on the deck's front card.
      final begin = tester.getCenter(find.byKey(const Key('today_begin')));
      final deck = tester.getRect(find.byKey(const Key('daily_plan')));
      expect(deck.contains(begin), isTrue);
      // The Exercises title stays on one line (no "Egzersizle / r").
      await tapKey(tester, 'tab_1');
      final title = find.text('Egzersizler').first;
      final box = tester.renderObject<RenderParagraph>(title);
      expect(box.didExceedMaxLines, isFalse);
      expect(tester.takeException(), isNull);
    });

    testWidgets('the first listen gets a volume hint and no draft note', (
      tester,
    ) async {
      player = FakeClipPlayer();
      final store = await _store();
      await tester.pumpWidget(app(store));
      await settle(tester);
      await tapKey(tester, 'today_begin');
      expect(find.byKey(const Key('listen_volume_hint')), findsOneWidget);
      expect(find.byKey(const Key('listen_draft_note')), findsNothing);
      expect(find.textContaining('Taslak içerik'), findsNothing);
      player.end.complete();
      await tapKey(tester, 'listen_play', settleMs: 200);
      expect(find.byKey(const Key('listen_volume_hint')), findsNothing);
    });

    testWidgets('a choir learner follows the package too', (tester) async {
      player = FakeClipPlayer();
      final store = await _store(_beginner(minutes: 10, goal: 'choir'));
      await tester.pumpWidget(app(store));
      await settle(tester);

      await tapKey(tester, 'tab_1');
      expect(store.activePackage?.id, musicIntroId);
      expect(find.byKey(const Key('pkg_start_card')), findsNothing);
    });

    testWidgets('English wording', (tester) async {
      player = FakeClipPlayer();
      final store = await _store({..._beginner(), 'language': 'en'});
      await tester.pumpWidget(app(store));
      await settle(tester);
      expect(find.text('Find the direction of two tones'), findsWidgets);
      expect(find.text('Level 1 · Direction and beat'), findsWidgets);
    });
  });

  test('a listen-choice round left early has no result', () async {
    final player = FakeClipPlayer()..end.complete();
    final history = InMemoryResultHistory();
    final c = ListenChoiceController(
      player: player,
      newRound: (rng) =>
          ContourChoiceRound(contourLevel('draft-contour-4'), rng),
      history: history,
      random: Random(1),
    );
    await c.play();
    c.answer(c.round.correctOf(0));
    await c.close();
    expect(c.result, isNull);
    expect(await history.load(), isEmpty);
    unawaited(Future<void>.value());
  });

  test('contour rounds are balanced and answer the shape', () {
    for (final level in draftContourLevels) {
      final round = ContourRound.generate(level, Random(7));
      expect(round.items, hasLength(ContourRound.itemCount));
      for (final s in level.shapes) {
        expect(
          round.items.where((i) => i.shape == s),
          hasLength(ContourRound.itemCount ~/ level.shapes.length),
        );
      }
      for (final item in round.items) {
        expect(item.hz, hasLength(level.noteCount));
        final ups = [
          for (var i = 1; i < item.hz.length; i++) item.hz[i] > item.hz[i - 1],
        ];
        switch (item.shape) {
          case ContourShape.up:
            expect(ups.every((u) => u), isTrue);
          case ContourShape.down:
            expect(ups.every((u) => !u), isTrue);
          case ContourShape.arch:
            expect(ups.first, isTrue);
            expect(ups.last, isFalse);
          case ContourShape.valley:
            expect(ups.first, isFalse);
            expect(ups.last, isTrue);
        }
      }
    }
  });

  group('PKG-02 Adımlar ve Atlamalar pilot', () {
    test('level 1: optional warm-up, the new step, rhythm, a check of the '
        'new step and the rhythm', () {
      final p = packageById(stepsLeapsId)!;
      expect(p.premium, isFalse);
      // Its three planned levels are built; dictation steps still wait.
      expect(p.moreLevelsLater, isFalse);
      expect(p.levels, hasLength(3));
      expect(nextPackageAfter(musicIntro)!.id, stepsLeapsId);
      expect(nextPackageAfter(p)!.id, tonalCentreId);
      final l1 = p.levels.first;
      expect(
        [for (final s in l1.practice) s.id],
        ['steps-leaps.l1.s1', 'steps-leaps.l1.s2', 'steps-leaps.l1.s3'],
      );
      expect(l1.practice.first.optional, isTrue);
      expect(
        [for (final s in l1.required) s.id],
        ['steps-leaps.l1.s2', 'steps-leaps.l1.s3'],
      );
      expect(
        [for (final c in l1.check.parts) c.task.kind],
        [PackageTaskKind.stepSize, PackageTaskKind.rhythm],
      );
      for (final c in l1.check.parts) {
        expect(p.stepById(c.reviewStepId)!.optional, isFalse);
      }
      // Every task resolves to real content.
      for (final s in l1.practice) {
        expect(s.task!.measured.exerciseId, s.task!.exerciseId);
      }
    });

    test('the cursor never waits for the optional warm-up', () {
      final p = packageById(stepsLeapsId)!;
      final l1 = p.levels.first;
      final ledger = PackageLedger();
      expect(PackageCursor.of(p, ledger).step!.id, 'steps-leaps.l1.s2');
      ledger.addPractice(
        'steps-leaps.l1.s2',
        attemptId: 'a',
        day: '2026-12-03',
        clean: true,
      );
      ledger.addPractice(
        'steps-leaps.l1.s3',
        attemptId: 'b',
        day: '2026-12-03',
        clean: true,
      );
      // K9: both required steps learned, the check waits for a second day.
      expect(PackageCursor.of(p, ledger).checkWaiting, isTrue);
      for (final (i, id) in [
        'steps-leaps.l1.s2',
        'steps-leaps.l1.s3',
      ].indexed) {
        ledger.addPractice(
          id,
          attemptId: 'c$i',
          day: '2026-12-04',
          clean: true,
        );
      }
      expect(PackageCursor.of(p, ledger).step, l1.check);
    });

    test('rounds: each step equally often, start notes change, examples '
        'start on Do', () {
      final starts = <double>{};
      for (var seed = 0; seed < 20; seed++) {
        final r = StepSizeRound.generate(draftStepSizeLevel, Random(seed));
        expect(r.items, hasLength(4));
        expect(r.items.where((i) => i.step == StepSize.semitone), hasLength(2));
        for (final i in r.items) {
          starts.add(i.firstHz);
          expect(i.secondHz, greaterThan(i.firstHz));
          final cents = 1200 * log(i.secondHz / i.firstHz) / ln2;
          expect(cents, closeTo(100.0 * i.step.semitones, 0.01));
        }
      }
      expect(starts.length, greaterThan(3));
      for (final st in StepSize.values) {
        final ex = stepSizeExample(st);
        expect(ex.first, stepSizeExampleRoot);
        final cents = 1200 * log(ex.last / ex.first) / ln2;
        expect(cents, closeTo(100.0 * st.semitones, 0.01));
      }
    });

    test('3 of 4 is clean, 2 of 4 is not, an unfinished round is invalid', () {
      const task = PackageTask(PackageTaskKind.stepSize, 'draft-step-size-12');
      final round = StepSizeChoiceRound(draftStepSizeLevel, Random(1));
      ExerciseResult result(int wrong, {bool finish = true}) => round.toResult(
        [
          for (var i = 0; i < round.length; i++)
            !finish && i == 3
                ? null
                : i < wrong
                ? 1 - round.correctOf(i)
                : round.correctOf(i),
        ],
        List.filled(round.length, 1),
        sessionId: 's',
        createdAt: DateTime.utc(2026, 12, 3),
      );
      expect(task.matches(result(1)), isTrue);
      expect(task.isClean(result(1)), isTrue);
      expect(task.isClean(result(2)), isFalse);
      final open = result(0, finish: false);
      expect(open.isValid, isFalse);
      expect(open.measurements['correct'], isNull);
      expect(task.isClean(open), isFalse);
      // A different exercise never counts for this step.
      expect(task.matches(_pitch('draft-perc-highlow-50').result), isFalse);
    });
  });

  group('package rounds count for the day (streak, XP, quests)', () {
    test('a new valid round adds its items, once', () async {
      final s = await _store();
      expect(s.practicedToday, isFalse);
      expect(s.streak, 0);
      final step = musicIntro.levels.first.practice.firstWhere(
        (x) => x.task!.kind != PackageTaskKind.rhythm,
      );
      final e = _resultFor(step.task!, clean: false);
      final total = e.result.measurements['total']! as int;
      final correct = e.result.measurements['correct']! as int;
      final xpBefore = s.xp;
      expect(s.recordPackagePractice(musicIntro, step, e), isTrue);
      expect(s.practicedToday, isTrue);
      expect(s.streak, 1);
      final today = s.days[dayKey(s.now)]!;
      expect(today.questions, total);
      expect(today.correct, correct);
      expect(today.sessions, 1);
      expect(s.todayXp, correct * 10 + (total - correct) * 2);
      expect(s.xp - xpBefore, s.todayXp);
      // Per-trainer stats and review memory stay quiz-only.
      expect(today.byTrainer, isEmpty);
      expect(s.memory, isEmpty);
      // The same attempt again changes nothing.
      expect(s.recordPackagePractice(musicIntro, step, e), isFalse);
      expect(s.days[dayKey(s.now)]!.questions, total);
    });

    test('a rhythm echo round is one question, right when clean', () async {
      final s = await _store();
      final step = musicIntro.levels.first.practice.firstWhere(
        (x) => x.task!.kind == PackageTaskKind.rhythm,
      );
      s.recordPackagePractice(musicIntro, step, _resultFor(step.task!));
      expect(s.days[dayKey(s.now)]!.questions, 1);
      expect(s.todayXp, 10);
    });

    test('invalid results add nothing to the day', () async {
      final s = await _store();
      final step = musicIntro.levels.first.practice.firstWhere(
        (x) => x.task!.kind == PackageTaskKind.pitchPair,
      );
      s.recordPackagePractice(
        musicIntro,
        step,
        _invalidPitch(step.task!.exerciseId),
      );
      expect(s.practicedToday, isFalse);
      expect(s.todayXp, 0);
    });

    test('a recorded check counts each part', () async {
      final s = await _store();
      final l1 = musicIntro.levels.first;
      _masterTwo(s, l1);
      final mark = _check(s, l1);
      expect(mark, isNotNull);
      final today = s.days[dayKey(s.now)]!;
      expect(today.sessions, 1);
      expect(today.questions, greaterThan(0));
      expect(s.streak, 1);
    });
  });
}
