import 'dart:async';
import 'dart:math' as math;
import 'dart:typed_data';

import 'package:flutter_test/flutter_test.dart';
import 'package:resonia/application/single_tone_session.dart';
import 'package:resonia/domain/audio/audio_capture.dart';
import 'package:resonia/domain/models/measurement_provenance.dart';
import 'package:resonia/infrastructure/audio/pcm16_wav.dart';
import 'package:resonia/trainer/audio/synth.dart';
import 'package:resonia/trainer/domain/curriculum.dart';
import 'package:resonia/trainer/domain/music.dart';
import 'package:resonia/trainer/domain/trainers.dart';
import 'package:resonia/trainer/sing/trainer_pitch_sing_session.dart';

import '../support/fake_audio_lab_backend.dart';
import '../support/fake_recording_pitch_worker.dart';

const _rate = 16000;

List<double> _noise(double seconds, {double rms = 0.001}) {
  var state = 17;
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

LessonNode _pitchNode({List<Register> registers = const [Register.medium]}) =>
    LessonNode(
      id: 'pitch-test',
      trainer: TrainerKind.pitch,
      kind: NodeKind.lesson,
      title: 'Test',
      subtitle: 'Test',
      items: const ['0', '4'],
      newItems: const ['4'],
      registers: registers,
    );

class _Player implements ReferenceClipPlayer {
  final calls = <String>[];
  List<int>? bytes;
  Completer<void> completion = Completer<void>();
  Completer<void>? playGate;

  @override
  Future<PlaybackHandle> playWav(List<int> wavBytes) async {
    calls.add('play');
    bytes = List.of(wavBytes);
    await playGate?.future;
    return PlaybackHandle(completion.future);
  }

  @override
  Future<void> stop() async => calls.add('stop');

  @override
  Future<void> close() async => calls.add('close');
}

Future<void> _settle([int ms = 20]) =>
    Future<void>.delayed(Duration(milliseconds: ms));

void main() {
  test('target binds pitch item, register and timbre without a score', () {
    final target = TrainerPitchSingTarget.forNode(
      node: _pitchNode(),
      itemId: '4',
      register: Register.medium,
      timbre: Timbre.clarinet,
    );
    expect(target.midi, 64);
    expect(target.frequencyHz, closeTo(midiToHz(64), 1e-9));
    expect(target.contentVersion, 'trainer-synth-v1:clarinet');
    expect(TrainerPitchSingSession.scoringEnabled, isFalse);
  });

  test('lower choir voice moves the sounding register down', () {
    final target = TrainerPitchSingTarget.forNode(
      node: _pitchNode(registers: const [Register.high]),
      itemId: '0',
      register: Register.high,
      voice: VoicePart.tenor,
    );
    expect(target.register, Register.medium);
    expect(target.midi, 60);
  });

  group('measured range', () {
    TrainerPitchSingTarget target(
      String item, {
      Register register = Register.medium,
      VoicePart? voice,
      (int, int)? range,
    }) => TrainerPitchSingTarget.forNode(
      node: _pitchNode(registers: [register]),
      itemId: item == '0' || item == '4' ? item : '4',
      register: register,
      voice: voice,
      measuredRange: range,
    );

    test('no range keeps the lesson note', () {
      final t = target('4');
      expect(t.midi, 64);
      expect(t.octaveShift, 0);
    });

    test('a lesson note already inside the range stays put', () {
      final t = target('4', range: (55, 72));
      expect(t.midi, 64);
      expect(t.octaveShift, 0);
    });

    test('a note above a low range moves down whole octaves only', () {
      // E4 (64) is above G2–A3; E3 (52) fits two semitones inside.
      final t = target('4', range: (43, 57));
      expect(t.midi, 52);
      expect(t.octaveShift, -1);
      expect(t.frequencyHz, closeTo(midiToHz(52), 1e-9));
      expect(t.midi % 12, 64 % 12);
    });

    test('a high-register drill comes down for a narrow voice', () {
      // High C (72) for a G3–G4 voice: C4 (60) is the singable octave.
      final t = target('0', register: Register.high, range: (55, 67));
      expect(t.midi, 60);
      expect(t.octaveShift, -1);
      expect(t.register, Register.high);
    });

    test('a note below a high range moves up', () {
      final t = target('0', register: Register.low, range: (60, 79));
      expect(t.midi, 72);
      expect(t.octaveShift, 2);
    });

    test('edge margin is preferred, the plain range is the fallback', () {
      // E4 (64): inside 62–74 margin is 64..72, so it stays.
      expect(TrainerPitchSingTarget.singableMidi(64, (62, 74)), 64);
      // C4 (60) in 59–70: margin 61..68 holds no C; plain range keeps 60.
      expect(TrainerPitchSingTarget.singableMidi(60, (59, 70)), 60);
      // C5 (72) in 59–70: margin has no C, plain range has 60.
      expect(TrainerPitchSingTarget.singableMidi(72, (59, 70)), 60);
    });

    test('the nearest fitting octave wins', () {
      // C4 (60) in 44–80: 48, 60 and 72 fit; the note itself wins.
      expect(TrainerPitchSingTarget.singableMidi(60, (44, 80)), 60);
      // Two octaves away when one is not enough: C2-range voice.
      expect(TrainerPitchSingTarget.singableMidi(72, (40, 52)), 48);
      // Only one C fits: 72 in 67–83, 48 in 41–57.
      expect(TrainerPitchSingTarget.singableMidi(60, (67, 83)), 72);
      expect(TrainerPitchSingTarget.singableMidi(60, (41, 57)), 48);
    });

    test('lower choir voice still applies before the range', () {
      final t = target(
        '0',
        register: Register.high,
        voice: VoicePart.tenor,
        range: (48, 64),
      );
      expect(t.register, Register.medium);
      expect(t.midi, 60);
      expect(t.octaveShift, 0);
    });

    test('stored range parsing ignores missing, broken and narrow values', () {
      expect(measuredRange(null), isNull);
      expect(measuredRange('abc'), isNull);
      expect(measuredRange('55'), isNull);
      expect(measuredRange('55-63'), isNull);
      expect(measuredRange('55-64'), (55, 64));
    });
  });

  test(
    'target rejects non-pitch, intro, foreign item and foreign register',
    () {
      final interval = LessonNode(
        id: 'interval-test',
        trainer: TrainerKind.interval,
        kind: NodeKind.lesson,
        title: 'Test',
        subtitle: 'Test',
        items: const ['P5'],
      );
      expect(
        () => TrainerPitchSingTarget.forNode(
          node: interval,
          itemId: 'P5',
          register: Register.medium,
        ),
        throwsArgumentError,
      );
      expect(
        () => TrainerPitchSingTarget.forNode(
          node: _pitchNode(),
          itemId: '7',
          register: Register.medium,
        ),
        throwsArgumentError,
      );
      expect(
        () => TrainerPitchSingTarget.forNode(
          node: _pitchNode(),
          itemId: '0',
          register: Register.high,
        ),
        throwsArgumentError,
      );
    },
  );

  test(
    'generated reference uses dedicated player and preserves evidence source',
    () async {
      final backend = FakeRoutedAudioLabBackend();
      final player = _Player();
      final worker = FakeRecordingPitchWorker();
      final target = TrainerPitchSingTarget.forNode(
        node: _pitchNode(),
        itemId: '4',
        register: Register.medium,
      );
      final session = TrainerPitchSingSession(
        target: target,
        capture: backend,
        referencePlayer: player,
        worker: worker,
        calibrationDuration: const Duration(milliseconds: 1),
        responseDelay: const Duration(milliseconds: 1),
        responseWindow: const Duration(milliseconds: 5),
      );
      backend.nextClip(_noise(2));
      await session.calibrate();
      backend.nextClip(_answer(target.frequencyHz));
      final run = session.startAttempt();
      await _settle(5);
      expect(player.calls, contains('play'));
      expect(player.bytes, isNotEmpty);
      expect(backend.calls, isNot(contains('reference')));
      player.completion.complete();
      await run;
      expect(session.diagnosticOutcome!.needsRetry, isFalse);
      expect(
        session.diagnosticOutcome!.evidence!.provenance.source,
        MeasurementSource.mock,
      );
      expect(
        session.diagnosticOutcome!.deviation!.absoluteCents.abs(),
        lessThan(20),
      );
      await session.close();
      session.dispose();
    },
  );

  test('silent response is neutral and never invokes analyzer', () async {
    final backend = FakeRoutedAudioLabBackend();
    final player = _Player();
    final worker = FakeRecordingPitchWorker();
    final target = TrainerPitchSingTarget.forNode(
      node: _pitchNode(),
      itemId: '0',
      register: Register.medium,
    );
    final session = TrainerPitchSingSession(
      target: target,
      capture: backend,
      referencePlayer: player,
      worker: worker,
      calibrationDuration: const Duration(milliseconds: 1),
      responseDelay: const Duration(milliseconds: 1),
      responseWindow: const Duration(milliseconds: 5),
    );
    backend.nextClip(_noise(2));
    await session.calibrate();
    backend.nextClip(_noise(1.5));
    final run = session.startAttempt();
    await _settle(5);
    player.completion.complete();
    await run;
    expect(session.diagnosticOutcome!.retryReason, SessionRetryReason.quality);
    expect(worker.calls, 0);
    await session.close();
    session.dispose();
  });

  test(
    'incomplete reference cannot start a new take or pitch analysis',
    () async {
      final backend = FakeRoutedAudioLabBackend()..nextClip(_noise(2));
      final player = _Player();
      final worker = FakeRecordingPitchWorker();
      final session = TrainerPitchSingSession(
        target: TrainerPitchSingTarget.forNode(
          node: _pitchNode(),
          itemId: '0',
          register: Register.medium,
        ),
        capture: backend,
        referencePlayer: player,
        worker: worker,
        calibrationDuration: const Duration(milliseconds: 1),
      );
      addTearDown(() async {
        await session.close();
        session.dispose();
      });
      await session.calibrate();
      backend.calls.clear();
      final run = session.startAttempt();
      await Future<void>.delayed(Duration.zero);
      expect(session.phase, SingleToneSessionPhase.referencePlaying);
      player.completion.completeError(
        StateError('Playback did not reach the end'),
      );
      await run;
      expect(session.diagnosticOutcome?.needsRetry, isTrue);
      expect(session.diagnosticOutcome?.evidence, isNull);
      expect(backend.calls, isNot(contains('start')));
      expect(session.canListenBack, isFalse);
      expect(worker.calls, 0);
      expect(player.calls, containsAllInOrder(['play', 'stop']));
    },
  );

  test('cancel during playback cannot publish a late diagnostic', () async {
    final backend = FakeRoutedAudioLabBackend();
    final player = _Player();
    final target = TrainerPitchSingTarget.forNode(
      node: _pitchNode(),
      itemId: '0',
      register: Register.medium,
    );
    final session = TrainerPitchSingSession(
      target: target,
      capture: backend,
      referencePlayer: player,
      worker: FakeRecordingPitchWorker(),
      calibrationDuration: const Duration(milliseconds: 1),
    );
    backend.nextClip(_noise(2));
    await session.calibrate();
    backend.calls.clear();
    final run = session.startAttempt();
    await _settle(5);
    await session.cancel();
    player.completion.complete();
    await run;
    expect(session.phase, SingleToneSessionPhase.idle);
    expect(session.diagnosticOutcome, isNull);
    expect(backend.calls, isNot(contains('start')));
    await session.close();
    session.dispose();
  });

  test('close owns both resources and is idempotent', () async {
    final backend = FakeRoutedAudioLabBackend();
    final player = _Player();
    final session = TrainerPitchSingSession(
      target: TrainerPitchSingTarget.forNode(
        node: _pitchNode(),
        itemId: '0',
        register: Register.medium,
      ),
      capture: backend,
      referencePlayer: player,
      worker: FakeRecordingPitchWorker(),
    );
    await session.close();
    await session.close();
    expect(player.calls.where((call) => call == 'close'), hasLength(1));
    expect(backend.calls.where((call) => call == 'close'), hasLength(1));
    expect(session.phase, SingleToneSessionPhase.closed);
    session.dispose();
  });

  for (final interrupted in [false, true]) {
    test(
      'pending take stays stopped after ${interrupted ? 'route change' : 'cancel'}',
      () async {
        final backend = FakeRoutedAudioLabBackend();
        final player = _Player();
        final target = TrainerPitchSingTarget.forNode(
          node: _pitchNode(),
          itemId: '4',
          register: Register.medium,
        );
        final session = TrainerPitchSingSession(
          target: target,
          capture: backend,
          referencePlayer: player,
          worker: FakeRecordingPitchWorker(),
          calibrationDuration: const Duration(milliseconds: 1),
          responseDelay: const Duration(milliseconds: 1),
          responseWindow: const Duration(milliseconds: 5),
        );
        backend.nextClip(_noise(2));
        await session.calibrate();
        expect(session.canListenBack, isFalse, reason: 'room noise is no take');

        backend.nextClip(_answer(target.frequencyHz));
        final run = session.startAttempt();
        await _settle(5);
        player.completion.complete();
        await run;
        expect(session.canListenBack, isTrue);

        player.calls.clear();
        player.completion = Completer<void>();
        await session.listenBack();
        expect(player.calls, ['play']);
        final wav = Pcm16Wav.decode(Uint8List.fromList(player.bytes!));
        expect(wav.samples, isNotEmpty);

        // A new attempt stops the playback before anything else and drops the
        // old take, so the microphone never hears it.
        backend.nextClip(_answer(target.frequencyHz));
        final again = session.startAttempt();
        expect(session.canListenBack, isFalse);
        await _settle(5);
        expect(player.calls[1], 'stop');
        player.completion.complete();
        await again;
        expect(session.canListenBack, isTrue);

        // Listen-back once, then the second attempt's reference; closed: none.
        expect(player.calls.where((c) => c == 'play').length, 2);

        // A queued new turn must not start after cancellation, even when the
        // previous take's player command had not returned yet.
        player.calls.clear();
        final gate = player.playGate = Completer<void>();
        final replay = session.listenBack();
        await _settle(0);
        expect(player.calls, ['play']);
        backend.calls.clear();
        final pending = session.startAttempt();
        final Future<void> cancel;
        if (interrupted) {
          backend.events.add(AudioLabInterruption.routeChanged);
          cancel = Future<void>.value();
        } else {
          cancel = session.cancel();
        }
        try {
          await _settle(0);
          expect(player.calls, ['play']);
          expect(session.canListenBack, isFalse);
          expect(backend.calls, isNot(contains('start')));
        } finally {
          gate.complete();
        }
        await Future.wait([replay, pending, cancel]);
        expect(player.calls.where((c) => c == 'play'), hasLength(1));
        expect(backend.calls, isNot(contains('start')));
        expect(session.canListenBack, isFalse);
        expect(session.canStart, isTrue);

        await session.close();
        await session.listenBack();
        expect(player.calls.where((c) => c == 'play'), hasLength(1));
      },
    );
  }

  test('route interruption stops replay and revokes the saved take', () async {
    final backend = FakeRoutedAudioLabBackend();
    final player = _Player();
    final target = TrainerPitchSingTarget.forNode(
      node: _pitchNode(),
      itemId: '4',
      register: Register.medium,
    );
    final session = TrainerPitchSingSession(
      target: target,
      capture: backend,
      referencePlayer: player,
      worker: FakeRecordingPitchWorker(),
      calibrationDuration: const Duration(milliseconds: 1),
      responseDelay: const Duration(milliseconds: 1),
      responseWindow: const Duration(milliseconds: 5),
    );
    addTearDown(() async {
      await session.close();
      session.dispose();
    });
    backend.nextClip(_noise(2));
    await session.calibrate();
    backend.nextClip(_answer(target.frequencyHz));
    final attempt = session.startAttempt();
    await _settle(5);
    player.completion.complete();
    await attempt;
    player.calls.clear();
    player.completion = Completer<void>();
    await session.listenBack();
    backend.calls.clear();
    backend.events.add(AudioLabInterruption.audioFocusLost);
    expect(session.canListenBack, isFalse);
    await session.listenBack();
    await _settle(0);
    expect(player.calls, ['play', 'stop']);
    expect(player.completion.isCompleted, isFalse);
    expect(backend.calls, isEmpty);
    expect(session.diagnosticOutcome?.evidence, isNotNull);
  });

  test('route interruption during PCM read leaves no replay take', () async {
    final backend = FakeRoutedAudioLabBackend();
    final player = _Player();
    final target = TrainerPitchSingTarget.forNode(
      node: _pitchNode(),
      itemId: '4',
      register: Register.medium,
    );
    final worker = FakeRecordingPitchWorker();
    final session = TrainerPitchSingSession(
      target: target,
      capture: backend,
      referencePlayer: player,
      worker: worker,
      calibrationDuration: const Duration(milliseconds: 1),
      responseDelay: const Duration(milliseconds: 1),
      responseWindow: const Duration(milliseconds: 5),
    );
    addTearDown(() async {
      await session.close();
      session.dispose();
    });
    backend.nextClip(_noise(2));
    await session.calibrate();
    backend.calls.clear();
    final samples = _answer(target.frequencyHz);
    backend.nextClip(samples);
    final gate = backend.readGate = Completer<CapturedAudioSamples>();
    final readStarted = backend.readStarted = Completer<void>();
    final playing = Completer<void>();
    final finished = Completer<void>();
    session.addListener(() {
      if (session.phase == SingleToneSessionPhase.referencePlaying &&
          !playing.isCompleted) {
        playing.complete();
      }
      if (session.phase == SingleToneSessionPhase.finished &&
          !finished.isCompleted) {
        finished.complete();
      }
    });
    final attempt = session.startAttempt();
    await playing.future;
    player.completion.complete();
    await readStarted.future;
    try {
      expect(backend.calls, contains('read'));
      backend.events.add(AudioLabInterruption.routeChanged);
    } finally {
      gate.complete(
        CapturedAudioSamples(
          sampleRateHz: 16000,
          samples: samples,
          source: MeasurementSource.mock,
        ),
      );
    }
    await attempt;
    await finished.future;
    expect(
      session.diagnosticOutcome?.retryReason,
      SessionRetryReason.interrupted,
    );
    expect(worker.calls, 0);
    expect(session.canListenBack, isFalse);
    await session.listenBack();
    expect(player.calls.where((c) => c == 'play'), hasLength(1));
  });
}
