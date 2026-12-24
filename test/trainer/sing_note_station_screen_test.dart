import 'dart:async';
import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:resonia/application/single_tone_session.dart';
import 'package:resonia/domain/audio/audio_capture.dart';
import 'package:resonia/trainer/app/scope.dart';
import 'package:resonia/trainer/audio/trainer_audio.dart';
import 'package:resonia/trainer/sing/dot_sphere.dart';
import 'package:resonia/trainer/sing/sing_note_station_screen.dart';
import 'package:resonia/trainer/sing/trainer_pitch_sing_session.dart';
import 'package:resonia/trainer/state/trainer_store.dart';

import '../support/fake_audio_lab_backend.dart';
import '../support/fake_recording_pitch_worker.dart';

const _rate = 16000;

List<double> _noise(double seconds, {double rms = 0.001}) {
  var state = 29;
  final amp = rms * math.sqrt(3);
  return List.generate((seconds * _rate).round(), (_) {
    state = (state * 1103515245 + 12345) & 0x7fffffff;
    return amp * (state / 0x7fffffff * 2 - 1);
  });
}

List<double> _answer(double hz) => [
  ..._noise(0.3),
  ...List.generate(
    (_rate * 1.2).round(),
    (i) => 0.2 * math.sin(2 * math.pi * hz * i / _rate),
  ),
];

class _Player implements ReferenceClipPlayer {
  final calls = <String>[];
  final completion = Completer<void>();

  @override
  Future<PlaybackHandle> playWav(List<int> wavBytes) async {
    calls.add('play');
    return PlaybackHandle(completion.future);
  }

  @override
  Future<void> stop() async => calls.add('stop');

  @override
  Future<void> close() async => calls.add('close');
}

Widget _app(
  TrainerStore store, {
  VoidCallback? onRoundFinished,
  TrainerPitchSingSession Function(TrainerPitchSingTarget)? factory,
}) => TrainerScope(
  store: store,
  audio: TrainerAudio.silent(),
  liveAudio: true,
  child: MaterialApp(
    home: SingNoteStationScreen(
      onRoundFinished: onRoundFinished,
      sessionFactory: factory,
    ),
  ),
);

Future<void> _tapKey(WidgetTester tester, String key) async {
  final finder = find.byKey(Key(key));
  await tester.ensureVisible(finder);
  await tester.pump();
  await tester.tap(finder);
}

void main() {
  test('standalone target moves only the octave into the range', () {
    final plain = TrainerPitchSingTarget.standalone(id: 't', midi: 60);
    expect(plain.midi, 60);
    expect(plain.octaveShift, 0);
    final low = TrainerPitchSingTarget.standalone(
      id: 't',
      midi: 60,
      measuredRange: (40, 55),
    );
    expect(low.midi % 12, 0);
    expect(low.midi, inInclusiveRange(40, 55));
    expect(low.octaveShift, -1);
  });

  testWidgets('station runs one unscored round and reports it once', (
    tester,
  ) async {
    final store = TrainerStore(MemoryTrainerPersistence());
    await store.load();
    final backend = FakeRoutedAudioLabBackend();
    final player = _Player();
    TrainerPitchSingTarget? target;
    var rounds = 0;
    await tester.pumpWidget(
      _app(
        store,
        onRoundFinished: () => rounds++,
        factory: (value) {
          target = value;
          return TrainerPitchSingSession(
            target: value,
            capture: backend,
            referencePlayer: player,
            worker: FakeRecordingPitchWorker(),
            calibrationDuration: const Duration(milliseconds: 1),
            responseDelay: const Duration(milliseconds: 1),
            responseWindow: const Duration(milliseconds: 5),
          );
        },
      ),
    );
    await tester.pump();
    // Trainer header, no legacy "Deneysel" pill, no open microphone yet.
    expect(find.text('Tek ses'), findsOneWidget);
    expect(find.text('Puansız'), findsOneWidget);
    expect(find.text('Deneysel'), findsNothing);
    expect(target!.midi, 60);
    expect(backend.calls, isNot(contains('permission')));
    expect(find.byKey(const Key('sing_calibrate')), findsOneWidget);

    final stage = tester.getRect(find.byKey(const Key('sing_card')));
    // No live reading is claimed while the microphone is closed.
    expect(find.text('Canlı tahmin · puan değil'), findsNothing);

    backend.nextClip(_noise(2));
    await _tapKey(tester, 'sing_calibrate');
    await tester.pump(const Duration(milliseconds: 5));
    await tester.pumpAndSettle();
    expect(find.byKey(const Key('sing_start')), findsOneWidget);
    expect(tester.getRect(find.byKey(const Key('sing_card'))), stage);

    backend.nextClip(_answer(target!.frequencyHz));
    await _tapKey(tester, 'sing_start');
    await tester.pump(const Duration(milliseconds: 5));
    player.completion.complete();
    await tester.pump(const Duration(milliseconds: 20));
    await tester.pumpAndSettle();
    expect(find.textContaining('Tanısal fark:'), findsOneWidget);
    expect(tester.getRect(find.byKey(const Key('sing_card'))), stage);
    expect(find.textContaining('puan değil'), findsOneWidget);
    expect(find.byKey(const Key('sing_scale')), findsOneWidget);
    expect(rounds, 1);
    expect(store.xp, 0);

    await tester.pumpWidget(const SizedBox());
    await tester.pumpAndSettle();
    expect(rounds, 1);
  });

  testWidgets('the dots follow the round; a wrong octave wins no tick', (
    tester,
  ) async {
    final store = TrainerStore(MemoryTrainerPersistence());
    await store.load();
    final backend = FakeRoutedAudioLabBackend();
    final player = _Player();
    late TrainerPitchSingSession session;
    await tester.pumpWidget(
      _app(
        store,
        factory: (value) => session = TrainerPitchSingSession(
          target: value,
          capture: backend,
          referencePlayer: player,
          worker: FakeRecordingPitchWorker(),
          calibrationDuration: const Duration(milliseconds: 100),
          responseDelay: const Duration(milliseconds: 500),
          responseWindow: const Duration(seconds: 2),
        ),
      ),
    );
    await tester.pump();
    DotSphere dots() => tester.widget(find.byType(DotSphere));
    bool night() => tester.widget<SingerNight>(find.byType(SingerNight)).on;
    final place = tester.getRect(find.byType(DotSphere));
    void expectTurn(DotTurn turn, {required bool dark}) {
      expect(dots().turn, turn);
      expect(night(), dark);
      expect(tester.getRect(find.byType(DotSphere)), place);
    }

    backend.nextClip(_noise(2));
    await _tapKey(tester, 'sing_calibrate');
    await tester.pump(const Duration(milliseconds: 20));
    expect(session.phase, SingleToneSessionPhase.calibrating);
    // Not the singer's turn, though the microphone is open.
    expectTurn(DotTurn.rest, dark: false);
    await tester.pump(const Duration(milliseconds: 100));
    await tester.pumpAndSettle();

    backend.nextClip(_answer(session.target.frequencyHz * 2));
    await _tapKey(tester, 'sing_start');
    await tester.pump(const Duration(milliseconds: 20));
    expectTurn(DotTurn.listen, dark: false);
    // The sphere takes as long as the note that is really played.
    expect(dots().gather, session.referenceDuration);
    expect(
      session.referenceDuration,
      greaterThanOrEqualTo(const Duration(milliseconds: 1300)),
    );
    player.completion.complete();
    await tester.pump(const Duration(milliseconds: 20));
    await tester.pump(const Duration(milliseconds: 100));
    expectTurn(DotTurn.ready, dark: true);
    await tester.pump(const Duration(milliseconds: 500));
    await tester.pump();
    expectTurn(DotTurn.sing, dark: true);
    expect(find.text('Canlı tahmin · puan değil'), findsOneWidget);
    await tester.pump(const Duration(seconds: 2));
    await tester.pumpAndSettle();
    expect(session.phase, SingleToneSessionPhase.finished);
    expectTurn(DotTurn.rest, dark: false);
    expect(find.byKey(const Key('sing_done_badge')), findsNothing);
  });

  testWidgets('session failure stays neutral', (tester) async {
    final store = TrainerStore(MemoryTrainerPersistence());
    await store.load();
    await tester.pumpWidget(
      _app(store, factory: (_) => throw UnsupportedError('test-only')),
    );
    await tester.pump();
    expect(find.byKey(const Key('sing_station_unavailable')), findsOneWidget);
    expect(find.textContaining('başlatılamadı'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });
}
