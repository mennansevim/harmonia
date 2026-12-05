import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:resonia/trainer/learn/lesson_flow.dart';
import 'package:resonia/trainer/prepare/breath_screen.dart';
import 'package:resonia/trainer/ui/kit.dart';

import 'trainer_app_test.dart' show app, memoryStore, settle, tapKey;

Map<String, Object?> _home({int minutes = 10}) => {
  'onboardingDone': true,
  'setupDone': true,
  'dailyMinutes': minutes,
};

String _text(WidgetTester tester, String key) =>
    tester.widget<Text>(find.byKey(Key(key))).data!;

void main() {
  testWidgets('the plan total and the next step time are told apart', (
    tester,
  ) async {
    final store = memoryStore(_home());
    await store.load();
    await tester.pumpWidget(app(store));
    await settle(tester);

    final total = _text(tester, 'today_plan_total');
    final next = _text(tester, 'today_next_step');
    expect(total, 'Bugünkü plan · yaklaşık 10 dk');
    expect(next, 'Nefesle başla · 2 dk');
    // Neither borrows the other's number.
    expect(next, isNot(contains('10')));
    expect(total, isNot(contains('2 dk')));

    // The button opens the step the line names.
    await tapKey(tester, 'today_begin');
    expect(find.byType(BreathScreen), findsOneWidget);
  });

  testWidgets('a step with no known time shows none, and the button goes '
      'to the step left', (tester) async {
    final store = memoryStore(_home());
    await store.load();
    store.markBreathDone();
    await tester.pumpWidget(app(store));
    await settle(tester);

    expect(_text(tester, 'today_plan_total'), 'Bugünkü plan · yaklaşık 10 dk');
    final next = _text(tester, 'today_next_step');
    expect(next, 'Sırada: Ders · 2 adım kaldı');
    expect(next, isNot(contains('dk')));
    await tapKey(tester, 'today_begin');
    expect(find.byType(LessonFlow), findsOneWidget);
  });

  testWidgets('a short day without breath starts with the lesson, no time', (
    tester,
  ) async {
    final store = memoryStore(_home(minutes: 3));
    await store.load();
    await tester.pumpWidget(app(store));
    await settle(tester);
    expect(_text(tester, 'today_plan_total'), 'Bugünkü plan · yaklaşık 3 dk');
    expect(_text(tester, 'today_next_step'), 'Dersle başla');
  });

  testWidgets('a finished day says so and offers no step', (tester) async {
    final store = memoryStore(_home());
    await store.load();
    store
      ..markBreathDone()
      ..recordSession()
      ..markVoiceDone();
    await tester.pumpWidget(app(store));
    await settle(tester);

    expect(_text(tester, 'today_title'), 'Bugünlük tamam');
    expect(_text(tester, 'today_plan_total'), 'Bugünkü plan · yaklaşık 10 dk');
    final next = _text(tester, 'today_next_step');
    expect(next, '3 adımın hepsi bitti');
    expect(next, isNot(contains('dk')));
    final begin = tester.widget<BigButton>(
      find.byKey(const Key('today_begin')),
    );
    expect(begin.onPressed, isNull);
  });

  testWidgets('large text keeps both times whole', (tester) async {
    tester.platformDispatcher.textScaleFactorTestValue = 2.0;
    addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
    tester.view.physicalSize = const Size(320, 640);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    final store = memoryStore(_home());
    await store.load();
    await tester.pumpWidget(app(store));
    await settle(tester);

    expect(_text(tester, 'today_plan_total'), 'Bugünkü plan · yaklaşık 10 dk');
    expect(_text(tester, 'today_next_step'), 'Nefesle başla · 2 dk');
    final line = tester.widget<Text>(find.byKey(const Key('today_next_step')));
    // Wraps, never cut with an ellipsis.
    expect(line.maxLines, isNull);
    expect(line.overflow, isNot(TextOverflow.ellipsis));
    expect(tester.takeException(), isNull);
  });

  testWidgets('English wording', (tester) async {
    tester.platformDispatcher.localesTestValue = const [Locale('en', 'US')];
    final store = memoryStore(_home());
    await store.load();
    await tester.pumpWidget(app(store));
    await settle(tester);
    expect(_text(tester, 'today_plan_total'), "Today's plan · about 10 min");
    expect(_text(tester, 'today_next_step'), 'Start with breath · 2 min');

    store.markBreathDone();
    await tester.pumpWidget(app(store));
    await settle(tester);
    expect(_text(tester, 'today_next_step'), 'Up next: Lesson · 2 steps left');
  });
}
