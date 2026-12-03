import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:resonia/trainer/domain/review_memory.dart';
import 'package:resonia/trainer/domain/review_pilot_log.dart';

void main() {
  final start = DateTime.utc(2026, 12, 3, 6);
  late ReviewPilotLog log;
  setUp(() {
    log = ReviewPilotLog(participantCode: 'pilot_01', consentAt: start);
  });

  void review(DateTime at, {String code = 'card_a', double after = 1}) =>
      log.recordReview(
        at: at,
        cardCode: code,
        firstAttemptCorrect: false,
        halfLifeDaysBefore: 2,
        halfLifeDaysAfter: after,
      );

  test('exports only explicit events and relative time', () {
    const week = Duration(days: 7);
    log.recordIntroduction(at: start, cardCode: 'card_a');
    review(start.add(week));
    log.recordGate(
      at: start.add(week),
      gateCode: 'gate_a',
      correct: 1,
      total: 2,
      consolidated: false,
    );
    final raw = log.exportJson(confirmed: true, at: start.add(week));
    expect(raw, isNot(contains(start.toIso8601String())));
    expect(jsonDecode(raw), {
      'schemaVersion': 1,
      'participantCode': 'pilot_01',
      'memoryModel': memoryModelVersion,
      'observedThroughUs': week.inMicroseconds,
      'events': [
        {'type': 'introduction', 'card': 'card_a', 'elapsedUs': 0},
        {
          'type': 'review',
          'card': 'card_a',
          'elapsedUs': week.inMicroseconds,
          'firstAttemptCorrect': false,
          'halfLifeDaysBefore': 2.0,
          'halfLifeDaysAfter': 1.0,
        },
        {
          'type': 'gate',
          'gate': 'gate_a',
          'elapsedUs': week.inMicroseconds,
          'correct': 1,
          'total': 2,
          'consolidated': false,
        },
      ],
    });
  });

  test('never backfills introductions after a review', () {
    review(start);
    expect(
      () => log.recordIntroduction(at: start, cardCode: 'card_a'),
      throwsStateError,
    );
    log.recordIntroduction(at: start, cardCode: 'card_b');
    expect(
      () => log.recordIntroduction(at: start, cardCode: 'card_b'),
      throwsStateError,
    );
  });

  test('rejects pre-consent, non-chronological and post-window events', () {
    expect(
      () => review(start.subtract(const Duration(microseconds: 1))),
      throwsArgumentError,
    );
    final end = start.add(ReviewPilotLog.duration);
    review(end.subtract(const Duration(microseconds: 1)));
    expect(() => review(start), throwsArgumentError);
    expect(() => review(end), throwsArgumentError);
    expect(() => log.exportJson(confirmed: true, at: start), throwsStateError);
    final data =
        jsonDecode(
              log.exportJson(
                confirmed: true,
                at: end.add(const Duration(days: 1)),
              ),
            )
            as Map<String, dynamic>;
    expect(data['observedThroughUs'], ReviewPilotLog.duration.inMicroseconds);
  });

  test('requires explicit export confirmation and respects revocation', () {
    review(start);
    expect(() => log.exportJson(confirmed: false, at: start), throwsStateError);
    log.revoke();
    expect(() => log.exportJson(confirmed: true, at: start), throwsStateError);
    expect(() => review(start), throwsStateError);
  });

  test('rejects malformed events without consuming event budget', () {
    expect(
      () => ReviewPilotLog(participantCode: 'p@example.org', consentAt: start),
      throwsArgumentError,
    );
    expect(() => review(start, code: 'free text'), throwsArgumentError);
    expect(() => review(start, after: double.nan), throwsArgumentError);
    expect(
      () => log.recordGate(
        at: start,
        gateCode: 'gate_a',
        correct: 2,
        total: 1,
        consolidated: false,
      ),
      throwsArgumentError,
    );
    for (var i = 0; i < ReviewPilotLog.maxEvents; i++) {
      review(start);
    }
    expect(() => review(start), throwsStateError);
    final data =
        jsonDecode(log.exportJson(confirmed: true, at: start))
            as Map<String, dynamic>;
    expect(data['events'], hasLength(ReviewPilotLog.maxEvents));
  });
}
