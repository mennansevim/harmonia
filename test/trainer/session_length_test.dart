// F3: today's session is short (3), normal (8) or deep (15). A pick changes
// only today's route; deep adds practice on the weakest measured listening
// skill other than today's lesson, or nothing without such evidence.
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:resonia/trainer/domain/trainers.dart';
import 'package:resonia/trainer/home/daily_route.dart';
import 'package:resonia/trainer/home/home_shell.dart';
import 'package:resonia/trainer/state/trainer_store.dart';

import 'trainer_app_test.dart' show app, tapKey, memoryStore, settle;

Map<String, Object?> _home({int minutes = 10}) => {
  'onboardingDone': true,
  'setupDone': true,
  'dailyMinutes': minutes,
};

Future<TrainerStore> _store({int minutes = 10}) async {
  final s = memoryStore(_home(minutes: minutes));
  await s.load();
  return s;
}

void _answer(TrainerStore s, TrainerKind k, int right, int total) {
  for (var i = 0; i < total; i++) {
    s.recordAnswer(k, 'x$i', i < right);
  }
}

void main() {
  test('chips round the daily setting; no pick keeps the old route', () async {
    expect(defaultSessionFor(3), 3);
    expect(defaultSessionFor(5), 8);
    expect(defaultSessionFor(10), 8);
    expect(defaultSessionFor(15), 15);
    expect(defaultSessionFor(20), 15);
    final s = await _store(minutes: 5);
    expect(s.sessionChoice, 8);
    expect(s.sessionMinutes, 5, reason: 'unpicked day keeps the setting');
    expect(s.route.voiceStep, isFalse);
  });

  test(
    'a pick lasts today only and never touches setting or XP goal',
    () async {
      final s = await _store();
      final goal = s.dailyXpGoal;
      s.pickSession(3);
      expect(s.sessionMinutes, 3);
      expect(s.route.breath, isFalse);
      expect(s.dailyMinutes, 10);
      expect(s.dailyXpGoal, goal);
      s.pickSession(7);
      expect(s.sessionMinutes, 3, reason: 'only offered lengths are taken');

      final doc = <String, Object?>{
        ..._home(),
        'sessionDay': '2026-10-28',
        'sessionPick': 3,
      };
      final old = memoryStore(doc);
      await old.load();
      expect(old.sessionMinutes, 10, reason: 'yesterday\'s pick expired');
    },
  );

  test('deep session adds the weak step only with measured evidence', () async {
    final s = await _store();
    s.pickSession(15);
    expect(s.route.weakStep, isTrue);
    expect(
      todaySteps(s, liveAudio: false).map((t) => t.id),
      isNot(contains('weak')),
      reason: 'no skill over the answer floor yet',
    );
    _answer(s, TrainerKind.chord, 5, 10);
    _answer(s, TrainerKind.scale, 8, 10);
    final lesson = focusTrainer(s);
    expect(lesson, isNot(TrainerKind.chord));
    final steps = todaySteps(s, liveAudio: false);
    final weak = steps.firstWhere((t) => t.id == 'weak');
    expect(weak.title, contains(TrainerKind.chord.shortTitle));
    expect(weak.isDone(), isTrue, reason: '10 chord answers given today');

    s.pickSession(8);
    expect(
      todaySteps(s, liveAudio: false).map((t) => t.id),
      isNot(contains('weak')),
    );
  });

  test('the weak step never repeats today\'s lesson skill', () async {
    final s = await _store();
    final lesson = focusTrainer(s);
    _answer(s, lesson, 2, 10);
    expect(s.weakPracticeTrainer(lesson), isNull);
  });

  testWidgets('home chips pick today\'s session and resize the route', (
    tester,
  ) async {
    final s = await _store();
    await tester.pumpWidget(app(s));
    await settle(tester);
    expect(find.textContaining('3 adım, yaklaşık'), findsOneWidget);
    await tapKey(tester, 'today_details');
    final normal = tester.widget<ChoiceChip>(
      find.byKey(const Key('session_8')),
    );
    expect(normal.selected, isTrue);
    await tester.tap(find.byKey(const Key('session_3')));
    await settle(tester);
    expect(s.sessionMinutes, 3);
    expect(find.text('Bugün 1 adım'), findsOneWidget);
    expect(find.textContaining('~3 dk'), findsOneWidget);
  });
}
