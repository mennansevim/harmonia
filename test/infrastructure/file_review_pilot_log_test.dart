import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:resonia/infrastructure/storage/file_review_pilot_log.dart';

void main() {
  final start = DateTime.utc(2026, 12, 3, 6);
  late Directory directory;
  late FileReviewPilotLog store;
  FileReviewPilotLog open() => FileReviewPilotLog(() async => directory);

  setUp(() async {
    directory = await Directory.systemTemp.createTemp('review-pilot-test-');
    store = open();
  });
  tearDown(() => directory.delete(recursive: true));

  Future<void> enroll({bool confirmed = true}) => store.enroll(
    confirmed: confirmed,
    participantCode: 'pilot_01',
    at: start,
  );

  test('requires enrollment and separate export confirmation', () async {
    expect(await store.statusAt(start), ReviewPilotStatus.notEnrolled);
    await expectLater(enroll(confirmed: false), throwsStateError);
    await expectLater(
      store.recordIntroduction(at: start, cardCode: 'card_a'),
      throwsStateError,
    );
    expect(await directory.list().isEmpty, isTrue);
    await enroll();
    expect(await store.statusAt(start), ReviewPilotStatus.collecting);
    expect(
      await open().statusAt(start.add(const Duration(days: 28))),
      ReviewPilotStatus.windowEnded,
    );
    await expectLater(enroll(), throwsStateError);
    await expectLater(
      store.exportJson(confirmed: false, at: start),
      throwsStateError,
    );
  });

  test(
    'resumes all event types and the original window after reopen',
    () async {
      await enroll();
      final week = start.add(const Duration(days: 7));
      await Future.wait([
        store.recordIntroduction(at: start, cardCode: 'card_a'),
        store.recordReview(
          at: week,
          cardCode: 'card_a',
          firstAttemptCorrect: false,
          halfLifeDaysBefore: 2,
          halfLifeDaysAfter: 1,
        ),
        store.recordGate(
          at: week,
          gateCode: 'gate_a',
          correct: 1,
          total: 2,
          consolidated: false,
        ),
      ]);
      store = open();
      await expectLater(
        store.recordIntroduction(at: week, cardCode: 'card_a'),
        throwsStateError,
      );
      await expectLater(
        store.recordIntroduction(at: start, cardCode: 'card_b'),
        throwsArgumentError,
      );
      await expectLater(
        store.recordIntroduction(
          at: start.add(const Duration(days: 28)),
          cardCode: 'card_b',
        ),
        throwsArgumentError,
      );
      final raw = await store.exportJson(confirmed: true, at: week);
      expect(raw, isNot(contains(start.toIso8601String())));
      final data = jsonDecode(raw) as Map<String, dynamic>;
      expect(data['observedThroughUs'], const Duration(days: 7).inMicroseconds);
      expect((data['events'] as List).map((dynamic event) => event['type']), [
        'introduction',
        'review',
        'gate',
      ]);
    },
  );

  test('invalid checkpoint is not overwritten and can be revoked', () async {
    await enroll();
    final file = File('${directory.path}/review_pilot_checkpoint.json');
    final checkpoint = jsonDecode(await file.readAsString()) as Map;
    checkpoint['events'] = [
      {'type': 'introduction', 'card': 'card_a', 'elapsedUs': 3},
      {'type': 'introduction', 'card': 'card_b', 'elapsedUs': 2},
    ];
    final corrupt = jsonEncode(checkpoint);
    await file.writeAsString(corrupt);
    await expectLater(
      store.exportJson(confirmed: true, at: start),
      throwsFormatException,
    );
    await expectLater(
      store.recordIntroduction(at: start, cardCode: 'card_c'),
      throwsFormatException,
    );
    expect(await file.readAsString(), corrupt);
    final temp = File('${file.path}.tmp');
    await temp.writeAsString(corrupt);
    final revocation = store.revoke();
    final lateWrite = expectLater(
      store.recordIntroduction(at: start, cardCode: 'card_c'),
      throwsStateError,
    );
    await revocation;
    await lateWrite;
    expect(await directory.list().isEmpty, isTrue);
    await expectLater(
      open().exportJson(confirmed: true, at: start),
      throwsStateError,
    );
  });

  test('failed deletion cannot restore consent after reopening', () async {
    await enroll();
    await store.recordIntroduction(at: start, cardCode: 'card_a');
    final marker = File('${directory.path}/review_pilot_withdrawal_pending');
    final checkpoint = File('${directory.path}/review_pilot_checkpoint.json');
    final interrupted = FileReviewPilotLog(() async {
      if (await marker.exists()) {
        throw const FileSystemException('Synthetic failure after marking');
      }
      return directory;
    });
    await expectLater(
      interrupted.revoke(),
      throwsA(isA<FileSystemException>()),
    );
    expect(await marker.readAsString(), '1');
    expect(await checkpoint.exists(), isTrue);

    store = open();
    expect(await store.statusAt(start), ReviewPilotStatus.cleanupRequired);
    await expectLater(enroll(), throwsStateError);
    await expectLater(
      store.recordIntroduction(at: start, cardCode: 'card_b'),
      throwsStateError,
    );
    await expectLater(
      store.exportJson(confirmed: true, at: start),
      throwsStateError,
    );
    await store.revoke();
    expect(await directory.list().isEmpty, isTrue);
    expect(await open().statusAt(start), ReviewPilotStatus.notEnrolled);
    await enroll();
  });
}
