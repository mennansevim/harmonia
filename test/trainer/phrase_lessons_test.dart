import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:resonia/domain/lang.dart';
import 'package:resonia/trainer/domain/phrase_lessons.dart';
import 'package:resonia/trainer/home/home_shell.dart';
import 'package:resonia/trainer/koro/clap_rhythm.dart';
import 'package:resonia/trainer/koro/melody_echo_levels.dart';
import 'package:resonia/trainer/learn/phrase_lesson_screen.dart';

import 'trainer_app_test.dart' show app, memoryStore, settle;

void main() {
  group('lesson content', () {
    test('three lessons, each with one aim and a valid return point', () {
      expect(phraseLessons, hasLength(3));
      expect({for (final l in phraseLessons) l.id}, hasLength(3));
      for (final l in phraseLessons) {
        expect(l.steps.length, inInclusiveRange(3, 5));
        expect(l.returnStep, inInclusiveRange(0, l.steps.length - 1));
        expect(l.outcome, isNotEmpty);
        expect(l.success, isNot(contains('%')));
      }
      expect(phraseLessonsVersion, startsWith('draft-'));
    });

    test('every step points at content that exists', () {
      final melodies = {
        for (final level in echoLevels)
          for (final m in level.melodies) m.id,
      };
      final rhythms = {for (final r in clapLadder) r.id};
      for (final l in phraseLessons) {
        for (final s in l.steps) {
          switch (s.kind) {
            case PhraseStepKind.echo || PhraseStepKind.drill:
              expect(melodies, contains(s.contentId), reason: s.contentId);
            case PhraseStepKind.clap:
              expect(rhythms, contains(s.contentId), reason: s.contentId);
            case PhraseStepKind.breath:
              expect(s.breathSeconds, inInclusiveRange(30, 120));
          }
        }
      }
    });

    test('a drill always follows a sung round of the same melody', () {
      for (final l in phraseLessons) {
        for (final (i, s) in l.steps.indexed) {
          if (s.kind != PhraseStepKind.drill) continue;
          final before = l.steps.take(i);
          expect(
            before.any(
              (b) =>
                  b.kind == PhraseStepKind.echo && b.contentId == s.contentId,
            ),
            isTrue,
            reason: '${l.id} step $i',
          );
        }
        final back = l.steps[l.returnStep];
        expect(back.kind, isNot(PhraseStepKind.breath));
      }
    });

    test('each lesson joins its own kind of work', () {
      final kinds = [
        for (final l in phraseLessons) {for (final s in l.steps) s.kind},
      ];
      expect(kinds[0], contains(PhraseStepKind.drill));
      expect(kinds[1], contains(PhraseStepKind.breath));
      expect(kinds[2], contains(PhraseStepKind.clap));
    });

    test('Turkish and English wording', () {
      final was = Lang.code;
      try {
        Lang.use('en');
        expect(phraseLessons.first.title, 'Rising and falling');
        Lang.use('tr');
        expect(phraseLessons.first.title, 'Çıkış ve iniş');
        for (final l in phraseLessons) {
          for (final s in l.steps) {
            expect(s.title, isNot(contains('|')));
            expect(s.cue, isNot(contains('|')));
          }
        }
      } finally {
        Lang.use(was);
      }
    });

    test('a finished lesson is remembered by day', () {
      final answers = <String, Object?>{};
      expect(phraseLessonDoneDay(answers, 'phrase-breath'), isNull);
      markPhraseLessonDone(answers, 'phrase-breath', '2026-12-05');
      markPhraseLessonDone(answers, 'phrase-groups', '2026-12-06');
      expect(phraseLessonDoneDay(answers, 'phrase-breath'), '2026-12-05');
      expect(phraseLessonDoneDay(answers, 'phrase-groups'), '2026-12-06');
    });
  });

  testWidgets('the breath lesson: a guide step that does not tick today', (
    tester,
  ) async {
    final store = memoryStore({'onboardingDone': true, 'setupDone': true});
    await store.load();
    await tester.pumpWidget(app(store));
    await settle(tester);
    Navigator.of(tester.element(find.byType(HomeShell))).push(
      MaterialPageRoute<void>(builder: (_) => const PhraseLessonsScreen()),
    );
    await settle(tester);
    Future<void> show(String key) => tester.scrollUntilVisible(
      find.byKey(Key(key)),
      120,
      scrollable: find.byType(Scrollable).last,
    );
    await show('phrase_draft_note');
    await tester.scrollUntilVisible(
      find.byKey(const Key('phrase_phrase-breath')),
      -120,
      scrollable: find.byType(Scrollable).last,
    );
    await tester.tap(find.byKey(const Key('phrase_phrase-breath')));
    await settle(tester);
    expect(find.byKey(const Key('phrase_tone')), findsOneWidget);
    await show('phrase_step_state_0');
    expect(find.byKey(const Key('phrase_return')), findsNothing);

    // A skipped guide is not a done step.
    await tester.tap(find.byKey(const Key('phrase_go')));
    await settle(tester);
    await tester.tap(find.byKey(const Key('breath_skip')));
    await settle(tester);
    expect(
      tester
          .widget<Text>(
            find.descendant(
              of: find.byKey(const Key('phrase_step_state_0')),
              matching: find.byType(Text),
            ),
          )
          .data,
      'SIRADAKİ',
    );

    await tester.tap(find.byKey(const Key('phrase_go')));
    await settle(tester);
    // The guide shows "Erken bitir" once it runs.
    await tester.tap(find.byKey(const Key('breath_start')));
    await tester.pump(const Duration(milliseconds: 300));
    await tester.tap(find.byKey(const Key('breath_finish_early')));
    await settle(tester);
    await tester.tap(find.byKey(const Key('breath_continue')));
    await settle(tester);
    // An early stop is not a done step either (dogfood 2026-12-07).
    expect(
      tester
          .widget<Text>(
            find.descendant(
              of: find.byKey(const Key('phrase_step_state_0')),
              matching: find.byType(Text),
            ),
          )
          .data,
      'SIRADAKİ',
    );

    // The whole minute is.
    await tester.tap(find.byKey(const Key('phrase_go')));
    await settle(tester);
    await tester.tap(find.byKey(const Key('breath_start')));
    await settle(tester, 61000);
    await tester.tap(find.byKey(const Key('breath_continue')));
    await settle(tester);
    expect(
      tester
          .widget<Text>(
            find.descendant(
              of: find.byKey(const Key('phrase_step_state_0')),
              matching: find.byType(Text),
            ),
          )
          .data,
      'YAPILDI',
    );
    expect(store.breathedToday, isFalse, reason: 'not the daily breath step');
    expect(find.byKey(const Key('phrase_return')), findsOneWidget);

    // Melody steps need the device; they say so instead of opening.
    await tester.tap(find.byKey(const Key('phrase_go')));
    await settle(tester);
    expect(find.text('Bu çalışma yalnız cihazda açılır.'), findsOneWidget);
    await tester.pumpWidget(const SizedBox());
    await settle(tester);
  });

  testWidgets('a clap step opens its own rhythm', (tester) async {
    final store = memoryStore({'onboardingDone': true, 'setupDone': true});
    await store.load();
    await tester.pumpWidget(app(store));
    await settle(tester);
    Navigator.of(tester.element(find.byType(HomeShell))).push(
      MaterialPageRoute<void>(
        builder: (_) => PhraseLessonScreen(lesson: phraseLessons[2]),
      ),
    );
    await settle(tester);
    await tester.scrollUntilVisible(
      find.byKey(const Key('phrase_step_state_1')),
      120,
      scrollable: find.byType(Scrollable).last,
    );
    await tester.tap(find.byKey(const Key('phrase_step_1')));
    await settle(tester);
    final screen = tester.widget<ClapRhythmScreen>(
      find.byType(ClapRhythmScreen),
    );
    expect(screen.lessonRhythmId, 'draft-aksak-7-8');
    expect(find.textContaining('7/8'), findsWidgets);
    expect(store.clapLevel, 0);
    await tester.pumpWidget(const SizedBox());
    await settle(tester);
  });

  testWidgets('large text: every step and action stays reachable', (
    tester,
  ) async {
    final store = memoryStore({'onboardingDone': true, 'setupDone': true});
    await store.load();
    tester.platformDispatcher.textScaleFactorTestValue = 2;
    addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
    await tester.pumpWidget(app(store));
    await settle(tester);
    Navigator.of(tester.element(find.byType(HomeShell))).push(
      MaterialPageRoute<void>(
        builder: (_) => PhraseLessonScreen(lesson: phraseLessons[0]),
      ),
    );
    await settle(tester);
    await tester.scrollUntilVisible(
      find.byKey(const Key('phrase_step_3')),
      200,
      scrollable: find.byType(Scrollable).last,
    );
    expect(find.byKey(const Key('phrase_go')).hitTestable(), findsOneWidget);
    expect(tester.takeException(), isNull);
    await tester.pumpWidget(const SizedBox());
    await settle(tester);
  });
}
