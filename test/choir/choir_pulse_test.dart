import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:resonia/choir/app/pulse_screen.dart';
import 'package:resonia/choir/domain/pulse_measure.dart';
import 'package:resonia/domain/audio/audio_capture.dart';
import 'package:resonia/domain/audio/capture_quality.dart';
import 'package:resonia/domain/models/measurement_provenance.dart';
import 'package:resonia/trainer/app/scope.dart';
import 'package:resonia/trainer/audio/trainer_audio.dart';
import 'package:resonia/trainer/koro/clap_rhythm.dart';
import 'package:resonia/trainer/state/trainer_store.dart';

/// KORO-EX-01 Faz 2b: pulse drills. Synthetic onsets prove the code path,
/// not the onset reader on a real voice or device.
class _Ear implements ClapListener {
  @override
  final MeasurementSource source = MeasurementSource.microphone;
  void Function(int ms)? _onset;
  var starts = 0;
  var stops = 0;
  var permissionAsked = 0;
  bool granted = true;
  bool failStop = false;
  void hear(int ms) => _onset?.call(ms);
  @override
  Future<bool> requestPermission() async {
    permissionAsked++;
    return granted;
  }

  @override
  Future<void> start(void Function(int ms) onClap) async {
    starts++;
    _onset = onClap;
  }

  @override
  Future<void> stop() async {
    if (failStop) throw StateError('Stop failed');
    stops++;
    _onset = null;
  }

  @override
  Future<void> close() async {}
}

class _Player implements ReferenceClipPlayer {
  var plays = 0;
  Completer<void>? ending;
  @override
  Future<PlaybackHandle> playWav(List<int> wavBytes) async {
    plays++;
    return PlaybackHandle(ending?.future ?? Future.value());
  }

  @override
  Future<void> stop() async {}
  @override
  Future<void> close() async {}
}

class _InterruptibleEar extends _Ear implements ClapInterruptionSource {
  final events = StreamController<AudioLabInterruption>.broadcast(sync: true);
  Completer<void>? opening;
  bool openingStarted = false;

  @override
  Stream<AudioLabInterruption> get interruptions => events.stream;

  @override
  Future<void> start(void Function(int ms) onClap) async {
    openingStarted = true;
    await opening?.future;
    await super.start(onClap);
  }

  @override
  Future<void> close() => events.close();
}

const _wired = AudioRouteSnapshot(
  input: AudioRouteKind.wired,
  output: AudioRouteKind.wired,
);
const _bluetooth = AudioRouteSnapshot(
  input: AudioRouteKind.builtIn,
  output: AudioRouteKind.bluetooth,
);

void main() {
  group('readInnerPulse', () {
    test('a steady line at the target tempo reads as that tempo', () {
      final r = readInnerPulse([
        for (var i = 0; i < 8; i++) 400 + i * 833,
      ], targetBpm: 72)!;
      expect(r.heard, 8);
      expect(r.skipped, 0);
      expect(r.sungBpm, closeTo(72.03, 0.05));
      expect(r.spreadMs, lessThan(1));
    });

    test('a slower line reads slower; a skipped beat counts as two', () {
      final slow = readInnerPulse([
        for (var i = 0; i < 8; i++) i * 900,
      ], targetBpm: 72)!;
      expect(slow.sungBpm, closeTo(66.7, 0.1));
      expect(slow.driftBpm, lessThan(0));
      final gap = readInnerPulse([0, 833, 1666, 3332, 4165], targetBpm: 72)!;
      expect(gap.heard, 5);
      expect(gap.skipped, 1);
      expect(gap.sungBpm, closeTo(72, 0.1));
    });

    test('uneven beats show as spread, not as a verdict', () {
      final r = readInnerPulse([
        0,
        880,
        1640,
        2540,
        3290,
        4200,
      ], targetBpm: 72)!;
      expect(r.spreadMs, greaterThan(20));
    });

    test('too few onsets or a bad tempo give null', () {
      expect(readInnerPulse([0, 833, 1666], targetBpm: 72), isNull);
      expect(readInnerPulse([], targetBpm: 72), isNull);
      expect(readInnerPulse([0, 833, 1666, 2500], targetBpm: 0), isNull);
      expect(readInnerPulse([0, 833, 700, 2500], targetBpm: 72), isNull);
    });
  });

  group('ChoirPulseScreen', () {
    late TrainerStore store;

    Future<void> open(
      WidgetTester tester,
      PulseDrill drill, {
      _Ear? ear,
      _Player? player,
      AudioRouteSnapshot route = _wired,
    }) async {
      store = TrainerStore(MemoryTrainerPersistence());
      await store.load();
      await tester.pumpWidget(
        TrainerScope(
          store: store,
          audio: TrainerAudio(),
          liveAudio: false,
          child: MaterialApp(
            home: ChoirPulseScreen(
              drill: drill,
              listener: ear,
              player: player ?? _Player(),
              routeProbe: () async => route,
            ),
          ),
        ),
      );
      await tester.pump();
    }

    int beatMs(int bpm) => (60000 / bpm).round();

    /// Taps Başla and runs the clicks until the microphone opens.
    Future<void> toSilence(WidgetTester tester, int bpm) async {
      await tester.tap(find.byKey(const Key('pulse_start')));
      await tester.pump();
      await tester.pump();
      final lastClick = pulseLeadInMs + (innerClickBeats - 1) * beatMs(bpm);
      await tester.pump(Duration(milliseconds: lastClick + beatMs(bpm) ~/ 2));
      await tester.pump();
    }

    testWidgets('guided drills keep the microphone off and say so', (
      tester,
    ) async {
      for (final drill in [PulseDrill.attack, PulseDrill.count]) {
        final player = _Player();
        await open(tester, drill, player: player);
        expect(find.byKey(const Key('pulse_draft_label')), findsOneWidget);
        expect(find.text('Mikrofon kapalı'), findsOneWidget);
        await tester.tap(find.byKey(const Key('pulse_start')));
        await tester.pump();
        await tester.pump();
        expect(player.plays, 1);
        await tester.pump(const Duration(milliseconds: pulseLeadInMs));
        expect(find.byKey(const Key('pulse_clicks')), findsOneWidget);
        if (drill == PulseDrill.count) expect(find.text('bir'), findsOneWidget);
        await tester.pump(
          Duration(milliseconds: guidedPulseBeats * beatMs(72)),
        );
        expect(find.byKey(const Key('pulse_unmeasured')), findsOneWidget);
        expect(find.textContaining('ölçüm yapılmadı'), findsOneWidget);
        await tester.pumpWidget(const SizedBox());
      }
    });

    testWidgets('inner tempo waits for actual click completion', (
      tester,
    ) async {
      final ear = _Ear();
      final player = _Player()..ending = Completer<void>();
      await open(tester, PulseDrill.inner, ear: ear, player: player);
      await toSilence(tester, 72);
      expect(ear.starts, 0);
      expect(find.byKey(const Key('pulse_clicks')), findsOneWidget);
      player.ending!.complete();
      await tester.pump();
      await tester.pump();
      expect(ear.starts, 1);
      expect(find.byKey(const Key('pulse_silent')), findsOneWidget);
      await tester.pumpWidget(const SizedBox());
    });

    testWidgets('interrupted click playback never opens the microphone', (
      tester,
    ) async {
      final ear = _Ear();
      final player = _Player()..ending = Completer<void>();
      await open(tester, PulseDrill.inner, ear: ear, player: player);
      await toSilence(tester, 72);
      player.ending!.completeError(StateError('Interrupted clip'));
      await tester.pump();
      await tester.pump();
      expect(ear.starts, 0);
      expect(find.byKey(const Key('pulse_setup')), findsOneWidget);
      expect(find.byKey(const Key('pulse_result')), findsNothing);
      expect(find.textContaining('Dinleme tamamlanmadı'), findsOneWidget);
      await tester.pumpWidget(const SizedBox());
    });

    testWidgets('stop failure blocks a pulse reading and a new attempt', (
      tester,
    ) async {
      final ear = _Ear();
      await open(tester, PulseDrill.inner, ear: ear);
      await toSilence(tester, 72);
      for (var i = 0; i < 8; i++) {
        ear.hear(i * 833);
      }
      ear.failStop = true;
      await tester.pump(Duration(milliseconds: innerSilentBeats * beatMs(72)));
      await tester.pump();
      expect(find.byKey(const Key('pulse_result')), findsNothing);
      expect(
        find.textContaining('Ses kaynakları kapatılamadı'),
        findsOneWidget,
      );
      await tester.tap(find.byKey(const Key('pulse_start')));
      await tester.pump();
      expect(ear.starts, 1);
      ear.failStop = false;
      await tester.pumpWidget(const SizedBox());
    });

    testWidgets(
      'background during pending microphone open stops late capture',
      (tester) async {
        final ear = _InterruptibleEar()..opening = Completer<void>();
        final player = _Player();
        await open(tester, PulseDrill.inner, ear: ear, player: player);
        await toSilence(tester, 72);
        expect(ear.openingStarted, isTrue);
        expect(ear.starts, 0);
        tester.binding.handleAppLifecycleStateChanged(
          AppLifecycleState.inactive,
        );
        tester.binding.handleAppLifecycleStateChanged(
          AppLifecycleState.resumed,
        );
        await tester.pump();
        await tester.tap(find.byKey(const Key('pulse_start')));
        await tester.pump();
        expect(player.plays, 1);
        ear.opening!.complete();
        await tester.pump();
        await tester.pump();
        expect(ear.starts, 1);
        expect(ear.stops, 1);
        expect(find.byKey(const Key('pulse_setup')), findsOneWidget);
        expect(find.byKey(const Key('pulse_result')), findsNothing);
        await tester.pumpWidget(const SizedBox());
      },
    );

    for (final event in AudioLabInterruption.values) {
      testWidgets('pulse interruption $event drops the active measurement', (
        tester,
      ) async {
        final ear = _InterruptibleEar();
        await open(tester, PulseDrill.inner, ear: ear);
        await toSilence(tester, 72);
        expect(find.byKey(const Key('pulse_silent')), findsOneWidget);
        for (var i = 0; i < 5; i++) {
          ear.hear(i * 833);
        }
        ear.events.add(event);
        await tester.pump();
        await tester.pump(
          Duration(milliseconds: innerSilentBeats * beatMs(72)),
        );
        expect(ear.stops, 1);
        expect(find.byKey(const Key('pulse_result')), findsNothing);
        expect(find.byKey(const Key('pulse_setup')), findsOneWidget);
        await tester.pumpWidget(const SizedBox());
      });
    }

    testWidgets('inner tempo reads only the silent bars, shown not stored', (
      tester,
    ) async {
      final ear = _Ear();
      await open(tester, PulseDrill.inner, ear: ear);
      expect(find.text('Deneysel · ölçüm doğrulanmadı'), findsOneWidget);
      expect(find.byKey(const Key('pulse_bluetooth')), findsNothing);
      final before = store.days.length;
      await toSilence(tester, 72);
      expect(ear.permissionAsked, 1);
      expect(ear.starts, 1, reason: 'the microphone opens after the clicks');
      expect(find.byKey(const Key('pulse_silent')), findsOneWidget);
      // No beat is drawn while the singer keeps the tempo alone.
      expect(find.byKey(const Key('pulse_dot_0')), findsNothing);
      for (var i = 0; i < 8; i++) {
        ear.hear(416 + i * 833);
      }
      // An onset after the window is not part of the reading.
      ear.hear(9000);
      await tester.pump(Duration(milliseconds: innerSilentBeats * beatMs(72)));
      await tester.pump();
      expect(find.byKey(const Key('pulse_result')), findsOneWidget);
      expect(find.text('72 vuruş/dk'), findsOneWidget);
      expect(find.textContaining('72,0'), findsOneWidget);
      expect(find.text('8'), findsOneWidget);
      expect(find.byKey(const Key('pulse_unverified')), findsOneWidget);
      expect(ear.stops, 1);
      // No history, no skill axis, no level.
      expect(store.days.length, before);
      expect(store.clapLevel, 0);
    });

    testWidgets('clicks before the microphone opens are never read', (
      tester,
    ) async {
      final ear = _Ear();
      await open(tester, PulseDrill.inner, ear: ear);
      await tester.tap(find.byKey(const Key('pulse_start')));
      await tester.pump();
      await tester.pump();
      // Click bleed during the click bars has nowhere to go.
      ear.hear(100);
      ear.hear(933);
      expect(ear.starts, 0);
      await tester.pump(
        Duration(
          milliseconds:
              pulseLeadInMs +
              (innerClickBeats - 1) * beatMs(72) +
              beatMs(72) ~/ 2,
        ),
      );
      await tester.pump();
      // A silent singer: nothing heard, so no tempo is shown.
      await tester.pump(Duration(milliseconds: innerSilentBeats * beatMs(72)));
      await tester.pump();
      expect(find.byKey(const Key('pulse_too_few')), findsOneWidget);
      expect(find.textContaining('duyulan 0'), findsOneWidget);
      expect(find.byKey(const Key('pulse_sung')), findsNothing);
    });

    testWidgets('three onsets are too few for a number', (tester) async {
      final ear = _Ear();
      await open(tester, PulseDrill.inner, ear: ear);
      await toSilence(tester, 72);
      for (final ms in [416, 1249, 2082]) {
        ear.hear(ms);
      }
      await tester.pump(Duration(milliseconds: innerSilentBeats * beatMs(72)));
      await tester.pump();
      expect(find.byKey(const Key('pulse_too_few')), findsOneWidget);
      expect(find.byKey(const Key('pulse_sung')), findsNothing);
    });

    testWidgets('Bluetooth shows the delay note', (tester) async {
      await open(tester, PulseDrill.inner, ear: _Ear(), route: _bluetooth);
      expect(find.byKey(const Key('pulse_bluetooth')), findsOneWidget);
      await tester.pumpWidget(const SizedBox());
      await open(tester, PulseDrill.attack, route: _bluetooth);
      expect(find.byKey(const Key('pulse_bluetooth')), findsOneWidget);
      expect(find.textContaining('Kablolu kulaklık'), findsOneWidget);
    });

    testWidgets('no permission means no measurement', (tester) async {
      final ear = _Ear()..granted = false;
      await open(tester, PulseDrill.inner, ear: ear);
      await tester.tap(find.byKey(const Key('pulse_start')));
      await tester.pump();
      await tester.pump();
      expect(find.byKey(const Key('pulse_denied')), findsOneWidget);
      expect(ear.starts, 0);
    });

    testWidgets('a picked tempo is the target', (tester) async {
      final ear = _Ear();
      await open(tester, PulseDrill.inner, ear: ear);
      await tester.tap(find.byKey(const Key('pulse_tempo_90')));
      await tester.pump();
      await toSilence(tester, 90);
      for (var i = 0; i < 6; i++) {
        ear.hear(333 + i * 667);
      }
      await tester.pump(Duration(milliseconds: innerSilentBeats * beatMs(90)));
      await tester.pump();
      expect(find.text('90 vuruş/dk'), findsOneWidget);
      expect(find.textContaining('90,0'), findsOneWidget);
    });
  });
}
