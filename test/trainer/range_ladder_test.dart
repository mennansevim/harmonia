import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:resonia/application/practice_preferences.dart';
import 'package:resonia/application/practice_reminder.dart';
import 'package:resonia/application/research_log.dart';
import 'package:resonia/application/result_history.dart';
import 'package:resonia/choir/data/choir_store.dart';
import 'package:resonia/domain/models/exercise.dart';
import 'package:resonia/domain/audio/audio_capture.dart';
import 'package:resonia/domain/models/measurement_provenance.dart';
import 'package:resonia/domain/models/score_metric.dart';
import 'package:resonia/infrastructure/audio/orphan_audio_cleaner.dart';
import 'package:resonia/trainer/app/trainer_app.dart';
import 'package:resonia/trainer/audio/piano_notes.dart';
import 'package:resonia/trainer/audio/trainer_audio.dart';
import 'package:resonia/trainer/domain/music.dart';
import 'package:resonia/trainer/home/home_shell.dart';
import 'package:resonia/trainer/koro/range_ladder.dart';
import 'package:resonia/trainer/koro/range_result_share.dart';
import 'package:resonia/trainer/koro/range_test.dart';
import 'package:resonia/trainer/state/trainer_store.dart';
import 'package:resonia/trainer/ui/jelly_stage.dart';

import '../support/fake_clip_player.dart';

/// Sings whatever the voice can reach: [low]..[high] in tune, everything
/// else an octave off (the classic wrong-octave answer).
class _Singer implements RangeProbe {
  _Singer(
    this.low,
    this.high, {
    this.source = MeasurementSource.unverified,
    this.analyzerVersion = 'unknown',
  });
  final int low;
  final int high;
  final MeasurementSource source;
  final String analyzerVersion;
  int? playing;
  int? comfortMidi = 57;
  final played = <int>[];
  int recordCalls = 0;
  bool failTargetCleanup = false;

  @override
  Future<bool> requestPermission() async => true;
  @override
  Stream<double> get levelDb => const Stream.empty();
  @override
  Future<RangeTake> record(Duration duration, {double? targetHz}) async {
    recordCalls++;
    final comfort = comfortMidi;
    if (comfort != null) {
      comfortMidi = null;
      return RangeTake.pitch(
        midiToHz(comfort),
        source: source,
        analyzerVersion: analyzerVersion,
      );
    }
    if (targetHz == null) {
      return RangeTake.failed(
        'No clear comfort pitch',
        source: source,
        analyzerVersion: analyzerVersion,
      );
    }
    if (failTargetCleanup) throw RangeCaptureCleanupFailure();
    final target = playing!;
    if (target >= low && target <= high) {
      return RangeTake.pitch(
        midiToHz(target) * 1.01,
        source: source,
        analyzerVersion: analyzerVersion,
      );
    }
    final octave = target > high ? -12 : 12;
    return RangeTake.pitch(
      midiToHz(target + octave),
      source: source,
      analyzerVersion: analyzerVersion,
    );
  }

  @override
  Future<void> close() async {}

  Future<void> play(int midi) async {
    playing = midi;
    played.add(midi);
  }
}

class _InterruptibleSinger extends _Singer implements InterruptibleRangeProbe {
  _InterruptibleSinger() : super(53, 69, source: MeasurementSource.microphone);
  final events = StreamController<AudioLabInterruption>.broadcast(sync: true);
  Completer<void>? targetGate;
  bool targetStarted = false;
  bool failTargetRoute = false;
  int? failAfterRecords;
  int cancels = 0;

  @override
  Stream<AudioLabInterruption> get interruptions => events.stream;

  @override
  Future<RangeTake> record(Duration duration, {double? targetHz}) async {
    if (targetHz != null) {
      targetStarted = true;
      await targetGate?.future;
      if (failTargetRoute) throw RangeCaptureRouteChanged();
      if (recordCalls == failAfterRecords) {
        throw const FormatException('PCM read failed');
      }
    }
    return super.record(duration, targetHz: targetHz);
  }

  @override
  Future<void> cancel() async {
    cancels++;
    await targetGate?.future;
  }

  @override
  Future<void> close() => events.close();
}

class _Bundle extends CachingAssetBundle {
  _Bundle(this.catalog);
  final String catalog;
  final loaded = <String>[];
  @override
  Future<ByteData> load(String key) async {
    loaded.add(key);
    if (key == PianoNoteBank.catalogPath) {
      return ByteData.sublistView(utf8.encode(catalog));
    }
    return ByteData.sublistView(Uint8List.fromList([1, 2, 3]));
  }
}

Future<TrainerStore> _pumpHome(
  WidgetTester tester, {
  ResearchLog? research,
  ResultHistoryRepository? history,
}) async {
  final store = TrainerStore(
    MemoryTrainerPersistence(null),
    clock: () => DateTime(2026, 11, 3, 9),
  );
  await store.load();
  store
    ..onboardingDone = true
    ..setupDone = true;
  await tester.pumpWidget(
    TrainerApp(
      store: store,
      audio: TrainerAudio.silent(),
      reminders: PracticeReminderCoordinator(
        preferences: InMemoryPracticePreferences(),
        platform: const UnavailablePracticeReminderPlatform(),
      ),
      history: history ?? InMemoryResultHistory(),
      choir: ChoirStore(
        persistence: MemoryChoirPersistence(),
        mediaRoot: () async => Directory.systemTemp,
      ),
      purgeTempAudio: () async => const OrphanCleanupReport(),
      liveAudio: false,
      startupCleanup: () async {},
      research: research,
    ),
  );
  for (var i = 0; i < 6; i++) {
    await tester.pump(const Duration(milliseconds: 100));
  }
  return store;
}

void main() {
  group('range ladder (Agora play-and-listen port)', () {
    test('the ladder holds the natural notes E1–C7', () {
      expect(rangeLadderNotes.first, 28);
      expect(rangeLadderNotes.last, 96);
      expect(rangeLadderNotes, hasLength(41));
      expect(rangeLadderNotes, contains(neutralStartMidi));
    });

    test('a take within 40 cents of the note is reached', () {
      final a4 = midiToHz(69);
      final j = judgeRangeTake(a4 * 1.02, 69); // about +34 cents
      expect(j.match, RangeMatch.matched);
      expect(j.closeness, greaterThanOrEqualTo(rangePassMark));
      expect(judgeRangeTake(a4 * 1.03, 69).match, RangeMatch.missed);
    });

    test('a wrong octave is never a success', () {
      final j = judgeRangeTake(midiToHz(57), 69);
      expect(j.match, RangeMatch.octaveOff);
      expect(j.octave, -1);
      expect(judgeRangeTake(midiToHz(81), 69).octave, 1);
    });

    test('an unmeasured take carries no pitch or closeness', () {
      final j = judgeRangeTake(null, 69);
      expect(j.match, RangeMatch.unmeasured);
      expect(j.closeness, isNull);
      expect(j.cents, isNull);
    });

    test('climbs, turns after two misses, descends and finishes', () {
      var l = RangeLadder.start(60);
      double hz(int m) => midiToHz(m);
      l = l.record(hz(60)); // C4
      l = l.record(hz(62)); // D4
      expect(l.currentMidi, 64);
      l = l.record(null);
      expect(l.attempt, 2);
      expect(l.currentMidi, 64);
      l = l.record(hz(52)); // E3: octave off
      expect(l.direction, RangeDirection.down);
      expect(l.currentMidi, 59);
      l = l.record(hz(59));
      l = l.record(hz(57));
      l = l.record(hz(40));
      l = l.record(hz(40));
      expect(l.done, isTrue);
      expect(l.reached, {57, 59, 60, 62});
      expect(l.bounds!.lowMidi, 57);
      expect(l.bounds!.highMidi, 62);
      expect(l.bounds!.semitones, 5);
      expect(
        l.log.where((a) => a.judgement.match == RangeMatch.unmeasured),
        hasLength(1),
      );
    });

    test('skipping ends a direction without a take', () {
      final l = RangeLadder.start(60).skipDirection();
      expect(l.direction, RangeDirection.down);
      expect(l.log, isEmpty);
      expect(l.skipDirection().done, isTrue);
    });

    test('one reached note is not a range', () {
      final l = RangeLadder.start(60).record(midiToHz(60));
      expect(l.bounds, isNull);
    });

    test('the comfortable take picks the nearest natural note', () {
      expect(startFromComfort(midiToHz(61)), anyOf(60, 62));
      expect(startFromComfort(midiToHz(48)), 48);
      expect(startFromComfort(null), neutralStartMidi);
    });
  });

  group('recorded piano notes', () {
    test('a catalog without a rights reference is ignored', () async {
      final bundle = _Bundle(
        jsonEncode({
          'kind': 'prerecorded_piano_notes',
          'rightsReference': null,
          'notes': {'C4': 'assets/audio/piano/notes/C4.wav'},
        }),
      );
      final bank = PianoNoteBank(bundle: bundle);
      expect(await bank.wav(60), isNull);
      expect(bundle.loaded, isNot(contains('assets/audio/piano/notes/C4.wav')));
    });

    test('a cleared catalog plays the listed note, synth elsewhere', () async {
      final bundle = _Bundle(
        jsonEncode({
          'kind': 'prerecorded_piano_notes',
          'rightsReference': 'Mennan Sevim, own recording, 2026',
          'notes': {'C4': 'assets/audio/piano/notes/C4.wav'},
        }),
      );
      final bank = PianoNoteBank(bundle: bundle);
      expect(await bank.wav(60), isNotNull);
      expect(await bank.wav(62), isNull);
      expect(await bank.wav(61), isNull);
      expect(PianoNoteBank.noteName(61), isNull);
      expect(PianoNoteBank.noteName(57), 'A3');
    });

    test('the bundled catalog is cleared by its owner', () async {
      final doc =
          jsonDecode(File(PianoNoteBank.catalogPath).readAsStringSync()) as Map;
      expect(doc['kind'], 'prerecorded_piano_notes');
      expect(doc['rightsReference'], contains('Mennan Sevim'));
    });
  });

  testWidgets('range reference interruption never begins a target take', (
    tester,
  ) async {
    final history = InMemoryResultHistory();
    final store = await _pumpHome(tester, history: history);
    final singer = _Singer(53, 69, source: MeasurementSource.microphone);
    final player = FakeClipPlayer();
    Navigator.of(tester.element(find.byType(HomeShell))).push(
      MaterialPageRoute<void>(
        builder: (_) => RangeTestScreen(
          probe: singer,
          referencePlayer: player,
          pause: const Duration(milliseconds: 10),
        ),
      ),
    );
    await tester.pumpAndSettle();
    await tester.tap(find.text('Başla'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 20));
    expect(player.calls, ['play']);
    expect(singer.recordCalls, 1, reason: 'only the comfort take');
    player.end.completeError(StateError('Interrupted reference'));
    await tester.pump();
    await tester.pump();
    expect(find.text('Ölçülemedi'), findsOneWidget);
    expect(find.textContaining('Referans tamamlanmadı'), findsOneWidget);
    expect(singer.recordCalls, 1);
    expect(store.rangeTests, isEmpty);
    expect(await history.load(), isEmpty);
    expect(player.calls, ['play', 'stop']);
    await tester.pumpWidget(const SizedBox());
    expect(player.calls.last, 'close');
  });

  testWidgets('range background invalidates a pending target take', (
    tester,
  ) async {
    final store = await _pumpHome(tester);
    final singer = _InterruptibleSinger()..targetGate = Completer<void>();
    Navigator.of(tester.element(find.byType(HomeShell))).push(
      MaterialPageRoute<void>(
        builder: (_) => RangeTestScreen(
          probe: singer,
          playNote: singer.play,
          pause: const Duration(milliseconds: 10),
        ),
      ),
    );
    await tester.pumpAndSettle();
    await tester.tap(find.text('Başla'));
    await tester.pump();
    expect(singer.targetStarted, isTrue);
    tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.inactive);
    tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.resumed);
    await tester.pump();
    expect(singer.cancels, 1);
    expect(find.textContaining('Ölçüm kesildi'), findsOneWidget);
    await tester.tap(find.text('Tekrar dene'));
    await tester.pump();
    expect(singer.played, hasLength(1));
    singer.targetGate!.complete();
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 300));
    expect(singer.played, hasLength(1));
    expect(store.rangeTests, isEmpty);
    expect(find.textContaining('Ölçüm kesildi'), findsOneWidget);
    await tester.pumpWidget(const SizedBox());
  });

  for (final event in AudioLabInterruption.values) {
    testWidgets('range $event invalidates a pending reference', (tester) async {
      final store = await _pumpHome(tester);
      final singer = _InterruptibleSinger();
      final end = Completer<void>();
      Navigator.of(tester.element(find.byType(HomeShell))).push(
        MaterialPageRoute<void>(
          builder: (_) => RangeTestScreen(
            probe: singer,
            playNote: (midi) async {
              await singer.play(midi);
              await end.future;
            },
            pause: const Duration(milliseconds: 10),
          ),
        ),
      );
      await tester.pumpAndSettle();
      await tester.tap(find.text('Başla'));
      await tester.pump();
      expect(singer.played, hasLength(1));
      singer.events.add(event);
      await tester.pump();
      end.complete();
      await tester.pump();
      expect(singer.recordCalls, 1);
      expect(singer.cancels, 1);
      expect(singer.played, hasLength(1));
      expect(store.rangeTests, isEmpty);
      expect(find.textContaining('Ölçüm kesildi'), findsOneWidget);
      await tester.pumpWidget(const SizedBox());
    });
  }

  testWidgets('range route mismatch without event aborts the ladder', (
    tester,
  ) async {
    final store = await _pumpHome(tester);
    final singer = _InterruptibleSinger()..failTargetRoute = true;
    Navigator.of(tester.element(find.byType(HomeShell))).push(
      MaterialPageRoute<void>(
        builder: (_) => RangeTestScreen(
          probe: singer,
          playNote: singer.play,
          pause: const Duration(milliseconds: 10),
        ),
      ),
    );
    await tester.pumpAndSettle();
    await tester.tap(find.text('Başla'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 20));
    expect(find.textContaining('Ölçüm kesildi'), findsOneWidget);
    expect(singer.cancels, 1);
    expect(singer.played, hasLength(1));
    expect(store.rangeTests, isEmpty);
    await tester.pumpWidget(const SizedBox());
  });

  testWidgets('record transport failure does not save a partial range', (
    tester,
  ) async {
    final history = InMemoryResultHistory();
    final store = await _pumpHome(tester, history: history);
    final singer = _InterruptibleSinger()..failAfterRecords = 3;
    Navigator.of(tester.element(find.byType(HomeShell))).push(
      MaterialPageRoute<void>(
        builder: (_) => RangeTestScreen(
          probe: singer,
          playNote: singer.play,
          pause: const Duration(milliseconds: 10),
        ),
      ),
    );
    await tester.pumpAndSettle();
    await tester.tap(find.text('Başla'));
    for (
      var i = 0;
      i < 50 && find.textContaining('Kayıt işlenemedi').evaluate().isEmpty;
      i++
    ) {
      await tester.pump(const Duration(milliseconds: 20));
    }
    expect(singer.played, hasLength(3));
    expect(singer.recordCalls, 3, reason: 'comfort and two valid target takes');
    expect(find.textContaining('Kayıt işlenemedi'), findsOneWidget);
    expect(singer.cancels, 1);
    expect(store.rangeTests, isEmpty);
    expect(store.rangeScores, isEmpty);
    expect(await history.load(), isEmpty);
    await tester.pumpWidget(const SizedBox());
  });

  testWidgets('range capture cleanup failure blocks further notes and result', (
    tester,
  ) async {
    final store = await _pumpHome(tester);
    final singer = _Singer(53, 69, source: MeasurementSource.microphone)
      ..failTargetCleanup = true;
    Navigator.of(tester.element(find.byType(HomeShell))).push(
      MaterialPageRoute<void>(
        builder: (_) => RangeTestScreen(
          probe: singer,
          playNote: singer.play,
          pause: const Duration(milliseconds: 10),
        ),
      ),
    );
    await tester.pumpAndSettle();
    await tester.tap(find.text('Başla'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 20));
    expect(find.textContaining('Ses kaynakları kapatılamadı'), findsOneWidget);
    expect(singer.recordCalls, 2);
    expect(singer.played, hasLength(1));
    expect(store.rangeTests, isEmpty);
    await tester.pumpWidget(const SizedBox());
  });

  testWidgets('play-and-listen run saves the range and the practice register', (
    tester,
  ) async {
    final research = ResearchLog(MemoryResearchPersistence());
    await research.load();
    await research.setConsent(true);
    final history = InMemoryResultHistory();
    final store = await _pumpHome(tester, research: research, history: history);
    // Fake transport, explicit learner-source contract. This is not device
    // accuracy evidence; it only verifies that microphone-tagged takes may
    // enter local progress.
    final singer = _Singer(
      53,
      69,
      source: MeasurementSource.microphone,
      analyzerVersion: 'fake-range-1',
    );
    Navigator.of(tester.element(find.byType(HomeShell))).push(
      MaterialPageRoute<void>(
        builder: (_) => RangeTestScreen(
          probe: singer,
          playNote: singer.play,
          pause: const Duration(milliseconds: 10),
        ),
      ),
    );
    await tester.pumpAndSettle();
    expect(find.text('Ses aralığını bul'), findsOneWidget);
    // "Başla" listens for the comfortable "aa" at once: no second page.
    await tester.tap(find.text('Başla'));
    for (
      var i = 0;
      i < 400 && find.byKey(const Key('range_result')).evaluate().isEmpty;
      i++
    ) {
      await tester.pump(const Duration(milliseconds: 20));
    }
    expect(find.byKey(const Key('range_result')), findsOneWidget);
    // Comfort take A3 → start there, up to A4, then down to F3.
    expect(singer.played.first, 57);
    expect(find.text('Fa3 – La4'), findsOneWidget);
    expect(store.koroRange, '53-69');
    expect(store.voicePart, isNotNull);
    // Octave-off answers above A4 were played but never reached.
    expect(singer.played, contains(71));
    // RANGE-04 (match-1): 17 cents sharp = closeness 83 → accuracy
    // (83−60)/40·100 = 57.5, all on the first try:
    // 0.625·57.5 + 0.375·100 = 73. The 16-semitone width is not scored.
    expect(store.rangeScores, [73]);
    // RANGE-LEADER: the device board keeps the reached notes only; the
    // octave-off takes above A4 never become the top note or a medal.
    expect(store.rangeTests, hasLength(1));
    expect(store.rangeTests.single.lowMidi, 53);
    expect(store.rangeTests.single.highMidi, 69);
    expect(store.rangeTests.single.points, 73);
    await tester.runAsync(() async {
      await Future<void>.delayed(Duration.zero);
    });
    final shared = await history.load();
    expect(shared, hasLength(1));
    final sharedResult = shared.single.result;
    expect(sharedResult.skill, Skill.range);
    expect(sharedResult.scores.overall.status, ScoreMetricStatus.notMeasured);
    expect(sharedResult.scores.accuracy.value, closeTo(73.08, 0.01));
    expect(sharedResult.provenance.source, MeasurementSource.microphone);
    expect(sharedResult.provenance.analyzerVersion, 'fake-range-1');
    expect(sharedResult.measurements['deviceAccuracyVerified'], isFalse);
    expect(sharedResult.isSuccess, isFalse);
    // A scripted probe is not the microphone, and this learner is in no
    // choir: nothing to share (STRAT-03 Faz 3.3).
    expect(find.byKey(const Key('range_share_card')), findsNothing);
    // The dial comes first; the results follow as swipeable story cards.
    await tester.scrollUntilVisible(
      find.byKey(const Key('range_stories')),
      200,
      scrollable: find.byType(Scrollable).first,
    );
    expect(
      tester.widget<Text>(find.byKey(const Key('range_score_points'))).data,
      '73',
    );
    // Range points: half width (16 of 36 semitones), half match (73).
    expect(
      tester.widget<Text>(find.byKey(const Key('range_points'))).data,
      '59',
    );
    expect(
      find.textContaining('İlk testin kaydedildi', skipOffstage: false),
      findsOneWidget,
    );
    // RANGE-INSIGHT: a learner-microphone result gets the reference words
    // (16 semitones: the typical untrained adult band) and a labelled growth estimate,
    // between the dial and the score.
    expect(
      find.byKey(const Key('range_insight'), skipOffstage: false),
      findsOneWidget,
    );
    expect(
      find.text('Yaklaşık 1,3 oktavlık bir sesin var.', skipOffstage: false),
      findsOneWidget,
    );
    expect(find.text('Harika bir sonuç!', skipOffstage: false), findsOneWidget);
    expect(
      find.byKey(const Key('range_insight_growth'), skipOffstage: false),
      findsOneWidget,
    );
    expect(find.text('Genişlik'), findsOneWidget);
    expect(find.text('16 yarım ses'), findsOneWidget);
    expect(find.textContaining('tipik'), findsNothing);
    expect(find.textContaining('altında'), findsNothing);
    await tester.scrollUntilVisible(
      find.byKey(const Key('range_public_card_open')),
      120,
      scrollable: find.byType(Scrollable).first,
    );
    // The bird in the dial keeps breathing while it is in view, so the
    // sheet is given its time instead of waiting for stillness.
    Future<void> settle() async {
      for (var i = 0; i < 10; i++) {
        await tester.pump(const Duration(milliseconds: 100));
      }
    }

    await tester.tap(find.byKey(const Key('range_public_card_open')));
    await settle();
    expect(find.byKey(const Key('range_public_card')), findsOneWidget);
    expect(find.textContaining('eşleme göstergesi 73/100'), findsOneWidget);
    expect(
      find.text('Ölçülen aralık · ses tipi veya yetenek değil'),
      findsOneWidget,
    );
    expect(find.textContaining('Yüzdelik gösterilmez'), findsOneWidget);
    expect(
      research.events.where(
        (event) => event['event'] == 'rangeShareCardOpened',
      ),
      hasLength(1),
    );
    final sent = <(String, Uint8List?)>[];
    debugRangeCardSharer = (text, png) async => sent.add((text, png));
    addTearDown(() => debugRangeCardSharer = null);
    await tester.runAsync(() async {
      await tester.tap(find.byKey(const Key('range_public_share')));
      await Future<void>.delayed(const Duration(milliseconds: 150));
    });
    await settle();
    expect(sent, hasLength(1));
    expect(
      research.events.where((event) => event['event'] == 'rangeShareRequested'),
      hasLength(1),
    );
    Navigator.of(
      tester.element(find.byKey(const Key('range_public_card'))),
    ).pop();
    await settle();
    // The result stays readable at 320 px wide and 1.8× text.
    tester.view
      ..physicalSize = const Size(320, 700)
      ..devicePixelRatio = 1;
    tester.platformDispatcher.textScaleFactorTestValue = 1.8;
    addTearDown(() {
      tester.view.reset();
      tester.platformDispatcher.clearTextScaleFactorTestValue();
    });
    await tester.pump();
    await tester.pump();
    final overflow = tester.takeException();
    expect(overflow, isNull);
    // The result list builds lazily; scroll to the story cards first
    // (scrolling to the icon itself would also slide the story pages).
    await tester.scrollUntilVisible(
      find.byKey(const Key('range_stories')),
      120,
      scrollable: find.byType(Scrollable).first,
    );
    await settle();
    await tester.tap(find.byKey(const Key('range_score_info')));
    await settle();
    expect(find.byKey(const Key('range_score_explain')), findsOneWidget);
    expect(find.textContaining('%62,5 isabet'), findsOneWidget);
    expect(find.textContaining('eşleme puanına girmez'), findsOneWidget);
    await tester.tap(find.text('Tamam'));
    await settle();
    expect(find.byKey(const Key('range_score_explain')), findsNothing);
  });

  testWidgets('the skip ends going up and the run can finish', (tester) async {
    final store = await _pumpHome(tester);
    final singer = _Singer(40, 90)..comfortMidi = null;
    // Holds a reference note so the skip lands while it is playing.
    Completer<void>? hold;
    Navigator.of(tester.element(find.byType(HomeShell))).push(
      MaterialPageRoute<void>(
        builder: (_) => RangeTestScreen(
          probe: singer,
          playNote: (m) async {
            await singer.play(m);
            hold = Completer<void>();
            await hold!.future;
          },
          pause: const Duration(milliseconds: 10),
        ),
      ),
    );
    await tester.pumpAndSettle();
    await tester.tap(find.text('Başla'));
    // No comfort "aa" from this singer: the take fails and the failure
    // page offers the neutral start.
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 300));
    await tester.tap(find.text('La3 notasından başla'));
    await tester.pump();
    Future<void> release() async {
      hold!.complete();
      for (var i = 0; i < 10; i++) {
        await tester.pump(const Duration(milliseconds: 20));
      }
    }

    await release(); // A3 reached
    expect(singer.played, [57, 59]);
    expect(find.text('Tizde sınırım bu, pese geç'), findsOneWidget);
    await tester.tap(find.byKey(const Key('range_skip')));
    await release(); // B3 skipped, turn, G3 playing
    expect(singer.played.last, 55);
    expect(find.text('Peste sınırım bu, bitir'), findsOneWidget);
    await release(); // G3 reached, F3 playing
    await tester.tap(find.byKey(const Key('range_skip')));
    await release();
    expect(find.byKey(const Key('range_result')), findsOneWidget);
    expect(find.text('Sol3 – La3'), findsOneWidget);
    // An unverified (scripted) run is not learner evidence: it never enters
    // the leaderboard or wins a place (RANGE-LEADER).
    expect(store.rangeTests, isEmpty);
    expect(find.byKey(const Key('range_leaderboard_card')), findsNothing);
    // Nor does it get the reference comparison (no mock/unverified praise).
    await tester.drag(find.byType(Scrollable).first, const Offset(0, -1200));
    await tester.pump();
    expect(
      find.byKey(const Key('range_insight'), skipOffstage: false),
      findsNothing,
    );
  });

  testWidgets('the singer gets a clear cue, a timer and the chain after', (
    tester,
  ) async {
    await _pumpHome(tester);
    final singer = _HeldSinger();
    Navigator.of(tester.element(find.byType(HomeShell))).push(
      MaterialPageRoute<void>(
        builder: (_) => RangeTestScreen(
          probe: singer,
          playNote: (_) async {},
          pause: const Duration(milliseconds: 800),
        ),
      ),
    );
    await tester.pumpAndSettle();
    await tester.tap(find.text('Başla'));
    await tester.pump();
    // "Başla" is already listening: a comfortable La3 starts the ladder.
    expect(find.text('Dinliyorum…'), findsOneWidget);
    singer.release();
    for (var i = 0; i < 40; i++) {
      await tester.pump(const Duration(milliseconds: 20));
    }
    // Singing: the cue says what to do, the timer runs, the chain steps away.
    expect(find.text('Şimdi sen söyle'), findsOneWidget);
    expect(find.text('La3 notasını "yaa" ile 3 saniye tut'), findsOneWidget);
    expect(find.byKey(const Key('pulse_chain')), findsNothing);
    final stage = tester.getRect(find.byType(JellyStage));
    singer.release();
    for (var i = 0; i < 40; i++) {
      await tester.pump(const Duration(milliseconds: 20));
    }
    // The take is judged: the progress chain is back, in the same stage.
    expect(find.byKey(const Key('pulse_chain')), findsOneWidget);
    expect(tester.getRect(find.byType(JellyStage)), stage);
    await tester.pump(const Duration(seconds: 1));
    await tester.pumpWidget(const SizedBox());
  });
}

/// Holds every take open until [release], so a test can look at the
/// singing step.
class _HeldSinger implements RangeProbe {
  Completer<void> _hold = Completer<void>();
  void release() {
    _hold.complete();
    _hold = Completer<void>();
  }

  @override
  Future<bool> requestPermission() async => true;
  @override
  Stream<double> get levelDb => const Stream.empty();
  @override
  Future<RangeTake> record(Duration duration, {double? targetHz}) async {
    await _hold.future;
    return RangeTake.pitch(midiToHz(57));
  }

  @override
  Future<void> close() async {}
}
