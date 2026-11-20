// "Show mascot": one preference that every helper-character spot follows.
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:resonia/trainer/app/scope.dart';
import 'package:resonia/trainer/audio/trainer_audio.dart';
import 'package:resonia/trainer/learn/lesson_flow.dart';
import 'package:resonia/trainer/state/trainer_store.dart';
import 'package:resonia/trainer/ui/mascot_catalog.dart';
import 'package:resonia/trainer/ui/motion.dart';

import 'trainer_app_test.dart' show app, memoryStore, settle;

Widget _hero(TrainerStore store, {bool reduce = false}) => MaterialApp(
  home: MediaQuery(
    data: MediaQueryData(disableAnimations: reduce),
    child: TrainerScope(
      store: store,
      audio: _audio,
      child: const Scaffold(
        body: Center(
          child: SizedBox(
            width: 400,
            child: LessonHero(
              eyebrow: 'E',
              title: 'Başlık',
              body: 'Gövde',
              mascot: MascotState.listening,
            ),
          ),
        ),
      ),
    ),
  ),
);

final _audio = TrainerAudio.silent();

void main() {
  test(
    'saves without the key keep the mascot on; the choice persists',
    () async {
      final old = memoryStore({'onboardingDone': true});
      await old.load();
      expect(old.showMascot, isTrue);

      final p = MemoryTrainerPersistence();
      final a = TrainerStore(p)..showMascot = false;
      a.save();
      await a.flush();
      final b = TrainerStore(p);
      await b.load();
      expect(b.showMascot, isFalse);
    },
  );

  testWidgets('every state has a still picture (a missing clip never leaves '
      'it empty)', (tester) async {
    for (final s in MascotState.values) {
      expect(mascotCatalog[s], isNotNull, reason: s.name);
    }
  });

  testWidgets('LessonHero: off removes the bird and its gap live', (
    tester,
  ) async {
    final store = memoryStore();
    await tester.pumpWidget(_hero(store));
    await tester.pump();
    expect(find.byType(MascotView), findsOneWidget);
    final textColumn = find
        .descendant(
          of: find.byType(LessonHero),
          matching: find.byType(Expanded),
        )
        .first;
    final withBird = tester.getSize(textColumn).width;

    store.showMascot = false;
    store.save();
    await tester.pump();
    expect(find.byType(MascotView), findsNothing); // gap and bird both gone
    expect(find.byType(Mascot), findsNothing);
    expect(find.byType(LiveMascot), findsNothing);
    final without = tester.getSize(textColumn).width;
    expect(without, greaterThan(withBird + 80));

    store.showMascot = true;
    store.save();
    await tester.pump();
    expect(find.byType(LiveMascot), findsOneWidget);
    expect(tester.getSize(textColumn).width, withBird);
  });

  testWidgets('reduced motion shows the still picture, not an animation', (
    tester,
  ) async {
    final store = memoryStore();
    await tester.pumpWidget(_hero(store, reduce: true));
    await tester.pump();
    expect(find.byType(Mascot), findsOneWidget);
    expect(find.byType(LiveMascot), findsNothing);
  });

  testWidgets('Settings switch is stored and the Today hero follows it', (
    tester,
  ) async {
    final view = TestWidgetsFlutterBinding.ensureInitialized()
        .platformDispatcher
        .views
        .first;
    view.physicalSize = const Size(1170, 2532);
    view.devicePixelRatio = 3;
    addTearDown(view.resetPhysicalSize);
    addTearDown(view.resetDevicePixelRatio);
    final store = memoryStore({'onboardingDone': true, 'setupDone': true});
    await store.load();
    await tester.pumpWidget(app(store));
    await settle(tester);
    expect(find.byType(LiveMascot), findsWidgets);

    await tester.tap(find.byKey(const Key('open_settings')));
    await settle(tester);
    final toggle = find.byKey(const Key('mascot_toggle'));
    await tester.scrollUntilVisible(toggle, 200);
    await tester.ensureVisible(toggle);
    await settle(tester);
    await tester.tap(toggle);
    await settle(tester);
    expect(store.showMascot, isFalse);
    expect(find.byType(LiveMascot), findsNothing);
    expect(find.byType(Mascot), findsNothing);
  });
}
