import 'dart:async';
import 'dart:convert';
import 'dart:io';
import 'dart:math';

import 'package:crypto/crypto.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:resonia/application/starter_triad_practice.dart';
import 'package:resonia/application/starter_triad_practice_session.dart';
import 'package:resonia/application/starter_triad_release_gate.dart';
import 'package:resonia/domain/audio/audio_capture.dart';
import 'package:resonia/domain/audio/reviewed_chord_recording_manifest.dart';
import 'package:resonia/domain/audio/starter_triad_recording_plan.dart';
import 'package:resonia/domain/lang.dart';
import 'package:resonia/domain/perception/starter_triad_round.dart';
import 'package:resonia/features/chord_exercise/starter_triad_qa_screen.dart';
import 'package:resonia/infrastructure/audio/pcm16_wav.dart';
import 'package:resonia/infrastructure/audio/reviewed_chord_bank_loader.dart';
import 'package:resonia/infrastructure/audio/reviewed_chord_recording_loader.dart';
import 'package:resonia/infrastructure/audio/starter_triad_approval_reader.dart';

import '../../../tool/benchmark/starter_triad_preflight.dart';

class _Player implements ReferenceClipPlayer {
  final calls = <Completer<void>>[];
  var failStop = false;
  var closes = 0;

  @override
  Future<PlaybackHandle> playWav(List<int> wavBytes) async {
    final played = Completer<void>();
    calls.add(played);
    return PlaybackHandle(played.future);
  }

  @override
  Future<void> stop() async {
    if (failStop) throw StateError('synthetic stop error');
  }

  @override
  Future<void> close() async => closes++;
}

void main() {
  late Directory root;
  late ReviewedChordBankLoader loader;
  late List<ReviewedChordRecording> rows;

  Future<void> writeManifest(Iterable<ReviewedChordRecording> recordings) =>
      File(
        '${root.path}/${ReviewedChordBankLoader.manifestFileName}',
      ).writeAsString(
        jsonEncode(
          ReviewedChordRecordingManifest(recordings.toList()).toJson(),
        ),
      );

  setUp(() async {
    root = await Directory.systemTemp.createTemp('starter-triad-test-');
    await Directory('${root.path}/3-notes').create();
    loader = ReviewedChordBankLoader(root: root);
    rows = [];
    var index = 0;
    for (final target in starterTriadTargets.entries) {
      index++;
      // Header/hash fixture only: deliberately not a musical recording.
      final samples = List<double>.filled(4800, 0)..[0] = index / 100;
      final bytes = Pcm16Wav(sampleRateHz: 48000, samples: samples).encode();
      await File('${root.path}/${target.key}').writeAsBytes(bytes);
      rows.add(
        ReviewedChordRecording(
          id: 'synthetic-$index',
          voiceCount: 3,
          relativePath: target.key,
          targetMidiNotes: target.value,
          sha256: sha256.convert(bytes).toString(),
          sampleRateHz: 48000,
          channels: 1,
          sampleFrames: samples.length,
          a4Hz: 440,
          rightsReference: 'synthetic-only',
          labelReviewReference: 'synthetic-only',
        ),
      );
    }
  });
  tearDown(() => root.delete(recursive: true));

  test(
    'local check binds both declared references and rejects unsafe sidecars',
    () async {
      await writeManifest(rows);
      final packet = await loader.loadStarterTriadsForPrivateQa();
      final digest = starterTriadPacketFingerprint(packet);
      final sidecar = File(
        '${root.path}/${StarterTriadApprovalReader.fileName}',
      );
      Map<String, Object?> declaration(String educatorDigest) => {
        'schemaVersion': 1,
        'distribution': {
          'packetFingerprint': digest,
          'reference': 'synthetic-rights',
        },
        'educator': {
          'packetFingerprint': educatorDigest,
          'reference': 'synthetic-listen',
        },
      };
      await expectLater(
        checkStarterTriadReferences(root),
        throwsFormatException,
      );
      await sidecar.writeAsString(jsonEncode(declaration(digest)));
      expect(await checkStarterTriadReferences(root), isTrue);
      await sidecar.writeAsString(jsonEncode(declaration('0' * 64)));
      expect(await checkStarterTriadReferences(root), isFalse);
      final syntheticCopy = await sidecar.rename('${root.path}/fixture.json');
      await Link(sidecar.path).create(syntheticCopy.path);
      await expectLater(
        checkStarterTriadReferences(root),
        throwsFormatException,
      );
    },
  );

  test('invalid declarations never disclose their source content', () {
    for (final bytes in [
      utf8.encode('private-educator-reference'),
      utf8.encode(
        '{"schemaVersion":1,"distribution":{},"educator":{},"extra":true}',
      ),
      List.filled(StarterTriadApprovalReader.maxBytes + 1, 0),
    ]) {
      expect(
        () => StarterTriadApprovalReader.decode(bytes),
        throwsA(
          isA<FormatException>().having(
            (error) => error.source,
            'private source',
            isNull,
          ),
        ),
      );
    }
  });

  test(
    'release intent is pinned to that exact K5 packet without relocking',
    () async {
      await writeManifest(rows);
      final packet = await loader.loadStarterTriadsForPrivateQa();
      final digest = starterTriadPacketFingerprint(packet);
      final distribution = (
        packetFingerprint: digest,
        reference: 'synthetic-rights',
      );
      final educator = (
        packetFingerprint: digest,
        reference: 'synthetic-listen',
      );
      StarterTriadAccess access({
        VerifiedStarterTriadPacket? candidate,
        StarterTriadApproval? reviewed,
        bool fresh = true,
        bool passed = false,
      }) => starterTriadAccess(
        packet: candidate ?? packet,
        distribution: distribution,
        educator: reviewed,
        newProfileAtRelease: fresh,
        levelAlreadyPassed: passed,
      );
      expect(access(), StarterTriadAccess.unavailable);
      expect(access(reviewed: educator), StarterTriadAccess.requiredPractice);
      expect(
        access(reviewed: educator, fresh: false),
        StarterTriadAccess.optionalPractice,
      );
      expect(
        access(reviewed: educator, passed: true),
        StarterTriadAccess.optionalPractice,
      );
      expect(
        access(reviewed: (packetFingerprint: digest, reference: ' ')),
        StarterTriadAccess.unavailable,
      );
      await writeManifest(rows.reversed);
      expect(
        starterTriadPacketFingerprint(
          await loader.loadStarterTriadsForPrivateQa(),
        ),
        digest,
      );
      final first = ReviewedChordRecording.fromJson({
        ...rows.first.toJson(),
        'rightsReference': 'changed-reference',
      });
      await writeManifest([first, ...rows.skip(1)]);
      expect(
        access(
          candidate: await loader.loadStarterTriadsForPrivateQa(),
          reviewed: educator,
        ),
        StarterTriadAccess.unavailable,
      );
    },
  );

  Future<StarterTriadPractice> buildPractice() async {
    await writeManifest(rows);
    return StarterTriadPractice.forPrivateQa(
      level: StarterTriadLevel.s8,
      packet: await loader.loadStarterTriadsForPrivateQa(),
      random: Random(42),
    );
  }

  StarterTriadPracticeSession session(
    _Player player,
    StarterTriadPractice practice,
  ) {
    final result = StarterTriadPracticeSession(
      practice: practice,
      player: player,
    );
    addTearDown(result.dispose);
    return result;
  }

  testWidgets('private screen requires replay after background interruption', (
    tester,
  ) async {
    Lang.use('en');
    addTearDown(() => Lang.use('tr'));
    final player = _Player();
    final run = session(player, (await tester.runAsync(buildPractice))!);
    final events = StreamController<void>();
    final monitor = Completer<List<Stream<void>>>();
    await tester.pumpWidget(
      MaterialApp(
        home: StarterTriadQaScreen(
          session: run,
          watchInterruptions: () => monitor.future,
        ),
      ),
    );
    final major = find.widgetWithText(OutlinedButton, 'Major');
    final play = find.widgetWithText(FilledButton, 'Play recording');
    expect(tester.widget<OutlinedButton>(major).onPressed, isNull);
    expect(tester.widget<FilledButton>(play).onPressed, isNull);
    expect(player.calls, isEmpty);
    monitor.complete([events.stream]);
    await tester.pump();
    await tester.tap(find.text('Play recording'));
    await tester.pump();
    expect(player.calls, hasLength(1));
    tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.inactive);
    await tester.pump();
    player.calls.first.complete();
    tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.resumed);
    await tester.pump();
    expect(tester.widget<OutlinedButton>(major).onPressed, isNull);
    expect(player.calls, hasLength(1));

    await tester.tap(find.text('Play recording'));
    await tester.pump();
    player.calls.last.complete();
    await tester.pump();
    expect(tester.widget<OutlinedButton>(major).onPressed, isNotNull);
    events.add(null);
    await tester.pump();
    expect(tester.widget<OutlinedButton>(major).onPressed, isNull);
    await tester.tap(play);
    await tester.pump();
    player.calls.last.complete();
    await tester.pump();
    await tester.tap(major);
    await tester.pump();
    await tester.tap(find.text('Continue'));
    await tester.pump();
    expect(find.text('S8 · 2/8'), findsOneWidget);
    expect(tester.widget<OutlinedButton>(major).onPressed, isNull);
    events.addError(StateError('synthetic monitoring error'));
    await tester.pump();
    expect(tester.widget<FilledButton>(play).onPressed, isNull);
    expect(
      find.text('Audio interruptions cannot be monitored.'),
      findsOneWidget,
    );
    await tester.pumpWidget(const SizedBox.shrink());
    await tester.pump();
    expect(player.closes, 1);
    expect(events.hasListener, isFalse);
    unawaited(events.close());
  });

  test(
    'private run requires completed audio and scores one answer per item',
    () async {
      final player = _Player();
      final run = session(player, await buildPractice());
      expect(player.calls, isEmpty);
      for (final question in run.practice.round.questions) {
        final playback = run.play();
        await run.play();
        await Future<void>.delayed(Duration.zero);
        expect(player.calls.length, run.index + 1);
        expect(run.answer(question.answer), isFalse);
        player.calls.last.complete();
        await playback;
        expect(run.answer(question.answer), isTrue);
        expect(run.answer(question.answer), isFalse);
        expect(run.score, isNull);
        run.next();
      }
      expect(run.score?.correct, 8);
      await run.close();
      await run.close();
      expect(player.closes, 1);
    },
  );

  test('interruptions and failed cleanup do not unlock answers', () async {
    final player = _Player();
    final run = session(player, await buildPractice());
    final first = run.play();
    await Future<void>.delayed(Duration.zero);
    player.failStop = true;
    await run.stop();
    await first;
    player.calls.single.complete();
    await run.play();
    expect(player.calls, hasLength(1));
    expect(run.phase, StarterTriadPhase.failed);
    expect(run.answer(StarterTriadQuality.major), isFalse);

    player.failStop = false;
    await run.stop();
    final retry = run.play();
    await Future<void>.delayed(Duration.zero);
    await run.close();
    player.calls.last.completeError(StateError('late fake completion'));
    await retry;
    expect(run.phase, StarterTriadPhase.closed);
    expect(run.score, isNull);
  });

  Matcher bankFailure(ChordBankLoadFailure failure) =>
      isA<ChordBankLoadException>().having(
        (e) => e.failure,
        'failure',
        failure,
      );

  test('S8–S9 intake does not satisfy full 2/3/4-voice readiness', () async {
    await writeManifest(rows.reversed);
    await loader.preflightStarterTriads();
    await expectLater(
      loader.load(),
      throwsA(bankFailure(ChordBankLoadFailure.incompleteVoiceCoverage)),
    );
  });

  test(
    'missing take and mismatched planned MIDI fail before playback',
    () async {
      final mismatch = throwsA(
        bankFailure(ChordBankLoadFailure.starterTriadPlanMismatch),
      );
      await writeManifest(rows.skip(1));
      await expectLater(loader.preflightStarterTriads(), mismatch);
      rows[0] = ReviewedChordRecording.fromJson({
        ...rows[0].toJson(),
        'targetMidiNotes': [60, 63, 67],
      });
      await writeManifest(rows);
      await expectLater(loader.preflightStarterTriads(), mismatch);
    },
  );

  test('complete metadata cannot hide modified audio bytes', () async {
    await writeManifest(rows);
    await File('${root.path}/${rows.last.relativePath}').writeAsBytes([0, 1]);
    await expectLater(
      loader.preflightStarterTriads(),
      throwsA(
        isA<ChordBankLoadException>()
            .having(
              (e) => e.failure,
              'failure',
              ChordBankLoadFailure.invalidRecording,
            )
            .having(
              (e) => e.recordingFailure,
              'WAV error',
              ChordRecordingLoadFailure.hashMismatch,
            ),
      ),
    );
  });

  test('inventory reports takes without creating reviewed metadata', () async {
    final missing = rows[0].relativePath;
    final mismatch = rows[1].relativePath;
    await File('${root.path}/$missing').delete();
    final wrongRate = Pcm16Wav(
      sampleRateHz: 44100,
      samples: List<double>.filled(4410, 0),
    ).encode();
    await File('${root.path}/$mismatch').writeAsBytes(wrongRate);
    await File(
      '${root.path}/${rows[2].relativePath}',
    ).copy('${root.path}/${rows[3].relativePath}');
    final report = await inventoryStarterTriads(root);
    expect(report['kind'], 'unreviewed_starter_triad_inventory');
    expect(report['technicalCandidates'], 12);
    final takes = (report['takes'] as List).cast<Map>();
    expect(takes.first['status'], 'missingFile');
    expect(takes[1]['status'], 'formatMismatch');
    expect(takes[1]['sampleRateHz'], 44100);
    expect(takes[2]['duplicateContent'], isTrue);
    expect(takes[3]['duplicateContent'], isTrue);
    expect(takes[4]['observedSha256'], rows[4].sha256);
    expect(jsonEncode(report), isNot(contains(root.path)));
    await expectLater(
      loader.preflightStarterTriads(),
      throwsA(bankFailure(ChordBankLoadFailure.missingManifest)),
    );
  });

  test(
    'private question audio is the exact verified take, isolated from edits',
    () async {
      await writeManifest(rows.reversed);
      final packet = await loader.loadStarterTriadsForPrivateQa();
      final expected = {for (final row in rows) row.id: row.sha256};
      for (final level in StarterTriadLevel.values) {
        final practice = StarterTriadPractice.forPrivateQa(
          level: level,
          packet: packet,
          random: Random(42),
        );
        for (final (index, question) in practice.round.questions.indexed) {
          final bytes = practice.wavForQuestion(index);
          expect(
            sha256.convert(bytes).toString(),
            expected[question.recordingId],
          );
          bytes[0] = 0;
          expect(
            sha256.convert(practice.wavForQuestion(index)).toString(),
            expected[question.recordingId],
          );
        }
        expect(() => practice.wavForQuestion(-1), throwsRangeError);
      }
    },
  );

  test(
    'private QA cannot compose a packet with a missing unverified take',
    () async {
      await writeManifest(rows);
      await File('${root.path}/${rows.last.relativePath}').delete();
      await expectLater(
        loader.loadStarterTriadsForPrivateQa(),
        throwsA(
          isA<ChordBankLoadException>().having(
            (error) => error.recordingFailure,
            'file failure',
            ChordRecordingLoadFailure.missingFile,
          ),
        ),
      );
    },
  );
}
