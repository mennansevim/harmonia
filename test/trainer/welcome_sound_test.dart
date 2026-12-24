import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:resonia/infrastructure/audio/welcome_sound.dart';
import 'package:resonia/trainer/app/trainer_app.dart';
import 'package:resonia/trainer/audio/trainer_audio.dart';
import 'package:resonia/trainer/domain/trainers.dart';
import 'package:resonia/trainer/settings/settings_tab.dart';
import 'package:resonia/trainer/state/trainer_store.dart';
import 'package:resonia/application/result_history.dart';
import 'package:resonia/infrastructure/audio/orphan_audio_cleaner.dart';

class _Welcome implements WelcomeSound {
  _Welcome({this.available = true});
  @override
  final bool available;
  int plays = 0, stops = 0;
  bool? short;
  @override
  Future<void> prepare() async {}
  @override
  Future<bool> play({bool short = false}) async {
    if (!available) return false;
    plays++;
    this.short = short;
    return true;
  }

  @override
  Future<void> stop() async => stops++;
}

class _Bundle extends CachingAssetBundle {
  _Bundle(this.bytes);
  final List<int>? bytes;
  @override
  Future<ByteData> load(String key) async => bytes == null
      ? throw FlutterError('missing')
      : ByteData.sublistView(Uint8List.fromList(bytes!));
}

void main() {
  var now = DateTime(2026, 12, 23, 9);
  late MemoryTrainerPersistence saved;

  Future<TrainerStore> learner() async {
    saved = MemoryTrainerPersistence();
    final store = TrainerStore(saved, clock: () => now);
    await store.load();
    store
      ..onboardingDone = true
      ..showMascot = false;
    return store;
  }

  Future<TrainerAudio> open(
    WidgetTester tester,
    TrainerStore store,
    WelcomeSound welcome,
  ) async {
    await tester.pumpWidget(const SizedBox());
    final audio = TrainerAudio.silent();
    await tester.pumpWidget(
      TrainerApp(
        store: store,
        audio: audio,
        welcome: welcome,
        history: InMemoryResultHistory(),
        liveAudio: false,
        startupCleanup: () async {},
        purgeTempAudio: () async => const OrphanCleanupReport(),
      ),
    );
    await tester.pump(const Duration(milliseconds: 50));
    return audio;
  }

  setUp(() => now = DateTime(2026, 12, 23, 9));

  testWidgets('greets in full once a day, briefly after that', (tester) async {
    final store = await learner();
    final first = _Welcome(), second = _Welcome(), third = _Welcome();
    await open(tester, store, first);
    expect(first.plays, 1);
    expect(first.short, isFalse);
    expect(store.welcomeDay, '2026-12-23');
    await open(tester, store, second);
    expect(second.plays, 1);
    expect(second.short, isTrue);
    expect(store.welcomeDay, '2026-12-23');
    now = DateTime(2026, 12, 24, 8);
    await open(tester, store, third);
    expect(third.plays, 1);
    expect(third.short, isFalse);
  });

  testWidgets('stays silent when off, in onboarding, or not in the build', (
    tester,
  ) async {
    final off = await learner()
      ..welcomeSound = false;
    final a = _Welcome();
    await open(tester, off, a);
    expect(a.plays, 0);

    final newcomer = await learner()
      ..onboardingDone = false;
    final b = _Welcome();
    await open(tester, newcomer, b);
    expect(b.plays, 0);

    final none = await learner();
    await open(tester, none, _Welcome(available: false));
    expect(none.welcomeDay, isNull, reason: 'the day is not used up');
  });

  testWidgets('a page, a lesson sound and leaving the app end it', (
    tester,
  ) async {
    final welcome = _Welcome();
    final audio = await open(tester, await learner(), welcome);
    expect(welcome.stops, 0);

    final nav = tester.state<NavigatorState>(find.byType(Navigator).first);
    nav.push(MaterialPageRoute<void>(builder: (_) => const Scaffold()));
    expect(welcome.stops, 1);

    audio.play(
      const SoundSpec([
        ToneEvent(0, .2, [60]),
      ]),
    );
    expect(welcome.stops, 2);
    await tester.pump(const Duration(seconds: 1));

    tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.inactive);
    expect(welcome.stops, 2);
    tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.hidden);
    expect(welcome.stops, 3);
    tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.inactive);
    tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.resumed);
    await tester.pump(const Duration(seconds: 1));
  });

  for (final there in [true, false]) {
    testWidgets('Settings switch, recording in the build: $there', (
      tester,
    ) async {
      tester.view.physicalSize = const Size(1200, 6000);
      addTearDown(tester.view.resetPhysicalSize);
      final store = await learner();
      final welcome = _Welcome(available: there);
      await open(tester, store, welcome);
      tester
          .state<NavigatorState>(find.byType(Navigator).first)
          .push(
            MaterialPageRoute<void>(
              builder: (_) => const Scaffold(body: SettingsTab()),
            ),
          );
      await tester.pump();
      await tester.pump(const Duration(seconds: 1));
      final toggle = find.byKey(const Key('welcome_sound_toggle'));
      expect(toggle, there ? findsOneWidget : findsNothing);
      if (!there) return;
      final before = welcome.stops;
      await tester.tap(toggle);
      await tester.pump();
      expect(store.welcomeSound, isFalse);
      expect(welcome.stops, before + 1);
    });
  }

  test('an old save keeps the greeting on', () async {
    final store = TrainerStore(
      MemoryTrainerPersistence({'version': 1, 'prefs': <String, Object?>{}}),
    );
    await store.load();
    expect(store.welcomeSound, isTrue);
    expect(store.welcomeDay, isNull);
  });

  test('an empty or missing recording means no greeting', () async {
    TestWidgetsFlutterBinding.ensureInitialized();
    for (final bytes in [null, <int>[]]) {
      final sound = AssetWelcomeSound(bundle: _Bundle(bytes));
      await sound.prepare();
      expect(sound.available, isFalse);
      expect(await sound.play(), isFalse);
      await sound.stop();
    }
  });
}
