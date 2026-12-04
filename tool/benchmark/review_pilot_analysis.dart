import 'dart:convert';
import 'dart:io';

import 'package:resonia/trainer/domain/review_pilot_log.dart';

const maxReviewExportBytes = 1024 * 1024;
const _dayUs = Duration.microsecondsPerDay;
const _weekUs = 7 * _dayUs;

/// Descriptive report for one consented export. Does not return identifiers,
/// infer missing observations, recompute the memory model, or judge acceptance.
Map<String, Object?> analyzeReviewPilotExport(List<int> bytes) {
  if (bytes.length > maxReviewExportBytes) {
    throw const FormatException('Review export exceeds byte budget');
  }
  final data = jsonDecode(utf8.decode(bytes));
  if (data is! Map<String, Object?> ||
      data.length != 5 ||
      data['schemaVersion'] != 1 ||
      !data.containsKey('participantCode') ||
      !data.containsKey('memoryModel') ||
      !data.containsKey('events')) {
    throw const FormatException('Expected participant review export v1');
  }
  final observed = data['observedThroughUs'];
  if (observed is! int ||
      observed < 0 ||
      observed > ReviewPilotLog.duration.inMicroseconds) {
    throw const FormatException('Invalid observation window');
  }
  // Reuse the event and memory-model validation at an arbitrary epoch.
  // This epoch is not participant data and is never emitted.
  final checkpoint = ReviewPilotLog.fromLocalCheckpoint({
    'checkpointVersion': 1,
    'participantCode': data['participantCode'],
    'memoryModel': data['memoryModel'],
    'consentAtUtc': '2000-01-01T00:00:00.000Z',
    'events': data['events'],
  }).toLocalCheckpoint();
  final events = checkpoint['events'] as List<Map<String, Object>>;
  final firstSeen = <String, int>{};
  final weekAnswers = <String, bool>{};
  final latestHalfLife = <String, double>{};
  final fullDays = observed ~/ _dayUs;
  final reviewsPerFullDay = List<int>.filled(fullDays, 0);
  var partialDayReviews = 0,
      reviewsWithoutIntroduction = 0,
      wrong = 0,
      wrongWithDecrease = 0,
      gateAttempts = 0,
      gateConsolidated = 0;
  for (final event in events) {
    final elapsed = event['elapsedUs'] as int;
    if (elapsed > observed) {
      throw const FormatException('Event after observation cutoff');
    }
    switch (event['type']) {
      case 'introduction':
        firstSeen[event['card'] as String] = elapsed;
      case 'review':
        final card = event['card'] as String;
        final seen = firstSeen[card];
        final correct = event['firstAttemptCorrect'] as bool;
        final before = event['halfLifeDaysBefore'] as double;
        final after = event['halfLifeDaysAfter'] as double;
        latestHalfLife[card] = after;
        if (!correct) {
          wrong++;
          if (after < before) wrongWithDecrease++;
        }
        if (seen == null) {
          reviewsWithoutIntroduction++;
        } else if (elapsed - seen >= _weekUs) {
          weekAnswers.putIfAbsent(card, () => correct);
        }
        final day = elapsed ~/ _dayUs;
        if (day < fullDays) {
          reviewsPerFullDay[day]++;
        } else {
          partialDayReviews++;
        }
      case 'gate':
        gateAttempts++;
        if (event['consolidated'] as bool) gateConsolidated++;
    }
  }
  final eligible = firstSeen.values.where((at) => observed - at >= _weekUs);
  final weekCorrect = weekAnswers.values.where((correct) => correct).length;
  final halfLives = latestHalfLife.values.toList()..sort();
  return {
    'observedThroughUs': observed,
    'observedIntroductions': firstSeen.length,
    'day7': {
      'eligibleCards': eligible.length,
      'notYetEligibleCards': firstSeen.length - eligible.length,
      'firstAnswersAtOrAfterDay7': weekAnswers.length,
      'correctFirstAnswers': weekCorrect,
      'eligibleCardsWithoutAnswer': eligible.length - weekAnswers.length,
      'accuracy': weekAnswers.isEmpty ? null : weekCorrect / weekAnswers.length,
    },
    'reviewsPerFullDay': reviewsPerFullDay,
    'partialDayReviews': partialDayReviews,
    'reviewsWithoutObservedIntroduction': reviewsWithoutIntroduction,
    'latestObservedHalfLivesDays': halfLives,
    'wrongReviews': wrong,
    'wrongReviewsWithHalfLifeDecrease': wrongWithDecrease,
    'gateAttempts': gateAttempts,
    'consolidatedGateAttempts': gateConsolidated,
    'gateConsolidatedRate': gateAttempts == 0
        ? null
        : gateConsolidated / gateAttempts,
  };
}

Future<void> main(List<String> args) async {
  if (args.isNotEmpty) {
    stderr.writeln(
      'Usage: dart tool/benchmark/review_pilot_analysis.dart < export.json',
    );
    exitCode = 64;
    return;
  }
  try {
    final bytes = <int>[];
    await for (final chunk in stdin) {
      if (bytes.length + chunk.length > maxReviewExportBytes) {
        throw const FormatException('Input byte budget exceeded');
      }
      bytes.addAll(chunk);
    }
    stdout.writeln(
      const JsonEncoder.withIndent(
        '  ',
      ).convert(analyzeReviewPilotExport(bytes)),
    );
  } on FormatException {
    // Do not print a JSON decoder's source excerpt or participant identifiers.
    stderr.writeln('Invalid or unsupported review pilot export.');
    exitCode = 65;
  }
}
