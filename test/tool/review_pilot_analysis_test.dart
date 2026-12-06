import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:resonia/trainer/domain/review_pilot_log.dart';

import '../../tool/benchmark/review_pilot_analysis.dart';

void main() {
  final start = DateTime.utc(2026, 12, 4);
  final week = start.add(const Duration(days: 7));
  late ReviewPilotLog log;

  setUp(() {
    log = ReviewPilotLog(participantCode: 'private_code', consentAt: start);
  });

  void review(String card, DateTime at, bool correct, {double after = 1}) =>
      log.recordReview(
        at: at,
        cardCode: card,
        firstAttemptCorrect: correct,
        halfLifeDaysBefore: 2,
        halfLifeDaysAfter: after,
      );

  String export(DateTime at) => log.exportJson(confirmed: true, at: at);

  test('uses only the first response at or after 168 hours', () {
    for (final card in ['card_a', 'card_b', 'card_c']) {
      log.recordIntroduction(at: start, cardCode: card);
    }
    review('card_a', week.subtract(const Duration(microseconds: 1)), true);
    review('card_a', week, false);
    review('card_a', week, true, after: 4);
    review('card_b', week, true, after: 4);
    review('pre_pilot', week, false, after: 2);
    log.recordIntroduction(at: week, cardCode: 'late_card');
    log.recordGate(
      at: week,
      gateCode: 'private_gate',
      correct: 2,
      total: 3,
      consolidated: true,
    );
    final result = analyzeReviewPilotExport(utf8.encode(export(week)));
    expect(result['day7'], {
      'eligibleCards': 3,
      'notYetEligibleCards': 1,
      'firstAnswersAtOrAfterDay7': 2,
      'correctFirstAnswers': 1,
      'eligibleCardsWithoutAnswer': 1,
      'accuracy': 0.5,
    });
    expect(result['reviewsPerFullDay'], [0, 0, 0, 0, 0, 0, 1]);
    expect(result['partialDayReviews'], 4);
    expect(result['reviewsWithoutObservedIntroduction'], 1);
    expect(result['latestObservedHalfLivesDays'], [2.0, 4.0, 4.0]);
    expect(result['wrongReviews'], 2);
    expect(result['wrongReviewsWithHalfLifeDecrease'], 1);
    expect(result['gateAttempts'], 1);
    expect(result['gateConsolidatedRate'], 1.0);
    expect(jsonEncode(result), isNot(matches('private_|card_a|pre_pilot')));
  });

  test('missing observations have no accuracy or consolidation rate', () {
    log.recordIntroduction(at: start, cardCode: 'card_a');
    final result = analyzeReviewPilotExport(
      utf8.encode(export(week.subtract(const Duration(microseconds: 1)))),
    );
    expect(result['day7'], {
      'eligibleCards': 0,
      'notYetEligibleCards': 1,
      'firstAnswersAtOrAfterDay7': 0,
      'correctFirstAnswers': 0,
      'eligibleCardsWithoutAnswer': 0,
      'accuracy': null,
    });
    expect(result['gateConsolidatedRate'], isNull);
  });

  test('rejects checkpoints, unknown model and events past cutoff', () {
    review('card_a', week, false);
    final valid = jsonDecode(export(week)) as Map<String, Object?>;
    for (final bad in [
      log.toLocalCheckpoint(),
      {...valid, 'memoryModel': 'different'},
      {...valid, 'observedThroughUs': 0},
      {...valid, 'consentAtUtc': start.toIso8601String()},
      {...valid, 'events': []..length = ReviewPilotLog.maxEvents + 1},
    ]) {
      expect(
        () => analyzeReviewPilotExport(utf8.encode(jsonEncode(bad))),
        throwsFormatException,
      );
    }
    expect(
      () => analyzeReviewPilotExport(List.filled(maxReviewExportBytes + 1, 0)),
      throwsFormatException,
    );
  });

  test(
    'cohort separates card and participant weighting and partial windows',
    () {
      List<int> result(String code, List<bool?> answers, DateTime at) {
        final entry = ReviewPilotLog(participantCode: code, consentAt: start);
        for (var i = 0; i < answers.length; i++) {
          entry.recordIntroduction(at: start, cardCode: 'card_$i');
        }
        for (var i = 0; i < answers.length; i++) {
          if (answers[i] case final bool correct) {
            entry.recordReview(
              at: week,
              cardCode: 'card_$i',
              firstAttemptCorrect: correct,
              halfLifeDaysBefore: 1,
              halfLifeDaysAfter: correct ? 2 : 0.5,
            );
          }
        }
        return utf8.encode(entry.exportJson(confirmed: true, at: at));
      }

      final inputs = [
        result('synthetic_A', [
          true,
          true,
          true,
        ], start.add(const Duration(days: 28))),
        result('synthetic_B', [false, null], week),
        result('synthetic_C', [], start),
      ];
      final cohort = analyzeReviewPilotCohort(inputs);
      expect(cohort, analyzeReviewPilotCohort(inputs.reversed));
      expect(cohort['exports'], 3);
      expect(cohort['completeWindows'], 1);
      expect(cohort['partialWindows'], 2);
      expect(cohort['day7'], {
        'eligibleCards': 5,
        'answeredCards': 4,
        'correctFirstAnswers': 3,
        'eligibleCardsWithoutAnswer': 1,
        'participantsWithAnswers': 2,
        'cardWeightedAccuracy': 0.75,
        'participantWeightedAccuracy': 0.5,
      });
      expect(cohort['fullParticipantDays'], 35);
      expect(cohort['reviewsOnFullDays'], 3);
      expect(cohort['partialDayReviews'], 1);
      expect(jsonEncode(cohort), isNot(contains('synthetic_')));
    },
  );

  test('cohort rejects repeated participant codes and empty input', () {
    final a = utf8.encode(export(start));
    final otherSnapshot = utf8.encode(export(week));
    expect(
      () => analyzeReviewPilotCohort([a, otherSnapshot]),
      throwsFormatException,
    );
    expect(() => analyzeReviewPilotCohort([]), throwsFormatException);
    final day7 = analyzeReviewPilotCohort([a])['day7'] as Map;
    expect(day7['cardWeightedAccuracy'], isNull);
    expect(day7['participantWeightedAccuracy'], isNull);
  });
}
