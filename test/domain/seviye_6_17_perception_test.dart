import 'dart:math';

import 'package:flutter_test/flutter_test.dart';
import 'package:resonia/domain/learning/measured_exercise.dart';
import 'package:resonia/domain/perception/balanced_draw.dart';
import 'package:resonia/domain/perception/melodic_dictation.dart';
import 'package:resonia/domain/perception/rhythm_dictation.dart';
import 'package:resonia/domain/perception/scale_choice.dart';
import 'package:resonia/domain/perception/scale_degree.dart';
import 'package:resonia/domain/perception/step_size.dart';
import 'package:resonia/trainer/domain/music.dart' show Scales;

final _at = DateTime.utc(2026, 12, 4);

void main() {
  group('balanced draw', () {
    test('a long round uses every option equally often', () {
      final d = drawBalanced([1, 2, 3], 6, Random(1));
      for (final o in [1, 2, 3]) {
        expect(d.where((x) => x == o), hasLength(2));
      }
    });

    test('a short round asks every new option, none twice', () {
      for (var seed = 0; seed < 30; seed++) {
        final d = drawBalanced(
          List.generate(12, (i) => i),
          6,
          Random(seed),
          fresh: [6],
        );
        expect(d, hasLength(6));
        expect(d.toSet(), hasLength(6));
        expect(d, contains(6));
      }
    });
  });

  group('step size: twelve intervals, direction, register', () {
    test('the PKG-02 levels still write direction up and no new keys', () {
      for (final l in stepSizeLevels.take(4)) {
        final r = StepSizeRound.generate(l, Random(3), count: l.items);
        final res = StepSizeOutcome(
          round: r,
          answers: [for (final i in r.items) i.step],
          plays: List.filled(r.items.length, 1),
        ).toResult(sessionId: 's', createdAt: _at);
        expect(res.target['direction'], 'up');
        expect(res.target.containsKey('register'), isFalse);
        expect(res.target.containsKey('down'), isFalse);
        expect(r.items.every((i) => !i.down), isTrue);
      }
    });

    test('the PKG-02 rounds are drawn exactly as before', () {
      // Same seed, same items as the pre-Seviye-6 generator.
      final r = StepSizeRound.generate(draftStepSizeLevel, Random(7));
      final rng = Random(7);
      final steps = [
        for (var i = 0; i < 4; i++) draftStepSizeLevel.steps[i % 2],
      ]..shuffle(rng);
      final firsts = [
        for (final _ in steps)
          StepSizeRound.bases[rng.nextInt(StepSizeRound.bases.length)],
      ];
      expect([for (final i in r.items) i.step], steps);
      expect([for (final i in r.items) i.firstHz], firsts);
    });

    test('every new level stays inside 80–1200 Hz for many seeds', () {
      for (final l in stepSizeLevels) {
        for (var seed = 0; seed < 200; seed++) {
          final r = StepSizeRound.generate(l, Random(seed), count: l.items);
          expect(r.items, hasLength(l.items));
          for (final i in r.items) {
            expect(i.lowHz, greaterThanOrEqualTo(80));
            expect(i.highHz, lessThanOrEqualTo(1200));
          }
        }
      }
    });

    test('down plays the higher tone first; mixed is half each way', () {
      final down = StepSizeRound.generate(
        draftIntervalSixDownLevel,
        Random(1),
        count: 6,
      );
      expect(down.items.every((i) => i.firstHz > i.secondHz), isTrue);
      final mixed = StepSizeRound.generate(
        draftIntervalNineMixedLevel,
        Random(1),
        count: 6,
      );
      expect(mixed.items.where((i) => i.down), hasLength(3));
      final res = StepSizeOutcome(
        round: mixed,
        answers: [for (final i in mixed.items) i.step],
        plays: List.filled(6, 1),
      ).toResult(sessionId: 's', createdAt: _at);
      expect(res.target['direction'], 'mixed');
      expect(res.target['down'], [for (final i in mixed.items) i.down]);
    });

    test('a short round always asks the newly added interval', () {
      for (var seed = 0; seed < 50; seed++) {
        final r = StepSizeRound.generate(
          draftIntervalTritoneLevel,
          Random(seed),
          count: 6,
        );
        expect(r.items.map((i) => i.step), contains(StepSize.tritone));
      }
    });

    test('the twelve semitone sizes are all different', () {
      expect({
        for (final s in StepSize.values) s.semitones,
      }, hasLength(StepSize.values.length));
      expect(draftIntervalTwelveMixedLevel.steps, hasLength(12));
      expect(
        draftIntervalTwelveMixedLevel.register.bases,
        containsAll([110.0, 220.0, 440.0]),
      );
    });

    test('5 of 6 passes a six-item round, 4 of 6 does not', () {
      final m = StepSizeMeasuredExercise(draftIntervalOctaveLevel);
      final r = StepSizeRound.generate(
        draftIntervalOctaveLevel,
        Random(2),
        count: 6,
      );
      List<StepSize?> answers(int wrong) => [
        for (final (k, i) in r.items.indexed)
          k < wrong ? StepSize.values.firstWhere((s) => s != i.step) : i.step,
      ];
      for (final (wrong, clean) in [(1, true), (2, false)]) {
        final res = StepSizeOutcome(
          round: r,
          answers: answers(wrong),
          plays: List.filled(6, 1),
        ).toResult(sessionId: 's$wrong', createdAt: _at);
        expect(m.isClean(res), clean, reason: '$wrong wrong');
      }
    });
  });

  group('scale degree', () {
    test('context: up the triad and back, ending on 1, 3 or 5', () {
      expect(degreeContext(0), [0, 4, 7, 12, 7, 4, 0]);
      expect(degreeContext(4).last, 4);
      expect(degreeContext(7).last, 7);
      expect(() => degreeContext(2), throwsArgumentError);
    });

    test('rounds are six items, balanced, ends vary, keys change', () {
      final tonics = <double>{};
      for (var seed = 0; seed < 30; seed++) {
        final r = ScaleDegreeRound.generate(draftDegree135Level, Random(seed));
        expect(r.items, hasLength(6));
        for (final d in [0, 4, 7]) {
          expect(r.items.where((i) => i.degree == d), hasLength(2));
          expect(r.items.where((i) => i.contextEnd == d), hasLength(2));
        }
        tonics.addAll(r.items.map((i) => i.tonicHz));
      }
      expect(tonics.length, greaterThan(3));
    });

    test('every level stays in range; new degrees are asked', () {
      for (final l in scaleDegreeLevels) {
        for (var seed = 0; seed < 100; seed++) {
          final r = ScaleDegreeRound.generate(l, Random(seed));
          for (final i in r.items) {
            expect(i.tonicHz, greaterThanOrEqualTo(80));
            expect(i.hzOf(12), lessThanOrEqualTo(1200));
            expect(l.degrees, contains(i.degree));
          }
          for (final d in l.newDegrees ?? const <int>[]) {
            expect(r.items.map((i) => i.degree), contains(d));
          }
        }
      }
    });

    test('5 of 6 is clean (not the old fixed 7)', () {
      final r = ScaleDegreeRound.generate(draftDegreeSixLevel, Random(4));
      final m = ScaleDegreeMeasuredExercise(draftDegreeSixLevel);
      final five = ScaleDegreeOutcome(
        round: r,
        answers: [
          for (final (k, i) in r.items.indexed)
            k == 0 ? (i.degree + 1) % 12 : i.degree,
        ],
        plays: List.filled(6, 1),
      ).toResult(sessionId: 'a', createdAt: _at);
      expect(five.measurements['correct'], 5);
      expect(m.isClean(five), isTrue);
      expect(m.cohort.matches(five), isTrue);
      final unanswered = ScaleDegreeOutcome(
        round: r,
        answers: [null, ...r.items.skip(1).map((i) => i.degree)],
        plays: List.filled(6, 1),
      ).toResult(sessionId: 'b', createdAt: _at);
      expect(unanswered.isValid, isFalse);
      expect(unanswered.measurements['correct'], isNull);
      expect(m.isClean(unanswered), isFalse);
    });

    test('the target records context and keys', () {
      final r = ScaleDegreeRound.generate(draftDegreeRegisterLevel, Random(1));
      final res = ScaleDegreeOutcome(
        round: r,
        answers: [for (final i in r.items) i.degree],
        plays: List.filled(6, 2),
      ).toResult(sessionId: 'a', createdAt: _at);
      expect(res.target['context'], 'melodic');
      expect(res.target['register'], 'lowAndHigh');
      expect(res.target['contextEnds'], hasLength(6));
      expect(res.measurements['referencePlays'], 2);
    });
  });

  group('scale choice', () {
    test('steps match the scale trainer for the same id', () {
      for (final k in ScaleKind.values) {
        expect(k.steps, Scales.byId(k.id).steps, reason: k.id);
      }
    });

    test('two scales: 8 items, 7 of 8; more: 6 items', () {
      expect(draftScaleMajorMinorLevel.items, 8);
      for (final l in scaleChoiceLevels.skip(1)) {
        expect(l.items, 6);
      }
      final r = ScaleChoiceRound.generate(draftScaleMajorMinorLevel, Random(1));
      expect(r.items.where((i) => i.scale == ScaleKind.major), hasLength(4));
      final m = ScaleChoiceMeasuredExercise(draftScaleMajorMinorLevel);
      ScaleKind flip(ScaleKind s) =>
          s == ScaleKind.major ? ScaleKind.naturalMinor : ScaleKind.major;
      for (final (wrong, clean) in [(1, true), (2, false)]) {
        final res = ScaleChoiceOutcome(
          round: r,
          answers: [
            for (final (k, i) in r.items.indexed)
              k < wrong ? flip(i.scale) : i.scale,
          ],
          plays: List.filled(8, 1),
        ).toResult(sessionId: 's$wrong', createdAt: _at);
        expect(m.isClean(res), clean);
      }
    });

    test('every scale level stays inside 80–1200 Hz', () {
      for (final l in scaleChoiceLevels) {
        for (var seed = 0; seed < 100; seed++) {
          for (final i in ScaleChoiceRound.generate(l, Random(seed)).items) {
            expect(i.hz.first, greaterThanOrEqualTo(80));
            expect(i.hz.last, lessThanOrEqualTo(1200));
          }
        }
      }
    });
  });

  group('melodic dictation', () {
    test('the ladder: 3, 4, 5, 6, 7, then 7 with two listens', () {
      expect(
        [for (final l in melodicDictationLevels) l.notes],
        [3, 4, 5, 6, 7, 7],
      );
      expect(melodicDictationLevels.last.maxListens, 2);
      expect(melodicDictationLevels.every((l) => l.items == 4), isTrue);
    });

    test('aligned marks: a skipped note does not mark the rest wrong', () {
      // Do-Mi-Sol-Fa-Mi heard, Do-Sol-Fa-Mi written (design doc §4.3).
      final a = alignDictation([0, 7, 5, 4], [0, 4, 7, 5, 4]);
      expect(a.right, 4);
      expect(a.missing, 1);
      expect(a.slots[1].mark, DictationMark.missing);
      expect(a.extra, 0);
    });

    test('aligned marks: a wrong note is paired with what was written', () {
      final a = alignDictation([0, 2, 7], [0, 4, 7]);
      expect(a.right, 2);
      expect(a.slots[1].mark, DictationMark.wrong);
      expect(a.slots[1].given, 2);
      final extra = alignDictation([0, 4, 5, 7], [0, 4, 7]);
      expect(extra.right, 3);
      expect(extra.extra, 1);
    });

    test('passing needs exact melodies: 3 of 4, aligned notes never pass', () {
      final level = melodicDictationLevels[2];
      final r = MelodicDictationRound.generate(level, Random(9));
      expect(r.melodies.every((m) => m.first == 0), isTrue);
      expect(r.melodies.every((m) => m.length == 5), isTrue);
      final m = MelodicDictationMeasuredExercise(level);
      List<int> skipOne(List<int> t) => [t[0], ...t.skip(2)];
      final three = MelodicDictationOutcome(
        round: r,
        answers: [skipOne(r.melodies[0]), ...r.melodies.skip(1)],
        plays: [1, 2, 3, 1],
      ).toResult(sessionId: 'a', createdAt: _at);
      expect(three.measurements['correct'], 3);
      expect(three.measurements['notesRight'], 19);
      expect(three.measurements['referencePlays'], 3);
      expect(m.isClean(three), isTrue);
      final two = MelodicDictationOutcome(
        round: r,
        answers: [
          skipOne(r.melodies[0]),
          skipOne(r.melodies[1]),
          ...r.melodies.skip(2),
        ],
        plays: [1, 1, 1, 1],
      ).toResult(sessionId: 'b', createdAt: _at);
      expect(two.measurements['notesRight'], 18);
      expect(m.isClean(two), isFalse);
    });

    test('listens over the limit are refused', () {
      final level = melodicDictationLevels.last;
      final r = MelodicDictationRound.generate(level, Random(1));
      expect(
        () => MelodicDictationOutcome(
          round: r,
          answers: r.melodies,
          plays: [1, 3, 1, 1],
        ),
        throwsArgumentError,
      );
    });

    test('advanced rounds keep their key in both stimulus and result', () {
      for (final level in melodicDictationLevels.skip(3)) {
        final seen = <MelodicDictationKey>{};
        final rng = Random(61);
        for (var i = 0; i < 32; i++) {
          final round = MelodicDictationRound.generate(level, rng);
          seen.add(round.key);
          for (final melody in round.melodies) {
            expect(melody.first, 0);
            expect(melody.every(round.key.scale.contains), isTrue);
            expect(
              melody.map(round.key.pitchClass).map(round.key.offsetFor),
              orderedEquals(melody),
            );
          }
          final result = MelodicDictationOutcome(
            round: round,
            answers: round.melodies,
            plays: [1, 1, 1, 1],
          ).toResult(sessionId: 'transposed', createdAt: _at);
          expect(result.target['key'], round.key.id);
          expect(result.contentVersion, 'draft-2');
          expect(result.measurements['correct'], 4);
        }
        expect(seen, level.keys.toSet());
      }
      expect(MelodicDictationKey.gMajor.pitchClass(11), 6);
      expect(MelodicDictationKey.fMajor.pitchClass(5), 10);
      expect(MelodicDictationKey.aMinor.scale, [0, 2, 3, 5, 7, 8, 10]);
    });
  });

  group('rhythm dictation', () {
    test('a half note and a quarter with a rest sound different', () {
      expect(
        sameRhythm(
          [RhythmBox.half, RhythmBox.half],
          [RhythmBox.half, RhythmBox.quarter, RhythmBox.quarterRest],
        ),
        isFalse,
      );
      expect(
        sameRhythm(
          [RhythmBox.quarter, RhythmBox.twoEighths, RhythmBox.half],
          [RhythmBox.quarter, RhythmBox.twoEighths, RhythmBox.half],
        ),
        isTrue,
      );
      expect(
        boxFits([RhythmBox.half, RhythmBox.quarter], RhythmBox.half),
        isFalse,
      );
    });

    test('measures are four beats and never start with a rest', () {
      for (final l in rhythmDictationLevels) {
        for (var seed = 0; seed < 100; seed++) {
          final m = randomMeasure(l.boxes, Random(seed));
          expect(measureBeats(m), 4);
          expect(m.first, isNot(RhythmBox.quarterRest));
          expect(m.every(l.boxes.contains), isTrue);
        }
      }
    });

    test('choose: three different options, the played one among them', () {
      for (var seed = 0; seed < 30; seed++) {
        final r = RhythmDictationRound.generate(
          draftRhythmDictationB1,
          Random(seed),
        );
        expect(r.items, hasLength(6));
        for (final i in r.items) {
          expect(i.options, hasLength(3));
          expect(i.answerIndex, greaterThanOrEqualTo(0));
          for (var a = 0; a < 3; a++) {
            for (var b = a + 1; b < 3; b++) {
              expect(sameRhythm(i.options[a], i.options[b]), isFalse);
            }
          }
        }
      }
    });

    test('build: 4 measures, 3 exactly right pass', () {
      final r = RhythmDictationRound.generate(
        draftRhythmDictationB3,
        Random(5),
      );
      expect(r.items, hasLength(4));
      expect(r.items.every((i) => i.options.isEmpty), isTrue);
      final m = RhythmDictationMeasuredExercise(draftRhythmDictationB3);
      final res = RhythmDictationOutcome(
        round: r,
        answers: [
          [RhythmBox.half, RhythmBox.half],
          ...r.items.skip(1).map((i) => i.measure),
        ],
        plays: [2, 2, 2, 2],
      ).toResult(sessionId: 'a', createdAt: _at);
      final firstRight = sameRhythm(r.items[0].measure, [
        RhythmBox.half,
        RhythmBox.half,
      ]);
      expect(res.measurements['correct'], firstRight ? 4 : 3);
      expect(m.isClean(res), isTrue);
      expect(m.cohort.matches(res), isTrue);
    });
  });
}
