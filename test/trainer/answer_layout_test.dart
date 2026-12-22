import 'dart:math';
import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:resonia/application/result_history.dart';
import 'package:resonia/domain/learning/measured_exercise.dart';
import 'package:resonia/domain/perception/melodic_dictation.dart';
import 'package:resonia/domain/perception/rhythm_dictation.dart';
import 'package:resonia/trainer/domain/learning_package.dart';
import 'package:resonia/trainer/koro/dictation.dart';
import 'package:resonia/trainer/learn/dictation_pages.dart';
import 'package:resonia/trainer/learn/package_flow.dart';
import 'package:resonia/trainer/ui/shrink_or_scroll.dart';
import 'package:resonia/trainer/domain/trainers.dart';
import 'package:resonia/trainer/quiz/quiz.dart';
import 'package:resonia/trainer/quiz/quiz_view.dart';

import '../support/fake_clip_player.dart';
import '../support/tour_fonts.dart';
import 'trainer_app_test.dart' show app, memoryStore;

// Answer → feedback → next on small phones and large text: nothing may
// overflow, the tiles and disc may not move when the answer comes, and the
// next button must be on screen without scrolling (user report 2026-12-06:
// "Sonraki" half off screen after answering on an iPhone).
const sizes = [Size(320, 640), Size(375, 667), Size(390, 844)];
const scales = [1.0, 1.3, 2.0];

/// Listen-choice variants that load the screen hardest.
const tasks = {
  'thirds (4 answers, examples)': PackageTask(
    PackageTaskKind.stepSize,
    'draft-interval-thirds',
  ),
  'half/whole (2 answers, examples)': PackageTask(
    PackageTaskKind.stepSize,
    'draft-step-size-12',
  ),
  'contour shapes': PackageTask(PackageTaskKind.contour, 'draft-contour-4'),
  'altered degrees': PackageTask(
    PackageTaskKind.scaleDegree,
    'draft-degree-altered',
  ),
  'nine scales': PackageTask(PackageTaskKind.scaleChoice, 'draft-scale-nine'),
  'mixed timed (S17)': PackageTask(PackageTaskKind.mixed, 'draft-mixed-timed'),
};

/// How many answer tiles are on screen now.
int answersShown() {
  var n = 0;
  while (find.byKey(Key('listen_option_$n')).evaluate().isNotEmpty) {
    n++;
  }
  return n;
}

/// Where the whole question (prompt, disc, every answer) fits the screen;
/// elsewhere the middle scrolls, but "Sonraki" stays on screen anyway.
/// Measured 2026-12-07 at text 1.0: up to four answers fit a 390×844
/// phone, two answers a 375×667 one too. Elsewhere (smaller phones, larger
/// text, the 6–12 answers of S15–S17) the middle scrolls.
bool fitsWithoutScroll(Size size, double scale, int answers) =>
    scale == 1.0 &&
    ((answers <= 4 && size.height >= 844) ||
        (answers <= 2 && size.height >= 667));

void main() {
  setUpAll(loadTourFonts);

  for (final MapEntry(key: name, value: task) in tasks.entries) {
    // Two fixed draws: answers and items differ per round, and a layout
    // fault can hide in one of them.
    for (final (inCheck, seed) in [(false, 1), (true, 2), (false, 7)]) {
      for (final size in sizes) {
        for (final scale in scales) {
          testWidgets('listen choice $name${inCheck ? ' check' : ''} '
              'seed $seed '
              '${size.width.toInt()}x${size.height.toInt()} text $scale', (
            tester,
          ) async {
            tester.view.physicalSize = size;
            tester.view.devicePixelRatio = 1;
            tester.platformDispatcher.textScaleFactorTestValue = scale;
            addTearDown(tester.view.reset);
            addTearDown(
              tester.platformDispatcher.clearTextScaleFactorTestValue,
            );
            final player = FakeClipPlayer()..end.complete();
            packagePlayerOverride = () => player;
            packageRandomOverride = () => Random(seed);
            addTearDown(() {
              packagePlayerOverride = null;
              packageRandomOverride = null;
            });
            await tester.pumpWidget(
              MaterialApp(
                home: packageExercise(
                  task,
                  title: "Yeni: Büyük ve küçük 3'lü",
                  history: InMemoryResultHistory(),
                  stepLabel: inCheck ? 'KONTROL 1/2 · ARALIK' : null,
                  inCheck: inCheck,
                ),
              ),
            );
            Future<void> step(int ms) async {
              await tester.pump(Duration(milliseconds: ms));
              expect(tester.takeException(), isNull);
            }

            await step(500);
            Rect r(String k) => tester.getRect(find.byKey(Key(k)));
            final count = answersShown();
            final last = find.byKey(Key('listen_option_${count - 1}'));
            final fits = fitsWithoutScroll(size, scale, count);
            if (!fits) {
              await tester.ensureVisible(find.byKey(const Key('listen_play')));
              await step(300);
            }
            // Words keep the learner's text size: only the disc shrinks.
            final line = 12 * 1.4 * scale - 0.5;
            expect(r('listen_volume_hint').height, greaterThanOrEqualTo(line));
            // The disc itself (its caption sits under it).
            await tester.tap(find.byKey(const Key('listen_disc_echo')));
            await step(500);
            final viewport = tester.getRect(find.byType(ShrinkOrScroll));
            if (fits) {
              // The answers are on screen without scrolling, above the
              // "Sonraki" bar.
              expect(
                tester.getRect(last).bottom,
                lessThanOrEqualTo(viewport.bottom),
              );
            } else {
              // Scroll fallback: bring the last answer into view.
              Scrollable.ensureVisible(
                tester.element(last),
                alignmentPolicy: ScrollPositionAlignmentPolicy.keepVisibleAtEnd,
              );
              await step(300);
            }
            final optBefore = tester.getRect(last);
            final discBefore = r('listen_play');
            await tester.tap(last);
            await step(900);
            // Nothing moves when the feedback comes.
            expect(tester.getRect(last), optBefore);
            expect(r('listen_play'), discBefore);
            // Right: the listen-again hint. Wrong: the two answers to
            // compare, big enough to tap and inside the held room.
            if (find.byKey(const Key('compare_chosen')).evaluate().isEmpty) {
              expect(r('listen_again_hint').height, greaterThanOrEqualTo(line));
            } else {
              for (final side in ['compare_chosen', 'compare_correct']) {
                expect(r(side).height, greaterThanOrEqualTo(48));
                expect(
                  r(side).bottom,
                  lessThanOrEqualTo(r('listen_option_0').top),
                );
              }
            }
            // The next button is fully on screen.
            final next = r('listen_next');
            expect(next.top, greaterThanOrEqualTo(0));
            expect(next.bottom, lessThanOrEqualTo(size.height));
            await tester.tap(find.byKey(const Key('listen_next')));
            await step(500);
            // The next item (its own prompt and answers in S17) lays out
            // cleanly too.
            await step(500);
          });
        }
      }
    }
  }

  for (final size in sizes) {
    for (final scale in scales) {
      final profile =
          '${size.width.toInt()}x${size.height.toInt()} text $scale';

      Future<void> setUp(WidgetTester tester) async {
        tester.view.physicalSize = size;
        tester.view.devicePixelRatio = 1;
        tester.platformDispatcher.textScaleFactorTestValue = scale;
        addTearDown(tester.view.reset);
        addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
      }

      Future<void> tapIn(WidgetTester tester, String key) async {
        final f = find.byKey(Key(key));
        await tester.ensureVisible(f);
        await tester.pump(const Duration(milliseconds: 300));
        await tester.tap(f);
        await tester.pump(const Duration(milliseconds: 400));
        expect(tester.takeException(), isNull);
      }

      void onScreen(WidgetTester tester, String key) {
        final r = tester.getRect(find.byKey(Key(key)));
        expect(r.top, greaterThanOrEqualTo(0), reason: key);
        expect(r.bottom, lessThanOrEqualTo(size.height), reason: key);
      }

      testWidgets('melodic dictation $profile', (tester) async {
        await setUp(tester);
        final level = melodicDictationLevels.first;
        final round = MelodicDictationRound.generate(level, Random(5));
        await tester.pumpWidget(
          MaterialApp(
            home: MelodicDictationPage(
              level: level,
              title: 'Ezgi diktesi',
              player: FakeClipPlayer()..end.complete(),
              history: InMemoryResultHistory(),
              isClean: MelodicDictationMeasuredExercise(level).isClean,
              random: Random(5),
            ),
          ),
        );
        await tester.pump(const Duration(milliseconds: 300));
        expect(tester.takeException(), isNull);
        // Listening is always on screen, before any scrolling.
        onScreen(tester, 'dictation_listen');
        await tapIn(tester, 'dictation_listen');
        final piano = find.byKey(const Key('dictation_piano'));
        await tester.ensureVisible(piano);
        await tester.pump(const Duration(milliseconds: 300));
        for (final pc in round.melodies.first.skip(1)) {
          final rect = tester.getRect(piano);
          final w = rect.width / 7;
          final i = const [0, 2, 4, 5, 7, 9, 11].indexOf(pc);
          await tester.tapAt(
            Offset(rect.left + (i + 0.5) * w, rect.bottom - 20),
          );
          await tester.pump(const Duration(milliseconds: 300));
        }
        final before = tester.getRect(piano);
        onScreen(tester, 'dictation_check');
        await tester.tap(find.byKey(const Key('dictation_check')));
        await tester.pump(const Duration(milliseconds: 400));
        expect(tester.takeException(), isNull);
        expect(find.byKey(const Key('dictation_feedback')), findsOneWidget);
        // The feedback line's room was held: the keys stay put.
        expect(tester.getRect(piano), before);
        onScreen(tester, 'dictation_next');
        await tapIn(tester, 'dictation_next');
      });

      testWidgets('rhythm dictation $profile', (tester) async {
        await setUp(tester);
        const level = draftRhythmDictationB1;
        await tester.pumpWidget(
          MaterialApp(
            home: RhythmDictationPage(
              level: level,
              title: 'Ritim diktesi',
              player: FakeClipPlayer()..end.complete(),
              history: InMemoryResultHistory(),
              isClean: RhythmDictationMeasuredExercise(level).isClean,
              random: Random(3),
            ),
          ),
        );
        await tester.pump(const Duration(milliseconds: 300));
        expect(tester.takeException(), isNull);
        await tapIn(tester, 'rhythm_dictation_listen');
        await tapIn(tester, 'rhythm_dictation_option_0');
        onScreen(tester, 'rhythm_dictation_next');
        await tapIn(tester, 'rhythm_dictation_next');
      });

      Future<void> pushOnApp(WidgetTester tester, Widget screen) async {
        final store = memoryStore({'onboardingDone': true, 'setupDone': true});
        await store.load();
        await tester.pumpWidget(app(store));
        await tester.pump(const Duration(milliseconds: 600));
        tester
            .state<NavigatorState>(find.byType(Navigator).first)
            .push(MaterialPageRoute<void>(builder: (_) => screen));
        for (var i = 0; i < 6; i++) {
          await tester.pump(const Duration(milliseconds: 150));
          expect(tester.takeException(), isNull);
        }
      }

      testWidgets('koro melodic dictation $profile', (tester) async {
        await setUp(tester);
        final melody = dictationMelody(
          math.Random(5),
          melodicDictationLengths[0],
        );
        await pushOnApp(tester, MelodicDictationScreen(random: math.Random(5)));
        final piano = find.byKey(const Key('dictation_piano'));
        await tester.ensureVisible(piano);
        await tester.pump(const Duration(milliseconds: 300));
        const whites = [0, 2, 4, 5, 7, 9, 11];
        for (final pc in melody) {
          final box = tester.getRect(piano);
          await tester.tapAt(
            Offset(
              box.left + box.width / 7 * (whites.indexOf(pc) + 0.5),
              box.bottom - 12,
            ),
          );
          await tester.pump(const Duration(milliseconds: 100));
        }
        final before = tester.getRect(piano);
        onScreen(tester, 'dictation_check');
        await tester.tap(find.byKey(const Key('dictation_check')));
        await tester.pump(const Duration(milliseconds: 400));
        expect(tester.takeException(), isNull);
        expect(tester.getRect(piano), before);
        onScreen(tester, 'dictation_next');
        await tester.pumpWidget(const SizedBox());
      });

      testWidgets('koro rhythm dictation $profile', (tester) async {
        await setUp(tester);
        final q = rhythmDictationQuestion(math.Random(9), 0);
        await pushOnApp(tester, RhythmDictationScreen(random: math.Random(9)));
        final pick = find.byKey(Key('rhythm_option_${q.options.length - 1}'));
        await tester.ensureVisible(pick);
        await tester.pump(const Duration(milliseconds: 300));
        final before = tester.getRect(pick);
        await tester.tap(pick);
        await tester.pump(const Duration(milliseconds: 400));
        expect(tester.takeException(), isNull);
        expect(tester.getRect(pick), before);
        onScreen(tester, 'rhythm_dictation_next');
        await tester.pumpWidget(const SizedBox());
      });

      for (final (kind, hints, timed) in [
        ('identify', true, false),
        ('identify', false, false),
        ('identify timed', true, true),
        ('yes/no', true, false),
        ('find', true, false),
      ]) {
        testWidgets('quiz $kind${hints ? ' lesson' : ''} $profile', (
          tester,
        ) async {
          await setUp(tester);
          final store = memoryStore({
            'onboardingDone': true,
            'setupDone': true,
          });
          await store.load();
          await tester.pumpWidget(app(store));
          await tester.pump(const Duration(milliseconds: 600));
          final gen = QuizGenerator(
            const QuizConfig(
              trainer: TrainerKind.interval,
              pool: ['m3', 'M3', 'P4', 'P5'],
            ),
            random: math.Random(3),
          );
          final questions = switch (kind) {
            'yes/no' => [gen.yesNo(), gen.yesNo()],
            'find' => [gen.find(choices: 3), gen.find(choices: 3)],
            _ => [gen.identify(), gen.identify()],
          };
          tester
              .state<NavigatorState>(find.byType(Navigator).first)
              .push(
                MaterialPageRoute<void>(
                  builder: (_) => QuizView(
                    title: "Yeni: Büyük ve küçük 3'lü",
                    questions: questions,
                    forceHints: hints,
                    timeLimitSeconds: timed ? 10 : null,
                    onFinished: (_) {},
                  ),
                ),
              );
          Future<void> wait(int frames) async {
            for (var i = 0; i < frames; i++) {
              await tester.pump(const Duration(milliseconds: 150));
              expect(tester.takeException(), isNull);
            }
          }

          await wait(8);
          final q = questions.first;
          if (kind == 'find') {
            // Listen to the reference, pick a wrong sound, check it.
            await tester.tap(find.bySemanticsLabel('Dinle'));
            await wait(6);
            final wrong = (q.correctIndex + 1) % q.sounds.length;
            final card = find.bySemanticsLabel(
              'Ses ${String.fromCharCode(65 + wrong)}',
            );
            await tester.ensureVisible(card);
            await wait(2);
            await tester.tap(card);
            await wait(2);
            final submit = find.byKey(const Key('quiz_find_submit'));
            final r = tester.getRect(submit);
            expect(r.bottom, lessThanOrEqualTo(size.height));
            await tester.tap(submit);
            await wait(8);
          } else {
            final Finder option;
            if (kind == 'yes/no') {
              option = find.text(q.isMatch ? 'Hayır, değil' : 'Evet, bu');
            } else {
              final wrong = q.options.firstWhere((o) => o != q.answer);
              option = find.text(itemLabel(TrainerKind.interval, wrong));
            }
            if (option.evaluate().isEmpty) {
              // The lesson path opens the options after the first listen.
              await tester.tap(find.byType(ListenDisc).first);
              await wait(10);
            }
            await tester.ensureVisible(option.first);
            await tester.pump(const Duration(milliseconds: 300));
            final disc = tester.getRect(find.byType(ListenDisc).first);
            await tester.tap(option.first);
            await wait(6);
            expect(tester.getRect(find.byType(ListenDisc).first), disc);
          }
          final next = tester.getRect(find.text('Sonraki soru'));
          expect(next.top, greaterThanOrEqualTo(0));
          expect(next.bottom, lessThanOrEqualTo(size.height));
          await tester.tap(find.text('Sonraki soru'));
          await wait(6);
        });
      }
    }
  }
}
