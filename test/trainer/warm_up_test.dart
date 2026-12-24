import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:resonia/domain/audio/audio_capture.dart';
import 'package:resonia/domain/audio/audio_session_port.dart';
import 'package:resonia/domain/audio/capture_quality.dart';
import 'package:resonia/trainer/app/scope.dart';
import 'package:resonia/trainer/audio/synth.dart';
import 'package:resonia/trainer/audio/trainer_audio.dart';
import 'package:resonia/trainer/audio/ui_sounds.dart';
import 'package:resonia/trainer/domain/music.dart';
import 'package:resonia/trainer/prepare/stair_scene.dart';
import 'package:resonia/trainer/prepare/warm_up_screen.dart';

import 'trainer_app_test.dart' show memoryStore;

class _GuidePlayer implements ReferenceClipPlayer {
  Completer<void>? playing;
  @override
  Future<PlaybackHandle> playWav(List<int> wavBytes) async =>
      PlaybackHandle((playing = Completer<void>()).future);
  @override
  Future<void> stop() async {
    if (playing case final pending? when !pending.isCompleted) {
      pending.complete();
    }
  }

  @override
  Future<void> close() => stop();
}

/// The app's audio session for the screen (R12), driven by the test.
class _Session implements AudioSessionPort {
  _Session({this.fails = false});
  final bool fails;
  final events_ = StreamController<AudioSessionEvent>();
  @override
  Future<Stream<AudioSessionEvent>> events() async {
    if (fails) throw StateError('no session');
    return events_.stream;
  }

  @override
  Future<AudioRouteSnapshot> currentRoute() async =>
      const AudioRouteSnapshot.unknown();
  @override
  Future<void> configureForExerciseCapture() async {}
}

final _phone = TargetPlatformVariant.only(TargetPlatform.iOS);

TrainerAudio _guideAudio(_GuidePlayer player) =>
    TrainerAudio(player: player, ui: UiSounds.silent())..timbre = Timbre.sine;

void main() {
  group('warm-up placement', () {
    final ranges = <(int, int)>[
      for (final p in VoicePart.values) (p.low, p.high),
      (53, 69),
      (55, 64),
      (50, 62),
    ];
    for (final pattern in warmUpPatterns) {
      for (final range in ranges) {
        test('${pattern.id} stays inside $range', () {
          final (low, high) = range;
          final repeats = warmUpRepeats(pattern, range);
          final start = warmUpStart(pattern, range);
          final spec = warmUpSpec(pattern, start, repeats: repeats);
          final notes = [for (final e in spec.events) e.midiNotes.single];
          expect(notes.length, pattern.steps.length * repeats);
          expect(repeats, inInclusiveRange(1, pattern.repeats));
          if (high - low - 4 >= pattern.span + pattern.repeats - 1) {
            expect(repeats, pattern.repeats);
            expect(notes.reduce((a, b) => a < b ? a : b), low + 2);
            expect(notes.reduce((a, b) => a > b ? a : b), lessThan(high - 1));
          } else {
            expect(notes.reduce((a, b) => a < b ? a : b), greaterThan(low - 1));
            expect(notes.reduce((a, b) => a > b ? a : b), lessThan(high + 1));
          }
        });
      }
    }

    test('each repeat starts a semitone higher', () {
      final p = warmUpPatterns.first;
      final spec = warmUpSpec(p, 60, repeats: 3);
      final firsts = [
        for (var r = 0; r < 3; r++) spec.events[r * p.steps.length],
      ];
      expect(
        [for (final e in firsts) e.midiNotes.single],
        [60 + p.steps.first, 61 + p.steps.first, 62 + p.steps.first],
      );
      expect(firsts[1].startSeconds, greaterThan(firsts[0].startSeconds));
    });
  });

  testWidgets('plays in the learner range, stops on leave, says draft', (
    tester,
  ) async {
    final store = memoryStore({'koroRange': '48-67'});
    await store.load();
    final audio = _guideAudio(_GuidePlayer());
    await tester.pumpWidget(
      TrainerScope(
        store: store,
        audio: audio,
        liveAudio: false,
        child: MaterialApp(
          home: Builder(
            builder: (context) => TextButton(
              onPressed: () => Navigator.of(context).push(
                MaterialPageRoute<void>(builder: (_) => const WarmUpScreen()),
              ),
              child: const Text('go'),
            ),
          ),
        ),
      ),
    );
    await tester.tap(find.text('go'));
    await tester.pumpAndSettle();
    expect(find.byKey(const Key('exercise_header_title')), findsOneWidget);
    expect(find.byKey(const Key('warmup_draft_label')), findsOneWidget);
    expect(find.text('Mikrofon kapalı'), findsOneWidget);
    expect(find.byKey(const Key('warmup_disclaimer')), findsOneWidget);
    await tester.tap(find.byKey(const Key('warmup_start')));
    await tester.pumpAndSettle();
    expect(find.byKey(const Key('warmup_syllable')), findsOneWidget);
    final id = warmUpPatterns.first.id;
    await tester.tap(find.byKey(Key('warmup_play_$id')));
    await tester.pump();
    expect(audio.playing.value, isTrue);
    expect(find.byKey(Key('warmup_stop_$id')), findsOneWidget);

    await tester.tap(find.byKey(const Key('exercise_info')));
    await tester.pumpAndSettle();
    expect(audio.playing.value, isFalse);
    expect(find.byKey(const Key('exercise_info_sheet')), findsOneWidget);
    expect(find.textContaining('kayıt, ölçüm, puan'), findsOneWidget);
    Navigator.of(
      tester.element(find.byKey(const Key('exercise_info_sheet'))),
    ).pop();
    await tester.pumpAndSettle();

    await tester.tap(find.byKey(Key('warmup_play_$id')));
    await tester.pump();
    expect(audio.playing.value, isTrue);
    Navigator.of(tester.element(find.byType(WarmUpScreen))).pop();
    await tester.pumpAndSettle();
    expect(audio.playing.value, isFalse);
    await tester.pump(const Duration(seconds: 30));
  });

  testWidgets('walks overview → each step → finish', (tester) async {
    final store = memoryStore({'koroRange': '48-67'});
    await store.load();
    final player = _GuidePlayer();
    final audio = _guideAudio(player);
    var finished = 0;
    await tester.pumpWidget(
      TrainerScope(
        store: store,
        audio: audio,
        liveAudio: false,
        child: MaterialApp(home: WarmUpScreen(onFinished: () => finished++)),
      ),
    );
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('warmup_start')));
    await tester.pumpAndSettle();
    final first = warmUpPatterns.first;
    // Nothing moves on the page when the guide starts or ends (TEMA-01 T5).
    final stage = find.byKey(Key('warmup_${first.id}'));
    final before = tester.getRect(stage);
    final button = tester.getRect(find.byKey(Key('warmup_play_${first.id}')));
    await tester.tap(find.byKey(Key('warmup_play_${first.id}')));
    await tester.pump();
    expect(audio.playing.value, isTrue);
    expect(tester.getRect(stage), before);
    expect(tester.getRect(find.byKey(Key('warmup_stop_${first.id}'))), button);
    await tester.pump(const Duration(milliseconds: 300));
    expect(
      tester.widget<SungScene>(find.byType(SungScene)).mode,
      StairMode.listen,
    );
    // The animation finishing before the player is not completion.
    await tester.pump(const Duration(seconds: 20));
    expect(find.byKey(const Key('warmup_next')), findsNothing);
    player.playing!.complete();
    await tester.pumpAndSettle();
    expect(find.byKey(const Key('warmup_next')), findsOneWidget);
    expect(tester.getRect(stage), before);
    await tester.tap(find.byKey(const Key('warmup_next')));
    await tester.pumpAndSettle();
    expect(find.text(warmUpPatterns[1].title), findsOneWidget);
    for (var i = 1; i < warmUpPatterns.length; i++) {
      await tester.tap(find.byKey(const Key('warmup_skip')));
      await tester.pumpAndSettle();
    }
    expect(find.byKey(const Key('warmup_finished')), findsOneWidget);
    expect(find.text('Rehber çalındı'), findsOneWidget);
    expect(
      find.text('1/3 rehber kalıp sona ulaştı. Sesin ölçülmedi.'),
      findsOneWidget,
    );
    expect(find.text('Sesin ısındı'), findsNothing);
    // One guide played to the end: today's optional step counts once.
    expect(finished, 1);
    await tester.tap(find.byKey(const Key('warmup_again')));
    await tester.pumpAndSettle();
    expect(find.text(warmUpPatterns.first.title), findsOneWidget);
    // A second pass to the finish page does not count twice.
    await tester.tap(find.byKey(const Key('warmup_next')));
    await tester.pumpAndSettle();
    for (var i = 1; i < warmUpPatterns.length; i++) {
      await tester.tap(find.byKey(const Key('warmup_skip')));
      await tester.pumpAndSettle();
    }
    expect(find.byKey(const Key('warmup_finished')), findsOneWidget);
    expect(finished, 1);
  });

  testWidgets('interrupted guide stays uncredited until a manual replay ends', (
    tester,
  ) async {
    final store = memoryStore({'koroRange': '48-67'});
    await store.load();
    final player = _GuidePlayer();
    final audio = _guideAudio(player);
    final interruptions = StreamController<void>();
    var finished = 0;
    await tester.pumpWidget(
      TrainerScope(
        store: store,
        audio: audio,
        liveAudio: false,
        child: MaterialApp(
          home: WarmUpScreen(
            interruptions: interruptions.stream,
            onFinished: () => finished++,
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('warmup_start')));
    await tester.pumpAndSettle();
    final play = find.byKey(Key('warmup_play_${warmUpPatterns.first.id}'));
    await tester.tap(play);
    await tester.pump();
    final cancelled = player.playing!;
    interruptions.add(null);
    await tester.pumpAndSettle();
    expect(cancelled.isCompleted, isTrue);
    expect(audio.playing.value, isFalse);
    expect(player.playing, same(cancelled));
    expect(find.byKey(const Key('warmup_next')), findsNothing);
    expect(find.text('Ses tamamlanmadı. Yeniden dene.'), findsOneWidget);
    expect(finished, 0);

    await tester.tap(play);
    await tester.pump();
    expect(player.playing, isNot(same(cancelled)));
    player.playing!.complete();
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('warmup_next')));
    await tester.pumpAndSettle();
    for (var i = 1; i < warmUpPatterns.length; i++) {
      await tester.tap(find.byKey(const Key('warmup_skip')));
      await tester.pumpAndSettle();
    }
    expect(finished, 1);
    await tester.pumpWidget(const SizedBox.shrink());
    expect(interruptions.hasListener, isFalse);
    unawaited(interruptions.close());
  });

  group('on a phone, the guide watches the app audio session', () {
    Future<(_GuidePlayer, TrainerAudio)> open(
      WidgetTester tester,
      AudioSessionPort? session,
    ) async {
      final store = memoryStore({'koroRange': '48-67'});
      await store.load();
      final player = _GuidePlayer();
      final audio = _guideAudio(player);
      await tester.pumpWidget(
        TrainerScope(
          store: store,
          audio: audio,
          audioSession: session,
          child: const MaterialApp(home: WarmUpScreen()),
        ),
      );
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(const Key('warmup_start')));
      await tester.pumpAndSettle();
      await tester.tap(
        find.byKey(Key('warmup_play_${warmUpPatterns.first.id}')),
      );
      await tester.pump();
      return (player, audio);
    }

    for (final kind in AudioSessionEventKind.values) {
      testWidgets('${kind.name} stops the guide', (tester) async {
        final session = _Session();
        final (player, audio) = await open(tester, session);
        final playing = player.playing!;
        session.events_.add(AudioSessionEvent(kind));
        await tester.pumpAndSettle();
        expect(playing.isCompleted, isTrue);
        expect(audio.playing.value, isFalse);
        expect(find.text('Ses tamamlanmadı. Yeniden dene.'), findsOneWidget);
        await tester.pumpWidget(const SizedBox.shrink());
        expect(session.events_.hasListener, isFalse);
      }, variant: _phone);
    }

    testWidgets('no session wired: the guide does not start', (tester) async {
      final (player, _) = await open(tester, null);
      expect(player.playing, isNull);
      expect(find.text('Ses tamamlanmadı. Yeniden dene.'), findsOneWidget);
    }, variant: _phone);

    testWidgets('a session that cannot open: the guide does not start', (
      tester,
    ) async {
      final (player, _) = await open(tester, _Session(fails: true));
      expect(player.playing, isNull);
    }, variant: _phone);
  });

  testWidgets('silent preview and skipping do not count as a warm-up', (
    tester,
  ) async {
    final store = memoryStore({'koroRange': '48-67'});
    await store.load();
    var finished = 0;
    await tester.pumpWidget(
      TrainerScope(
        store: store,
        audio: TrainerAudio.silent(),
        liveAudio: false,
        child: MaterialApp(home: WarmUpScreen(onFinished: () => finished++)),
      ),
    );
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('warmup_start')));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(Key('warmup_play_${warmUpPatterns.first.id}')));
    await tester.pumpAndSettle();
    expect(find.byKey(const Key('warmup_next')), findsNothing);
    for (var i = 0; i < warmUpPatterns.length; i++) {
      await tester.tap(find.byKey(const Key('warmup_skip')));
      await tester.pumpAndSettle();
    }
    expect(find.byKey(const Key('warmup_finished')), findsOneWidget);
    expect(finished, 0);
    expect(find.text('Isınma atlandı'), findsOneWidget);
    expect(
      find.textContaining('Günlük ısınma adımı sayılmadı'),
      findsOneWidget,
    );
    expect(find.text('Sesin ısındı'), findsNothing);
    await tester.pump(const Duration(seconds: 30));
  });

  test('note index follows the guide timing', () {
    final p = warmUpPatterns.first;
    final spec = warmUpSpec(p, 60, repeats: 2);
    expect(warmUpNoteAt(spec, -0.1), isNull);
    expect(warmUpNoteAt(spec, 0), 0);
    expect(warmUpNoteAt(spec, spec.events[3].startSeconds + 0.01), 3);
    expect(
      warmUpNoteAt(spec, spec.events[p.steps.length].startSeconds),
      p.steps.length,
    );
    expect(warmUpNoteAt(spec, spec.durationSeconds + 1), isNull);
  });
}
