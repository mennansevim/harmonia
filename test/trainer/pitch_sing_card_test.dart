import 'dart:async';
import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:resonia/domain/audio/audio_capture.dart';
import 'package:resonia/domain/audio/pitch_deviation.dart';
import 'package:resonia/trainer/app/scope.dart';
import 'package:resonia/trainer/audio/trainer_audio.dart';
import 'package:resonia/trainer/domain/curriculum.dart';
import 'package:resonia/trainer/domain/trainers.dart';
import 'package:resonia/trainer/learn/lesson_flow.dart';
import 'package:resonia/trainer/learn/pitch_sing_card.dart';
import 'package:resonia/trainer/sing/trainer_pitch_sing_session.dart';
import 'package:resonia/trainer/state/trainer_store.dart';

import '../support/fake_audio_lab_backend.dart';
import '../support/fake_recording_pitch_worker.dart';

const _rate = 16000;

List<double> _sine(double hz, double seconds, {double amp = 0.2}) =>
    List.generate(
      (seconds * _rate).round(),
      (i) => amp * math.sin(2 * math.pi * hz * i / _rate),
    );

List<double> _noise(double seconds) {
  var state = 29;
  return List.generate((seconds * _rate).round(), (_) {
    state = (state * 1103515245 + 12345) & 0x7fffffff;
    return 0.0017 * (state / 0x7fffffff * 2 - 1);
  });
}

class _LiveBackend extends FakeRoutedAudioLabBackend
    implements LiveSampleSource {
  final live = StreamController<List<double>>.broadcast(sync: true);
  @override
  Stream<List<double>> get liveSamples => live.stream;
  @override
  int get liveSampleRateHz => _rate;
}

class _Player implements ReferenceClipPlayer {
  final completion = Completer<void>();
  @override
  Future<PlaybackHandle> playWav(List<int> wavBytes) async =>
      PlaybackHandle(completion.future);
  @override
  Future<void> stop() async {}
  @override
  Future<void> close() async {}
}

class _Rig {
  final backend = _LiveBackend();
  final player = _Player();
  final store = TrainerStore(MemoryTrainerPersistence());
  TrainerPitchSingTarget? target;
  late final LessonNode node = trainerPaths[TrainerKind.pitch]!.nodes
      .firstWhere((n) => n.kind == NodeKind.lesson && n.newItems.length == 1);

  Widget app({bool reduced = false}) => TrainerScope(
    store: store,
    audio: TrainerAudio.silent(),
    liveAudio: true,
    child: MaterialApp(
      builder: (context, child) => MediaQuery(
        data: MediaQuery.of(context).copyWith(disableAnimations: reduced),
        child: child!,
      ),
      home: LessonFlow(
        node: node,
        random: math.Random(3),
        pitchSingSessionFactory: (value) {
          target = value;
          return TrainerPitchSingSession(
            target: value,
            capture: backend,
            referencePlayer: player,
            worker: FakeRecordingPitchWorker(),
            calibrationDuration: const Duration(milliseconds: 1),
            responseDelay: const Duration(milliseconds: 1),
            responseWindow: const Duration(seconds: 1),
          );
        },
      ),
    ),
  );

  Future<void> tap(WidgetTester tester, String key) async {
    final finder = find.byKey(Key(key));
    await tester.ensureVisible(finder);
    await tester.pump();
    await tester.tap(finder);
  }

  /// Opens the sing step, calibrates and runs into the responding phase.
  Future<void> toResponding(
    WidgetTester tester,
    List<double> Function(double hz) answer, {
    bool reduced = false,
  }) async {
    await store.load();
    await tester.pumpWidget(app(reduced: reduced));
    if (find.byKey(const Key('lead_sing')).hitTestable().evaluate().isEmpty) {
      await tester.tap(find.bySemanticsLabel('Dinle'));
      await tester.pumpAndSettle();
    }
    await tester.tap(find.byKey(const Key('lead_sing')));
    await tester.pumpAndSettle();
    expect(find.byKey(const Key('sing_optional_hint')), findsOneWidget);
    backend.nextClip(_noise(2));
    await tap(tester, 'sing_calibrate');
    await tester.pump(const Duration(milliseconds: 5));
    await tester.pumpAndSettle();
    backend.nextClip(answer(target!.frequencyHz));
    await tap(tester, 'sing_start');
    await tester.pump(const Duration(milliseconds: 5));
    player.completion.complete();
    await tester.pump(const Duration(milliseconds: 5));
    await tester.pump(const Duration(milliseconds: 5));
  }

  Future<void> finish(WidgetTester tester) async {
    await tester.pump(const Duration(seconds: 1));
    await tester.pumpAndSettle();
  }
}

List<double> _answer(double hz) => [..._noise(0.3), ..._sine(hz, 1.2)];

Future<void> _waitForLivePitch(WidgetTester tester) async {
  for (var i = 0; i < 20; i++) {
    await tester.runAsync(
      () => Future<void>.delayed(const Duration(milliseconds: 10)),
    );
    await tester.pump();
    if (find.text('Sesini bekliyorum…').evaluate().isEmpty) return;
  }
}

void main() {
  testWidgets('sing step shows live pitch near target and celebrates', (
    tester,
  ) async {
    final rig = _Rig();
    await rig.toResponding(tester, _answer);
    expect(find.byKey(const Key('sing_step_2_current')), findsOneWidget);
    expect(find.byKey(const Key('sing_orb')), findsOneWidget);
    expect(find.byKey(const Key('sing_live_meter')), findsOneWidget);
    expect(find.text('Sesini bekliyorum…'), findsOneWidget);
    rig.backend.live.add(_sine(rig.target!.frequencyHz * 1.01, 0.3));
    await _waitForLivePitch(tester);
    expect(find.byKey(const Key('sing_live_marker')), findsOneWidget);
    expect(find.text('Hedefin üstündesin ↓'), findsOneWidget);

    await rig.finish(tester);
    expect(find.byKey(const Key('sing_celebration')), findsOneWidget);
    expect(find.byKey(const Key('sing_done_badge')), findsOneWidget);
    expect(find.byKey(const Key('sing_feedback')), findsOneWidget);
    expect(find.byKey(const Key('sing_live_meter')), findsNothing);
    expect(rig.store.isComplete(rig.node.id), isFalse);
    expect(rig.store.trainerReps(TrainerKind.pitch), 0);
  });

  testWidgets('a wrong octave gets no live marker and no celebration', (
    tester,
  ) async {
    final rig = _Rig();
    await rig.toResponding(tester, (hz) => _answer(hz * 2));
    rig.backend.live.add(_sine(rig.target!.frequencyHz * 2, 0.3));
    await _waitForLivePitch(tester);
    expect(find.byKey(const Key('sing_live_marker')), findsNothing);
    expect(find.textContaining('oktav tiz duyuluyor'), findsOneWidget);
    await rig.finish(tester);
    expect(find.byKey(const Key('sing_celebration')), findsNothing);
    expect(find.byKey(const Key('sing_done_badge')), findsNothing);
  });

  testWidgets('silence is neutral: no celebration', (tester) async {
    final rig = _Rig();
    await rig.toResponding(tester, (_) => _noise(1.5));
    await rig.finish(tester);
    expect(find.byKey(const Key('sing_not_counted')), findsOneWidget);
    expect(find.byKey(const Key('sing_celebration')), findsNothing);
  });

  testWidgets('reduced motion: orb holds still and result shows at once', (
    tester,
  ) async {
    final rig = _Rig();
    await rig.toResponding(tester, _answer, reduced: true);
    expect(find.byKey(const Key('sing_orb')), findsOneWidget);
    expect(tester.binding.hasScheduledFrame, isFalse);
    await tester.pump(const Duration(seconds: 1));
    await tester.pump();
    await tester.pump();
    expect(find.byKey(const Key('sing_celebration')), findsOneWidget);
    expect(tester.binding.hasScheduledFrame, isFalse);
  });

  group('singFeedbackText', () {
    PitchDeviation off(double cents) => PitchDeviation(
      detectedHz: 440 * math.pow(2, cents / 1200).toDouble(),
      targetHz: 440,
    );

    test('names the target and the measured cents within a semitone', () {
      expect(
        singFeedbackText(off(-18), 'La4'),
        'La4 notasının 18 sent altındaydın; bir dahakine azıcık yükselt.',
      );
      expect(singFeedbackText(off(32), 'La4'), contains('32 sent üstündeydin'));
    });

    test('gives no number past a semitone or on the target', () {
      expect(singFeedbackText(off(140), 'La4'), contains('Başka bir notaya'));
      expect(singFeedbackText(off(140), 'La4'), isNot(contains('sent')));
      expect(singFeedbackText(off(0.2), 'La4'), contains('denk geldin'));
    });
  });
}
