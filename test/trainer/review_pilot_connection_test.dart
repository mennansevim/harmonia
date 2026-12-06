import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:resonia/infrastructure/storage/file_review_pilot_log.dart';
import 'package:resonia/trainer/domain/curriculum.dart';
import 'package:resonia/trainer/domain/trainers.dart';
import 'package:resonia/trainer/state/trainer_store.dart';

void main() {
  final start = DateTime.utc(2026, 12, 4);
  late DateTime now;
  late FileReviewPilotLog log;
  late TrainerStore store;
  late Directory dir;
  const key = 'private item label';

  setUp(() async {
    now = start;
    dir = await Directory.systemTemp.createTemp('review-pilot-connection-');
    log = FileReviewPilotLog(() async => dir);
    store = TrainerStore(
      MemoryTrainerPersistence(),
      clock: () => now,
      reviewPilot: log,
    );
    await store.load();
  });
  tearDown(() async {
    await store.flush();
    store.dispose();
    await dir.delete(recursive: true);
  });

  test(
    'normal practice and unknown cards do not become pilot reviews',
    () async {
      store.recordAnswer(TrainerKind.pitch, key, true);
      store.recordAnswer(TrainerKind.pitch, key, false, fromReviewCard: true);
      expect(await dir.list().isEmpty, isTrue);
      await log.enroll(confirmed: true, participantCode: 'p1', at: start);
      store.recordAnswer(
        TrainerKind.pitch,
        'new item',
        true,
        fromReviewCard: true,
      );
      store.recordAnswer(TrainerKind.pitch, key, true);
      now = start.add(const Duration(days: 7));
      store.recordAnswer(TrainerKind.pitch, key, false, fromReviewCard: true);
      final exported = await log.exportJson(confirmed: true, at: now);
      expect(exported, isNot(contains(key)));
      final events = (jsonDecode(exported) as Map)['events'] as List;
      final event = events.single as Map;
      expect(event['card'], matches(r'^[a-f0-9]{32}$'));
      expect(event['type'], 'review');
      expect(event['firstAttemptCorrect'], false);
      expect(event['halfLifeDaysBefore'], isA<num>());
      expect(event['halfLifeDaysAfter'], isA<num>());
    },
  );

  test('captures measured gate attempts and revokes on data reset', () async {
    await log.enroll(confirmed: true, participantCode: 'p1', at: start);
    final gate = trainerPaths[TrainerKind.pitch]!.nodes.firstWhere(
      (n) => n.isGate,
    );
    store.completeNode(gate, 1); // No measured counts.
    store.completeNode(gate, 0.9, correct: 18, total: 20);
    now = start.add(const Duration(days: 1));
    store.completeNode(gate, 0.9, correct: 18, total: 20);
    final data =
        jsonDecode(await log.exportJson(confirmed: true, at: now)) as Map;
    final attempts = (data['events'] as List).cast<Map>();
    expect(attempts.map((e) => e['type']), ['gate', 'gate']);
    expect(attempts.map((e) => e['consolidated']), [false, true]);
    expect(attempts.map((e) => e['gate']).toSet(), hasLength(1));
    store.completeNode(gate, 0.9, correct: 18, total: 20);
    await store.resetAll();
    expect(await dir.list().isEmpty, isTrue);
    await expectLater(
      log.exportJson(confirmed: true, at: now),
      throwsStateError,
    );
    await log.enroll(confirmed: true, participantCode: 'p2', at: now);
    store.completeNode(gate, 0.9, correct: 18, total: 20);
    final newData =
        jsonDecode(await log.exportJson(confirmed: true, at: now)) as Map;
    expect(newData['events'], isEmpty);
  });

  test(
    'explicit intro links to a later review; no pre-consent backfill',
    () async {
      final items = TrainerKind.pitch.allItems.toList();
      final fresh = items[0], known = items[1], beforeConsent = items[2];
      store.recordAnswer(TrainerKind.pitch, known, true);
      await log.enroll(confirmed: true, participantCode: 'p1', at: start);
      for (final item in [known, fresh, fresh, beforeConsent]) {
        store.observeReviewPilotIntroduction(
          TrainerKind.pitch,
          item,
          requestedAt: item == beforeConsent
              ? start.subtract(const Duration(seconds: 1))
              : start,
        );
      }
      store.recordAnswer(TrainerKind.pitch, fresh, true);
      now = start.add(const Duration(days: 7));
      store.recordAnswer(TrainerKind.pitch, fresh, false, fromReviewCard: true);
      final export =
          jsonDecode(await log.exportJson(confirmed: true, at: now)) as Map;
      final events = (export['events'] as List).cast<Map>();
      expect(events.map((e) => e['type']), ['introduction', 'review']);
      expect(events.first['card'], events.last['card']);
      expect(events.first['elapsedUs'], 0);
    },
  );
}
