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
import 'package:resonia/trainer/domain/kept_takes.dart';
import 'package:resonia/trainer/home/home_shell.dart';
import 'package:resonia/trainer/koro/melody_echo.dart';
import 'package:resonia/trainer/koro/melody_echo_levels.dart';
import 'package:resonia/trainer/ranking/duel_screen.dart';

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

    test('a transition is two neighbouring notes, slow or normal', () {
      final normal = transitionEchoSpec([60, 64, 67, 65], 1);
      expect([for (final e in normal.events) e.midiNotes.single], [64, 67]);
      expect(normal.events[1].startSeconds, closeTo(0.8, 1e-9));
      expect(normal.events.first.durationSeconds, closeTo(0.6, 1e-9));
      final slow = transitionEchoSpec([60, 64, 67, 65], 2, slow: true);
      expect([for (final e in slow.events) e.midiNotes.single], [67, 65]);
      expect(slow.events[1].startSeconds, closeTo(1.6, 1e-9));
      expect(slow.events.first.durationSeconds, closeTo(1.2, 1e-9));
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

  for (final exam in [false, true]) {
    testWidgets('two-note practice is offered in practice only (exam=$exam)', (
      tester,
    ) async {
      final store = memoryStore({'onboardingDone': true, 'setupDone': true});
      final history = InMemoryResultHistory();
      await store.load();
      await tester.pumpWidget(app(store, history: history));
      await settle(tester);
      _Backend? backend;
      Navigator.of(tester.element(find.byType(HomeShell))).push(
        MaterialPageRoute<void>(
          builder: (_) => MelodyEchoScreen(
            examMode: exam,
            random: math.Random(4),
            worker: FakeRecordingPitchWorker.new,
            backendFactory: (reference) => backend = _Backend(reference),
          ),
        ),
      );
      await settle(tester);
      expect(
        find.byKey(const Key('echo_drill')),
        exam ? findsNothing : findsOneWidget,
      );
      if (exam) {
        await tester.pumpWidget(const SizedBox());
        await settle(tester);
        return;
      }
      final audio = TrainerScope.of(
        tester.element(find.byType(MelodyEchoScreen)),
      ).audio;
      final level = store.melodyEchoLevel;

      await tester.tap(find.byKey(const Key('echo_drill')));
      await settle(tester);
      expect(find.byKey(const Key('drill_title')), findsOneWidget);
      // Every neighbouring pair of the placed melody, as large rows.
      final notes = find.byKey(const Key('drill_pair_0'));
      expect(notes, findsOneWidget);
      var pairs = 0;
      while (find.byKey(Key('drill_pair_$pairs')).evaluate().isNotEmpty) {
        pairs++;
      }
      expect(pairs, greaterThanOrEqualTo(2));
      expect(find.byKey(const Key('drill_cue')), findsNothing);

      // Picking the last pair plays it slowly at once.
      await tester.tap(find.byKey(Key('drill_pair_${pairs - 1}')));
      await tester.pump();
      expect(audio.playing.value, isTrue);
      expect(find.byKey(const Key('drill_cue')), findsOneWidget);
      expect(audio.playLength, const Duration(milliseconds: 2800));
      await tester.tap(find.byKey(const Key('drill_play')));
      await tester.pump();
      expect(audio.playLength, const Duration(milliseconds: 1400));
      await tester.tap(find.byKey(const Key('drill_play_slow')));
      await tester.pump();
      expect(audio.playLength, const Duration(milliseconds: 2800));

      // Nothing is measured, stored or unlocked by the practice.
      expect(backend, isNull, reason: 'no microphone session opened');
      expect(store.melodyEchoLevel, level);
      expect(await history.load(), isEmpty);

      // Back to the whole melody: the sheet closes, the study sound stops
      // and the normal round starts.
      await tester.tap(find.byKey(const Key('drill_back')));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 400));
      expect(find.byKey(const Key('drill_title')), findsNothing);
      expect(backend, isNotNull, reason: 'the normal round opened');
      expect(find.byKey(const Key('echo_start')), findsNothing);
      await tester.pumpWidget(const SizedBox());
      await tester.pump(const Duration(seconds: 1));
    });
  }

  testWidgets('closing the sheet stops a two-note playback', (tester) async {
    final store = memoryStore({'onboardingDone': true, 'setupDone': true});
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
    final audio = TrainerScope.of(
      tester.element(find.byType(MelodyEchoScreen)),
    ).audio;
    await tester.tap(find.byKey(const Key('echo_drill')));
    await settle(tester);
    await tester.tap(find.byKey(const Key('drill_pair_0')));
    await tester.pump();
    expect(audio.playing.value, isTrue);
    // Closing the sheet without going back stops the sound too.
    Navigator.of(tester.element(find.byKey(const Key('drill_title')))).pop();
    await settle(tester);
    expect(audio.playing.value, isFalse);
    expect(find.byKey(const Key('echo_start')), findsOneWidget);
    await tester.pumpWidget(const SizedBox());
    await settle(tester);
  });

  /// One measured microphone round, sung right, on an open echo screen.
  Future<void> singRound(
    WidgetTester tester,
    _Backend Function() backend,
  ) async {
    await tester.tap(find.byKey(const Key('echo_start')));
    await tester.pump();
    backend().nextClip(List.filled(32000, 0.0));
    await tester.pump(const Duration(seconds: 2));
    await tester.pump();
    await tester.pump();
    backend().nextClip(
      _sung(backend().reference.frequenciesHz),
      source: MeasurementSource.microphone,
    );
    backend().playbackEnd.complete();
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 600));
    await tester.pump();
    await tester.tap(find.byKey(const Key('echo_finish')));
    for (var i = 0; i < 20; i++) {
      await tester.pump(const Duration(milliseconds: 50));
    }
    await tester.runAsync(() => Future<void>.delayed(Duration.zero));
    await tester.pump();
  }

  for (final exam in [false, true]) {
    testWidgets('a measured take can be kept in practice only (exam=$exam)', (
      tester,
    ) async {
      final store = memoryStore({'onboardingDone': true, 'setupDone': true});
      await store.load();
      final kept = InMemoryKeptTakeStore();
      await tester.pumpWidget(app(store, keptTakes: kept));
      await settle(tester);
      late _Backend backend;
      Navigator.of(tester.element(find.byType(HomeShell))).push(
        MaterialPageRoute<void>(
          builder: (_) => MelodyEchoScreen(
            examMode: exam,
            random: math.Random(4),
            worker: FakeRecordingPitchWorker.new,
            backendFactory: (reference) => backend = _Backend(reference),
          ),
        ),
      );
      await settle(tester);
      expect(find.byKey(const Key('echo_keep')), findsNothing);
      await singRound(tester, () => backend);
      expect(
        tester.widget<Text>(find.byKey(const Key('echo_status'))).data,
        'Ezgiyi tuttun',
      );
      if (exam) {
        expect(find.byKey(const Key('echo_keep')), findsNothing);
      } else {
        expect(find.byKey(const Key('echo_keep')), findsOneWidget);
        await tester.tap(find.byKey(const Key('echo_keep')));
        await settle(tester);
        expect(find.byKey(const Key('keep_title')), findsOneWidget);
        expect(find.textContaining('yalnız bu cihazda'), findsOneWidget);
        // Cancelling keeps nothing.
        await tester.tap(find.byKey(const Key('keep_cancel')));
        await settle(tester);
        expect(await kept.list(), isEmpty);

        await tester.tap(find.byKey(const Key('echo_keep')));
        await settle(tester);
        await tester.tap(find.byKey(const Key('keep_confirm')));
        await settle(tester);
        final takes = await kept.list();
        expect(takes, hasLength(1));
        expect(
          [for (final n in takes.single.notes) midiToHz(n)],
          [for (final hz in backend.reference.frequenciesHz) closeTo(hz, 1e-6)],
        );
        expect(takes.single.contentVersion, echoContentVersion);
        expect(find.byKey(const Key('echo_keep')), findsNothing);
      }
      await tester.pumpWidget(const SizedBox());
      await tester.pump(const Duration(seconds: 1));
    });
  }

  testWidgets('a full device keeps nothing and says so', (tester) async {
    final store = memoryStore({'onboardingDone': true, 'setupDone': true});
    await store.load();
    final kept = InMemoryKeptTakeStore()..failNextKeep = true;
    await tester.pumpWidget(app(store, keptTakes: kept));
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
    await singRound(tester, () => backend);
    await tester.tap(find.byKey(const Key('echo_keep')));
    await settle(tester);
    await tester.tap(find.byKey(const Key('keep_confirm')));
    await settle(tester);
    expect(await kept.list(), isEmpty);
    expect(find.textContaining('saklanamadı'), findsOneWidget);
    expect(find.byKey(const Key('echo_keep')), findsOneWidget);
    await tester.pumpWidget(const SizedBox());
    await tester.pump(const Duration(seconds: 1));
  });

  testWidgets('singing a kept melody again uses the very same notes', (
    tester,
  ) async {
    final store = memoryStore({'onboardingDone': true, 'setupDone': true});
    await store.load();
    final melody = echoLevels[2].melodies[1];
    final notes = [for (final n in melody.steps) n + 50];
    final take = KeptTake(
      id: 'a',
      melodyId: melody.id,
      melodyName: melody.name,
      contentVersion: echoContentVersion,
      notes: notes,
      level: 2,
      recordedAt: DateTime(2026, 12, 1),
      sampleRateHz: 16000,
    );
    await tester.pumpWidget(app(store));
    await settle(tester);
    late _Backend backend;
    Navigator.of(tester.element(find.byType(HomeShell))).push(
      MaterialPageRoute<void>(
        builder: (_) => MelodyEchoScreen(
          again: take,
          random: math.Random(9),
          worker: FakeRecordingPitchWorker.new,
          backendFactory: (reference) => backend = _Backend(reference),
        ),
      ),
    );
    await settle(tester);
    expect(
      tester.widget<Text>(find.byKey(const Key('echo_melody'))).data,
      melody.name,
    );
    expect(find.textContaining('SEVİYE 3/'), findsOneWidget);
    await tester.tap(find.byKey(const Key('echo_start')));
    await tester.pump();
    expect(backend.reference.frequenciesHz, [
      for (final n in notes) closeTo(midiToHz(n), 1e-6),
    ]);
    await tester.pumpWidget(const SizedBox());
    await tester.pump(const Duration(seconds: 1));
  });

  testWidgets('a lesson step: its melody, no level change, back to lesson', (
    tester,
  ) async {
    final store = memoryStore({'onboardingDone': true, 'setupDone': true});
    await store.load();
    await tester.pumpWidget(app(store));
    await settle(tester);
    late _Backend backend;
    var rounds = 0;
    Navigator.of(tester.element(find.byType(HomeShell))).push(
      MaterialPageRoute<void>(
        builder: (_) => MelodyEchoScreen(
          lessonMelodyId: 'l5-hill',
          onRoundFinished: () => rounds++,
          random: math.Random(4),
          worker: FakeRecordingPitchWorker.new,
          backendFactory: (reference) => backend = _Backend(reference),
        ),
      ),
    );
    await settle(tester);
    expect(
      tester.widget<Text>(find.byKey(const Key('echo_melody'))).data,
      'Tepe',
    );
    await singRound(tester, () => backend);
    expect(rounds, 1);
    expect(
      tester.widget<Text>(find.byKey(const Key('echo_status'))).data,
      'Ezgiyi tuttun',
    );
    expect(store.melodyEchoLevel, 0, reason: 'a lesson moves no level');
    expect(find.byKey(const Key('echo_next')), findsNothing);
    expect(find.byKey(const Key('echo_lesson_back')), findsOneWidget);
    await tester.tap(find.byKey(const Key('echo_lesson_back')));
    await settle(tester);
    expect(find.byType(MelodyEchoScreen), findsNothing);
    await tester.pumpWidget(const SizedBox());
    await tester.pump(const Duration(seconds: 1));
  });

  testWidgets('a drill step opens two-note practice at once', (tester) async {
    final store = memoryStore({'onboardingDone': true, 'setupDone': true});
    await store.load();
    await tester.pumpWidget(app(store));
    await settle(tester);
    Navigator.of(tester.element(find.byType(HomeShell))).push(
      MaterialPageRoute<void>(
        builder: (_) => MelodyEchoScreen(
          lessonMelodyId: 'l5-hill',
          drillFirst: true,
          random: math.Random(4),
          worker: FakeRecordingPitchWorker.new,
          backendFactory: _Backend.new,
        ),
      ),
    );
    await settle(tester);
    expect(find.byKey(const Key('drill_title')), findsOneWidget);
    expect(find.byKey(const Key('drill_pair_3')), findsOneWidget);
    expect(find.byKey(const Key('drill_pair_4')), findsNothing);
    await tester.pumpWidget(const SizedBox());
    await settle(tester);
  });

  testWidgets('the mock exam melody comes back for practice', (tester) async {
    final store = memoryStore({'onboardingDone': true, 'setupDone': true});
    await store.load();
    await tester.pumpWidget(app(store));
    await settle(tester);
    late _Backend backend;
    EchoPlacement? placed;
    Navigator.of(tester.element(find.byType(HomeShell))).push(
      MaterialPageRoute<void>(
        builder: (_) => MelodyEchoScreen(
          examMode: true,
          onPlaced: (p) => placed = p,
          random: math.Random(4),
          worker: FakeRecordingPitchWorker.new,
          backendFactory: (reference) => backend = _Backend(reference),
        ),
      ),
    );
    await settle(tester);
    await singRound(tester, () => backend);
    expect(placed, isNotNull);
    expect(
      [for (final n in placed!.notes) midiToHz(n)],
      [for (final hz in backend.reference.frequenciesHz) closeTo(hz, 1e-6)],
    );
    final name = tester.widget<Text>(find.byKey(const Key('echo_melody'))).data;
    await tester.pumpWidget(const SizedBox());
    await tester.pump(const Duration(seconds: 1));

    // Practice opens on that very melody, two-note practice first.
    await tester.pumpWidget(app(store));
    await settle(tester);
    Navigator.of(tester.element(find.byType(HomeShell))).push(
      MaterialPageRoute<void>(
        builder: (_) => MelodyEchoScreen(
          placement: placed,
          drillFirst: true,
          random: math.Random(99),
          worker: FakeRecordingPitchWorker.new,
          backendFactory: _Backend.new,
        ),
      ),
    );
    await settle(tester);
    expect(find.byKey(const Key('drill_title')), findsOneWidget);
    expect(
      find.byKey(Key('drill_pair_${placed!.notes.length - 2}')),
      findsOneWidget,
    );
    Navigator.of(tester.element(find.byKey(const Key('drill_title')))).pop();
    await settle(tester);
    expect(
      tester.widget<Text>(find.byKey(const Key('echo_melody'))).data,
      name,
    );
    await tester.pumpWidget(const SizedBox());
    await settle(tester);
  });

  testWidgets('large text on a small phone: the result actions fit', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(320, 568);
    tester.view.devicePixelRatio = 1;
    tester.platformDispatcher.textScaleFactorTestValue = 2;
    addTearDown(tester.view.reset);
    addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
    final store = memoryStore({'onboardingDone': true, 'setupDone': true});
    await store.load();
    await tester.pumpWidget(app(store, keptTakes: InMemoryKeptTakeStore()));
    for (var n = 0; n < 6; n++) {
      await tester.pump(const Duration(milliseconds: 100));
    }
    expect(tester.takeException(), isNull, reason: 'home fits');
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
    for (var n = 0; n < 6; n++) {
      await tester.pump(const Duration(milliseconds: 100));
    }
    // The opening frames of the push can be 1–2 px short at this size; the
    // settled screen and the result must fit.
    tester.takeException();
    await tester.pump(const Duration(milliseconds: 100));
    expect(tester.takeException(), isNull, reason: 'the settled screen fits');
    await singRound(tester, () => backend);
    expect(tester.takeException(), isNull);
    for (final key in ['echo_next', 'echo_keep', 'echo_drill', 'echo_slow']) {
      await tester.ensureVisible(find.byKey(Key(key)));
      await tester.pump();
      expect(find.byKey(Key(key)).hitTestable(), findsOneWidget, reason: key);
    }
    await tester.pumpWidget(const SizedBox());
    await tester.pump(const Duration(seconds: 1));
  });

  for (final mic in [true, false]) {
    testWidgets('duel mode (${mic ? 'microphone' : 'not a microphone'}): '
        'own range, no study aids, only a microphone take is reported, once, '
        'and no level unlocks', (tester) async {
      final store = memoryStore({'onboardingDone': true, 'setupDone': true});
      await store.load();
      await tester.pumpWidget(app(store, history: InMemoryResultHistory()));
      await settle(tester);
      late _Backend backend;
      final scores = <(int, int)>[];
      Navigator.of(tester.element(find.byType(HomeShell))).push(
        MaterialPageRoute<void>(
          builder: (_) => MelodyEchoScreen(
            duelMelodyId: 'l1-up',
            onDuelScored: (r, s) => scores.add((r, s)),
            worker: FakeRecordingPitchWorker.new,
            backendFactory: (reference) => backend = _Backend(reference),
          ),
        ),
      );
      await settle(tester);
      expect(
        tester.widget<Text>(find.byKey(const Key('echo_melody'))).data,
        duelMelody('l1-up')!.name,
      );
      expect(find.byKey(const Key('echo_slow')), findsNothing);
      expect(find.byKey(const Key('echo_drill')), findsNothing);

      await tester.tap(find.byKey(const Key('echo_start')));
      await tester.pump();
      backend.nextClip(List.filled(32000, 0.0));
      await tester.pump(const Duration(seconds: 2));
      await tester.pump();
      await tester.pump();
      backend.nextClip(
        _sung(backend.reference.frequenciesHz),
        source: mic
            ? MeasurementSource.microphone
            : MeasurementSource.synthetic,
      );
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

      expect(scores, mic ? [(3, 3)] : isEmpty);
      expect(store.melodyEchoLevel, 0, reason: 'a duel unlocks no level');
      expect(
        find.byKey(const Key('echo_duel_back')),
        mic ? findsOneWidget : findsNothing,
      );
      expect(find.byKey(const Key('echo_next')), findsNothing);
      await tester.pumpWidget(const SizedBox());
      await tester.pump(const Duration(seconds: 1));
    });
  }
}
