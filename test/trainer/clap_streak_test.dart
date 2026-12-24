import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:resonia/domain/audio/audio_capture.dart';
import 'package:resonia/domain/models/measurement_provenance.dart';
import 'package:resonia/features/rhythm_imitation/jelly_scene.dart';
import 'package:resonia/trainer/home/home_shell.dart';
import 'package:resonia/trainer/koro/aksak_patterns.dart';
import 'package:resonia/trainer/koro/clap_rhythm.dart';
import 'package:resonia/trainer/koro/clap_stage.dart';
import 'package:resonia/trainer/koro/voice_count.dart';
import 'dart:math' as math;
import 'package:resonia/trainer/state/trainer_store.dart';
import 'package:resonia/trainer/ui/clap_bird.dart';
import 'package:resonia/trainer/ui/round_streak.dart';

import 'trainer_app_test.dart' show app, memoryStore, settle, tapKey;

class _Ear implements ClapListener {
  @override
  final MeasurementSource source = MeasurementSource.microphone;
  void Function(int ms)? _onClap;
  bool stopped = false;
  void clap(int ms) => _onClap?.call(ms);
  @override
  Future<bool> requestPermission() async => true;
  @override
  Future<void> start(void Function(int ms) onClap) async {
    stopped = false;
    _onClap = onClap;
  }

  @override
  Future<void> stop() async => stopped = true;
  @override
  Future<void> close() async {}
}

class _Player implements ReferenceClipPlayer {
  @override
  Future<PlaybackHandle> playWav(List<int> wavBytes) async =>
      PlaybackHandle(Future.value());
  @override
  Future<void> stop() async {}
  @override
  Future<void> close() async {}
}

JellyScene _scene(WidgetTester tester) =>
    tester.widget<JellyScene>(find.byType(JellyScene));

String? _status(WidgetTester tester) =>
    tester.widget<Text>(find.byKey(const Key('clap_status'))).data;

Future<_Ear> _open(WidgetTester tester, TrainerStore store) async {
  await tester.pumpWidget(app(store));
  await settle(tester);
  final ear = _Ear();
  Navigator.of(tester.element(find.byType(HomeShell))).push(
    MaterialPageRoute<void>(
      builder: (_) => ClapRhythmScreen(player: _Player(), listener: ear),
    ),
  );
  await settle(tester);
  return ear;
}

/// Plays the rhythm until the microphone is open.
Future<void> _toTurn(WidgetTester tester, ClapRhythm rhythm, Key start) async {
  await tester.tap(find.byKey(start));
  await tester.pump();
  await tester.pump();
  await tester.pump(
    Duration(milliseconds: clapLeadInMs + rhythm.onsetsMs.last + 600),
  );
  await tester.pump();
  await tester.pump();
  await tester.pump(const Duration(milliseconds: 300));
  await tester.pump();
}

Future<void> _clap(WidgetTester tester, _Ear ear, Iterable<int> ms) async {
  for (final o in ms) {
    ear.clap(o + 500);
    await tester.pump(const Duration(milliseconds: 1));
  }
}

void main() {
  group('success bar and streak helpers', () {
    test('only learner capture may unlock clap progress', () {
      expect(isClapProgressEligible(MeasurementSource.microphone), isTrue);
      for (final source in const [
        MeasurementSource.unverified,
        MeasurementSource.mock,
        MeasurementSource.synthetic,
      ]) {
        expect(isClapProgressEligible(source), isFalse);
      }
    });

    test('ratio counts extras against the round', () {
      expect(roundRatio(right: 6, expected: 6), 1.0);
      expect(roundRatio(right: 6, expected: 6, extra: 2), 0.75);
      expect(roundRatio(right: 0, expected: 0), isNull);
    });

    test('100 % needs every event; lower bars allow some misses', () {
      expect(meetsPassBar(1.0, 100), isTrue);
      expect(meetsPassBar(8 / 9, 100), isFalse);
      expect(meetsPassBar(8 / 9, 80), isTrue);
      expect(meetsPassBar(0.7, 70), isTrue);
      expect(meetsPassBar(0.69, 70), isFalse);
      expect(meetsPassBar(null, 60), isFalse);
      expect(passPercentChoices, contains(100));
    });

    test('a streak opens at two passes and a miss resets it', () {
      final s = RoundStreak();
      s.record(true);
      expect(s.active, isFalse);
      s.record(true);
      expect(s.active, isTrue);
      expect(s.count, 2);
      s.record(true);
      s.record(false);
      expect(s.count, 0);
      expect(s.best, 3);
      expect(streakMessage(2), isNot(streakMessage(5)));
    });

    test('the store keeps a valid bar and drops an unknown one', () async {
      final ok = memoryStore({'passPercent': 80});
      await ok.load();
      expect(ok.passPercent, 80);
      final bad = memoryStore({'passPercent': 55});
      await bad.load();
      expect(bad.passPercent, 100);
    });
  });

  group('clap ladder length', () {
    test('an aksak rhythm grows by whole bars and keeps its closing beat', () {
      final five = draftAksakPatterns.first;
      final r = ClapRhythm.of(
        five,
        RhythmFamily.turkish,
        barBeats: 5,
        closing: true,
      );
      expect(r.extendedTo(9).beats, [0, 2, 5, 7, 10, 12, 15, 17, 20]);
      expect(r.extendedTo(3).beats, r.beats, reason: 'long enough already');
    });

    test('a rhythm that does not repeat by bar is left alone', () {
      const odd = ClapRhythm(
        'x',
        'x',
        RhythmFamily.western,
        [0, 1, 2.5],
        90,
        barBeats: 2,
      );
      expect(odd.extendedTo(10).beats, odd.beats);
    });

    test('claps never get fewer as the level rises', () {
      final ladder = clapLadder;
      final base = clapRhythmsEasyToHard;
      expect(ladder.map((r) => r.id).toList(), base.map((r) => r.id).toList());
      expect(ladder.first.beats, base.first.beats);
      for (var i = 1; i < ladder.length; i++) {
        expect(
          ladder[i].beats.length,
          greaterThanOrEqualTo(ladder[i - 1].beats.length),
          reason: ladder[i].id,
        );
        expect(
          ladder[i].beats.length,
          greaterThanOrEqualTo(clapLadderMinClaps(i)),
        );
      }
      expect(ladder.last.beats.length, greaterThan(base.last.beats.length));
      expect(clapDotsHiddenFrom(ladder.length), ladder.length ~/ 2);
    });
  });

  testWidgets('the ball plays the reference on the jellies, no hands', (
    tester,
  ) async {
    final store = memoryStore({'onboardingDone': true, 'setupDone': true});
    await store.load();
    await _open(tester, store);
    await tester.tap(find.byKey(const Key('clap_start')));
    await tester.pump();
    await tester.pump();
    expect(find.byType(JellyScene), findsOneWidget);
    expect(find.byType(ClapStage), findsNothing);
    expect(find.byType(ClapBird), findsNothing);
    await tester.pumpWidget(const SizedBox());
  });

  testWidgets('a stray clap after the last one is not counted as extra', (
    tester,
  ) async {
    final store = memoryStore({'onboardingDone': true, 'setupDone': true});
    await store.load();
    final ear = await _open(tester, store);
    final rhythm = clapLadder.first;
    await _toTurn(tester, rhythm, const Key('clap_start'));
    await _clap(tester, ear, rhythm.onsetsMs);
    // Judged on the last expected clap, before any timeout.
    await tester.pump();
    expect(ear.stopped, isTrue);
    ear.clap(rhythm.onsetsMs.last + 800);
    await tester.pump(const Duration(seconds: 3));
    expect(_status(tester), 'Ritmi yakaladın');
    expect(find.textContaining(' fazla'), findsNothing);
    expect(
      find.descendant(
        of: find.byKey(const Key('clap_result_summary')),
        matching: find.textContaining('fazla'),
      ),
      findsNothing,
    );
    await tester.pumpWidget(const SizedBox());
  });

  testWidgets('a lower success bar lets a near miss pass', (tester) async {
    final store = memoryStore({
      'onboardingDone': true,
      'setupDone': true,
      'passPercent': 70,
    });
    await store.load();
    final ear = await _open(tester, store);
    final rhythm = clapLadder.first;
    await _toTurn(tester, rhythm, const Key('clap_start'));
    // 3 of 4 claps = 75 %: under 100 it fails, at 70 it passes.
    await _clap(tester, ear, rhythm.onsetsMs.take(3));
    await tester.pump(const Duration(seconds: 3));
    await tester.pump();
    expect(_status(tester), 'Ritmi yakaladın');
    await tester.pumpWidget(const SizedBox());
  });

  testWidgets('two clean rounds in a row open the streak chip', (tester) async {
    final store = memoryStore({'onboardingDone': true, 'setupDone': true});
    await store.load();
    final ear = await _open(tester, store);
    final rhythm = clapLadder.first;
    await _toTurn(tester, rhythm, const Key('clap_start'));
    await _clap(tester, ear, rhythm.onsetsMs);
    await tester.pump();
    expect(_status(tester), 'Ritmi yakaladın');
    expect(_scene(tester).passed, isTrue);
    expect(find.byKey(const Key('clap_streak')), findsNothing);
    await _toTurn(tester, rhythm, const Key('clap_again'));
    await _clap(tester, ear, rhythm.onsetsMs);
    await tester.pump();
    // DESIGN-23: the compact pill beside the level tag, not a banner.
    expect(find.byKey(const Key('clap_streak')), findsOneWidget);
    expect(find.text('2 üst üste · %100'), findsOneWidget);
    expect(find.byKey(const Key('streak_banner')), findsNothing);
    await tester.pumpWidget(const SizedBox());
  });

  testWidgets('advanced levels hide the dots and go ear only', (tester) async {
    final hidden = clapDotsHiddenFrom(clapLadder.length);
    final early = memoryStore({'onboardingDone': true, 'setupDone': true});
    await early.load();
    await _open(tester, early);
    expect(find.byKey(const Key('clap_track')), findsOneWidget);
    expect(_scene(tester).hidden, isFalse);
    expect(find.byKey(const Key('clap_ears_only')), findsNothing);
    await tester.pumpWidget(const SizedBox());

    final late = memoryStore({
      'onboardingDone': true,
      'setupDone': true,
      'clapLevel': hidden,
    });
    await late.load();
    await _open(tester, late);
    expect(find.byKey(const Key('clap_blind')), findsOneWidget);
    expect(_scene(tester).hidden, isTrue);
    expect(find.byKey(const Key('clap_ears_only')), findsOneWidget);
    await tester.pumpWidget(const SizedBox());
  });

  testWidgets('a miss is marked beat by beat and said in one sentence', (
    tester,
  ) async {
    final store = memoryStore({
      'onboardingDone': true,
      'setupDone': true,
      'clapLevel': 1,
    });
    await store.load();
    final ear = await _open(tester, store);
    final rhythm = clapLadder[1];
    final ms = rhythm.onsetsMs;
    await _toTurn(tester, rhythm, const Key('clap_start'));
    // Every clap comes, but the second is 200 ms late: outside its window.
    await _clap(tester, ear, [
      for (final (i, o) in ms.indexed) i == 1 ? o + 200 : o,
    ]);
    await tester.pump();
    expect(_status(tester), 'Henüz tam değil');
    expect(
      find.text('2. alkış yerinde değildi. Bir kez daha dinle.'),
      findsOneWidget,
    );
    final scene = _scene(tester);
    expect(scene.hidden, isFalse);
    expect(scene.verdicts, [
      for (var i = 0; i < ms.length; i++)
        i == 1 ? JellyVerdict.missed : JellyVerdict.caught,
    ]);
    expect(scene.extrasMs, [ms[1] + 200]);
    expect(store.clapLevel, 1);
    // One miss: only another try. After the second, a step back too.
    expect(find.byKey(const Key('clap_easier')), findsNothing);
    await _toTurn(tester, rhythm, const Key('clap_again'));
    await _clap(tester, ear, ms.take(2));
    await tester.pump(const Duration(seconds: 3));
    expect(
      find.text(
        'Ritimde ${ms.length} alkış var, 2 alkış duydum. Bir kez daha dinle.',
      ),
      findsOneWidget,
    );
    expect(find.byKey(const Key('clap_easier')), findsOneWidget);
    await tester.pumpWidget(const SizedBox());
  });

  testWidgets('an opened rhythm is picked from the level list', (tester) async {
    final store = memoryStore({
      'onboardingDone': true,
      'setupDone': true,
      'clapLevel': clapLadder.length - 1,
    });
    await store.load();
    await _open(tester, store);
    expect(find.byKey(const Key('clap_blind')), findsOneWidget);
    await tester.tap(find.byKey(const Key('clap_level_picker')));
    await settle(tester);
    expect(tester.takeException(), isNull);
    final first = find.byKey(Key('clap_level_${clapLadder.first.id}'));
    await tester.tap(first);
    await settle(tester);
    expect(
      tester.widget<Text>(find.byKey(const Key('clap_title'))).data,
      startsWith(clapLadder.first.title),
    );
    // Picking does not start the rhythm and does not lower the level.
    expect(find.byKey(const Key('clap_start')), findsOneWidget);
    expect(find.byKey(const Key('clap_track')), findsOneWidget);
    expect(store.clapLevel, clapLadder.length - 1);
    await tester.pumpWidget(const SizedBox());
  });

  testWidgets('a lesson rhythm ends with "Devam et", not the ladder', (
    tester,
  ) async {
    final store = memoryStore({'onboardingDone': true, 'setupDone': true});
    await store.load();
    await tester.pumpWidget(app(store));
    await settle(tester);
    final ear = _Ear();
    final rhythm = clapLadder.first;
    Navigator.of(tester.element(find.byType(HomeShell))).push(
      MaterialPageRoute<void>(
        builder: (_) => ClapRhythmScreen(
          player: _Player(),
          listener: ear,
          lessonRhythmId: rhythm.id,
        ),
      ),
    );
    await settle(tester);
    expect(find.textContaining('Seviye'), findsNothing);
    await _toTurn(tester, rhythm, const Key('clap_start'));
    await _clap(tester, ear, rhythm.onsetsMs);
    await tester.pump();
    expect(_status(tester), 'Ritmi yakaladın');
    expect(find.textContaining('Seviye'), findsNothing);
    expect(find.byKey(const Key('clap_next')), findsNothing);
    expect(store.clapLevel, 0);
    await tester.tap(find.byKey(const Key('clap_continue')));
    await settle(tester);
    expect(find.byType(ClapRhythmScreen), findsNothing);
    await tester.pumpWidget(const SizedBox());
  });

  test('a turn never times out inside a rhythm', () {
    for (final r in clapLadder) {
      final ms = r.onsetsMs;
      for (var i = 1; i < ms.length; i++) {
        expect(ms[i] - ms[i - 1], lessThan(2500), reason: r.id);
      }
      expect(r.lastBeatMs, greaterThan(0), reason: r.id);
    }
  });

  test('the last beat runs to the end of the bar', () {
    ClapRhythm of(String id) => clapRhythms.firstWhere((r) => r.id == id);
    // 100 BPM, 8 beats, last clap on 6; 120 BPM in three, last on 5.
    expect(of('draft-clap-son-clave').lastBeatMs, closeTo(1200, 0.01));
    expect(of('draft-clap-waltz').lastBeatMs, closeTo(500, 0.01));
    final five = of('draft-aksak-5-8');
    expect(
      five.lastBeatMs,
      closeTo((five.beats[1] - five.beats[0]) * 60000 / five.bpm, 0.01),
    );
  });

  testWidgets('Settings sets the success bar', (tester) async {
    final store = memoryStore({'onboardingDone': true, 'setupDone': true});
    await store.load();
    await tester.pumpWidget(app(store));
    await settle(tester);
    await tapKey(tester, 'open_settings');
    await tapKey(tester, 'settings_exercise');
    await tapKey(tester, 'settings_pass_percent');
    await tester.tap(find.text('%80'));
    await settle(tester);
    expect(store.passPercent, 80);
    await tester.pumpWidget(const SizedBox());
  });

  testWidgets('voice count opens a streak on two right answers', (
    tester,
  ) async {
    final store = memoryStore({'onboardingDone': true, 'setupDone': true});
    await store.load();
    await tester.pumpWidget(app(store));
    await settle(tester);
    // Same draws as the screen: an answer, then its voicing.
    final copy = math.Random(7);
    final answers = <int>[];
    for (var i = 0; i < 2; i++) {
      answers.add(2 + copy.nextInt(3));
      choirVoicing(answers.last, copy);
    }
    Navigator.of(tester.element(find.byType(HomeShell))).push(
      MaterialPageRoute<void>(
        builder: (_) => VoiceCountScreen(random: math.Random(7), length: 3),
      ),
    );
    await settle(tester);
    await tester.tap(find.byKey(Key('voices_${answers[0]}')));
    await tester.pump();
    expect(find.byKey(const Key('voices_streak')), findsNothing);
    await tester.pump(const Duration(milliseconds: 1200));
    await tester.tap(find.byKey(const Key('voices_next')));
    await tester.pump();
    await tester.tap(find.byKey(Key('voices_${answers[1]}')));
    await tester.pump();
    // DESIGN-23b: the compact pill beside the title, not a banner.
    expect(find.byKey(const Key('voices_streak')), findsOneWidget);
    expect(find.text('2 üst üste · %100'), findsOneWidget);
    await tester.pumpWidget(const SizedBox());
    await tester.pump(const Duration(seconds: 2));
  });
}
