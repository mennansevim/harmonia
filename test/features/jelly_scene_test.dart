import 'dart:async';
import 'dart:typed_data';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:resonia/domain/audio/audio_capture.dart';
import 'package:resonia/domain/audio/rhythm_reference_clock.dart';
import 'package:resonia/domain/content/rhythm_concepts.dart';
import 'package:resonia/domain/content/rhythm_patterns.dart';
import 'package:resonia/features/rhythm_imitation/jelly_scene.dart';
import 'package:resonia/features/rhythm_imitation/rhythm_imitation_screen.dart';
import 'package:resonia/infrastructure/audio/click_track.dart';
import 'package:resonia/infrastructure/audio/jelly_voices.dart';
import 'package:resonia/infrastructure/audio/tap_sound.dart';

/// Keeps the clip and answers playWav only when [start] completes.
class _Player implements ReferenceClipPlayer {
  List<int> wav = const [];
  Completer<void> start = Completer()..complete();
  Completer<void> end = Completer();
  @override
  Future<PlaybackHandle> playWav(List<int> wavBytes) async {
    wav = wavBytes;
    await start.future;
    return PlaybackHandle(end.future);
  }

  @override
  Future<void> stop() async {}
  @override
  Future<void> close() async {}
}

class _Sound implements TapSound {
  final log = <String>[];
  @override
  void tap(String note) => log.add(note);
  @override
  void result({required bool passed}) => log.add(passed ? 'passed' : 'not yet');
  @override
  void stopResult() {}
  @override
  Future<void> close() async {}
}

RhythmPattern _pattern(String id) => [
  ...draftRhythmPatterns,
  ...rhythmLadderPatterns,
  ...rhythmConceptPatterns,
].firstWhere((p) => p.exercise.exercise.id == id);

void main() {
  late _Player player;
  late _Sound sound;
  late JellyVoices voices;

  Future<void> open(
    WidgetTester tester,
    RhythmPattern pattern, {
    bool packageStep = false,
    bool inCheck = false,
    bool reduced = false,
  }) async {
    tester.view.physicalSize = const Size(390, 844);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    player = _Player();
    sound = _Sound();
    voices = (await tester.runAsync<JellyVoices?>(() => JellyVoices.load()))!;
    await tester.pumpWidget(
      MaterialApp(
        home: MediaQuery(
          data: MediaQueryData(
            size: const Size(390, 844),
            disableAnimations: reduced,
          ),
          child: RhythmImitationScreen(
            key: UniqueKey(),
            player: player,
            tapSound: sound,
            voices: voices,
            patterns: [pattern],
            packageStep: packageStep,
            inCheck: inCheck,
          ),
        ),
      ),
    );
  }

  Future<void> listen(WidgetTester tester) async {
    await tester.tap(find.byKey(const Key('rhythm_listen')));
    await tester.pump();
  }

  Future<void> answer(WidgetTester tester, List<int> ms) async {
    player.end.complete();
    await tester.pump();
    final pad = tester.getCenter(find.byKey(const Key('rhythm_tap_pad')));
    for (final t in ms) {
      final g = await tester.createGesture();
      await g.down(pad, timeStamp: Duration(milliseconds: 9000 + t));
      await g.up(timeStamp: Duration(milliseconds: 9040 + t));
      await tester.pump();
    }
    await tester.pump(const Duration(seconds: 3));
    await tester.pumpAndSettle();
  }

  JellyScene scene(WidgetTester tester) =>
      tester.widget<JellyScene>(find.byType(JellyScene));

  testWidgets('reference and taps share one tune; a clean round closes it', (
    tester,
  ) async {
    final pattern = draftRhythmPatterns.first;
    final onsets = RhythmReferenceClock.onsetsMs(pattern.exercise.protocol)!;
    await open(tester, pattern);
    await listen(tester);
    expect(
      player.wav,
      renderVoiceTrack(
        onsets,
        (i) => voices.samplesOf(['E4', 'G4', 'A4', 'C5'][i]),
      ).encode(),
    );
    await answer(tester, onsets);
    expect(sound.log, ['E4', 'G4', 'A4', 'C5', 'passed']);
    expect(scene(tester).passed, isTrue);
    expect(scene(tester).verdicts, everyElement(JellyVerdict.caught));
  });

  testWidgets('metre checks play one pitch; only practice accents the bars', (
    tester,
  ) async {
    final pattern = _pattern(changingMeterConceptId);
    final onsets = RhythmReferenceClock.onsetsMs(pattern.exercise.protocol)!;
    Uint8List track(String Function(int) note) => Uint8List.fromList(
      renderVoiceTrack(onsets, (i) => voices.samplesOf(note(i))).encode(),
    );
    await open(tester, pattern, packageStep: true, inCheck: true);
    await listen(tester);
    expect(player.wav, track((_) => 'E4'));
    await open(tester, pattern, packageStep: true);
    await listen(tester);
    expect(
      player.wav,
      track((i) => changingMeterAccents.contains(i) ? 'C5' : 'E4'),
    );
  });

  testWidgets('late, missed and extra taps reach the jellies', (tester) async {
    // Reference 0/750/1500/2250.
    await open(tester, draftRhythmPatterns.first);
    await listen(tester);
    await answer(tester, [0, 850, 1150, 2250]);
    final s = scene(tester);
    expect(s.verdicts, [
      JellyVerdict.caught,
      JellyVerdict.shifted,
      JellyVerdict.missed,
      JellyVerdict.caught,
    ]);
    expect(s.extrasMs, [1150]);
    expect(s.passed, isFalse);
    expect(sound.log.last, 'not yet');
    expect(find.byKey(const Key('rhythm_tap_pad')), findsNothing);
  });

  testWidgets('an unmeasured round closes without a sound or a verdict', (
    tester,
  ) async {
    await open(tester, draftRhythmPatterns.first);
    await listen(tester);
    await answer(tester, [0]);
    expect(find.text('Ölçüm alınamadı'), findsOneWidget);
    expect(sound.log, hasLength(1));
    expect(scene(tester).verdicts, isNull);
  });

  testWidgets('by-ear levels hide the beats until they are judged', (
    tester,
  ) async {
    final pattern = _pattern('concept-syncopation');
    final onsets = RhythmReferenceClock.onsetsMs(pattern.exercise.protocol)!;
    await open(tester, pattern);
    expect(find.byKey(const Key('rhythm_blind')), findsOneWidget);
    await listen(tester);
    expect(scene(tester).hidden, isTrue);
    await answer(tester, onsets);
    expect(find.byKey(const Key('rhythm_track')), findsOneWidget);
    expect(scene(tester).verdicts, hasLength(onsets.length));
  });

  testWidgets('the ball waits until the clip really plays', (tester) async {
    await open(tester, draftRhythmPatterns.first);
    player.start = Completer();
    await listen(tester);
    await tester.pump(const Duration(seconds: 1));
    expect(scene(tester).mode, JellyMode.listening);
    expect(scene(tester).started, isFalse);
    player.start.complete();
    await tester.pump();
    expect(scene(tester).started, isTrue);
    await tester.pump(const Duration(seconds: 1));
    player.end.complete();
    await tester.pumpAndSettle();
  });

  testWidgets('the stage stays put with the first tap and comes to rest', (
    tester,
  ) async {
    await open(tester, draftRhythmPatterns.first, reduced: true);
    await tester.pumpAndSettle();
    await listen(tester);
    player.end.complete();
    await tester.pumpAndSettle();
    final before = tester.getRect(find.byType(JellyScene));
    await tester.tapAt(before.center);
    await tester.pump();
    expect(tester.getRect(find.byType(JellyScene)), before);
    await tester.pumpAndSettle();
    expect(tester.takeException(), isNull);
  });
}
