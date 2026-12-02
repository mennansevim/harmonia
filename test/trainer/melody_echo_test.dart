import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:resonia/application/melody_session.dart';
import 'package:resonia/application/result_history.dart';
import 'package:resonia/domain/audio/audio_capture.dart';
import 'package:resonia/domain/models/exercise.dart';
import 'package:resonia/infrastructure/audio/synthetic_melody_backend.dart';
import 'package:resonia/domain/models/measurement_provenance.dart';
import 'package:resonia/trainer/app/scope.dart';
import 'package:resonia/trainer/domain/music.dart';
import 'package:resonia/trainer/home/home_shell.dart';
import 'package:resonia/trainer/koro/melody_echo.dart';
import 'package:resonia/trainer/koro/melody_echo_levels.dart';

import '../support/fake_audio_lab_backend.dart';
import '../support/fake_recording_pitch_worker.dart';
import 'trainer_app_test.dart' show app, memoryStore, settle;

class _Backend extends FakeRoutedAudioLabBackend
    implements MelodyReferenceBackend, ReplayableTakeSource {
  _Backend(this.reference);
  @override
  final DiagnosticMelodyReference reference;

  CapturedAudioSamples? _take;
  int takePlays = 0;

  @override
  Future<CapturedAudioSamples> readRecording() async {
    final take = await super.readRecording();
    _take = take.samples.isEmpty ? null : take;
    return take;
  }

  @override
  CapturedAudioSamples? get lastTake => _take;
  @override
  void forgetTake() => _take = null;
  @override
  Future<void> playTake() async => takePlays++;
  @override
  Future<void> stopTake() async {}
}

/// Sine tones for [hz], 600 ms each with 200 ms gaps, at 16 kHz.
List<double> _sung(List<double> hz) {
  const rate = 16000;
  final out = List<double>.filled(rate * 3 ~/ 10, 0, growable: true);
  for (final f in hz) {
    for (var i = 0; i < rate * 6 ~/ 10; i++) {
      out.add(0.3 * math.sin(2 * math.pi * f * i / rate));
    }
    out.addAll(List.filled(rate * 2 ~/ 10, 0.0));
  }
  return out;
}

void main() {
  group('echo levels', () {
    test('go from easy to hard and stay within the reference limits', () {
      expect(echoLevels, hasLength(14));
      var previous = 0;
      for (final level in echoLevels) {
        expect(level.melodies.length, greaterThanOrEqualTo(4));
        final notes = level.melodies.first.steps.length;
        expect(notes, greaterThanOrEqualTo(previous));
        previous = notes;
        for (final m in level.melodies) {
          expect(m.steps.length, inInclusiveRange(3, 8));
          expect(m.highest - m.lowest, lessThanOrEqualTo(12));
        }
      }
      final ids = [
        for (final l in echoLevels)
          for (final m in l.melodies) m.id,
      ];
      expect(ids.toSet(), hasLength(ids.length));
    });

    test('melodies are placed inside every practice range', () {
      for (final part in VoicePart.values) {
        for (final level in echoLevels) {
          for (final m in level.melodies) {
            for (final shift in [-2, 0, 2]) {
              final notes = placeMelody(m, part.low, part.high, shift: shift);
              expect(notes.reduce(math.min), greaterThanOrEqualTo(part.low));
              expect(notes.reduce(math.max), lessThanOrEqualTo(part.high));
              // The diagnostic reference accepts 80–1200 Hz only.
              for (final n in notes) {
                expect(midiToHz(n), inInclusiveRange(80, 1200));
              }
            }
          }
        }
      }
    });

    test('the measured range wins over the part, then a neutral default', () {
      expect(echoRange('45-70', VoicePart.soprano), (45, 70));
      expect(echoRange('bad', VoicePart.bass), (40, 64));
      expect(echoRange('60-62', null), (53, 69));
      expect(echoRange(null, null), (53, 69));
    });

    test('slow listening is the same notes at half speed', () {
      final spec = slowEchoSpec([60, 64, 67]);
      expect(spec.events, hasLength(3));
      expect([for (final e in spec.events) e.midiNotes.single], [60, 64, 67]);
      expect(spec.events[1].startSeconds, closeTo(1.6, 1e-9));
      expect(spec.events.first.durationSeconds, closeTo(1.2, 1e-9));
      expect(echoSlowFactor, 2.0);
    });

    test('never picks the same melody twice in a row', () {
      final random = math.Random(1);
      var last = pickEchoMelody(random, 2);
      for (var i = 0; i < 40; i++) {
        final next = pickEchoMelody(random, 2, after: last.id);
        expect(next.id, isNot(last.id));
        last = next;
      }
    });
  });

  testWidgets('listen, sing, compare, and a matched melody unlocks a level', (
    tester,
  ) async {
    final store = memoryStore({'onboardingDone': true, 'setupDone': true});
    final history = InMemoryResultHistory();
    await store.load();
    await tester.pumpWidget(app(store, history: history));
    await settle(tester);
    late _Backend backend;
    var rounds = 0;
    Navigator.of(tester.element(find.byType(HomeShell))).push(
      MaterialPageRoute<void>(
        builder: (_) => MelodyEchoScreen(
          onRoundFinished: () => rounds++,
          random: math.Random(4),
          worker: FakeRecordingPitchWorker.new,
          backendFactory: (reference) => backend = _Backend(reference),
        ),
      ),
    );
    await settle(tester);
    expect(find.byKey(const Key('exercise_header_title')), findsOneWidget);
    expect(find.byKey(const Key('echo_stage')), findsOneWidget);
    expect(find.byKey(const Key('echo_draft_label')), findsOneWidget);
    expect(find.textContaining('SEVİYE 1/14'), findsOneWidget);
    expect(find.byKey(const Key('echo_start')), findsOneWidget);

    await tester.tap(find.byKey(const Key('exercise_info')));
    await settle(tester);
    expect(find.byKey(const Key('exercise_info_sheet')), findsOneWidget);
    expect(find.textContaining('genel puan, XP veya ustalık'), findsOneWidget);
    Navigator.of(
      tester.element(find.byKey(const Key('exercise_info_sheet'))),
    ).pop();
    await settle(tester);

    await tester.tap(find.byKey(const Key('echo_start')));
    await tester.pump();
    backend.nextClip(List.filled(32000, 0.0));
    await tester.pump(const Duration(seconds: 2));
    await tester.pump();
    await tester.pump();
    expect(
      tester.widget<Text>(find.byKey(const Key('echo_status'))).data,
      'Dinle',
    );

    backend.nextClip(
      _sung(backend.reference.frequenciesHz),
      source: MeasurementSource.microphone,
    );
    backend.playbackEnd.complete();
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 600));
    await tester.pump();
    expect(find.byKey(const Key('echo_finish')), findsOneWidget);

    await tester.tap(find.byKey(const Key('echo_finish')));
    for (var i = 0; i < 20; i++) {
      await tester.pump(const Duration(milliseconds: 50));
    }
    await tester.runAsync(() => Future<void>.delayed(Duration.zero));
    await tester.pump();

    expect(
      tester.widget<Text>(find.byKey(const Key('echo_status'))).data,
      'Ezgiyi tuttun',
    );
    for (var i = 0; i < backend.reference.frequenciesHz.length; i++) {
      expect(
        tester.widget<Text>(find.byKey(Key('echo_verdict_$i'))).data,
        'Tuttu',
      );
    }
    expect(store.melodyEchoLevel, 1);
    expect(rounds, 1, reason: 'one finished round reports once');
    final entries = await history.load();
    expect(entries, hasLength(1));
    expect(entries.single.result.skill, Skill.melody);
    expect(entries.single.result.scores.overall.isMeasured, isFalse);
    expect(entries.single.result.scores.memory.isMeasured, isTrue);
    expect(
      entries.single.result.provenance.source,
      MeasurementSource.microphone,
    );
    expect(
      entries.single.result.measurements['deviceAccuracyVerified'],
      isFalse,
    );
    expect(find.byKey(const Key('echo_next')), findsOneWidget);
    await tester.tap(find.byKey(const Key('echo_listen_back')));
    await tester.pump();
    expect(backend.takePlays, 1, reason: 'the finished take plays back');
    await tester.pumpWidget(const SizedBox());
    await tester.pump(const Duration(seconds: 1));
  });

  testWidgets('a lower success bar passes a melody with one wrong note', (
    tester,
  ) async {
    final store = memoryStore({
      'onboardingDone': true,
      'setupDone': true,
      'passPercent': 60,
    });
    await store.load();
    await tester.pumpWidget(app(store));
    await settle(tester);
    late _Backend backend;
    Navigator.of(tester.element(find.byType(HomeShell))).push(
      MaterialPageRoute<void>(
        builder: (_) => MelodyEchoScreen(
          random: math.Random(4),
          worker: FakeRecordingPitchWorker.new,
          backendFactory: (reference) => backend = _Backend(reference),
        ),
      ),
    );
    await settle(tester);
    await tester.tap(find.byKey(const Key('echo_start')));
    await tester.pump();
    backend.nextClip(List.filled(32000, 0.0));
    await tester.pump(const Duration(seconds: 2));
    await tester.pump();
    await tester.pump();
    final hz = [...backend.reference.frequenciesHz];
    // The last note three semitones sharp: a wrong pitch, not an octave.
    hz[hz.length - 1] *= math.pow(2, 3 / 12);
    backend.nextClip(_sung(hz), source: MeasurementSource.microphone);
    backend.playbackEnd.complete();
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 600));
    await tester.pump();
    await tester.tap(find.byKey(const Key('echo_finish')));
    for (var i = 0; i < 20; i++) {
      await tester.pump(const Duration(milliseconds: 50));
    }
    await tester.runAsync(() => Future<void>.delayed(Duration.zero));
    await tester.pump();
    expect(hz.length, inInclusiveRange(3, 8));
    expect(
      tester.widget<Text>(find.byKey(const Key('echo_status'))).data,
      'Ezgiyi tuttun',
    );
    expect(store.melodyEchoLevel, 1);
    await tester.pumpWidget(const SizedBox());
    await tester.pump(const Duration(seconds: 1));
  });

  testWidgets('the top level opens with an eight-note melody', (tester) async {
    final store = memoryStore({
      'onboardingDone': true,
      'setupDone': true,
      'melodyEchoLevel': 13,
    });
    await store.load();
    await tester.pumpWidget(app(store));
    await settle(tester);
    Navigator.of(tester.element(find.byType(HomeShell))).push(
      MaterialPageRoute<void>(
        builder: (_) => MelodyEchoScreen(
          random: math.Random(4),
          worker: FakeRecordingPitchWorker.new,
          backendFactory: _Backend.new,
        ),
      ),
    );
    await settle(tester);
    expect(find.textContaining('SEVİYE 14/14'), findsOneWidget);
    expect(find.textContaining('8 nota.'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  test('the echo level is read back from the saved document', () async {
    final store = memoryStore({'melodyEchoLevel': 3});
    await store.load();
    expect(store.melodyEchoLevel, 3);
  });

  for (final exam in [false, true]) {
    testWidgets('slow listening is offered in practice only (exam=$exam)', (
      tester,
    ) async {
      final store = memoryStore({'onboardingDone': true, 'setupDone': true});
      await store.load();
      await tester.pumpWidget(app(store));
      await settle(tester);
      Navigator.of(tester.element(find.byType(HomeShell))).push(
        MaterialPageRoute<void>(
          builder: (_) => MelodyEchoScreen(
            examMode: exam,
            random: math.Random(4),
            worker: FakeRecordingPitchWorker.new,
            backendFactory: _Backend.new,
          ),
        ),
      );
      await settle(tester);
      expect(find.byKey(const Key('echo_start')), findsOneWidget);
      expect(
        find.byKey(const Key('echo_slow')),
        exam ? findsNothing : findsOneWidget,
      );
      if (!exam) {
        final audio = TrainerScope.of(
          tester.element(find.byType(MelodyEchoScreen)),
        ).audio;
        await tester.tap(find.byKey(const Key('echo_slow')));
        await tester.pump();
        expect(audio.playing.value, isTrue);
        // Leaving the screen must stop it before another screen can open
        // the microphone.
        Navigator.of(tester.element(find.byType(MelodyEchoScreen))).pop();
        await settle(tester);
        expect(audio.playing.value, isFalse);
        expect(tester.takeException(), isNull);
      }
      await tester.pumpWidget(const SizedBox());
      await settle(tester);
    });
  }
}
