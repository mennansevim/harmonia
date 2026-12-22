// WIDE-01/02: goal → minutes → first session, legacy save compatibility,
// permission-free first run and the post-first-session reminder.
import 'dart:ui' show CheckedState, Tristate;

import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:resonia/trainer/domain/music.dart';
import 'package:resonia/trainer/domain/trainers.dart';
import 'package:resonia/trainer/home/daily_route.dart';
import 'package:resonia/trainer/onboarding/onboarding_flow.dart';
import 'package:resonia/trainer/prepare/warm_up_screen.dart';
import 'package:resonia/trainer/state/trainer_store.dart';
import 'package:resonia/trainer/ui/kit.dart';

import 'trainer_app_test.dart'
    show app, memoryStore, packageStore, passWelcomeWords, settle, tapKey;

/// Texts of the steps that moved out of onboarding.
const _movedOut = [
  'Mikrofonunu deneyelim',
  'Ses aralığını ölçelim',
  'Günlük hatırlatma ister misin?',
  'Vocalart\'ı nasıl kullanacaksın?',
  'Önce neye odaklanalım?',
];

void _expectNoMovedStep() {
  for (final t in _movedOut) {
    expect(find.text(t), findsNothing, reason: t);
  }
}

Future<TrainerStore> _onboard(
  WidgetTester tester,
  String goal, {
  bool toggleChoir = false,
  int minutes = 10,
  String level = 'beginner',
  bool package = false,
}) async {
  final store = package ? packageStore() : memoryStore();
  await store.load();
  await tester.pumpWidget(app(store));
  await settle(tester);
  await tapKey(tester, 'get_started');
  await tapKey(tester, 'ob_continue'); // The first listen can wait.
  await tapKey(tester, 'ob_continue'); // Name is optional.
  await tapKey(tester, 'goal_$goal');
  if (toggleChoir) await tapKey(tester, 'ob_choir');
  await tapKey(tester, 'ob_continue');
  await tapKey(tester, 'level_$level');
  await tapKey(tester, 'ob_continue');
  await tapKey(tester, 'minutes_$minutes');
  await tapKey(tester, 'ob_continue');
  return store;
}

void main() {
  group('GOAL-MULTI-01 several goals share the days by weight', () {
    const ear = PracticeGoal.ear;
    const voice = PracticeGoal.voice;
    const exam = PracticeGoal.exam;

    test('the cycle gives n, n-1 … 1 days and starts on the main goal', () {
      expect(goalCycle([ear]), [ear]);
      expect(goalCycle([ear, voice]), [ear, voice, ear]);
      expect(goalCycle([ear, voice, exam]), [
        ear,
        voice,
        ear,
        exam,
        voice,
        ear,
      ]);
      final six = goalCycle(PracticeGoal.values);
      expect(six, hasLength(21));
      for (final (i, g) in PracticeGoal.values.indexed) {
        expect(six.where((x) => x == g), hasLength(6 - i), reason: g.id);
      }
      expect(goalOfDay(const [], 3), isNull);
      expect(goalOfDay([ear, voice], -5), ear);
      expect(goalOfDay([ear, voice], 4), voice);
    });

    test('a legacy single goal is read as a one-goal list; unknown ids and '
        'repeats are dropped', () {
      expect(goalsFrom({'goal': 'exam'}), [exam]);
      expect(goalsFrom({}), isEmpty);
      expect(
        goalsFrom({
          'goal': 'ear',
          'goals': ['voice', 'nope', 7, 'voice', 'ear'],
        }),
        [voice, ear],
      );
      // An unreadable list falls back to the single goal.
      expect(goalsFrom({'goal': 'ear', 'goals': 'voice'}), [ear]);
    });

    test('each day is planned by the goal whose day it is; every chosen '
        'goal stays on the route', () {
      final answers = <String, Object?>{};
      writeGoals(answers, [ear, voice], day: '2026-10-29');
      expect(answers['goal'], 'ear');
      DailyRoute on(int day) =>
          routeFor(answers, 10, today: DateTime(2026, 10, 29 + day));
      // Day 0 and 2: the ear route (no voice step). Day 1: the voice route.
      expect(on(0).goal, ear);
      expect(on(0).voiceStep, isFalse);
      expect(on(1).goal, voice);
      expect(on(1).voiceStep, isTrue);
      expect(on(2).goal, ear);
      expect(on(3).goal, ear); // The cycle starts again.
      expect(on(1).goals, [ear, voice]);
      // Without a date, or with an unreadable start day, the main goal plans.
      expect(routeFor(answers, 10).goal, ear);
      answers['goalsDay'] = 'yesterday';
      expect(on(1).goal, ear);
      // A single goal plans every day, exactly as before.
      writeGoals(answers, [voice], day: '2026-10-29');
      expect(on(1).goal, voice);
      expect(on(5).goal, voice);
      writeGoals(answers, const [], day: '2026-10-29');
      expect(answers, isEmpty);
    });
  });

  setUp(() {
    final binding = TestWidgetsFlutterBinding.ensureInitialized();
    binding.platformDispatcher.views.first.physicalSize = const Size(
      1170,
      2532,
    );
    binding.platformDispatcher.views.first.devicePixelRatio = 3;
  });

  group('DailyRoute.plan', () {
    test('no goal keeps the legacy minutes-only route exactly', () {
      for (final m in dailyMinuteChoices) {
        final legacy = DailyRoute.forMinutes(m);
        final planned = DailyRoute.plan(minutes: m);
        expect(planned.breathSeconds, legacy.breathSeconds, reason: '$m');
        expect(planned.voiceStep, legacy.voiceStep, reason: '$m');
        expect(planned.lesson, isTrue);
        expect(planned.goal, isNull);
      }
    });

    test('every goal routes to ready content only', () {
      for (final g in PracticeGoal.values) {
        for (final m in dailyMinuteChoices) {
          final r = DailyRoute.plan(goal: g, minutes: m);
          expect(r.goal, g);
          expect(r.stepCount, greaterThan(0), reason: '$g $m');
          // A lesson appears only when the goal has a ready one.
          expect(r.lesson, g.lesson != null, reason: '$g $m');
        }
      }
    });

    test('voice goals are never a silent interval-only route', () {
      for (final g in [PracticeGoal.voice, PracticeGoal.choir]) {
        for (final m in dailyMinuteChoices) {
          final r = DailyRoute.plan(goal: g, minutes: m);
          expect(r.breath, isTrue, reason: '$g $m');
          expect(r.voiceStep, m > 3, reason: '$g $m');
          // The draft warm-up only on "Sesimi hazırlamak".
          expect(
            r.warmUpStep,
            g == PracticeGoal.voice && m > 3,
            reason: '$g $m',
          );
        }
      }
      expect(PracticeGoal.voice.lesson, TrainerKind.pitch);
    });

    test('speech/stage has no lesson and says its content is pending', () {
      final r = DailyRoute.plan(goal: PracticeGoal.stage, minutes: 3);
      expect(r.lesson, isFalse);
      expect(r.voiceStep, isFalse);
      expect(r.breath, isTrue);
      expect(r.stepCount, 1);
      expect(PracticeGoal.stage.lesson, isNull);
      expect(PracticeGoal.stage.pendingContent, isNotNull);
    });

    test('listening goals open no microphone step', () {
      for (final g in [
        PracticeGoal.beginner,
        PracticeGoal.ear,
        PracticeGoal.exam,
      ]) {
        for (final m in dailyMinuteChoices) {
          expect(DailyRoute.plan(goal: g, minutes: m).voiceStep, isFalse);
        }
      }
    });

    test('an unknown stored goal falls back to the legacy route', () {
      final r = routeFor({'goal': 'astronaut'}, 10);
      expect(r.goal, isNull);
      expect(r.lesson, isTrue);
    });
  });

  group('resumeStep maps saves from older builds', () {
    test('old steps land on the nearest new step', () {
      expect(resumeStep('role'), Ob.goal);
      expect(resumeStep('mic'), Ob.goal);
      expect(resumeStep('part'), Ob.goal);
      expect(resumeStep('focus'), Ob.goal);
      expect(resumeStep('notation'), Ob.minutes);
      expect(resumeStep('minutes'), Ob.minutes);
      expect(resumeStep('reminder'), Ob.ready);
      expect(resumeStep('ready'), Ob.ready);
      expect(resumeStep('goal'), Ob.goal);
      expect(resumeStep('garbage'), Ob.welcome);
    });
  });

  testWidgets('a beginner goal opens the level step with beginner chosen', (
    tester,
  ) async {
    final store = memoryStore();
    await store.load();
    await tester.pumpWidget(app(store));
    await settle(tester);
    await passWelcomeWords(tester);
    await tapKey(tester, 'get_started');
    await tapKey(tester, 'ob_continue'); // The first listen can wait.
    await tapKey(tester, 'ob_continue'); // Name is optional.
    await tapKey(tester, 'ob_continue');
    await tapKey(tester, 'goal_beginner');
    await tapKey(tester, 'ob_continue');
    expect(find.text('Müzikte neredesin?'), findsOneWidget);
    expect(store.answers['level'], 'beginner');
    // Already chosen: continue works without asking again, and it can
    // still be changed.
    await tapKey(tester, 'level_some');
    expect(store.answers['level'], 'some');
  });

  testWidgets('first run is goal → minutes → ready, no permission step', (
    tester,
  ) async {
    final store = memoryStore();
    await store.load();
    await tester.pumpWidget(app(store));
    await settle(tester);
    await passWelcomeWords(tester);
    expect(find.text('Kulağını ve sesini her gün geliştir'), findsOneWidget);
    await tapKey(tester, 'get_started');
    await tapKey(tester, 'ob_continue'); // The first listen can wait.
    await tapKey(tester, 'ob_continue'); // Name is optional.
    await tapKey(tester, 'ob_continue'); // Name is optional.
    expect(find.text('Ne için çalışıyorsun?'), findsOneWidget);
    expect(find.text('3/5'), findsOneWidget);
    // Continue stays disabled until a goal is picked.
    await tapKey(tester, 'ob_continue');
    expect(find.text('Ne için çalışıyorsun?'), findsOneWidget);
    _expectNoMovedStep();

    await tapKey(tester, 'goal_choir');
    // Rehearsal prep implies a choir; shown as a ticked, clearable box.
    expect(store.inChoir, isTrue);
    expect(
      tester.getSemantics(find.byKey(const Key('ob_choir'))),
      // ignore: deprecated_member_use
      containsSemantics(hasSelectedState: true, isSelected: true),
    );
    await tapKey(tester, 'ob_continue');
    expect(find.text('Müzikte neredesin?'), findsOneWidget);
    expect(find.text('4/5'), findsOneWidget);
    // Continue stays disabled until a level is picked.
    await tapKey(tester, 'ob_continue');
    expect(find.text('Müzikte neredesin?'), findsOneWidget);
    await tapKey(tester, 'level_beginner');
    await tapKey(tester, 'ob_continue');
    expect(find.text('Günde kaç dakika ayırabilirsin?'), findsOneWidget);
    expect(find.text('5/5'), findsOneWidget);
    _expectNoMovedStep();
    await tapKey(tester, 'minutes_10');
    await tapKey(tester, 'ob_continue');

    expect(find.text('Planın kuruldu'), findsOneWidget);
    expect(find.text('Koro provasına hazırlanmak'), findsOneWidget);
    expect(find.text('Aralık Eğitimi'), findsOneWidget);
    expect(
      find.text('Rotanın sonunda isteğe bağlı bir ses adımı'),
      findsOneWidget,
    );
    expect(find.text('Ödevlerin Koro sekmesinde'), findsOneWidget);
    expect(store.answers['obStep'], 'ready');
    _expectNoMovedStep();

    await tester.ensureVisible(find.text('Ana sayfaya git'));
    await tester.tap(find.text('Ana sayfaya git'));
    await settle(tester);
    expect(store.onboardingDone, isTrue);
    expect(store.setupDone, isTrue);
    expect(store.dailyMinutes, 10);
    expect(store.notation, NoteNotation.solfege);
    expect(store.answers['goal'], 'choir');
    expect(store.lastTrainer, TrainerKind.interval.id);
    expect(store.answers['focus'], [TrainerKind.interval.id]);
    // Reminder pending, but not offered before any practice.
    expect(store.answers['reminderAsked'], isFalse);
    expect(store.notifications, isFalse);
    expect(find.byKey(const Key('reminder_nudge')), findsNothing);
    // Nothing measured during onboarding.
    expect(store.koroRange, isNull);
    expect(store.part, isNull);
    // The voice/choir switch moved to Settings: Today opens without it.
    expect(find.byKey(const Key('mode_choir')), findsNothing);
    expect(find.byKey(const Key('route_breath')), findsOneWidget);
    expect(find.byKey(const Key('route_lesson')), findsOneWidget);
    expect(find.byKey(const Key('route_voice')), findsOneWidget);
  });

  testWidgets('the minutes detail follows the pick from the real rules', (
    tester,
  ) async {
    // ONBOARD-ARC-02: left of the wheel, what the length sets.
    final store = memoryStore();
    await store.load();
    await tester.pumpWidget(app(store));
    await settle(tester);
    await tapKey(tester, 'get_started');
    await tapKey(tester, 'ob_continue'); // The first listen can wait.
    await tapKey(tester, 'ob_continue'); // Name is optional.
    await tapKey(tester, 'goal_ear');
    await tapKey(tester, 'ob_continue');
    await tapKey(tester, 'level_beginner');
    await tapKey(tester, 'ob_continue');
    expect(find.text('Düzenli pratik'), findsOneWidget);
    expect(find.text('50 XP'), findsOneWidget);
    expect(find.text('70 dk'), findsOneWidget);
    expect(find.text('Ek pratik'), findsNothing);

    await tapKey(tester, 'minutes_15');
    await settle(tester);
    expect(store.dailyMinutes, 15);
    expect(find.text('Derin çalışma'), findsOneWidget);
    expect(find.text('80 XP'), findsOneWidget);
    expect(find.text('105 dk'), findsOneWidget);
    expect(find.text('Ek pratik'), findsOneWidget, reason: 'deep session');
  });

  testWidgets('back from minutes keeps the picked goal', (tester) async {
    final store = memoryStore();
    await store.load();
    await tester.pumpWidget(app(store));
    await settle(tester);
    await tapKey(tester, 'get_started');
    await tapKey(tester, 'ob_continue'); // The first listen can wait.
    await tapKey(tester, 'ob_continue'); // Name is optional.
    await tapKey(tester, 'ob_continue'); // Name is optional.
    await tapKey(tester, 'goal_ear');
    await tapKey(tester, 'ob_continue');
    await tester.tap(find.byTooltip('Geri').first);
    await settle(tester);
    expect(find.text('Ne için çalışıyorsun?'), findsOneWidget);
    expect(store.answers['goal'], 'ear');
    // Goals are a multi-choice list: selected or not, not one of a group,
    // and never a switch (dogfood 2026-12-07).
    expect(
      tester.getSemantics(find.byKey(const Key('goal_ear'))),
      // ignore: deprecated_member_use
      containsSemantics(
        hasSelectedState: true,
        isSelected: true,
        isInMutuallyExclusiveGroup: false,
        hasCheckedState: false,
        hint: 'Ana hedef',
      ),
    );
    expect(
      tester.getSemantics(find.byKey(const Key('goal_voice'))),
      // ignore: deprecated_member_use
      containsSemantics(hasSelectedState: true, isSelected: false),
    );
  });

  testWidgets('several goals: the first picked is the main one; taking it '
      'out promotes the next', (tester) async {
    final store = memoryStore();
    await store.load();
    await tester.pumpWidget(app(store));
    await settle(tester);
    await tapKey(tester, 'get_started');
    await tapKey(tester, 'ob_continue'); // The first listen can wait.
    await tapKey(tester, 'ob_continue'); // Name is optional.
    await tapKey(tester, 'ob_continue');
    await tapKey(tester, 'goal_ear');
    await tapKey(tester, 'goal_voice');
    await tapKey(tester, 'goal_exam');
    expect(store.answers['goals'], ['ear', 'voice', 'exam']);
    expect(store.answers['goal'], 'ear');
    expect(store.answers['goalsDay'], dayKey(store.now));
    expect(find.text('Ana'), findsOneWidget);
    expect(
      tester.getSemantics(find.byKey(const Key('goal_exam'))),
      // ignore: deprecated_member_use
      containsSemantics(isSelected: true, hint: '3. hedef'),
    );

    // Tapping a chosen goal takes it out; the next becomes the main one.
    await tapKey(tester, 'goal_ear');
    expect(store.answers['goals'], ['voice', 'exam']);
    expect(store.answers['goal'], 'voice');

    // With none chosen the step cannot go on.
    await tapKey(tester, 'goal_voice');
    await tapKey(tester, 'goal_exam');
    expect(store.answers.containsKey('goal'), isFalse);
    await tapKey(tester, 'ob_continue');
    // Still on the goal step (its title may be scrolled out of the list).
    expect(find.byKey(const Key('goal_exam')), findsOneWidget);
    expect(find.byKey(const Key('level_beginner')), findsNothing);
  });

  testWidgets('an ear goal without a choir opens in voice training', (
    tester,
  ) async {
    final store = await _onboard(tester, 'ear', minutes: 5);
    expect(find.text('Aralık Eğitimi'), findsOneWidget);
    expect(
      find.text('Rotanın sonunda isteğe bağlı bir ses adımı'),
      findsNothing,
    );
    await tester.ensureVisible(find.text('Ana sayfaya git'));
    await tester.tap(find.text('Ana sayfaya git'));
    await settle(tester);
    expect(store.inChoir, isFalse);
    // STRAT-03: the mode switch is there for everyone, but the app opens in
    // voice training and the bottom bar has no choir tab.
    expect(store.appMode, 'voice');
    expect(find.byKey(const Key('tab_koro')), findsNothing);
    expect(find.byKey(const Key('choir_tab_home')), findsNothing);
    expect(find.byKey(const Key('route_voice')), findsNothing);
  });

  testWidgets('the choir box clears again after picking rehearsal prep', (
    tester,
  ) async {
    final store = await _onboard(tester, 'choir', toggleChoir: true);
    expect(store.answers['goal'], 'choir');
    expect(store.inChoir, isFalse);
    expect(store.roles, isEmpty);
    expect(find.text('Ödevlerin Koro sekmesinde'), findsNothing);
  });

  testWidgets('a beginner starts Müziğe Başlangıç, no microphone step', (
    tester,
  ) async {
    final store = await _onboard(tester, 'beginner', minutes: 3, package: true);
    // PKG-01: the plan names the package and the first step is the main
    // action; the range test stays a link.
    expect(find.text('Nota Eğitimi'), findsNothing);
    expect(find.text('Seviye 1 · Yön ve vuruş'), findsOneWidget);
    expect(
      tester.widget(find.byKey(const Key('today_session_begin'))),
      isA<BigButton>(),
    );
    await tester.ensureVisible(find.text('Ana sayfaya git'));
    await tester.tap(find.text('Ana sayfaya git'));
    await settle(tester);
    expect(store.lastTrainer, TrainerKind.pitch.id);
    expect(find.byKey(const Key('route_lesson')), findsOneWidget);
    expect(find.byKey(const Key('route_breath')), findsNothing);
    expect(find.byKey(const Key('route_voice')), findsNothing);
  });

  testWidgets('speech/stage gets no silent interval lesson', (tester) async {
    final store = await _onboard(tester, 'stage', minutes: 5);
    expect(find.text('Konuşma ve sahne hazırlığı'), findsOneWidget);
    expect(find.byKey(const Key('ob_pending')), findsOneWidget);
    expect(find.text('Aralık Eğitimi'), findsNothing);
    await tester.ensureVisible(find.text('Ana sayfaya git'));
    await tester.tap(find.text('Ana sayfaya git'));
    await settle(tester);
    expect(store.lastTrainer, isNull);
    expect(store.answers['focus'], isNull);
    expect(find.byKey(const Key('route_lesson')), findsNothing);
    expect(find.byKey(const Key('route_breath')), findsOneWidget);
    expect(find.text('Hazırlığa başla'), findsOneWidget);
    // What the goal still lacks is said on the profile, next to the goal.
    expect(find.byKey(const Key('route_pending')), findsNothing);
    await tapKey(tester, 'open_settings');
    await tester.scrollUntilVisible(
      find.byKey(const Key('route_pending')),
      200,
      scrollable: find.byType(Scrollable).last,
    );
    expect(find.byKey(const Key('route_pending')), findsOneWidget);
    await tester.tap(find.byTooltip('Geri').first);
    await settle(tester);

    // The guide's exits say "finish", not "go to the lesson".
    await tapKey(tester, 'today_begin');
    expect(find.text('Şimdilik bitir'), findsOneWidget);
    expect(find.text('Nefesi atla, derse geç'), findsNothing);
    await tapKey(tester, 'breath_skip');
    // Skipping is not finishing: the step stays open, no evidence written.
    expect(store.breathedToday, isFalse);
    expect(store.sessionToday, isFalse);
    expect(store.xp, 0);
    expect(find.text('Hazırlığa başla'), findsOneWidget);
  });

  testWidgets('the first session starts with the breath guide, no mic', (
    tester,
  ) async {
    await _onboard(tester, 'voice');
    await tapKey(tester, 'today_session_begin');
    expect(find.byKey(const Key('breath_skip')), findsOneWidget);
    expect(find.text('Nefesi atla, derse geç'), findsOneWidget);
    expect(find.text('Mikrofon kapalı'), findsOneWidget);
    expect(find.text('Sesin net geliyor mu?'), findsNothing);
  });

  testWidgets('the ready screen offers one next step, no mic hook', (
    tester,
  ) async {
    await _onboard(tester, 'voice');
    expect(find.byKey(const Key('ob_range')), findsNothing);
    expect(find.byKey(const Key('ob_placement')), findsNothing);
    expect(find.byKey(const Key('today_session_begin')), findsOneWidget);
    expect(find.text('Ana sayfaya git'), findsOneWidget);
    expect(find.text('Mikrofon izni gerekli'), findsNothing);
  });

  testWidgets('a legacy finished save keeps its route and is not nagged', (
    tester,
  ) async {
    final store = memoryStore({
      'onboardingDone': true,
      'setupDone': true,
      'dailyMinutes': 10,
      'answers': {
        'role': 'singer',
        'focus': ['voice', 'chord'],
      },
      'lastTrainer': 'chord',
      'xp': 120,
      'breathDay': '2026-10-29',
      'days': {
        '2026-10-28': {'q': 4, 'c': 3, 's': 1},
      },
    });
    await store.load();
    await tester.pumpWidget(app(store));
    await settle(tester);
    expect(store.answers['goal'], isNull);
    expect(store.roles, {'singer'});
    expect(store.xp, 120);
    expect(find.byKey(const Key('get_started')), findsNothing);
    expect(find.byKey(const Key('route_breath')), findsOneWidget);
    expect(find.byKey(const Key('route_lesson')), findsOneWidget);
    expect(find.byKey(const Key('route_voice')), findsOneWidget);
    expect(find.byKey(const Key('route_pending')), findsNothing);
    // Active before, but they answered the old reminder step.
    expect(find.byKey(const Key('reminder_nudge')), findsNothing);
    // The voice/choir switch moved to Settings: Today opens without it.
    expect(find.byKey(const Key('mode_choir')), findsNothing);
  });

  testWidgets('a run saved on the old focus step resumes at the goal and '
      'keeps its answers', (tester) async {
    final store = memoryStore({
      'dailyMinutes': 15,
      'koroRange': '48-67',
      'answers': {
        'obStep': 'focus',
        'role': ['conductor'],
        'focus': ['scale'],
      },
    });
    await store.load();
    await tester.pumpWidget(app(store));
    await settle(tester);
    expect(find.text('Ne için çalışıyorsun?'), findsOneWidget);
    expect(store.inChoir, isTrue);
    expect(store.koroRange, '48-67');
    await tapKey(tester, 'goal_exam');
    // Already in a choir: the conductor role is kept as it was.
    expect(store.roles, {'conductor'});
    await tapKey(tester, 'ob_continue');
    await tapKey(tester, 'level_beginner');
    await tapKey(tester, 'ob_continue');
    expect(store.dailyMinutes, 15);
    await tapKey(tester, 'ob_continue');
    await tester.ensureVisible(find.text('Ana sayfaya git'));
    await tester.tap(find.text('Ana sayfaya git'));
    await settle(tester);
    expect(store.answers['focus'], ['scale']);
    expect(store.lastTrainer, TrainerKind.interval.id);
  });

  testWidgets('a run saved on the old notation step resumes at minutes', (
    tester,
  ) async {
    final store = memoryStore({
      'answers': {'obStep': 'notation'},
    });
    await store.load();
    await tester.pumpWidget(app(store));
    await settle(tester);
    expect(find.text('Günde kaç dakika ayırabilirsin?'), findsOneWidget);
    expect(find.text('5/5'), findsOneWidget);
  });

  testWidgets('a run saved on the old reminder step resumes at ready and '
      'finishes on the legacy focus', (tester) async {
    final store = memoryStore({
      'answers': {
        'obStep': 'reminder',
        'focus': ['chord'],
      },
    });
    await store.load();
    await tester.pumpWidget(app(store));
    await settle(tester);
    expect(find.text('Planın kuruldu'), findsOneWidget);
    expect(find.text('Akor Tanıma'), findsOneWidget);
    await tester.ensureVisible(find.text('Ana sayfaya git'));
    await tester.tap(find.text('Ana sayfaya git'));
    await settle(tester);
    expect(store.lastTrainer, TrainerKind.chord.id);
  });

  testWidgets('the reminder is offered once, after the day\'s work', (
    tester,
  ) async {
    final store = memoryStore({
      'onboardingDone': true,
      'setupDone': true,
      'dailyMinutes': 5,
      'answers': {'goal': 'stage', 'reminderAsked': false},
    });
    await store.load();
    await tester.pumpWidget(app(store));
    await settle(tester);
    expect(find.byKey(const Key('reminder_nudge')), findsNothing);

    // The stage day is the breathing guide alone: done with it.
    store.markBreathDone();
    await settle(tester);
    final nudge = find.byKey(const Key('reminder_nudge'));
    await tester.scrollUntilVisible(
      nudge,
      200,
      scrollable: find.byType(Scrollable).first,
    );
    expect(nudge, findsOneWidget);
    // A secondary card: the route keeps the one primary action.
    expect(
      find.descendant(of: nudge, matching: find.byType(BigButton)),
      findsNothing,
    );
    await tapKey(tester, 'reminder_skip');
    expect(find.byKey(const Key('reminder_nudge')), findsNothing);
    expect(store.answers['reminderAsked'], isTrue);
    expect(store.notifications, isFalse);
  });

  testWidgets('settings changes the goal and minutes; the route follows', (
    tester,
  ) async {
    final store = memoryStore({
      'onboardingDone': true,
      'setupDone': true,
      'dailyMinutes': 10,
      'answers': {'goal': 'ear'},
    });
    await store.load();
    await tester.pumpWidget(app(store));
    await settle(tester);
    expect(find.byKey(const Key('route_voice')), findsNothing);
    await tapKey(tester, 'open_settings');
    expect(find.text('Kulağımı geliştirmek'), findsOneWidget);
    await tapKey(tester, 'settings_goal');
    // Adding a goal keeps the main one; taking the main one out promotes
    // the other. The last goal cannot be taken out.
    await tapKey(tester, 'settings_goal_stage');
    expect(store.answers['goals'], ['ear', 'stage']);
    expect(store.answers['goal'], 'ear');
    await tapKey(tester, 'settings_goal_ear');
    expect(store.answers['goals'], ['stage']);
    await tapKey(tester, 'settings_goal_stage');
    expect(store.answers['goal'], 'stage');
    await tapKey(tester, 'settings_goal_done');
    expect(find.text('Konuşma ve sahne hazırlığı'), findsOneWidget);
    await tapKey(tester, 'settings_minutes');
    await tester.tap(find.text('3 dk').last);
    await settle(tester);
    expect(store.dailyMinutes, 3);
    final route = routeFor(store.answers, store.dailyMinutes);
    expect(route.lesson, isFalse);
    expect(route.breathSeconds, 60);
  });

  testWidgets('dogfood 2026-12-07: the voice goal offers the draft warm-up '
      'as an optional step that never holds the plan open', (tester) async {
    final store = memoryStore({
      'onboardingDone': true,
      'setupDone': true,
      'dailyMinutes': 10,
      'answers': {
        'goal': 'voice',
        'goals': ['voice'],
      },
    });
    await store.load();
    await tester.pumpWidget(app(store));
    await settle(tester);
    expect(find.byKey(const Key('route_breath')), findsOneWidget);
    expect(find.byKey(const Key('route_warmup')), findsOneWidget);
    expect(
      find.text('İsteğe bağlı · taslak, eğitimci onayı bekliyor'),
      findsOneWidget,
    );
    String text(String k) => tester.widget<Text>(find.byKey(Key(k))).data!;
    // Breath, lesson, voice: the warm-up is not counted.
    expect(text('today_next_step'), 'Nefesle başla · 2 dk');
    expect(
      find.textContaining('3 adım + 1 isteğe bağlı, yaklaşık'),
      findsOneWidget,
    );

    store.markBreathDone();
    await settle(tester);
    // The button moves past the warm-up to the next required step.
    final next = text('today_next_step');
    expect(next, isNot(contains('Isınma')));
    expect(next, contains('2 adım kaldı'));

    store
      ..recordSession()
      ..markVoiceDone();
    await settle(tester);
    expect(store.warmedUpToday, isFalse);
    expect(text('today_title'), 'Bugünlük tamam');
    expect(text('today_next_step'), '3 adımın hepsi bitti');
    // Still offered, never ticked as done.
    final tile = tester
        .getSemantics(find.byKey(const Key('route_warmup')))
        .getSemanticsData();
    expect(tile.hasAction(SemanticsAction.tap), isTrue);
    await tester.ensureVisible(find.byKey(const Key('route_warmup')));
    await tapKey(tester, 'route_warmup');
    expect(find.byType(WarmUpScreen), findsOneWidget);
    expect(find.byKey(const Key('warmup_draft_label')), findsOneWidget);
    Navigator.of(tester.element(find.byType(WarmUpScreen))).pop();
    await settle(tester);

    store.markWarmUpDone();
    await settle(tester);
    expect(store.warmedUpToday, isTrue);
  });

  testWidgets('dogfood 2026-12-07: goal and level cards are enabled '
      'controls with their state on the tappable node', (tester) async {
    final semantics = tester.ensureSemantics();
    final store = memoryStore();
    await store.load();
    await tester.pumpWidget(app(store));
    await settle(tester);
    await tapKey(tester, 'get_started');
    await tapKey(tester, 'ob_continue'); // The first listen can wait.
    await tapKey(tester, 'ob_continue');
    final goal = find.byKey(const Key('goal_voice'));
    expect(
      tester.getSemantics(goal),
      matchesSemantics(
        hasTapAction: true,
        hasFocusAction: true,
        isFocusable: true,
        isButton: true,
        hasSelectedState: true,
        isSelected: false,
        hasEnabledState: true,
        isEnabled: true,
        label:
            'Sesimi hazırlamak\nNefes, isteğe bağlı ısınma, nota dersi ve ses '
            'adımı',
        textDirection: TextDirection.ltr,
      ),
    );
    expect(find.byKey(const Key('goal_pending_voice')), findsNothing);
    await tapKey(tester, 'goal_voice');
    // The missing warm-ups are said while choosing, on the card itself.
    expect(
      tester.widget<Text>(find.byKey(const Key('goal_pending_voice'))).data,
      PracticeGoal.voice.pendingContent,
    );
    final chosen = tester.getSemantics(goal).getSemanticsData();
    expect(chosen.label, contains(PracticeGoal.voice.pendingContent!));
    expect(chosen.flagsCollection.isSelected, Tristate.isTrue);
    expect(chosen.flagsCollection.isChecked, CheckedState.none);
    expect(chosen.flagsCollection.isEnabled, Tristate.isTrue);
    await tapKey(tester, 'ob_continue');
    final level = tester
        .getSemantics(find.byKey(const Key('level_beginner')))
        .getSemanticsData();
    expect(level.hasAction(SemanticsAction.tap), isTrue);
    expect(level.flagsCollection.isButton, isTrue);
    expect(level.flagsCollection.isEnabled, Tristate.isTrue);
    expect(level.flagsCollection.isSelected, isNot(Tristate.none));
    semantics.dispose();
  });
}
