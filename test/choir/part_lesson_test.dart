// KORO-JOLE-01 J1: the part lessons with sound, and the jelly stair they
// share with the sung warm-up. Notes must fit the part and come from the
// piano recordings; the singer's turn is silent; nothing is measured.
import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:resonia/choir/app/part_lesson_screen.dart';
import 'package:resonia/choir/domain/choir.dart';
import 'package:resonia/choir/domain/choir_warm_ups.dart';
import 'package:resonia/choir/domain/guided_blocks.dart';
import 'package:resonia/choir/domain/part_lessons.dart';
import 'package:resonia/domain/audio/audio_capture.dart';
import 'package:resonia/domain/lang.dart';
import 'package:resonia/infrastructure/audio/pcm16_wav.dart';
import 'package:resonia/trainer/app/scope.dart';
import 'package:resonia/trainer/audio/piano_notes.dart';
import 'package:resonia/trainer/audio/piano_sampler.dart';
import 'package:resonia/trainer/audio/synth.dart';
import 'package:resonia/trainer/audio/trainer_audio.dart';
import 'package:resonia/trainer/audio/ui_sounds.dart';
import 'package:resonia/trainer/domain/trainers.dart';
import 'package:resonia/trainer/prepare/stair_scene.dart';
import 'package:resonia/trainer/prepare/sung_pattern.dart';
import 'package:resonia/trainer/ui/kit.dart';

import '../trainer/trainer_app_test.dart' show memoryStore;

class _Player implements ReferenceClipPlayer {
  Completer<void>? playing;

  /// Holds back the start of the sound.
  Completer<void>? gate;
  @override
  Future<PlaybackHandle> playWav(List<int> wavBytes) async {
    final end = playing = Completer<void>();
    await gate?.future;
    return PlaybackHandle(end.future);
  }

  @override
  Future<void> stop() async {
    if (playing case final p? when !p.isCompleted) p.complete();
  }

  @override
  Future<void> close() => stop();
}

class _Audio extends TrainerAudio {
  _Audio(_Player player) : super(player: player, ui: UiSounds.silent()) {
    timbre = Timbre.sine;
  }

  /// The notes of every sound asked for.
  final asked = <List<int>>[];
  final piano = <bool>[];
  @override
  Future<Pcm16Wav> render(
    SoundSpec spec, {
    bool evenLevels = false,
    bool recordedPiano = false,
  }) async {
    asked.add([for (final e in spec.events) e.midiNotes.single]);
    piano.add(recordedPiano);
    return super.render(spec, evenLevels: evenLevels);
  }
}

Finder _key(String k) => find.byKey(Key(k));

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  tearDown(() => Lang.use('tr'));

  (int, int) own(ChoirPart p) => (p.voice.low, p.voice.high);

  group('notes', () {
    test('every step has a pattern; the lesson belongs to the part group', () {
      for (final part in ChoirPart.values) {
        final block = partBlock(part);
        expect(block.area, BlockArea.part);
        final all = partExercises(part);
        expect(
          [for (final e in all) e.step.id],
          [for (final s in block.steps) s.id],
        );
        for (final e in all) {
          final p = e.pattern;
          expect(p.steps.reduce((a, b) => a < b ? a : b), 0, reason: p.id);
          if (p.syllables.isNotEmpty) {
            expect(p.syllables, hasLength(p.steps.length), reason: p.id);
          }
        }
      }
    });

    test('keys stay inside the part and the recordings', () {
      for (final part in ChoirPart.values) {
        for (final e in partExercises(part)) {
          for (final range in [
            own(part),
            (50, 59), // The narrowest range that counts as measured.
            (28, 45), // Partly and wholly outside the recordings.
            (76, 90),
            (90, 96),
          ]) {
            final keys = partKeys(e, part, range);
            final why = '${e.pattern.id} $range';
            expect(keys, hasLength(2), reason: why);
            expect((keys[1] - keys[0]).abs(), 1, reason: why);
            // Too narrow for the pattern: the part's own range counts.
            bool within((int, int) r) =>
                keys.every((k) => k >= r.$1 && k + e.pattern.span <= r.$2);
            expect(within(range) || within(own(part)), isTrue, reason: why);
            expect(within(recordedNotes), isTrue, reason: why);
          }
        }
      }
    });

    test('each part sings in its own octave', () {
      int first(ChoirPart p) => partKeys(partExercises(p)[0], p, own(p))[0];
      expect(first(ChoirPart.soprano), 67);
      expect(first(ChoirPart.alto), 62);
      expect(first(ChoirPart.tenor), inInclusiveRange(60, 68));
      expect(first(ChoirPart.bass), 49);
    });

    test('every lesson renders from the piano recordings', () async {
      final sampler = PianoSampler(PianoNoteBank());
      for (final part in ChoirPart.values) {
        for (final e in partExercises(part)) {
          for (final k in partKeys(e, part, own(part))) {
            final spec = sungKeySpec(e.pattern, k);
            expect(
              await sampler.render(spec, evenLevels: true),
              isNotNull,
              reason: '${e.pattern.id} $k',
            );
          }
        }
      }
    });

    test('a slide is given one note and sung for its whole length', () {
      final p = partExercises(ChoirPart.alto)[1].pattern;
      expect(p.glide, isTrue);
      expect(sungKeySpec(p, 60).events.single.midiNotes, [60]);
      expect(sungKeySpec(p, 60).durationSeconds, lessThan(1.5));
      expect(sungBackSpec(p, 60).durationSeconds, sungKeySeconds(p));
      expect(sungKeySeconds(p), greaterThan(3));
    });
  });

  Future<(_Player, TrainerAudio)> open(
    WidgetTester tester,
    ChoirPart part, {
    ChoirPart? myPart,
    bool silent = false,
    double text = 1,
    String range = '',
    Stream<void>? interruptions,
  }) async {
    final store = memoryStore(range.isEmpty ? {} : {'koroRange': range});
    await store.load();
    final player = _Player();
    final audio = silent ? TrainerAudio.silent() : _Audio(player);
    await tester.pumpWidget(
      TrainerScope(
        store: store,
        audio: audio,
        liveAudio: false,
        child: MaterialApp(
          theme: trainerTheme(),
          builder: (context, child) => MediaQuery(
            data: MediaQuery.of(
              context,
            ).copyWith(textScaler: TextScaler.linear(text)),
            child: child!,
          ),
          home: PartLessonScreen(
            part: part,
            myPart: myPart,
            interruptions: interruptions,
          ),
        ),
      ),
    );
    await tester.pump();
    return (player, audio);
  }

  Future<void> tap(WidgetTester tester, String k) async {
    await tester.ensureVisible(_key(k));
    await tester.pump();
    await tester.tap(_key(k));
    await tester.pump();
  }

  Future<void> ended(WidgetTester tester, _Player player) async {
    player.playing!.complete();
    await tester.pump();
    await tester.pump();
  }

  Future<void> seconds(WidgetTester tester, double s) async {
    for (var i = 0; i < s * 10; i++) {
      await tester.pump(const Duration(milliseconds: 100));
    }
  }

  StairScene scene(WidgetTester tester) =>
      tester.widget<StairScene>(find.byType(StairScene));
  String status(WidgetTester tester) =>
      tester.widget<Text>(_key('part_status')).data!;

  testWidgets('listen, sing, two keys, next step, the end', (tester) async {
    final (player, audio) = await open(tester, ChoirPart.soprano);
    final heard = (audio as _Audio).asked;
    expect(_key('part_lesson_draft'), findsOneWidget);
    expect(find.text('Mikrofon kapalı'), findsOneWidget);
    expect(find.textContaining('zorlanma varsa dur'), findsOneWidget);
    final all = partExercises(ChoirPart.soprano);
    await tap(tester, 'part_step_sop-vowels');
    for (final (i, e) in all.indexed) {
      expect(_key('part_sung_${e.step.id}'), findsOneWidget);
      expect(find.textContaining('zorlanma varsa dur'), findsOneWidget);
      final before = heard.length;
      await tap(tester, 'part_start');
      for (final root in partKeys(e, ChoirPart.soprano, (60, 81))) {
        await tester.pump();
        expect(status(tester), 'Dinle');
        expect(scene(tester).mode, StairMode.listen);
        // Its own notes sound: no touching over them.
        expect(scene(tester).onTouch, isNull);
        expect(heard.last, [for (final s in e.pattern.steps) root + s]);
        await ended(tester, player);
        expect(status(tester), 'Şimdi sen söyle');
        expect(scene(tester).mode, StairMode.sing);
        final asked = heard.length;
        await seconds(tester, turnSeconds + sungKeySeconds(e.pattern));
        // The singer's turn is silent.
        expect(heard, hasLength(asked));
        await seconds(tester, breathBetweenKeys + 0.3);
      }
      expect(heard, hasLength(before + 2));
      expect(status(tester), 'Bu adım bitti');
      expect(find.text('Ölçüm yapılmadı.'), findsOneWidget);
      if (i < 2) await tap(tester, 'part_next');
    }
    expect(audio.piano, everyElement(isTrue));
    expect(find.text('Dersi bitir'), findsOneWidget);
    // Once more starts the same step again.
    await tap(tester, 'part_again');
    expect(status(tester), 'Dinle');
    await tester.pumpWidget(const SizedBox());
    await tester.pump(const Duration(seconds: 20));
  });

  testWidgets('the ball waits for the sound, not for its preparation', (
    tester,
  ) async {
    final (player, _) = await open(tester, ChoirPart.bass);
    await tap(tester, 'part_step_bass-fall');
    player.gate = Completer<void>();
    await tap(tester, 'part_start');
    await seconds(tester, 1);
    expect(scene(tester).seconds, isNull);
    player.gate!.complete();
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 100));
    expect(scene(tester).seconds, lessThan(0.15));
    await tester.pumpWidget(const SizedBox());
  });

  testWidgets('no sound or a call waits for a tap; back closes the step', (
    tester,
  ) async {
    await open(tester, ChoirPart.tenor, silent: true);
    await tap(tester, 'part_step_ten-down');
    await tap(tester, 'part_start');
    await seconds(tester, 20);
    expect(status(tester), 'Ses durdu');
    expect(find.text('Devam et'), findsOneWidget);
    await tester.pumpWidget(const SizedBox());

    final calls = StreamController<void>.broadcast();
    addTearDown(calls.close);
    final (_, audio) = await open(
      tester,
      ChoirPart.tenor,
      interruptions: calls.stream,
    );
    await tap(tester, 'part_step_ten-light');
    await tap(tester, 'part_start');
    calls.add(null);
    await tester.pump();
    await tester.pump();
    expect(audio.playing.value, isFalse);
    expect(status(tester), 'Ses durdu');
    await seconds(tester, 20);
    expect((audio as _Audio).asked, hasLength(1));
    await tester.binding.handlePopRoute();
    await tester.pump();
    expect(_key('part_lesson_overview'), findsOneWidget);
  });

  testWidgets('a touched jelly sounds its note; a touched part its octave', (
    tester,
  ) async {
    final (player, audio) = await open(tester, ChoirPart.bass);
    final heard = (audio as _Audio).asked;
    await tester.tap(_key('part_jelly_tenor'));
    await tester.pump();
    expect(heard.single, [easyRoot(own(ChoirPart.tenor))]);
    expect(_key('part_step_ten-light'), findsOneWidget);
    await tap(tester, 'part_jelly_bass');
    await tap(tester, 'part_step_bass-fall');
    final box = tester.getRect(find.byType(StairScene));
    await tester.tapAt(Offset(box.left + 30, box.bottom - 80));
    await tester.pump();
    final e = partExercises(ChoirPart.bass)[0];
    final root = partKeys(e, ChoirPart.bass, own(ChoirPart.bass))[0];
    expect(heard.last, [root + 7]);
    expect(audio.piano, everyElement(isTrue));
    await player.stop();
    await tester.pumpAndSettle();
  });

  testWidgets('my measured range counts in my part only', (tester) async {
    final (_, audio) = await open(
      tester,
      ChoirPart.alto,
      myPart: ChoirPart.alto,
      range: '55-67',
    );
    await tester.tap(_key('part_jelly_soprano'));
    await tester.pump();
    await tester.tap(_key('part_jelly_alto'));
    await tester.pump();
    expect((audio as _Audio).asked, [
      [easyRoot(own(ChoirPart.soprano))],
      [easyRoot((55, 67))],
    ]);
  });

  group('stair', () {
    Widget stair(
      SungPattern p, {
      StairMode mode = StairMode.idle,
      double? at,
      bool reduced = false,
    }) => MaterialApp(
      home: MediaQuery(
        data: MediaQueryData(disableAnimations: reduced),
        child: StairScene(pattern: p, mode: mode, seconds: at),
      ),
    );

    testWidgets('draws every pattern in every state and comes to rest', (
      tester,
    ) async {
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.reset);
      final all = [
        for (final part in ChoirPart.values)
          for (final e in partExercises(part)) e.pattern,
        for (final w in singerWarmUps)
          for (final s in w.steps)
            if (s is SungStep) s.pattern,
        silentNumber,
      ];
      for (final size in const [Size(288, 230), Size(360, 420)]) {
        tester.view.physicalSize = size;
        for (final p in all) {
          for (final mode in StairMode.values) {
            for (final at in [null, 0.0, 0.7, sungKeySeconds(p)]) {
              await tester.pumpWidget(stair(p, mode: mode, at: at));
              await tester.pump(const Duration(milliseconds: 40));
              expect(tester.takeException(), isNull, reason: p.id);
            }
          }
          await tester.pumpWidget(stair(p));
          await tester.pumpAndSettle();
        }
      }
    });

    testWidgets('a key played again starts the stair again', (tester) async {
      (int, bool) at() =>
          StairScene.positionOf(tester.state(find.byType(StairScene)));
      Future<void> show(double? seconds, {int silent = 4}) => tester.pumpWidget(
        stair(
          silentNumber.withSilentStep(silent),
          mode: StairMode.listen,
          at: seconds,
        ),
      );
      await show(null);
      await show(0.1);
      await show(silentNumber.stride * 4 + 0.2);
      expect(at(), (4, false));
      // Another silent number: stopped, prepared, from the first note.
      await show(null, silent: 5);
      expect(at().$1, -1);
      await show(0.1, silent: 5);
      expect(at(), (0, false));
      // The same one again.
      await show(null, silent: 5);
      expect(at(), (0, true));
      await show(0.1, silent: 5);
      expect(at(), (0, false));
      await tester.pumpWidget(const SizedBox());
    });

    testWidgets('after a slide the ring stays at its end', (tester) async {
      final p = partExercises(ChoirPart.alto)[1].pattern;
      await tester.pumpWidget(stair(p, mode: StairMode.sing));
      expect(
        StairScene.positionOf(tester.state(find.byType(StairScene))).$2,
        isFalse,
      );
      await tester.pumpWidget(stair(p, mode: StairMode.sing, at: 3.5));
      await tester.pumpWidget(stair(p, mode: StairMode.sing));
      expect(
        StairScene.positionOf(tester.state(find.byType(StairScene))).$2,
        isTrue,
      );
      await tester.pumpWidget(const SizedBox());
    });

    testWidgets('reduced motion still shows whose turn it is', (tester) async {
      await tester.pumpWidget(stair(fiveNotes, reduced: true));
      await tester.pumpAndSettle();
      await tester.pumpWidget(
        stair(fiveNotes, mode: StairMode.sing, at: 0.1, reduced: true),
      );
      await tester.pump(const Duration(milliseconds: 50));
      expect(tester.takeException(), isNull);
      await tester.pumpWidget(const SizedBox());
    });

    test('the mouth follows the vowel', () {
      expect(mouthFor('mi'), JellyMouth.i);
      expect(mouthFor('na'), JellyMouth.a);
      expect(mouthFor('o'), JellyMouth.o);
      expect(mouthFor('u'), JellyMouth.u);
      expect(mouthFor('brr'), JellyMouth.trill);
      expect(mouthFor('mmm'), JellyMouth.hum);
      expect(mouthFor('3'), JellyMouth.a);
    });
  });

  for (final lang in ['tr', 'en']) {
    testWidgets('small phone, large text, $lang: nothing overflows', (
      tester,
    ) async {
      Lang.use(lang);
      tester.view.physicalSize = const Size(320, 568);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.reset);
      for (final part in ChoirPart.values) {
        final (player, _) = await open(tester, part, text: 2);
        for (final s in partBlock(part).steps) {
          await tap(tester, 'part_step_${s.id}');
          await tap(tester, 'part_start');
          await ended(tester, player);
          await seconds(tester, 1);
          await tap(tester, 'part_pause');
          expect(tester.takeException(), isNull, reason: s.id);
          await tester.binding.handlePopRoute();
          await tester.pump();
        }
        await tester.pumpWidget(const SizedBox());
        await tester.pump(const Duration(seconds: 10));
      }
    });
  }
}
