import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:resonia/trainer/app/scope.dart';
import 'package:resonia/trainer/state/trainer_store.dart';
import 'package:resonia/trainer/ui/kit.dart' show BigButton;

import '../support/tour_fonts.dart';
import 'trainer_app_test.dart' show app, memoryStore, settle, tapKey;

/// "İlk açılışta önce ses" (user decision 2026-12-22): the first thing the
/// app does after the silent welcome is play two notes on the learner's tap.
Future<TrainerStore> _open(WidgetTester tester) async {
  final store = memoryStore();
  await store.load();
  await tester.pumpWidget(app(store));
  await settle(tester);
  return store;
}

String _next(WidgetTester tester) =>
    tester.widget<BigButton>(find.byKey(const Key('ob_continue'))).label;

String _note(WidgetTester tester) =>
    tester.widget<Text>(find.byKey(const Key('ob_listen_note'))).data!;

void main() {
  testWidgets('three taps to the first sound; it never starts by itself, and '
      'the answers open once it was heard', (tester) async {
    final store = await _open(tester);
    var taps = 0;
    for (final key in ['ob_lets_go', 'get_started']) {
      await tester.tap(find.byKey(Key(key)));
      taps++;
      await settle(tester, 1200);
    }
    final audio = TrainerScope.read(
      tester.element(find.byKey(const Key('ob_listen_play'))),
    ).audio;
    await settle(tester, 2000);
    expect(audio.playing.value, isFalse, reason: 'no autoplay');
    // Closed before the sound: tapping an answer does nothing.
    await tapKey(tester, 'ob_listen_higher');
    expect(find.textContaining('Doğru'), findsNothing);
    expect(_next(tester), 'Şimdilik atla');

    await tester.tap(find.byKey(const Key('ob_listen_play')));
    taps++;
    await tester.pump();
    expect(audio.playing.value, isTrue);
    expect(taps, 3);
    await settle(tester, 2200);
    await tapKey(tester, 'ob_listen_higher');
    expect(_note(tester), startsWith('Doğru, ikinci nota daha tizdi.'));
    expect(_next(tester), 'Devam');

    // It shows what a lesson is like and leaves no trace of itself.
    expect(store.xp, 0);
    expect(store.streak, 0);
    expect(store.activeDayCount, 0);
    expect(store.totalQuestions, 0);
    await tapKey(tester, 'ob_continue');
    expect(find.byKey(const Key('ob_name')), findsOneWidget);
    expect(find.text('2/5'), findsOneWidget);
  });

  testWidgets('a wrong answer is not praised and can be heard again', (
    tester,
  ) async {
    await _open(tester);
    await tapKey(tester, 'get_started');
    await tapKey(tester, 'ob_listen_play', settleMs: 2200);
    await tapKey(tester, 'ob_listen_lower');
    expect(_note(tester), startsWith('İkinci nota daha tizdi. Yeniden dinle'));
    expect(find.textContaining('Doğru'), findsNothing);
    await tester.tap(find.byKey(const Key('ob_listen_play')));
    await tester.pump();
    final audio = TrainerScope.read(
      tester.element(find.byKey(const Key('ob_listen_play'))),
    ).audio;
    expect(audio.playing.value, isTrue);
    // Leaving the step ends its sound.
    await tapKey(tester, 'ob_continue', settleMs: 800);
    expect(audio.playing.value, isFalse);
  });

  testWidgets('a sound that breaks off is not counted as heard', (
    tester,
  ) async {
    await _open(tester);
    await tapKey(tester, 'get_started');
    await tapKey(tester, 'ob_listen_play', settleMs: 200);
    final audio = TrainerScope.read(
      tester.element(find.byKey(const Key('ob_listen_play'))),
    ).audio;
    await audio.stop();
    await settle(tester);
    expect(_note(tester), startsWith('Ses tamamlanmadı.'));
    await tapKey(tester, 'ob_listen_higher');
    expect(find.textContaining('Doğru'), findsNothing);
    // The way on stays open.
    await tapKey(tester, 'ob_continue');
    expect(find.byKey(const Key('ob_name')), findsOneWidget);
  });

  for (final scale in [1.0, 1.35, 2.0]) {
    testWidgets('fits a small phone at text $scale', (tester) async {
      tester.view.physicalSize = const Size(320, 640);
      tester.view.devicePixelRatio = 1;
      tester.platformDispatcher.textScaleFactorTestValue = scale;
      addTearDown(tester.view.reset);
      addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
      await tester.runAsync(loadTourFonts);
      await _open(tester);
      await tapKey(tester, 'get_started');
      expect(tester.takeException(), isNull);
      await tapKey(tester, 'ob_listen_play', settleMs: 2200);
      await tapKey(tester, 'ob_listen_lower');
      expect(tester.takeException(), isNull);
      expect(find.byKey(const Key('ob_continue')).hitTestable(), findsOne);
    });
  }
}
