import 'dart:async';
import 'dart:math' as math;
import 'dart:typed_data';
import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:resonia/domain/lang.dart';
import 'package:resonia/domain/learning/measured_exercise.dart';
import 'package:resonia/domain/perception/melodic_dictation.dart';
import 'package:resonia/domain/perception/wrong_note.dart';
import 'package:resonia/trainer/app/scope.dart';
import 'package:resonia/trainer/audio/trainer_audio.dart';
import 'package:resonia/trainer/koro/voice_count.dart';
import 'package:resonia/trainer/koro/wrong_note_screen.dart';
import 'package:resonia/trainer/learn/dictation_pages.dart';
import 'package:resonia/trainer/ui/bead_scene.dart';
import 'package:resonia/trainer/ui/jelly_stage.dart';
import 'package:resonia/trainer/ui/note_scene.dart';

import '../support/fake_clip_player.dart';
import '../support/tour_fonts.dart';
import 'trainer_app_test.dart' show memoryStore;

// TEMA-01, fourth step: the beads follow the melody but must not show how it
// goes before the answer is given, and the page must not move when it is.

final _boundary = GlobalKey();

Future<void> _show(
  WidgetTester tester,
  Widget page, {
  Size size = const Size(390, 844),
  bool reduced = false,
}) async {
  tester.view.physicalSize = size;
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.reset);
  final store = memoryStore({'onboardingDone': true, 'setupDone': true});
  await store.load();
  // An empty page first drops the last question's state.
  await tester.pumpWidget(const SizedBox());
  await tester.pumpWidget(
    RepaintBoundary(
      key: _boundary,
      child: TrainerScope(
        store: store,
        audio: TrainerAudio.silent(),
        child: MaterialApp(
          theme: ThemeData(fontFamily: 'Inter'),
          builder: (context, child) => MediaQuery(
            data: MediaQuery.of(context).copyWith(disableAnimations: reduced),
            child: child!,
          ),
          home: page,
        ),
      ),
    ),
  );
  await tester.pump();
}

Future<void> _run(WidgetTester tester, int ms) async {
  for (var i = 0; i < ms; i += 50) {
    await tester.pump(const Duration(milliseconds: 50));
  }
}

Future<void> _close(WidgetTester tester) async {
  await tester.pumpWidget(const SizedBox());
  await tester.pump(const Duration(seconds: 2));
}

Future<Uint8List> _pixels(WidgetTester tester) async {
  final render =
      _boundary.currentContext!.findRenderObject()! as RenderRepaintBoundary;
  return (await tester.runAsync(() async {
    final image = await render.toImage();
    final data = await image.toByteData(format: ui.ImageByteFormat.rawRgba);
    image.dispose();
    return data!.buffer.asUint8List();
  }))!;
}

Future<void> _tap(WidgetTester tester, String key) async {
  final f = find.byKey(Key(key));
  await tester.ensureVisible(f);
  await tester.pump();
  await tester.tap(f);
  await tester.pump();
}

BeadScene _beads(WidgetTester tester) =>
    tester.widget<BeadScene>(find.byType(BeadScene));

Widget _dictation(
  MelodicDictationLevel level,
  int seed,
  FakeClipPlayer player,
) => MelodicDictationPage(
  key: ValueKey(seed),
  level: level,
  title: 'Ezgi diktesi',
  player: player,
  isClean: MelodicDictationMeasuredExercise(level).isClean,
  random: math.Random(seed),
);

void main() {
  final lang = Lang.en;
  setUpAll(loadTourFonts);
  setUp(() => Lang.en = false);
  tearDown(() => Lang.en = lang);

  for (final level in [
    melodicDictationLevels.first,
    melodicDictationLevels.last,
  ]) {
    testWidgets('dictation of ${level.exerciseId}: the page looks the same '
        'whatever the melody is', (tester) async {
      final frames = <String, List<Uint8List>>{};
      for (var seed = 1; seed < 60 && frames.length < 3; seed++) {
        final round = MelodicDictationRound.generate(level, math.Random(seed));
        final melody = round.melodies.first;
        // The key is told, so only melodies of one key may look alike.
        if (round.key != level.keys.first || frames.containsKey('$melody')) {
          continue;
        }
        final player = FakeClipPlayer()..end = Completer<void>();
        await _show(tester, _dictation(level, seed, player));
        final seen = [await _pixels(tester)];
        await _tap(tester, 'dictation_listen');
        for (var i = 0; i < 10; i++) {
          await _run(tester, 300);
          seen.add(await _pixels(tester));
        }
        player.end.complete();
        await _run(tester, 9000);
        seen.add(await _pixels(tester));
        frames['$melody'] = seen;
      }
      expect(frames, hasLength(3));
      final first = frames.values.first;
      // The frames differ among themselves: the picture is not just empty.
      expect(first[0], isNot(orderedEquals(first[2])));
      for (final other in frames.values.skip(1)) {
        for (final (i, frame) in other.indexed) {
          expect(
            frame.indexed.every((p) => p.$2 == first[i][p.$1]),
            isTrue,
            reason: 'frame $i of ${frames.keys}',
          );
        }
      }
      await _close(tester);
    });
  }

  testWidgets('the game looks the same whichever note was changed', (
    tester,
  ) async {
    // Rounds that open with the same tune but another note changed.
    WrongNoteQuestion opening(int seed) =>
        buildWrongNoteRound(0, math.Random(seed)).first;
    final title = opening(1).tune.title;
    final seeds = <int, int>{};
    for (var seed = 1; seed < 400 && seeds.length < 3; seed++) {
      final q = opening(seed);
      if (q.tune.title == title) seeds.putIfAbsent(q.wrongIndex, () => seed);
    }
    expect(seeds, hasLength(3));

    List<Uint8List>? first;
    for (final MapEntry(key: wrong, value: seed) in seeds.entries) {
      await _show(
        tester,
        WrongNoteScreen(
          key: ValueKey(seed),
          random: math.Random(seed),
          length: 2,
        ),
      );
      await _tap(tester, 'wrong_note_start');
      final seen = <Uint8List>[];
      for (var i = 0; i < 12; i++) {
        await _run(tester, 350);
        seen.add(await _pixels(tester));
      }
      await _run(tester, 15000);
      seen.add(await _pixels(tester));
      // Nor does a pick say anything before it is confirmed.
      await _tap(tester, 'wrong_note_bead_1');
      await _run(tester, 400);
      seen.add(await _pixels(tester));
      first ??= seen;
      expect(first[0], isNot(orderedEquals(first[3])));
      for (final (i, frame) in seen.indexed) {
        expect(
          frame.indexed.every((p) => p.$2 == first![i][p.$1]),
          isTrue,
          reason: 'frame $i, note $wrong changed',
        );
      }
    }
    await _close(tester);
  });

  testWidgets('one closed lantern hides how many voices there are', (
    tester,
  ) async {
    final frames = <int, List<Uint8List>>{};
    for (var seed = 1; seed < 40 && frames.length < 3; seed++) {
      final voices = 2 + math.Random(seed).nextInt(3);
      if (frames.containsKey(voices)) continue;
      await _show(
        tester,
        VoiceCountScreen(
          key: ValueKey(seed),
          random: math.Random(seed),
          length: 3,
        ),
      );
      final seen = <Uint8List>[];
      for (var i = 0; i < 6; i++) {
        await _run(tester, 200);
        seen.add(await _pixels(tester));
      }
      await _run(tester, 9000);
      seen.add(await _pixels(tester));
      frames[voices] = seen;
      expect(tester.widget<NoteScene>(find.byType(NoteScene)).count, 1);
      await _tap(tester, 'voices_$voices');
      expect(
        tester.widget<NoteScene>(find.byType(NoteScene)).heights,
        hasLength(voices),
      );
      await _close(tester);
    }
    expect(frames.keys.toSet(), {2, 3, 4});
    final first = frames.values.first;
    for (final other in frames.values.skip(1)) {
      for (final (i, frame) in other.indexed) {
        expect(
          frame.indexed.every((p) => p.$2 == first[i][p.$1]),
          isTrue,
          reason: 'frame $i',
        );
      }
    }
  });

  testWidgets('a bead lights when its own note starts', (tester) async {
    final scene = SizedBox(
      width: 340,
      height: 200,
      child: BeadScene(
        beads: [for (var i = 0; i < 4; i++) Bead(spoken: '$i')],
        onsets: const [0, 0.7, 1.4, 2.8],
        sound: 1,
      ),
    );
    await _show(tester, Center(child: scene));
    final playing = tester.state<BeadSceneState>(find.byType(BeadScene));
    // Milliseconds into the sound, and the bead that must be lit by then.
    var at = 0;
    for (final (ms, bead) in const [
      (300, 0),
      (650, 0),
      (900, 1),
      (1600, 2),
      (2700, 2),
      (3000, 3),
    ]) {
      await _run(tester, ms - at);
      at = ms;
      expect(playing.lit.$1, {bead}, reason: '$ms ms');
    }
    await _close(tester);
  });

  testWidgets('beads that are the answer are their own, finger-wide buttons', (
    tester,
  ) async {
    for (final width in const [320.0, 390.0]) {
      for (var n = 3; n <= 20; n++) {
        final tapped = <int>[];
        final stage = width - 32;
        await _show(
          tester,
          Center(
            child: SizedBox(
              width: stage,
              height: BeadScene.heightFor(stage, n),
              child: BeadScene(
                beads: [for (var i = 0; i < n; i++) Bead(spoken: 'ses $i')],
                keyOf: (i) => Key('b$i'),
                onTap: tapped.add,
              ),
            ),
          ),
          size: Size(width, 640),
        );
        final rects = [
          for (var i = 0; i < n; i++) tester.getRect(find.byKey(Key('b$i'))),
        ];
        for (final (i, r) in rects.indexed) {
          expect(r.width, greaterThanOrEqualTo(45.9), reason: '$n beads');
          expect(r.height, greaterThanOrEqualTo(45.9), reason: '$n beads');
          expect(find.semantics.byLabel('ses $i'), findsOne);
          for (final other in rects.skip(i + 1)) {
            expect(r.deflate(0.01).overlaps(other), isFalse);
          }
          await tester.tapAt(r.center);
        }
        expect(tapped, [for (var i = 0; i < n; i++) i]);
      }
    }
    await _close(tester);
  });

  for (final size in const [Size(390, 844), Size(320, 640)]) {
    testWidgets('checking a dictation moves nothing: $size', (tester) async {
      final level = melodicDictationLevels.first;
      final round = MelodicDictationRound.generate(level, math.Random(4));
      final player = FakeClipPlayer()..end.complete();
      await _show(tester, _dictation(level, 4, player), size: size);
      await _tap(tester, 'dictation_listen');
      await _run(tester, 400);
      final box = tester.getRect(find.byKey(const Key('dictation_piano')));
      for (var i = 1; i < round.melodies.first.length; i++) {
        // The first note again: never the melody.
        await tester.tapAt(Offset(box.left + box.width / 14, box.bottom - 12));
        await tester.pump();
      }
      Size stage() => tester.getSize(find.byType(JellyStage));
      Rect bar(String key) => tester.getRect(find.byKey(Key(key)));
      final before = (stage(), bar('dictation_check'));
      await _tap(tester, 'dictation_check');
      await _run(tester, 1500);
      expect((stage(), bar('dictation_next')), before);
      expect(find.byKey(const Key('compare_chosen')), findsOneWidget);
      expect(tester.takeException(), isNull);
      await _close(tester);
    });

    testWidgets('answering the game moves nothing: $size', (tester) async {
      await _show(
        tester,
        WrongNoteScreen(random: math.Random(1), length: 2),
        size: size,
      );
      final q = buildWrongNoteRound(0, math.Random(1)).first;
      await _tap(tester, 'wrong_note_start');
      await _run(tester, 15000);
      await _tap(tester, 'wrong_note_bead_${q.wrongIndex == 0 ? 2 : 1}');
      Size stage() => tester.getSize(find.byType(JellyStage));
      Rect bar(String key) => tester.getRect(find.byKey(Key(key)));
      final before = (stage(), bar('wrong_note_confirm'));
      await _tap(tester, 'wrong_note_confirm');
      await _run(tester, 1500);
      expect((stage(), bar('wrong_note_next')), before);
      final scene = _beads(tester);
      expect(scene.shaped, isTrue);
      expect(
        [
          for (final (i, b) in scene.beads.indexed)
            if (b.ghost != null) i,
        ],
        [q.wrongIndex],
      );
      expect(tester.takeException(), isNull);
      await _close(tester);
    });
  }

  testWidgets('at rest, and with reduced motion, no frame is asked for', (
    tester,
  ) async {
    for (final reduced in [false, true]) {
      final player = FakeClipPlayer()..end.complete();
      await _show(
        tester,
        _dictation(melodicDictationLevels.first, 4, player),
        reduced: reduced,
      );
      await _tap(tester, 'dictation_listen');
      if (reduced) {
        final state = tester.state<BeadSceneState>(find.byType(BeadScene));
        await _run(tester, 100);
        expect(state.lifts, state.goals, reason: 'nothing swings');
      }
      await _run(tester, 9000);
      expect(tester.binding.hasScheduledFrame, isFalse);
    }
    await _close(tester);
  });
}
