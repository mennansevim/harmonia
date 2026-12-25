import 'dart:math';
import 'dart:typed_data';
import 'dart:ui' as ui;

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:resonia/infrastructure/audio/tone_clip.dart';
import 'package:resonia/application/listen_choice_controller.dart';
import 'package:resonia/application/result_history.dart';
import 'package:resonia/domain/models/exercise_result.dart';
import 'package:resonia/domain/perception/rhythm_dictation.dart';
import 'package:resonia/features/rhythm_imitation/jelly_scene.dart';
import 'package:resonia/trainer/domain/learning_package.dart';
import 'package:resonia/trainer/learn/dictation_pages.dart';
import 'package:resonia/trainer/learn/listen_choice_screen.dart';
import 'package:resonia/trainer/learn/listen_stage.dart';
import 'package:resonia/trainer/learn/package_flow.dart';
import 'package:resonia/trainer/ui/jelly_stage.dart';
import 'package:resonia/trainer/ui/note_scene.dart';

import '../support/fake_clip_player.dart';

// TEMA-01, second step: the stage of "listen, then pick" follows the sound
// but must never show the answer before it is given.

const _kinds = {
  'direction': PackageTask(PackageTaskKind.pitchPair, 'draft-perc-highlow-200'),
  'contour': PackageTask(PackageTaskKind.contour, 'draft-contour-4'),
  'half or whole': PackageTask(PackageTaskKind.stepSize, 'draft-step-size-12'),
  'twelve intervals': PackageTask(
    PackageTaskKind.stepSize,
    'draft-interval-twelve-mixed',
  ),
  'degree': PackageTask(PackageTaskKind.scaleDegree, 'draft-degree-altered'),
  'nine scales': PackageTask(PackageTaskKind.scaleChoice, 'draft-scale-nine'),
  'metre': PackageTask(
    PackageTaskKind.meterChoice,
    'draft-meter-choice-2-4-3-4',
  ),
};

final _boundary = GlobalKey();

Future<void> _pump(WidgetTester tester, Widget child) async {
  tester.view.physicalSize = const Size(390, 844);
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.reset);
  // An empty page first drops the last round's state.
  await tester.pumpWidget(const SizedBox());
  await tester.pumpWidget(
    RepaintBoundary(
      key: _boundary,
      child: MaterialApp(home: child),
    ),
  );
}

Future<void> _run(WidgetTester tester, int ms) async {
  for (var i = 0; i < ms; i += 50) {
    await tester.pump(const Duration(milliseconds: 50));
  }
}

/// The pixels now, only those of [part] if given.
Future<Uint8List> _pixels(WidgetTester tester, {Finder? part}) async {
  final render =
      _boundary.currentContext!.findRenderObject()! as RenderRepaintBoundary;
  final rect = part == null ? null : tester.getRect(part);
  return (await tester.runAsync(() async {
    final image = await render.toImage();
    final data = (await image.toByteData(
      format: ui.ImageByteFormat.rawRgba,
    ))!.buffer.asUint8List();
    final width = image.width;
    image.dispose();
    if (rect == null) return data;
    final out = BytesBuilder();
    for (var y = rect.top.ceil(); y < rect.bottom.floor(); y++) {
      out.add(
        Uint8List.sublistView(
          data,
          (y * width + rect.left.ceil()) * 4,
          (y * width + rect.right.floor()) * 4,
        ),
      );
    }
    return out.takeBytes();
  }))!;
}

/// [inner]'s item as if [option] were its answer.
class _As implements ListenChoiceRound {
  _As(this.inner, this.option);
  final ListenChoiceRound inner;
  final int option;
  @override
  int get length => inner.length;
  @override
  int correctOf(int item) => option;
  @override
  List<int> wavOf(int item) => inner.wavAs(item, option);
  @override
  List<int> wavAs(int item, int o) => inner.wavAs(item, o);
  @override
  ToneClip? clipAs(int item, int o) => inner.clipAs(item, o);
  @override
  List<double> notesOf(int item) => inner.notesAs(item, option);
  @override
  List<double> notesAs(int item, int o) => inner.notesAs(item, o);
  @override
  List<double> onsetsAs(int item, int o) => inner.onsetsAs(item, o);
  @override
  Duration? get answerTime => inner.answerTime;
  @override
  ExerciseResult toResult(
    List<int?> answers,
    List<int> plays, {
    required String sessionId,
    required DateTime createdAt,
    List<bool>? timedOut,
  }) => throw UnimplementedError();
}

ListenChoiceScreen _screen(PackageTask task) =>
    packageExercise(task, title: 'x', history: InMemoryResultHistory())
        as ListenChoiceScreen;

/// Loudness of [wav] (16-bit mono, 48 kHz) between two moments.
double _level(List<int> wav, double from, double to) {
  final data = ByteData.sublistView(Uint8List.fromList(wav), 44);
  var sum = 0.0, n = 0;
  final end = min((to * 48000).round(), data.lengthInBytes ~/ 2);
  for (var i = max(0, (from * 48000).round()); i < end; i++) {
    final v = data.getInt16(i * 2, Endian.little) / 32768;
    sum += v * v;
    n++;
  }
  return n == 0 ? 0 : sqrt(sum / n);
}

void _startsAt(List<int> wav, double at, String reason) {
  final sound = _level(wav, at + 0.01, at + 0.06);
  expect(sound, greaterThan(0.01), reason: '$reason: silent at $at s');
  if (at < 0.02) return;
  expect(
    _level(wav, at - 0.012, at - 0.002),
    lessThan(sound / 4),
    reason: '$reason: already sounding before $at s',
  );
}

void main() {
  tearDown(() {
    packagePlayerOverride = null;
    packageRandomOverride = null;
  });
  setUp(() => packagePlayerOverride = FakeClipPlayer.new);

  for (final MapEntry(key: name, value: task) in _kinds.entries) {
    testWidgets('$name: the stage is the same whatever the answer is', (
      tester,
    ) async {
      final screen = _screen(task);
      final rounds = <ListenChoiceRound>[];
      if (task.kind == PackageTaskKind.meterChoice) {
        // Two items at one tempo, one in each metre.
        final byTempo = <int, Map<int, (MeterListenChoiceRound, int)>>{};
        for (var seed = 0; seed < 40; seed++) {
          final r = MeterListenChoiceRound(Random(seed));
          // Only first items: the scene below draws item 0.
          byTempo.putIfAbsent(r.round.items[0].$2, () => {})[r.correctOf(0)] = (
            r,
            0,
          );
        }
        final both = byTempo.values.firstWhere((m) => m.length == 2);
        rounds.addAll([for (final (r, _) in both.values) r]);
      } else {
        final round = screen.newRound(Random(3));
        rounds.addAll([
          for (var o = 0; o < screen.options.length; o++) _As(round, o),
        ]);
      }
      expect(rounds.length, greaterThan(1));
      List<Uint8List>? first;
      for (final round in rounds) {
        Widget scene(bool sounds) => Center(
          child: SizedBox(
            width: 340,
            height: 300,
            child: ListenStageScene(
              stage: screen.stage,
              round: round,
              item: 0,
              options: [for (final o in screen.options) o.label],
              answered: false,
              chosen: null,
              sounding: sounds ? ListenSound.item : null,
              soundsStarted: sounds ? 1 : 0,
            ),
          ),
        );
        final shots = <Uint8List>[];
        final sounds = ValueNotifier(false);
        await _pump(
          tester,
          ValueListenableBuilder(
            valueListenable: sounds,
            builder: (_, on, _) => scene(on),
          ),
        );
        // Long enough to come to rest: what moves next is the sound's.
        await _run(tester, 6000);
        shots.add(await _pixels(tester));
        sounds.value = true;
        for (final ms in [150, 800, 1200, 1500]) {
          await _run(tester, ms);
          shots.add(await _pixels(tester));
        }
        first ??= shots;
        for (var i = 0; i < shots.length; i++) {
          expect(
            listEquals(shots[i], first[i]),
            isTrue,
            reason: 'moment $i tells answer ${round.correctOf(0)}',
          );
        }
      }
      // The check can see a difference: the sound does move the stage.
      expect(first!.skip(1).any((s) => !listEquals(s, first![0])), isTrue);
      await tester.pumpWidget(const SizedBox());
    });

    testWidgets('$name: the waiting page is the same for every round', (
      tester,
    ) async {
      Uint8List? first;
      final answers = <int>{};
      for (var seed = 1; seed <= 6; seed++) {
        packageRandomOverride = () => Random(seed);
        final screen = _screen(task);
        answers.add(screen.newRound(Random(seed)).correctOf(0));
        await _pump(tester, screen);
        await _run(tester, 100);
        final shot = await _pixels(tester);
        first ??= shot;
        expect(listEquals(shot, first), isTrue, reason: 'seed $seed');
      }
      expect(answers.length, greaterThan(1));
      await tester.pumpWidget(const SizedBox());
    });

    test('$name: the drawing follows the sound as it is rendered', () {
      final screen = _screen(task);
      final round = screen.newRound(Random(5));
      for (var item = 0; item < round.length; item++) {
        for (var o = 0; o < screen.options.length; o++) {
          final wav = round.wavAs(item, o);
          final onsets = round.onsetsAs(item, o);
          expect(onsets, isNotEmpty);
          for (final at in onsets) {
            _startsAt(wav, at, '$name, item $item, option $o');
          }
        }
      }
    });
  }

  for (final level in [
    draftRhythmDictationB1,
    draftRhythmDictationB2,
    draftRhythmDictationB3,
  ]) {
    Widget page(int seed, FakeClipPlayer player) => RhythmDictationPage(
      level: level,
      title: 'Ritim diktesi',
      player: player,
      history: InMemoryResultHistory(),
      isClean: (_) => true,
      random: Random(seed),
    );

    testWidgets('rhythm dictation ${level.exerciseId}: the stage hides it', (
      tester,
    ) async {
      List<Uint8List>? first;
      for (var seed = 1; seed <= 6; seed++) {
        final player = FakeClipPlayer();
        final shots = <Uint8List>[];
        Future<void> shoot() async =>
            shots.add(await _pixels(tester, part: find.byType(JellyStage)));
        await _pump(tester, page(seed, player));
        await _run(tester, 100);
        await shoot();
        await tester.tap(find.byKey(const Key('rhythm_dictation_listen')));
        for (final ms in [150, 2400, 700, 700]) {
          await _run(tester, ms);
          await shoot();
        }
        player.end.complete();
        await _run(tester, 200);
        await shoot();
        first ??= shots;
        for (var i = 0; i < shots.length; i++) {
          expect(
            listEquals(shots[i], first[i]),
            isTrue,
            reason: 'moment $i, seed $seed',
          );
        }
      }
      await tester.pumpWidget(const SizedBox());
    });

    testWidgets('rhythm dictation ${level.exerciseId}: then draws it as it '
        'sounds, rests empty', (tester) async {
      var rests = 0;
      for (var seed = 1; seed <= 8; seed++) {
        final player = FakeClipPlayer()..end.complete();
        final item = RhythmDictationRound.generate(
          level,
          Random(seed),
        ).items.first;
        await _pump(tester, page(seed, player));
        Future<void> tap(String key) async {
          await tester.ensureVisible(find.byKey(Key(key)));
          await tester.pump();
          await tester.tap(find.byKey(Key(key)));
          await tester.pump(const Duration(milliseconds: 100));
        }

        await tap('rhythm_dictation_listen');
        if (level.mode == RhythmDictationMode.choose) {
          await tap('rhythm_dictation_option_${item.answerIndex}');
        } else {
          for (final b in item.measure) {
            await tap('rhythm_box_${b.name}');
          }
          await tap('rhythm_dictation_check');
        }
        final scene = tester.widget<JellyScene>(find.byType(JellyScene));
        final notes = measureNotes(item.measure);
        expect(scene.hidden, isFalse);
        expect(scene.onsetsMs, hasLength(notes.length));
        final wav = renderRhythmMeasure(item.measure);
        for (final ms in scene.onsetsMs) {
          _startsAt(wav, (scene.leadInMs + ms) / 1000, 'seed $seed');
        }
        // What is not a note is left out of the drawing.
        final beat = rhythmDictationBeatSeconds * 1000;
        final drawn = scene.lengthsMs!.reduce((a, b) => a + b) / beat;
        expect(drawn, closeTo(notes.fold(0.0, (a, n) => a + n.$2), 1e-6));
        if (item.measure.contains(RhythmBox.quarterRest)) {
          rests++;
          expect(drawn, lessThan(rhythmMeasureBeats));
        }
      }
      if (level.boxes.contains(RhythmBox.quarterRest)) {
        expect(rests, greaterThan(0));
      }
      await tester.pumpWidget(const SizedBox());
    });
  }

  testWidgets('at rest the stage asks for no more frames', (tester) async {
    for (final task in _kinds.values) {
      final player = FakeClipPlayer();
      packagePlayerOverride = () => player;
      await _pump(tester, _screen(task));
      await _run(tester, 6000);
      expect(tester.binding.hasScheduledFrame, isFalse, reason: 'waiting');
      await tester.tap(find.byKey(const Key('listen_play')));
      await _run(tester, 200);
      player.end.complete();
      await _run(tester, 200);
      await tester.tap(find.byKey(const Key('listen_option_0')));
      await _run(tester, 8000);
      expect(tester.binding.hasScheduledFrame, isFalse, reason: 'answered');
    }
    await tester.pumpWidget(const SizedBox());
  });

  testWidgets('an example is not the item: it lights nothing', (tester) async {
    final player = FakeClipPlayer();
    packagePlayerOverride = () => player;
    await _pump(tester, _screen(_kinds['half or whole']!));
    await _run(tester, 100);
    await tester.tap(find.byKey(const Key('listen_example_0')));
    await _run(tester, 200);
    expect(player.calls, ['play']);
    expect(tester.widget<NoteScene>(find.byType(NoteScene)).sound, isNull);
    player.end.complete();
    await tester.pumpWidget(const SizedBox());
  });
}
