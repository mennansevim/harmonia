import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:resonia/application/result_history.dart';
import 'package:resonia/infrastructure/audio/orphan_audio_cleaner.dart';
import 'package:resonia/infrastructure/audio/welcome_sound.dart';
import 'package:resonia/trainer/app/trainer_app.dart';
import 'package:resonia/trainer/audio/trainer_audio.dart';
import 'package:resonia/trainer/state/trainer_store.dart';
import 'package:resonia/trainer/ui/launch_scene.dart';

class _Welcome implements WelcomeSound {
  _Welcome({this.sounds = true, this.delay = Duration.zero});
  final bool sounds;
  final Duration delay;
  int stops = 0;
  @override
  bool get available => sounds;
  @override
  Future<void> prepare() async {}
  @override
  Future<bool> play({bool short = false}) => delay == Duration.zero
      ? Future.value(sounds)
      : Future.delayed(delay, () => sounds);
  @override
  Future<void> stop() async => stops++;
}

void main() {
  final scene = find.byType(LaunchScene);

  Future<TrainerStore> learner({bool newcomer = false}) async {
    final store = TrainerStore(
      MemoryTrainerPersistence(),
      clock: () => DateTime(2026, 12, 24, 9),
    );
    await store.load();
    return store
      ..onboardingDone = !newcomer
      ..showMascot = false;
  }

  Future<void> open(
    WidgetTester tester,
    TrainerStore store, {
    WelcomeSound? welcome,
    bool drawable = true,
  }) async {
    final art = drawable ? await tester.runAsync(LaunchArt.load) : null;
    if (drawable) expect(art, isNotNull, reason: 'shader and images load');
    await tester.pumpWidget(
      TrainerApp(
        store: store,
        audio: TrainerAudio.silent(),
        welcome: welcome,
        launchArt: () async => art,
        history: InMemoryResultHistory(),
        liveAudio: false,
        startupCleanup: () async {},
        purgeTempAudio: () async => const OrphanCleanupReport(),
      ),
    );
    await tester.pump();
    await tester.pump();
  }

  LaunchCut? cut(WidgetTester tester) => tester.widget<LaunchScene>(scene).cut;

  testWidgets('full scene first, the short one later that day', (tester) async {
    final store = await learner();
    await open(tester, store, welcome: _Welcome());
    expect(cut(tester), LaunchCut.long);
    await tester.pump(const Duration(milliseconds: 4700));
    expect(scene, findsOneWidget);
    await tester.pump(const Duration(milliseconds: 200));
    await tester.pump();
    expect(scene, findsNothing);

    await tester.pumpWidget(const SizedBox());
    await open(tester, store, welcome: _Welcome());
    expect(cut(tester), LaunchCut.short);
    await tester.pump(const Duration(seconds: 2));
    await tester.pump();
    expect(scene, findsNothing);
  });

  testWidgets('a launch without sound is short and keeps the day', (
    tester,
  ) async {
    final store = await learner();
    await open(tester, store, welcome: _Welcome(sounds: false));
    expect(cut(tester), LaunchCut.short);
    expect(store.welcomeDay, isNull);
    await tester.pump(const Duration(seconds: 2));
  });

  testWidgets('a slow player does not hold back or shorten the scene', (
    tester,
  ) async {
    final store = await learner();
    await open(
      tester,
      store,
      welcome: _Welcome(delay: const Duration(seconds: 2)),
    );
    expect(cut(tester), isNull);
    await tester.pump(const Duration(milliseconds: 750));
    await tester.pump();
    expect(cut(tester), LaunchCut.long);
    await tester.pump(const Duration(seconds: 2));
    expect(store.welcomeDay, '2026-12-24');
    await tester.pump(const Duration(seconds: 4));
  });

  testWidgets('a tap fades it out and ends the sound', (tester) async {
    final welcome = _Welcome();
    await open(tester, await learner(), welcome: welcome);
    await tester.pump(const Duration(milliseconds: 500));
    await tester.tapAt(const Offset(200, 300));
    expect(welcome.stops, 1);
    await tester.pump(const Duration(milliseconds: 100));
    expect(scene, findsOneWidget);
    await tester.pump(const Duration(milliseconds: 200));
    await tester.pump();
    expect(scene, findsNothing);
  });

  testWidgets('leaving the app or opening a page drops it', (tester) async {
    await open(tester, await learner(), welcome: _Welcome());
    tester
        .state<NavigatorState>(find.byType(Navigator).first)
        .push(MaterialPageRoute<void>(builder: (_) => const Scaffold()));
    await tester.pump();
    expect(scene, findsNothing);
    await tester.pump(const Duration(seconds: 1));
  });

  testWidgets('a newcomer and a phone that cannot draw it go straight in', (
    tester,
  ) async {
    await open(tester, await learner(newcomer: true), welcome: _Welcome());
    expect(scene, findsNothing);
    await tester.pumpWidget(const SizedBox());
    await open(tester, await learner(), drawable: false);
    expect(scene, findsNothing);
    await tester.pumpWidget(const SizedBox());
    await tester.pump(const Duration(seconds: 1));
  });

  testWidgets('reduced motion rests on one picture', (tester) async {
    tester.platformDispatcher.accessibilityFeaturesTestValue =
        const FakeAccessibilityFeatures(reduceMotion: true);
    addTearDown(tester.platformDispatcher.clearAccessibilityFeaturesTestValue);
    await open(tester, await learner(), welcome: _Welcome());
    expect(tester.widget<LaunchScene>(scene).still, isTrue);
    await tester.pump(const Duration(milliseconds: 950));
    expect(scene, findsOneWidget);
    await tester.pump(const Duration(milliseconds: 300));
    await tester.pump();
    expect(scene, findsNothing);
  });

  testWidgets('a screen reader gets the app at once', (tester) async {
    tester.platformDispatcher.accessibilityFeaturesTestValue =
        const FakeAccessibilityFeatures(accessibleNavigation: true);
    addTearDown(tester.platformDispatcher.clearAccessibilityFeaturesTestValue);
    await open(tester, await learner(), welcome: _Welcome());
    expect(scene, findsNothing);
    await tester.pump(const Duration(seconds: 1));
  });
}
