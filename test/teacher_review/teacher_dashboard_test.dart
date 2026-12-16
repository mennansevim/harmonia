import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:resonia/application/result_history.dart';
import 'package:resonia/domain/lang.dart';
import 'package:resonia/teacher_review/review_catalog.dart';
import 'package:resonia/teacher_review/teacher_dashboard.dart';
import 'package:resonia/trainer/app/scope.dart';
import 'package:resonia/trainer/ui/kit.dart';
import 'package:resonia/trainer/audio/trainer_audio.dart';
import 'package:resonia/trainer/state/trainer_store.dart';
import 'package:shared_preferences/shared_preferences.dart';

Future<TrainerStore> _store() async {
  final store = TrainerStore(
    MemoryTrainerPersistence({'onboardingDone': true, 'setupDone': true}),
  );
  await store.load();
  return store;
}

void main() {
  setUp(() {
    Lang.use('tr');
    SharedPreferences.setMockInitialValues({});
  });

  testWidgets('dashboard lays out on a desktop window', (tester) async {
    tester.view.physicalSize = const Size(1440, 900);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(
      TeacherDashboardApp(
        store: await _store(),
        audio: TrainerAudio.silent(),
        history: InMemoryResultHistory(),
        liveAudio: false,
      ),
    );
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 100));
    expect(find.text('Vocalart · Öğretmen inceleme panosu'), findsOneWidget);
    expect(find.text('Aç'), findsWidgets);
  });

  testWidgets('a row opens its real screen in the phone frame', (tester) async {
    tester.view.physicalSize = const Size(1440, 900);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(
      TeacherDashboardApp(
        store: await _store(),
        audio: TrainerAudio.silent(),
        history: InMemoryResultHistory(),
        liveAudio: false,
      ),
    );
    await tester.pump();
    await tester.tap(find.byKey(const Key('open_prep.breath')));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 600));
    expect(find.text('Soldaki listeden bir adım seç.'), findsNothing);
    await tester.tap(find.byKey(const Key('phone_home')));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 600));
    expect(find.text('Soldaki listeden bir adım seç.'), findsOneWidget);
    await tester.pumpWidget(const SizedBox());
    await tester.pump(const Duration(seconds: 5));
  });

  testWidgets('every row and check part builds its screen', (tester) async {
    tester.view.physicalSize = const Size(390, 844);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    final store = await _store();
    store.koroRange = '48-67';
    final builders = <(String, WidgetBuilder)>[
      for (final item in buildReviewCatalog()) ...[
        (item.id, item.open),
        for (final (i, p) in item.parts.indexed) ('${item.id}#$i', p.open),
      ],
    ];
    for (final (id, open) in builders) {
      await tester.pumpWidget(
        TrainerScope(
          store: store,
          audio: TrainerAudio.silent(),
          history: InMemoryResultHistory(),
          liveAudio: false,
          child: MaterialApp(
            key: ValueKey(id),
            theme: trainerTheme(),
            home: Builder(builder: open),
          ),
        ),
      );
      await tester.pump(const Duration(milliseconds: 50));
      expect(tester.takeException(), isNull, reason: id);
    }
    await tester.pumpWidget(const SizedBox());
    await tester.pump(const Duration(seconds: 5));
  });
}
