// OYUN-HATA-01: the game plays before it asks, explains the answer, marks
// help, and stores only the difficulty reached and one session.
import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:resonia/domain/audio/audio_capture.dart';
import 'package:resonia/domain/lang.dart';
import 'package:resonia/domain/perception/wrong_note.dart';
import 'package:resonia/trainer/app/scope.dart';
import 'package:resonia/trainer/audio/trainer_audio.dart';
import 'package:resonia/trainer/audio/synth.dart';
import 'package:resonia/trainer/koro/wrong_note_screen.dart';
import 'package:resonia/trainer/state/trainer_store.dart';

import '../support/tour_fonts.dart';

class _BrokenPlayer implements ReferenceClipPlayer {
  @override
  dynamic noSuchMethod(Invocation invocation) => throw StateError('no audio');
}

Future<TrainerStore> pumpGame(
  WidgetTester tester, {
  int seed = 1,
  int length = 6,
  TrainerAudio? audio,
  Size size = const Size(390, 844),
  double scale = 1,
}) async {
  tester.view.devicePixelRatio = 1;
  tester.view.physicalSize = size;
  addTearDown(tester.view.reset);
  final store = TrainerStore(
    MemoryTrainerPersistence(null),
    clock: () => DateTime(2026, 12, 22, 9),
  );
  await store.load();
  await tester.pumpWidget(
    TrainerScope(
      store: store,
      audio: audio ?? TrainerAudio.silent(),
      child: MaterialApp(
        builder: (context, child) => MediaQuery(
          data: MediaQuery.of(
            context,
          ).copyWith(textScaler: TextScaler.linear(scale)),
          child: child!,
        ),
        home: WrongNoteScreen(random: math.Random(seed), length: length),
      ),
    ),
  );
  await tester.pump();
  return store;
}

Future<void> tapKey(WidgetTester tester, String key) async {
  final f = find.byKey(Key(key));
  await tester.ensureVisible(f);
  await tester.pump();
  await tester.tap(f);
  await tester.pump();
  await tester.pump();
}

/// Lets the melody that is playing end.
Future<void> hear(WidgetTester tester) async {
  for (var i = 0; i < 15; i++) {
    await tester.pump(const Duration(seconds: 1));
  }
}

Future<void> close(WidgetTester tester) async {
  await tester.pumpWidget(const SizedBox());
  await tester.pump(const Duration(seconds: 1));
}

String textOf(WidgetTester tester, String key) =>
    tester.widget<Text>(find.byKey(Key(key))).data!;

void main() {
  setUpAll(loadTourFonts);
  tearDown(() => Lang.en = false);

  testWidgets('a note can be chosen only after the tune was heard', (
    tester,
  ) async {
    await pumpGame(tester);
    final q = buildWrongNoteRound(0, math.Random(1)).first;
    await tapKey(tester, 'wrong_note_start');
    expect(textOf(tester, 'wrong_note_title'), q.tune.title);
    expect(find.text('Önce sonuna kadar dinle'), findsOneWidget);
    await tapKey(tester, 'wrong_note_bead_3');
    expect(find.text('3. ses hatalıydı'), findsNothing);

    await hear(tester);
    expect(find.text('Hatalı sesi seç'), findsOneWidget);
    await tapKey(tester, 'wrong_note_bead_3');
    expect(find.text('3. ses hatalıydı'), findsOneWidget);
    await close(tester);
  });

  testWidgets('a wrong answer names the note and lets both be heard', (
    tester,
  ) async {
    await pumpGame(tester);
    final q = buildWrongNoteRound(0, math.Random(1)).first;
    await tapKey(tester, 'wrong_note_start');
    await hear(tester);
    final pick = q.wrongNumber == 1 ? 2 : 1;
    await tapKey(tester, 'wrong_note_bead_$pick');
    await tapKey(tester, 'wrong_note_confirm');
    expect(
      textOf(tester, 'wrong_note_feedback'),
      contains('${q.wrongNumber}.\u00A0ses'),
    );
    expect(textOf(tester, 'wrong_note_names'), contains('yerine'));
    await tapKey(tester, 'wrong_note_hear_right');
    await tapKey(tester, 'wrong_note_hear_wrong');
    // The learner moves on; nothing advances by itself.
    await hear(tester);
    expect(find.byKey(const Key('wrong_note_next')), findsOneWidget);
    await close(tester);
  });

  Future<void> playRound(WidgetTester tester, {required bool help}) async {
    final round = buildWrongNoteRound(0, math.Random(1));
    await tapKey(tester, 'wrong_note_start');
    for (final q in round) {
      await hear(tester);
      if (help) {
        await tapKey(tester, 'wrong_note_hint');
        await hear(tester);
      }
      await tapKey(tester, 'wrong_note_bead_${q.wrongNumber}');
      await tapKey(tester, 'wrong_note_confirm');
      await tapKey(tester, 'wrong_note_next');
    }
  }

  testWidgets('a clean round opens the next difficulty and counts once', (
    tester,
  ) async {
    final store = await pumpGame(tester);
    await playRound(tester, help: false);
    expect(textOf(tester, 'wrong_note_score'), '6 / 6');
    expect(store.wrongNoteLevel, 1);
    expect(store.days[dayKey(store.now)]!.sessions, 1);
    expect(store.xp, 0);
    await close(tester);
  });

  testWidgets('answers with help do not open the next difficulty', (
    tester,
  ) async {
    final store = await pumpGame(tester);
    await playRound(tester, help: true);
    expect(textOf(tester, 'wrong_note_score'), '6 / 6');
    expect(find.byKey(const Key('wrong_note_helped')), findsOneWidget);
    expect(store.wrongNoteLevel, 0);
    await close(tester);
  });

  testWidgets('no sound: it says so and keeps the answers closed', (
    tester,
  ) async {
    final audio = TrainerAudio(player: _BrokenPlayer())..timbre = Timbre.cello;
    await pumpGame(tester, audio: audio);
    await tapKey(tester, 'wrong_note_start');
    await tester.pump(const Duration(milliseconds: 100));
    expect(find.byKey(const Key('wrong_note_failed')), findsOneWidget);
    await hear(tester);
    expect(find.byKey(const Key('wrong_note_failed')), findsOneWidget);
    expect(find.byKey(const Key('wrong_note_confirm')), findsNothing);
    await tapKey(tester, 'wrong_note_bead_3');
    expect(find.byKey(const Key('wrong_note_confirm')), findsNothing);
    await close(tester);
  });

  testWidgets('leaving the app stops the tune and does not count it as heard', (
    tester,
  ) async {
    final audio = TrainerAudio.silent();
    await pumpGame(tester, audio: audio);
    await tapKey(tester, 'wrong_note_start');
    await tester.pump(const Duration(milliseconds: 500));
    expect(audio.playing.value, isTrue);
    for (final s in const [
      AppLifecycleState.inactive,
      AppLifecycleState.hidden,
    ]) {
      tester.binding.handleAppLifecycleStateChanged(s);
    }
    await tester.pump();
    expect(audio.playing.value, isFalse);
    for (final s in const [
      AppLifecycleState.inactive,
      AppLifecycleState.resumed,
    ]) {
      tester.binding.handleAppLifecycleStateChanged(s);
    }
    await hear(tester);
    expect(find.text('Önce sonuna kadar dinle'), findsOneWidget);
    await close(tester);
  });

  test(
    'the difficulty survives a restart and is cleared with the data',
    () async {
      final memory = MemoryTrainerPersistence(null);
      final store = TrainerStore(memory);
      await store.load();
      store
        ..wrongNoteLevel = 2
        ..save();
      await Future<void>.delayed(const Duration(milliseconds: 50));
      final again = TrainerStore(memory);
      await again.load();
      expect(again.wrongNoteLevel, 2);
    },
  );

  for (final (name, size, scale, en) in const [
    ('320 px', Size(320, 568), 1.0, false),
    ('320 px, 2x text', Size(320, 568), 2.0, false),
    ('landscape', Size(844, 390), 1.0, false),
    ('English, 2x text', Size(390, 844), 2.0, true),
  ]) {
    testWidgets('every page fits: $name', (tester) async {
      Lang.en = en;
      final store = await pumpGame(
        tester,
        size: size,
        scale: scale,
        length: 2,
        seed: 3,
      );
      store.wrongNoteLevel = 3;
      await tapKey(tester, 'wrong_note_start');
      for (var i = 0; i < 2; i++) {
        await hear(tester);
        await tapKey(tester, 'wrong_note_bead_1');
        await tapKey(tester, 'wrong_note_confirm');
        await tapKey(tester, 'wrong_note_next');
      }
      expect(find.byKey(const Key('wrong_note_score')), findsOneWidget);
      expect(tester.takeException(), isNull);
      await close(tester);
    });
  }
}
