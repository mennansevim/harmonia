// KORO-REF-01 F1: the choir's sung warm-up. Every pattern and key must come
// from the piano recordings and stay in range; the singer's flow runs on by
// itself but never without sound; the conductor's screen moves by hand.
import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:resonia/choir/app/choir_warm_up_screen.dart';
import 'package:resonia/choir/app/rehearsal_warm_up_screen.dart';
import 'package:resonia/choir/domain/choir.dart';
import 'package:resonia/choir/domain/choir_warm_ups.dart';
import 'package:resonia/domain/audio/audio_capture.dart';
import 'package:resonia/domain/lang.dart';
import 'package:resonia/trainer/app/scope.dart';
import 'package:resonia/trainer/audio/piano_notes.dart';
import 'package:resonia/trainer/audio/piano_sampler.dart';
import 'package:resonia/trainer/audio/synth.dart';
import 'package:resonia/trainer/audio/trainer_audio.dart';
import 'package:resonia/trainer/audio/ui_sounds.dart';
import 'package:resonia/infrastructure/audio/pcm16_wav.dart';
import 'package:resonia/trainer/domain/trainers.dart';
import 'package:resonia/trainer/prepare/breath_screen.dart';
import 'package:resonia/trainer/prepare/sung_pattern.dart';
import 'package:resonia/trainer/ui/kit.dart';
import 'package:resonia/trainer/ui/screen_awake.dart';

import '../trainer/trainer_app_test.dart' show memoryStore;

class _Player implements ReferenceClipPlayer {
  Completer<void>? playing;
  var plays = 0;
  @override
  Future<PlaybackHandle> playWav(List<int> wavBytes) async {
    plays++;
    return PlaybackHandle((playing = Completer<void>()).future);
  }

  @override
  Future<void> stop() async {
    if (playing case final p? when !p.isCompleted) p.complete();
  }

  @override
  Future<void> close() => stop();
}

/// Keeps what the screens ask for; the recordings themselves are checked
/// against the real files below, outside the widget clock.
class _Audio extends TrainerAudio {
  _Audio(_Player player) : super(player: player, ui: UiSounds.silent()) {
    timbre = Timbre.sine;
  }
  final piano = <bool>[];
  @override
  Future<Pcm16Wav> render(
    SoundSpec spec, {
    bool evenLevels = false,
    bool recordedPiano = false,
  }) async {
    piano.add(recordedPiano);
    return super.render(spec, evenLevels: evenLevels);
  }
}

Finder _key(String k) => find.byKey(Key(k));

/// Every sung pattern of F1, the silent number in each of its forms.
final _patterns = <SungPattern>{
  for (final w in [...singerWarmUps, rehearsalWarmUp])
    for (final s in w.steps)
      if (s is SungStep) s.pattern,
  fiveNotesShort,
  for (final s in silentChoices.values) silentNumber.withSilentStep(s),
}.toList();

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  tearDown(() => Lang.use('tr'));

  group('keys and sound', () {
    final ranges = <(int, int)>[
      for (final p in ChoirPart.values) (p.voice.low, p.voice.high),
      (53, 69), // No part, no measurement.
      (50, 59), // The narrowest range that counts as measured.
      (60, 69),
      (28, 45), // Below and above what the piano recordings hold.
      (22, 40),
      (70, 88),
      (76, 90),
    ];

    test('every singer key stays in the range and in the recordings', () {
      for (final p in _patterns) {
        for (final range in ranges) {
          final keys = sungKeys(p, range);
          for (final root in keys) {
            expect(rootRecorded(p, root), isTrue, reason: '${p.id} $range');
            for (final e in sungKeySpec(p, root).events) {
              expect(
                e.midiNotes.single,
                inInclusiveRange(range.$1, range.$2),
                reason: '${p.id} $range',
              );
            }
          }
          // A semitone at a time, and back to where it began.
          for (var i = 1; i < keys.length; i++) {
            expect((keys[i] - keys[i - 1]).abs(), 1);
          }
          if (keys.isNotEmpty) expect(keys.last, keys.first);
        }
        for (final part in ChoirPart.values) {
          final v = part.voice;
          expect(sungKeys(p, (v.low, v.high)).length, 5, reason: p.id);
        }
      }
    });

    test('no room for a pattern gives no keys, not a wrong one', () {
      expect(sungKeys(fiveNotes, (76, 90)), isEmpty);
    });

    test('the conductor roots fit every part, an octave apart', () {
      final (low, high) = rehearsalRoots;
      for (final p in _patterns) {
        for (final part in [ChoirPart.soprano, ChoirPart.alto]) {
          expect(low, greaterThanOrEqualTo(part.voice.low));
          expect(high + p.span, lessThanOrEqualTo(part.voice.high));
        }
        for (final part in [ChoirPart.tenor, ChoirPart.bass]) {
          expect(low - 12, greaterThanOrEqualTo(part.voice.low));
          expect(high - 12 + p.span, lessThanOrEqualTo(part.voice.high));
        }
      }
    });

    test('every note F1 can ask for has a piano recording', () async {
      final sampler = PianoSampler(PianoNoteBank());
      // The whole span the screens allow, by hand or by themselves.
      for (var m = recordedNotes.$1; m <= recordedNotes.$2; m++) {
        final source = await sampler.sourceFor(m);
        expect(source, isNotNull, reason: '$m');
        // Long enough for the longest written note (0.8 s).
        expect(source!.samples.length / source.sampleRateHz, greaterThan(1));
      }
      expect(await sampler.sourceFor(recordedNotes.$1 - 1), isNull);
      expect(await sampler.sourceFor(recordedNotes.$2 + 1), isNull);
    });

    test('each pattern renders from the recordings, never the synth', () async {
      final sampler = PianoSampler(PianoNoteBank());
      for (final p in _patterns) {
        for (final root in [rehearsalRoots.$1, rehearsalRoots.$2 - 12]) {
          final spec = sungKeySpec(p, root);
          expect(
            await sampler.render(spec, evenLevels: true),
            isNotNull,
            reason: p.id,
          );
          // The player gives up on a guide after 30 seconds.
          expect(spec.durationSeconds, lessThan(10));
        }
      }
    });

    test(
      'another timbre in Settings does not turn it into the synth',
      () async {
        final audio = TrainerAudio(ui: UiSounds.silent())..timbre = Timbre.sine;
        final sampler = PianoSampler(PianoNoteBank());
        for (final p in _patterns) {
          final spec = sungKeySpec(p, 62);
          final heard = await audio.render(
            spec,
            evenLevels: true,
            recordedPiano: true,
          );
          final piano = (await sampler.render(spec, evenLevels: true))!;
          expect(heard.sampleRateHz, piano.sampleRateHz);
          expect(
            listEquals(heard.samples, piano.samples),
            isTrue,
            reason: p.id,
          );
        }
        expect(audio.timbre, Timbre.sine);
      },
    );

    test('the silent number is a gap in time, not a note', () {
      for (final MapEntry(key: number, value: step) in silentChoices.entries) {
        final p = silentNumber.withSilentStep(step);
        final spec = sungKeySpec(p, 60);
        final notes = [for (final e in spec.events) e.midiNotes.single];
        expect(notes, isNot(contains(60 + step)));
        expect(p.syllables[p.steps.indexOf(step)], '$number');
        expect(spec.durationSeconds, closeTo(sungKeySeconds(p), 0.001));
        final silentAt = p.steps.indexOf(step);
        final t = silentAt * (p.noteSeconds + 0.08) + 0.01;
        expect(sungStepAt(p, t), silentAt);
      }
    });

    test('syllables match the notes, and every pattern has an easier way', () {
      for (final p in _patterns) {
        if (p.syllables.isNotEmpty) {
          expect(p.syllables.length, p.steps.length, reason: p.id);
        }
        expect(p.steps.reduce((a, b) => a < b ? a : b), 0, reason: p.id);
        expect(p.focus, isNotEmpty, reason: p.id);
        // The lip trill says it in its own text.
        expect(
          p.easierTr.isNotEmpty || p.howTr.contains('Zor gelirse'),
          isTrue,
          reason: p.id,
        );
      }
    });

    test('the orders take the minutes they say', () {
      double seconds(WarmUpStep s, (int, int) range) => switch (s) {
        TalkStep(:final block) => block.seconds.toDouble(),
        BreathStep(:final seconds) => seconds.toDouble(),
        SungStep(:final pattern) =>
          sungKeys(pattern, range).length *
              (keyRoundSeconds(pattern) + turnSeconds),
      };
      for (final w in singerWarmUps) {
        for (final part in ChoirPart.values) {
          final v = part.voice;
          final total = w.steps.fold<double>(
            0,
            (t, s) => t + stepChangeSeconds + seconds(s, (v.low, v.high)),
          );
          expect(total, lessThanOrEqualTo(w.minutes * 60), reason: w.id);
          expect(total, greaterThan((w.minutes - 1) * 60), reason: w.id);
        }
      }
      // The conductor's, walking all the way up on every pattern.
      final keys = rehearsalRoots.$2 - rehearsalRoots.$1 + 1;
      final total = rehearsalWarmUp.steps.fold<double>(
        0,
        (t, s) =>
            t +
            switch (s) {
              TalkStep(:final block) => block.seconds,
              BreathStep(:final seconds) => seconds,
              SungStep(:final pattern) => keys * keyRoundSeconds(pattern),
            },
      );
      expect(total / 60, inInclusiveRange(10, 12));
    });
  });

  Future<(_Player, TrainerAudio, StreamController<void>)> open(
    WidgetTester tester,
    Widget Function(Stream<void> interruptions) screen, {
    bool silent = false,
    double text = 1,
  }) async {
    final store = memoryStore({'koroRange': '48-67'});
    await store.load();
    final player = _Player();
    final audio = silent ? TrainerAudio.silent() : _Audio(player);
    final interruptions = StreamController<void>.broadcast();
    addTearDown(interruptions.close);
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
          home: screen(interruptions.stream),
        ),
      ),
    );
    await tester.pump();
    return (player, audio, interruptions);
  }

  Future<void> tap(WidgetTester tester, String k) async {
    await tester.ensureVisible(_key(k));
    await tester.pump();
    await tester.tap(_key(k));
    await tester.pump();
  }

  /// The player reaches the end of the clip.
  Future<void> ended(WidgetTester tester, _Player player) async {
    player.playing!.complete();
    await tester.pump();
    await tester.pump();
  }

  Future<void> seconds(WidgetTester tester, double s) async {
    for (var i = 0; i < s * 4; i++) {
      await tester.pump(const Duration(milliseconds: 250));
    }
  }

  group('singer', () {
    final sungOnly = ChoirWarmUp('test', 5, [
      const SungStep(vowelCircle),
      const SungStep(silentNumber),
    ]);
    final roundSeconds =
        turnSeconds + sungKeySeconds(vowelCircle) + breathBetweenKeys;

    testWidgets('runs key after key and on to the next step by itself', (
      tester,
    ) async {
      final (player, audio, _) = await open(
        tester,
        (i) => ChoirWarmUpScreen(warmUp: sungOnly, interruptions: i),
      );
      expect(_key('choir_warmup_draft'), findsOneWidget);
      expect(find.text('Mikrofon kapalı'), findsOneWidget);
      expect(_key('choir_warmup_stop_note'), findsOneWidget);
      await tap(tester, 'choir_warmup_start');
      expect(_key('choir_warmup_change'), findsOneWidget);
      expect(player.plays, 0);
      await seconds(tester, stepChangeSeconds + 0.5);
      for (var k = 1; k <= 5; k++) {
        expect(player.plays, k);
        expect(find.textContaining('Ton $k / 5'), findsOneWidget);
        expect(find.text('Dinle'), findsOneWidget);
        await ended(tester, player);
        expect(find.text('Şimdi sen söyle'), findsOneWidget);
        await seconds(tester, roundSeconds + 0.5);
      }
      expect(find.text('Sessiz sayı'), findsWidgets);
      await seconds(tester, stepChangeSeconds);
      expect(_key('choir_warmup_sung_silent-number'), findsOneWidget);
      expect(player.plays, 6);
      // Another silent number starts the key again, sounding anew.
      await tap(tester, 'silent_4');
      await tester.pump();
      expect(player.plays, 7);
      expect((audio as _Audio).piano, List.filled(7, true));
      await tap(tester, 'choir_warmup_skip');
      expect(_key('choir_warmup_finished'), findsOneWidget);
      expect(find.textContaining('Ölçüm yapılmadı'), findsOneWidget);
      expect(find.textContaining('ısındı'), findsNothing);
      await tester.pump(const Duration(seconds: 30));
      expect(player.plays, 7);
    });

    testWidgets('without sound it waits instead of running through', (
      tester,
    ) async {
      await open(
        tester,
        (i) => ChoirWarmUpScreen(warmUp: sungOnly, interruptions: i),
        silent: true,
      );
      await tap(tester, 'choir_warmup_start');
      await seconds(tester, 60);
      expect(find.textContaining('Ton 1 / 5'), findsOneWidget);
      expect(_key('choir_warmup_resume'), findsOneWidget);
      expect(find.text('Ses durdu. Hazır olunca devam et.'), findsOneWidget);
    });

    testWidgets('a call stops it, also between keys, until a tap', (
      tester,
    ) async {
      final (player, audio, interruptions) = await open(
        tester,
        (i) => ChoirWarmUpScreen(warmUp: sungOnly, interruptions: i),
      );
      await tap(tester, 'choir_warmup_start');
      await seconds(tester, stepChangeSeconds + 0.5);
      interruptions.add(null);
      await tester.pump();
      await tester.pump();
      expect(audio.playing.value, isFalse);
      expect(_key('choir_warmup_resume'), findsOneWidget);
      await seconds(tester, 40);
      expect(player.plays, 1);

      // The same key again; then headphones out in the breath after it.
      await tap(tester, 'choir_warmup_resume');
      expect(player.plays, 2);
      expect(find.textContaining('Ton 1 / 5'), findsOneWidget);
      await ended(tester, player);
      await seconds(tester, turnSeconds + sungKeySeconds(vowelCircle) + 0.4);
      interruptions.add(null);
      await tester.pump();
      await tester.pump();
      expect(_key('choir_warmup_resume'), findsOneWidget);
      await seconds(tester, 40);
      expect(player.plays, 2);
    });

    testWidgets('leaving the app or the screen ends sound and timers', (
      tester,
    ) async {
      final (player, audio, _) = await open(
        tester,
        (i) => ChoirWarmUpScreen(warmUp: sungOnly, interruptions: i),
      );
      await tap(tester, 'choir_warmup_start');
      await seconds(tester, stepChangeSeconds + 0.5);
      tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.inactive);
      await tester.pump();
      expect(audio.playing.value, isFalse);
      tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.resumed);
      await tester.pump();
      expect(_key('choir_warmup_resume'), findsOneWidget);
      await tap(tester, 'choir_warmup_resume');
      expect(player.plays, 2);
      await tester.pumpWidget(const SizedBox.shrink());
      expect(audio.playing.value, isFalse);
      await tester.pump(const Duration(seconds: 40));
      expect(player.plays, 2);
    });

    testWidgets('body text runs on its clock; breath opens its own screen', (
      tester,
    ) async {
      await open(
        tester,
        (i) => ChoirWarmUpScreen(warmUp: singerWarmUps.first, interruptions: i),
      );
      final block = (singerWarmUps.first.steps.first as TalkStep).block;
      await tap(tester, 'choir_warmup_start');
      await seconds(tester, stepChangeSeconds + 0.5);
      expect(_key('choir_warmup_talk_${block.steps[0].id}'), findsOneWidget);
      await seconds(tester, 5);
      await tap(tester, 'choir_warmup_pause');
      await seconds(tester, 60);
      expect(_key('choir_warmup_talk_${block.steps[0].id}'), findsOneWidget);
      await tap(tester, 'choir_warmup_resume');
      await seconds(tester, block.steps[0].seconds.toDouble());
      expect(_key('choir_warmup_talk_${block.steps[1].id}'), findsOneWidget);
      await tap(tester, 'choir_warmup_skip');
      await seconds(tester, stepChangeSeconds + 1);
      final breath = tester.widget<BreathScreen>(find.byType(BreathScreen));
      expect(breath.totalSeconds, 60);
      expect(breath.lessonNext, isFalse);
      Navigator.of(tester.element(find.byType(BreathScreen))).pop();
      await tester.pump();
      await tester.pump(const Duration(seconds: 1));
      expect(_key('choir_warmup_change'), findsOneWidget);
      expect(find.text('Dudak titretme'), findsWidgets);
      await tester.pumpWidget(const SizedBox.shrink());
    });
  });

  group('conductor', () {
    Future<(_Player, TrainerAudio, StreamController<void>)> rehearsal(
      WidgetTester tester,
    ) async {
      final r = await open(
        tester,
        (i) => RehearsalWarmUpScreen(interruptions: i),
      );
      expect(_key('rehearsal_talk_body'), findsOneWidget);
      await tap(tester, 'rehearsal_warmup_next');
      expect(_key('rehearsal_sung_lip-trill'), findsOneWidget);
      return r;
    }

    String root(WidgetTester tester) =>
        tester.widget<Text>(_key('rehearsal_root')).data!;

    testWidgets('moves by hand, one key at a time, and never by itself', (
      tester,
    ) async {
      final (player, audio, _) = await rehearsal(tester);
      expect(root(tester), 'Do');
      expect(player.plays, 0);
      await tap(tester, 'rehearsal_play');
      expect(player.plays, 1);
      await ended(tester, player);
      await seconds(tester, 30);
      expect(player.plays, 1);
      expect(find.text('Tekrar'), findsOneWidget);
      final focus = tester.widget<Text>(_key('rehearsal_focus')).data;
      await tap(tester, 'rehearsal_up');
      await tap(tester, 'rehearsal_up');
      expect(root(tester), 'Re');
      expect(player.plays, 3);
      expect(audio.playing.value, isTrue);
      expect((audio as _Audio).piano, List.filled(3, true));
      expect(tester.widget<Text>(_key('rehearsal_focus')).data, isNot(focus));
      await tap(tester, 'rehearsal_play'); // "Durdur" while it sounds.
      expect(audio.playing.value, isFalse);
      await tap(tester, 'rehearsal_warmup_next');
      expect(root(tester), 'Do');
      await seconds(tester, 30);
      expect(player.plays, 3);
    });

    testWidgets('walks up to the limit only, and the limit can be moved', (
      tester,
    ) async {
      final (player, _, interruptions) = await rehearsal(tester);
      await tap(tester, 'rehearsal_auto');
      for (var i = 0; i < 5; i++) {
        await tap(tester, 'rehearsal_top_down');
      }
      expect(find.text('En tiz başlangıç: Re'), findsOneWidget);
      await tap(tester, 'rehearsal_play');
      for (var i = 0; i < 3; i++) {
        expect(player.plays, i + 1);
        await ended(tester, player);
        await seconds(tester, keyRoundSeconds(lipTrill));
      }
      await seconds(tester, 30);
      expect(player.plays, 3);
      expect(root(tester), 'Re');
      // The conductor may still go past it.
      await tap(tester, 'rehearsal_up');
      expect(root(tester), 'Mi♭');
      expect(player.plays, 4);
      interruptions.add(null);
      await tester.pump();
      await tester.pump();
      expect(find.text('Ses durdu. Yeniden çal.'), findsOneWidget);
      await seconds(tester, 30);
      expect(player.plays, 4);
    });

    testWidgets('by hand it stops where the piano recordings end', (
      tester,
    ) async {
      await rehearsal(tester);
      await tap(tester, 'rehearsal_sound_off');
      for (var i = 0; i < 40; i++) {
        await tap(tester, 'rehearsal_up');
      }
      // 73 + 7 = 80, the highest recorded note.
      expect(root(tester), 'Re♭');
      for (var i = 0; i < 60; i++) {
        await tap(tester, 'rehearsal_down');
      }
      // 39 − 12 = 27, the lowest one in the men's octave.
      expect(root(tester), 'Mi♭');
    });

    testWidgets('sound off shows the order and never plays', (tester) async {
      final (player, _, _) = await rehearsal(tester);
      await tap(tester, 'rehearsal_sound_off');
      expect(_key('rehearsal_play'), findsNothing);
      await tap(tester, 'rehearsal_up');
      expect(root(tester), 'Re♭');
      for (var i = 2; i < rehearsalWarmUp.steps.length; i++) {
        await tap(tester, 'rehearsal_warmup_next');
      }
      expect(_key('rehearsal_talk_text-rhythm'), findsOneWidget);
      await tap(tester, 'rehearsal_warmup_next');
      expect(_key('rehearsal_warmup_finished'), findsOneWidget);
      expect(player.plays, 0);
    });

    testWidgets('the five notes can be sung short', (tester) async {
      await rehearsal(tester);
      for (var i = 0; i < 3; i++) {
        await tap(tester, 'rehearsal_warmup_next');
      }
      expect(_key('rehearsal_sung_five-note'), findsOneWidget);
      await tap(tester, 'rehearsal_short');
      expect(_key('rehearsal_sung_five-note-short'), findsOneWidget);
    });
  });

  testWidgets('the screen stays on only while a warm-up runs', (tester) async {
    final sent = <Object?>[];
    tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(
      ScreenAwake.channel,
      (call) async {
        sent.add(call.arguments);
        return null;
      },
    );
    addTearDown(
      () => tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(
        ScreenAwake.channel,
        null,
      ),
    );
    await open(
      tester,
      (i) => ChoirWarmUpScreen(
        warmUp: ChoirWarmUp('t', 5, const [SungStep(vowelCircle)]),
        interruptions: i,
      ),
    );
    expect(sent, isEmpty);
    await tap(tester, 'choir_warmup_start');
    expect(sent, [true]);
    await tap(tester, 'choir_warmup_pause');
    expect(sent, [true, false]);
    await tap(tester, 'choir_warmup_resume');
    tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.inactive);
    await tester.pump();
    expect(sent, [true, false, true, false]);
    tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.resumed);
    await tester.pumpWidget(const SizedBox.shrink());
    expect(sent.last, isFalse);
    await tester.pump(const Duration(seconds: 10));
  });

  for (final lang in ['tr', 'en']) {
    testWidgets('small phone, large text, $lang: nothing overflows', (
      tester,
    ) async {
      Lang.use(lang);
      tester.view.physicalSize = const Size(320, 568);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.reset);
      final steps = [
        for (final s in singerWarmUps.last.steps)
          if (s is! BreathStep) s,
      ];
      await open(
        tester,
        // The breath guide is the app's own screen, not this one's.
        (i) => ChoirWarmUpScreen(
          warmUp: ChoirWarmUp('t', 10, steps),
          interruptions: i,
        ),
        text: 2,
      );
      await tap(tester, 'choir_warmup_start');
      for (var i = 0; i < steps.length; i++) {
        await seconds(tester, stepChangeSeconds + 1);
        await tap(tester, 'choir_warmup_skip');
      }
      expect(_key('choir_warmup_finished'), findsOneWidget);
      await tester.pumpWidget(const SizedBox.shrink());

      await open(
        tester,
        (i) => RehearsalWarmUpScreen(interruptions: i),
        text: 2,
      );
      for (var i = 0; i < rehearsalWarmUp.steps.length; i++) {
        if (_key('rehearsal_auto').evaluate().isNotEmpty) {
          await tap(tester, 'rehearsal_auto');
          await tap(tester, 'rehearsal_play');
        }
        await tap(tester, 'rehearsal_warmup_next');
      }
      expect(_key('rehearsal_warmup_finished'), findsOneWidget);
      await tester.pumpWidget(const SizedBox.shrink());
      await tester.pump(const Duration(seconds: 40));
    });
  }
}
