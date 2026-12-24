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
import 'package:resonia/trainer/ui/answer_tiles.dart';
import 'package:resonia/trainer/ui/jelly_stage.dart';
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

/// Where the whole question (stage and every answer) fits the screen;
/// elsewhere the middle scrolls, but the bottom button stays on screen.
bool fitsWithoutScroll(Size size, double scale, int answers) =>
    scale == 1.0 &&
    (size.height >= 844 || (answers <= 4 && size.height >= 667));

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
            // A check's own label takes a row more on a small phone.
            final fits =
                fitsWithoutScroll(size, scale, count) &&
                !(inCheck && (count > 4 || (count > 2 && size.height < 844)));
            // Words keep the learner's text size.
            final line = 12 * 1.4 * scale - 0.5;
            expect(r('listen_volume_hint').height, greaterThanOrEqualTo(line));
            // Listening never needs a scroll.
            final listen = r('listen_play');
            expect(listen.top, greaterThanOrEqualTo(0));
            expect(listen.bottom, lessThanOrEqualTo(size.height));
            final page = tester.state<ScrollableState>(
              find
                  .descendant(
                    of: find.byType(StagePage),
                    matching: find.byType(Scrollable),
                  )
                  .first,
            );
            if (fits) expect(page.position.maxScrollExtent, 0);
            await tester.tap(find.byKey(const Key('listen_play')));
            // The answers come into view by themselves while it sounds.
            for (var i = 0; i < 8; i++) {
              await step(100);
            }
            expect(
              tester.getRect(last).bottom,
              lessThanOrEqualTo(r('listen_play').top),
            );
            final options = [
              for (var i = 0; i < count; i++) r('listen_option_$i'),
            ];
            final stage = tester.getRect(find.byType(JellyStage));
            final bar = r('listen_play').top;
            await tester.tap(last);
            await step(900);
            // Nothing moves when the feedback comes.
            expect([
              for (var i = 0; i < count; i++) r('listen_option_$i'),
            ], options);
            expect(tester.getRect(find.byType(JellyStage)), stage);
            expect(r('listen_next').top, bar);
            // What the item was, or that it can be heard again.
            final told = find.byKey(const Key('listen_explained'));
            expect(
              r(
                told.evaluate().isEmpty
                    ? 'listen_again_hint'
                    : 'listen_explained',
              ).height,
              greaterThanOrEqualTo(line),
            );
            // Wrong: the two answers to compare, big enough to tap and
            // inside the held room.
            if (find.byKey(const Key('compare_chosen')).evaluate().isNotEmpty) {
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

      for (final level in [draftRhythmDictationB1, draftRhythmDictationB3]) {
        testWidgets('rhythm dictation ${level.mode.name} $profile', (
          tester,
        ) async {
          await setUp(tester);
          final round = RhythmDictationRound.generate(level, Random(3));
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
          onScreen(tester, 'rhythm_dictation_listen');
          await tapIn(tester, 'rhythm_dictation_listen');
          final stage = find.byType(JellyStage);
          final Rect before;
          if (level.mode == RhythmDictationMode.choose) {
            final option = find.byKey(const Key('rhythm_dictation_option_0'));
            await tester.ensureVisible(option);
            await tester.pump(const Duration(milliseconds: 300));
            before = tester.getRect(stage);
            await tester.tap(option);
          } else {
            for (final b in round.items.first.measure) {
              await tapIn(tester, 'rhythm_box_${b.name}');
            }
            before = tester.getRect(stage);
            onScreen(tester, 'rhythm_dictation_check');
            await tester.tap(find.byKey(const Key('rhythm_dictation_check')));
          }
          for (var i = 0; i < 5; i++) {
            await tester.pump(const Duration(milliseconds: 100));
            expect(tester.takeException(), isNull);
          }
          if (level.mode == RhythmDictationMode.choose) {
            expect(tester.getRect(stage), before);
          } else {
            // The boxes leave, so the page goes back up to the result.
            expect(tester.getSize(stage), before.size);
            final page = tester.getRect(find.byType(StagePage));
            final told = tester.getRect(
              find.byKey(const Key('rhythm_dictation_feedback')),
            );
            expect(told.top, greaterThanOrEqualTo(page.top));
            expect(told.bottom, lessThanOrEqualTo(page.bottom));
          }
          onScreen(tester, 'rhythm_dictation_next');
          await tapIn(tester, 'rhythm_dictation_next');
        });
      }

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
            await tester.ensureVisible(option.first);
            await tester.pump(const Duration(milliseconds: 300));
            List<Rect> places() => [
              tester.getRect(find.byType(JellyStage)),
              tester.getRect(find.byType(AnswerTiles)),
            ];
            final page = find.descendant(
              of: find.byType(StagePage),
              matching: find.byType(Scrollable),
            );
            double offset() =>
                tester.state<ScrollableState>(page.first).position.pixels;
            final before = places(), from = offset();
            await tester.tap(option.first);
            await wait(8);
            // With large text the page goes to the result instead.
            if (scale < 2) {
              expect([
                for (final r in places()) r.translate(0, offset() - from),
              ], before);
            }
            if (scale == 1 && size.height >= 844) expect(offset(), from);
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
