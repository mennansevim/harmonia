import 'dart:math' as math;
import 'dart:typed_data';
import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:resonia/domain/lang.dart';
import 'package:resonia/trainer/app/scope.dart';
import 'package:resonia/trainer/audio/trainer_audio.dart';
import 'package:resonia/trainer/domain/curriculum.dart';
import 'package:resonia/trainer/domain/trainers.dart';
import 'package:resonia/trainer/learn/lesson_flow.dart';
import 'package:resonia/trainer/quiz/quiz.dart';
import 'package:resonia/trainer/quiz/quiz_view.dart';
import 'package:resonia/trainer/quiz/sound_scene.dart';
import 'package:resonia/trainer/ui/answer_tiles.dart';
import 'package:resonia/trainer/ui/jelly_stage.dart';
import 'package:resonia/trainer/ui/note_scene.dart';

import 'trainer_app_test.dart' show memoryStore;

// TEMA-01, third step: the question's stage follows the sound but must not
// show the answer before it is given, and must not move when it is.

const _pools = {
  TrainerKind.pitch: ['0', '2', '4', '5', '7'],
  TrainerKind.interval: ['m2', 'M3', 'P5', 'P8'],
  TrainerKind.chord: ['maj', 'min', 'dim', 'dom7'],
  TrainerKind.scale: ['major', 'natural_minor', 'pentatonic_major'],
  TrainerKind.progression: ['I-IV-V-I', 'I-V-vi-IV', 'I-vi-IV-V'],
};

final _boundary = GlobalKey();

QuizGenerator _gen(TrainerKind kind, {int seed = 1, bool tonal = false}) =>
    QuizGenerator(
      QuizConfig(trainer: kind, pool: _pools[kind]!, tonal: tonal),
      random: math.Random(seed),
    );

Future<TrainerAudio> _pump(
  WidgetTester tester,
  List<QuizQuestion> questions, {
  bool lesson = true,
  int? limit,
  Size size = const Size(390, 844),
  bool reduced = false,
}) async {
  tester.view.physicalSize = size;
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.reset);
  final store = memoryStore({'onboardingDone': true, 'setupDone': true});
  await store.load();
  final audio = TrainerAudio.silent();
  // An empty page first drops the last question's state.
  await tester.pumpWidget(const SizedBox());
  await tester.pumpWidget(
    RepaintBoundary(
      key: _boundary,
      child: TrainerScope(
        store: store,
        audio: audio,
        child: MaterialApp(
          builder: (context, child) => MediaQuery(
            data: MediaQuery.of(context).copyWith(disableAnimations: reduced),
            child: child!,
          ),
          home: QuizView(
            title: 'x',
            questions: questions,
            forceHints: lesson,
            timeLimitSeconds: limit,
            onFinished: (_) {},
          ),
        ),
      ),
    ),
  );
  return audio;
}

Future<void> _run(WidgetTester tester, int ms) async {
  for (var i = 0; i < ms; i += 50) {
    await tester.pump(const Duration(milliseconds: 50));
  }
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

NoteScene _scene(WidgetTester tester) =>
    tester.widget<NoteScene>(find.byType(NoteScene));

/// One "what is this?" per answer of the pool.
Map<String, QuizQuestion> _byAnswer(TrainerKind kind, {bool tonal = false}) {
  final out = <String, QuizQuestion>{};
  for (var seed = 0; seed < 200 && out.length < 3; seed++) {
    final q = _gen(kind, seed: seed, tonal: tonal).identify();
    out.putIfAbsent(q.answer, () => q);
  }
  expect(out.length, 3);
  return out;
}

void main() {
  final lang = Lang.en;
  setUp(() => Lang.en = false);
  tearDown(() => Lang.en = lang);

  for (final (kind, tonal) in [
    for (final k in TrainerKind.values) (k, false),
    (TrainerKind.pitch, true),
  ]) {
    final name = '${kind.name}${tonal ? ' in a key' : ''}';
    testWidgets('$name: the page looks the same whatever the answer is', (
      tester,
    ) async {
      final frames = <String, List<Uint8List>>{};
      for (final MapEntry(key: answer, value: q) in _byAnswer(
        kind,
        tonal: tonal,
      ).entries) {
        await _pump(tester, [q]);
        final seen = <Uint8List>[];
        for (var i = 0; i < 12; i++) {
          await tester.pump(const Duration(milliseconds: 50));
          if (i.isOdd) seen.add(await _pixels(tester));
        }
        // Long after the sound: at rest.
        await _run(tester, 9000);
        seen.add(await _pixels(tester));
        frames[answer] = seen;
        await tester.pumpWidget(const SizedBox());
      }
      final first = frames.values.first;
      for (final MapEntry(key: answer, value: other) in frames.entries) {
        for (var i = 0; i < first.length; i++) {
          expect(other[i], first[i], reason: '$answer, frame $i');
        }
      }
    });
  }

  testWidgets('yes/no: the page does not tell what was played', (tester) async {
    for (final kind in TrainerKind.values) {
      final target = _pools[kind]!.first;
      final byAnswer = <String, QuizQuestion>{};
      for (var seed = 0; seed < 60; seed++) {
        final q = _gen(kind, seed: seed).yesNo(target: target);
        byAnswer.putIfAbsent(q.answer, () => q);
      }
      expect(byAnswer.length, greaterThan(1));
      Uint8List? first;
      for (final q in byAnswer.values) {
        await _pump(tester, [q]);
        await _run(tester, 9000);
        final now = await _pixels(tester);
        first ??= now;
        expect(now, first, reason: '${kind.name}: ${q.answer}');
      }
    }
    await tester.pumpWidget(const SizedBox());
  });

  testWidgets('"which one": the offered sounds hang level and unnamed', (
    tester,
  ) async {
    for (final kind in TrainerKind.values) {
      final q = _gen(kind).find(choices: 3);
      await _pump(tester, [q]);
      expect(_scene(tester).count, 1);
      await tester.tap(find.byKey(const Key('quiz_find_reference')));
      await _run(tester, 9000);
      final scene = _scene(tester);
      expect(scene.count, 3, reason: kind.name);
      expect(scene.heights, isNull);
      expect(scene.focus, isNull);
      expect(scene.names, ['A', 'B', 'C']);
      expect(scene.mood, NoteMood.waiting);
    }
    await tester.pumpWidget(const SizedBox());
  });

  test('every lantern lights when its own note starts', () {
    for (final kind in TrainerKind.values) {
      for (final id in _pools[kind]!) {
        final spec = SoundFactory(math.Random(4)).item(kind, id);
        final scene =
            SoundScene(
                  kind: kind,
                  spec: spec,
                  shown: id,
                  ladder: _pools[kind]!,
                  nameOf: (id) => id,
                ).build(_NoContext())
                as NoteScene;
        final lit = [for (final o in scene.onsets) ?o];
        expect(lit, switch (kind) {
          TrainerKind.pitch => [spec.events.last.startSeconds],
          TrainerKind.chord => List.filled(
            spec.events.single.midiNotes.length,
            0,
          ),
          _ => [for (final e in spec.events) e.startSeconds],
        }, reason: '${kind.name} $id');
        // Higher note, higher lantern.
        if (kind == TrainerKind.scale || kind == TrainerKind.interval) {
          final heights = scene.heights!;
          for (var i = 1; i < heights.length; i++) {
            expect(heights[i], greaterThan(heights[i - 1]), reason: id);
          }
        }
      }
    }
  });

  testWidgets('a miss moves neither the stage, the answers nor the button', (
    tester,
  ) async {
    for (final size in const [Size(390, 844), Size(375, 667)]) {
      for (final kind in TrainerKind.values) {
        final q = _byAnswer(kind).values.first;
        await _pump(tester, [q, q], size: size);
        await _run(tester, 9000);
        final stage = find.byType(JellyStage);
        final answers = find.byWidgetPredicate(
          (w) => w is AnswerTiles || w is PianoAnswer,
        );
        final before = [tester.getRect(stage), tester.getRect(answers)];
        final bottom = tester.getRect(find.byKey(const Key('quiz_play'))).top;
        final wrong = q.options.firstWhere((o) => o != q.answer);
        final tile = find.byKey(Key('quiz_option_$wrong'));
        await tester.tap(
          tile.evaluate().isNotEmpty
              ? tile
              : find.bySemanticsLabel(itemLabel(kind, wrong)).first,
        );
        await _run(tester, 600);
        expect(find.byKey(const Key('quiz_review')), findsOneWidget);
        expect(find.byKey(const Key('quiz_feel')), findsOneWidget);
        expect(
          [tester.getRect(stage), tester.getRect(answers)],
          before,
          reason: '${kind.name} $size',
        );
        expect(tester.getRect(find.byKey(const Key('quiz_next'))).top, bottom);
      }
    }
    await tester.pumpWidget(const SizedBox());
  });

  for (final kind in TrainerKind.values) {
    testWidgets('${kind.name}: the lesson with the most sounds fits', (
      tester,
    ) async {
      List<String> sounds(LessonNode n) =>
          n.newItems.isEmpty ? n.items : n.newItems;
      final node = trainerPaths[kind]!.nodes
          .where((n) => n.kind == NodeKind.lesson)
          .reduce((a, b) => sounds(b).length > sounds(a).length ? b : a);
      expect(sounds(node).length, greaterThan(8));
      addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
      for (final (size, scale) in const [
        (Size(390, 844), 1.0),
        (Size(320, 568), 1.0),
        (Size(320, 568), 2.0),
      ]) {
        tester.platformDispatcher.textScaleFactorTestValue = scale;
        final store = memoryStore({'onboardingDone': true, 'setupDone': true});
        await store.load();
        tester.view.physicalSize = size;
        tester.view.devicePixelRatio = 1;
        addTearDown(tester.view.reset);
        await tester.pumpWidget(const SizedBox());
        await tester.pumpWidget(
          TrainerScope(
            store: store,
            audio: TrainerAudio.silent(),
            child: MaterialApp(
              home: LessonFlow(node: node, random: math.Random(4)),
            ),
          ),
        );
        await _run(tester, 800);
        expect(tester.takeException(), isNull, reason: '$size x$scale');
        for (final id in sounds(node)) {
          final pill = tester.getRect(find.byKey(Key('lead_play_$id')));
          expect(pill.width, greaterThanOrEqualTo(40), reason: id);
          expect(pill.height, greaterThanOrEqualTo(48), reason: id);
        }
      }
      await tester.pumpWidget(const SizedBox());
      await tester.pump(const Duration(seconds: 6));
    });
  }

  testWidgets('comparing draws the sound that plays, then the right one', (
    tester,
  ) async {
    final q = _byAnswer(TrainerKind.interval).values.first;
    final wrong = q.options.firstWhere((o) => o != q.answer);
    await _pump(tester, [q]);
    await _run(tester, 9000);
    await tester.tap(find.byKey(Key('quiz_option_$wrong')));
    await _run(tester, 600);
    expect(tester.widget<SoundScene>(find.byType(SoundScene)).shown, q.answer);
    await tester.tap(find.byKey(const Key('compare_chosen')));
    await tester.pump(const Duration(milliseconds: 50));
    final scene = tester.widget<SoundScene>(find.byType(SoundScene));
    expect(scene.shown, wrong);
    expect(scene.sound, isNotNull);
    expect(scene.mood, NoteMood.chosen);
    await _run(tester, 9000);
    expect(tester.widget<SoundScene>(find.byType(SoundScene)).shown, q.answer);
  });

  testWidgets('at rest, and with reduced motion, no frame is asked for', (
    tester,
  ) async {
    final q = _byAnswer(TrainerKind.scale).values.first;
    await _pump(tester, [q]);
    await _run(tester, 9000);
    expect(tester.hasRunningAnimations, isFalse);
    expect(tester.binding.transientCallbackCount, 0);
    await _pump(tester, [q], reduced: true);
    await _run(tester, 9000);
    expect(tester.binding.transientCallbackCount, 0);
  });

  testWidgets('the clock stands on the band and stops for the exit question', (
    tester,
  ) async {
    final q = _byAnswer(TrainerKind.interval).values.first;
    await _pump(tester, [q], limit: 10);
    await _run(tester, 4000);
    final clock = find.byKey(const Key('quiz_clock'));
    expect(clock, findsOneWidget);
    String left() =>
        tester.widget<Text>(find.textContaining(RegExp(r'^\d+ sn$'))).data!;
    final before = left();
    expect(before, isNot('10 sn'));
    await tester.tap(find.byTooltip('Geri').first);
    await _run(tester, 15000);
    expect(find.text('Pratik bitsin mi?'), findsOneWidget);
    await tester.tap(find.text('Devam et'));
    await _run(tester, 300);
    expect(left(), before);
    expect(find.textContaining('Süre doldu'), findsNothing);
    await _run(tester, 12000);
    expect(find.text('Süre doldu. Doğrusu: ${_long(q)}'), findsOneWidget);
    await tester.pumpWidget(const SizedBox());
  });
}

String _long(QuizQuestion q) => itemLabel(q.trainer, q.answer, long: true);

/// [SoundScene.build] reads nothing from its context.
class _NoContext extends Fake implements BuildContext {}
