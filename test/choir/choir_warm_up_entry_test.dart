// KORO-REF-01 F1: where the warm-ups open from. The conductor finds the
// rehearsal warm-up on a rehearsal and on the choir home; a singer does not,
// and opens their own from the exercises tab.
import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:resonia/choir/app/choir_exercises_tab.dart';
import 'package:resonia/choir/app/choir_scope.dart';
import 'package:resonia/choir/app/choir_screen.dart';
import 'package:resonia/choir/app/choir_warm_up_screen.dart';
import 'package:resonia/choir/app/events_screen.dart';
import 'package:resonia/choir/app/part_lesson_screen.dart';
import 'package:resonia/choir/app/rehearsal_warm_up_screen.dart';
import 'package:resonia/choir/data/choir_bundle.dart';
import 'package:resonia/choir/data/choir_store.dart';
import 'package:resonia/choir/domain/choir.dart';
import 'package:resonia/choir/domain/event.dart';
import 'package:resonia/domain/audio/capture_quality.dart';
import 'package:resonia/trainer/app/scope.dart';
import 'package:resonia/trainer/audio/trainer_audio.dart';
import 'package:resonia/trainer/ui/kit.dart';

import '../trainer/trainer_app_test.dart' show memoryStore;
import 'choir_screens_test.dart' show FakeCapture, FakeFiles, FakePlayer;
import 'support/choir_lab.dart';

void main() {
  late ChoirLab lab;
  setUp(() async => lab = await ChoirLab.open());
  tearDown(() => lab.close());

  Finder key(String k) => find.byKey(Key(k));

  Future<(ChoirStore, ChoirStore, ChoirEvent, ChoirEvent)> phones(
    WidgetTester tester,
  ) async {
    late ChoirStore sef, ece;
    late ChoirEvent rehearsal, concert;
    await tester.runAsync(() async {
      sef = await lab.phone('sef');
      ChoirEvent event(String id, EventKind kind) => ChoirEvent(
        id: id,
        choirId: lab.choirId,
        kind: kind,
        title: id,
        startsAt: lab.server.now.add(const Duration(days: 2)),
        createdAt: lab.server.now,
      );
      await sef.saveEvent(rehearsal = event('prova', EventKind.rehearsal));
      await sef.saveEvent(concert = event('konser', EventKind.concert));
      ece = await lab.phone('ece');
    });
    return (sef, ece, rehearsal, concert);
  }

  Future<void> show(WidgetTester tester, ChoirStore store, Widget home) async {
    tester.view.physicalSize = const Size(1200, 5400);
    addTearDown(tester.view.reset);
    final trainer = memoryStore({});
    await trainer.load();
    await tester.pumpWidget(
      TrainerScope(
        key: UniqueKey(),
        store: trainer,
        audio: TrainerAudio.silent(),
        liveAudio: false,
        child: ChoirScope(
          store: store,
          bundles: ChoirBundles(store, () async => lab.tmp),
          files: FakeFiles(),
          newPlayer: FakePlayer.new,
          newCapture: () => FakeCapture(() => AudioRouteKind.wired),
          workDirectory: () async => lab.tmp,
          child: MaterialApp(
            theme: trainerTheme(),
            locale: const Locale('tr'),
            supportedLocales: const [Locale('en'), Locale('tr')],
            localizationsDelegates: GlobalMaterialLocalizations.delegates,
            home: home,
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();
  }

  testWidgets('a rehearsal opens the warm-up for the conductor only', (
    tester,
  ) async {
    final (sef, ece, rehearsal, concert) = await phones(tester);
    await show(tester, sef, EventScreen(eventId: concert.id));
    expect(key('event_card'), findsOneWidget);
    expect(key('event_warm_up'), findsNothing);
    await show(tester, ece, EventScreen(eventId: rehearsal.id));
    expect(key('event_card'), findsOneWidget);
    expect(key('event_warm_up'), findsNothing);
    await show(tester, sef, EventScreen(eventId: rehearsal.id));
    await tester.tap(key('event_warm_up'));
    await tester.pumpAndSettle();
    expect(find.byType(RehearsalWarmUpScreen), findsOneWidget);
  });

  testWidgets('the choir home opens it for the conductor only', (tester) async {
    final (sef, ece, _, _) = await phones(tester);
    await show(tester, ece, ChoirScreen(choirId: lab.choirId));
    expect(key('choir_library'), findsOneWidget);
    expect(key('choir_warm_up'), findsNothing);
    await show(tester, sef, ChoirScreen(choirId: lab.choirId));
    await tester.tap(key('choir_warm_up'));
    await tester.pumpAndSettle();
    expect(find.byType(RehearsalWarmUpScreen), findsOneWidget);
  });

  testWidgets('a singer opens a warm-up with their own choir part', (
    tester,
  ) async {
    final (_, ece, _, _) = await phones(tester);
    await show(
      tester,
      ece,
      ChoirTabFrame(child: ChoirExercisesTab(choirId: lab.choirId)),
    );
    expect(key('choir_ex_warmup-5'), findsOneWidget);
    await tester.tap(key('choir_ex_warmup-10'));
    await tester.pumpAndSettle();
    final screen = tester.widget<ChoirWarmUpScreen>(
      find.byType(ChoirWarmUpScreen),
    );
    expect(screen.part, ChoirPart.soprano);
    expect(screen.warmUp.minutes, 10);
  });

  testWidgets('the other parts\' cards open from one row', (tester) async {
    final (_, ece, _, _) = await phones(tester);
    await show(
      tester,
      ece,
      ChoirTabFrame(child: ChoirExercisesTab(choirId: lab.choirId)),
    );
    await tester.scrollUntilVisible(
      key('choir_ex_other_parts'),
      200,
      scrollable: find.byType(Scrollable).last,
    );
    await tester.ensureVisible(key('choir_ex_other_parts'));
    await tester.pumpAndSettle();
    await tester.tap(key('choir_ex_other_parts'));
    await tester.pumpAndSettle();
    expect(key('choir_ex_part-soprano'), findsNothing);
    for (final p in ['alto', 'tenor', 'bass']) {
      expect(key('choir_ex_part-$p'), findsOneWidget);
    }
    await tester.tap(key('choir_ex_part-tenor'));
    await tester.pumpAndSettle();
    // Their own lesson, with sound; my range counts only in my own part.
    final lesson = tester.widget<PartLessonScreen>(
      find.byType(PartLessonScreen),
    );
    expect((lesson.part, lesson.myPart), (ChoirPart.tenor, ChoirPart.soprano));
    expect(key('part_lesson_overview'), findsOneWidget);
  });
}
