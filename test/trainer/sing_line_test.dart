import 'dart:math';

import 'package:flutter_test/flutter_test.dart';
import 'package:resonia/application/listen_choice_controller.dart';
import 'package:resonia/domain/perception/melodic_contour.dart';
import 'package:resonia/domain/perception/step_size.dart';
import 'package:resonia/infrastructure/audio/click_track.dart';
import 'package:resonia/trainer/domain/learning_package.dart';
import 'package:resonia/trainer/home/home_shell.dart';
import 'package:resonia/trainer/home/today_steps.dart';
import 'package:resonia/trainer/koro/melody_echo_levels.dart';

import 'trainer_app_test.dart' show packageStore;

/// The 2026-12-09 programme revision (docs/product/
/// SES_EGITIM_PLANI_REVIZYON_2026-12-09.md): the singing line, the 8-item
/// two-option rounds and the tonic context on Seviye 3–5.
void main() {
  group('singing line', () {
    test('every level has one optional, unscored singing step', () {
      // Levels 12–17 too, so Today's voice step never falls back to the
      // range test once the range is known (also after the programme).
      expect(programmeLevels, hasLength(17));
      for (final l in programmeLevels) {
        final sing = l.singStep;
        expect(sing, isNotNull, reason: 'Seviye ${l.number}');
        expect(sing!.id, '${l.id}.sing');
        expect(sing.optional, isTrue);
        expect(l.required, isNot(contains(sing)));
        expect(l.practice, isNot(contains(sing)));
        // Never a check part, and the kind may never be one.
        expect(practiceOnlyKinds, contains(PackageTaskKind.sing));
        for (final part in l.check.parts) {
          expect(part.task.kind, isNot(PackageTaskKind.sing));
        }
        // Nothing it could record is ever clean.
        expect(sing.task!.measured.cohort.scoringVersion, 'unscored');
      }
    });

    test('every singing exercise resolves within the echo limits', () {
      for (final l in programmeLevels) {
        final sing = l.singStep;
        if (sing == null) continue;
        final id = sing.task!.exerciseId;
        if (id == singLineHoldId) {
          expect(l.number, 1, reason: 'only Seviye 1 holds one note');
          continue;
        }
        final found = echoMelodyById(id);
        expect(found, isNotNull, reason: id);
        final (level, melody) = found!;
        expect(level, inInclusiveRange(0, echoLevels.length - 1));
        expect(melody.steps.length, inInclusiveRange(3, 8), reason: id);
        expect(melody.highest - melody.lowest, lessThanOrEqualTo(12));
      }
    });

    test("Today's voice step is the current level's singing step", () async {
      final store = packageStore({
        'onboardingDone': true,
        'setupDone': true,
        'dailyMinutes': 8,
        'koroRange': '48-67',
        'answers': {
          'goals': ['voice'],
          'goal': 'voice',
          'goalsDay': '2026-10-29',
        },
      });
      await store.load();
      final sing = currentSingStep(store)!;
      expect(sing.level, 1);
      expect(sing.step.id, 'music-intro.l1.sing');
      TodayStep voice({required bool live}) => todaySteps(
        store,
        liveAudio: live,
      ).singleWhere((s) => s.id == 'voice');
      expect(voice(live: true).title, sing.step.title);
      // No live audio: the listening task, never the singing screen.
      expect(voice(live: false).title, 'Kaç ses duyuyorsun?');
    });

    test('without a range the voice step is the range test', () async {
      final store = packageStore({
        'onboardingDone': true,
        'setupDone': true,
        'dailyMinutes': 8,
        'answers': {
          'goals': ['voice'],
          'goal': 'voice',
          'goalsDay': '2026-10-29',
        },
      });
      await store.load();
      final voice = todaySteps(
        store,
        liveAudio: true,
      ).singleWhere((s) => s.id == 'voice');
      expect(voice.title, 'Ses aralığı testi');
    });

    test('the cursor never stops on a singing step', () {
      for (final l in programmeLevels) {
        final order = [...l.required.map((s) => s.id), l.check.id];
        expect(order, isNot(contains('${l.id}.sing')));
      }
    });
  });

  group('two-option rounds: 8 items, 7 right', () {
    test('Seviye 1 direction and the two-shape motif use 8 items', () {
      expect(PitchPairRound.items, 8);
      final two = contourLevel('draft-contour-3');
      final four = contourLevel('draft-contour-4');
      expect(two.shapes, hasLength(2));
      expect(contourRoundItems(two), 8);
      expect(ContourChoiceRound(two, Random(1)).length, 8);
      // Four shapes keep 3 of 4 (P(guess) ≈ 5 %).
      expect(contourRoundItems(four), 4);
    });

    test('Seviye 3 keeps 3 of 4 (user decision 2026-12-04)', () {
      expect(draftStepSizeLevel.items, 4);
    });
  });

  group('tonic context on Seviye 3–5', () {
    test('the four interval levels carry it, with a new content version', () {
      for (final l in [
        draftStepSizeLevel,
        draftIntervalThirdsLevel,
        draftIntervalFifthLevel,
        draftIntervalFourthLevel,
      ]) {
        expect(l.tonicContext, isTrue, reason: l.exerciseId);
        expect(l.contentVersion, 'draft-2', reason: l.exerciseId);
      }
      expect(draftIntervalSixDownLevel.tonicContext, isFalse);
    });

    test('an item plays the arpeggio before the pair', () {
      final plain = renderTonePair(261.63, 293.66).encode();
      final framed = renderTonicThenPair(261.63, 293.66);
      // About seven short notes and a pause more.
      expect(framed.length, greaterThan(plain.length * 2));
      final round = StepSizeChoiceRound(draftStepSizeLevel, Random(3));
      expect(round.wavOf(0).length, greaterThan(plain.length));
    });
  });
}
