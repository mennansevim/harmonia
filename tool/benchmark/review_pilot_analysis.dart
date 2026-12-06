import 'dart:convert';
import 'dart:io';

import 'package:resonia/trainer/domain/review_pilot_log.dart';

const maxReviewExportBytes = 1024 * 1024;
const maxReviewCohortExports = 64;
const _dayUs = Duration.microsecondsPerDay;
const _weekUs = 7 * _dayUs;

/// Descriptive report for one consented export. Does not return identifiers,
/// infer missing observations, recompute the memory model, or judge acceptance.
Map<String, Object?> analyzeReviewPilotExport(List<int> bytes) =>
    _analyze(bytes).summary;

({String code, Map<String, Object?> summary}) _analyze(List<int> bytes) {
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
  return (
    code: checkpoint['participantCode'] as String,
    summary: {
      'observedThroughUs': observed,
      'observedIntroductions': firstSeen.length,
      'day7': {
        'eligibleCards': eligible.length,
        'notYetEligibleCards': firstSeen.length - eligible.length,
        'firstAnswersAtOrAfterDay7': weekAnswers.length,
        'correctFirstAnswers': weekCorrect,
        'eligibleCardsWithoutAnswer': eligible.length - weekAnswers.length,
        'accuracy': weekAnswers.isEmpty
            ? null
            : weekCorrect / weekAnswers.length,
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
    },
  );
}

/// Cohort description only. Each file must be a single explicitly selected
/// participant export. Never prints codes or treats window length as activity.
Map<String, Object?> analyzeReviewPilotCohort(Iterable<List<int>> exports) {
  final codes = <String>{};
  var completeWindows = 0,
      eligible = 0,
      answers = 0,
      correct = 0,
      fullDays = 0,
      reviewsOnFullDays = 0,
      partialDayReviews = 0,
      gateAttempts = 0,
      consolidated = 0;
  final participantAccuracies = <double>[];
  for (final bytes in exports) {
    if (codes.length >= maxReviewCohortExports) {
      throw const FormatException('Too many review exports');
    }
    final participant = _analyze(bytes);
    if (!codes.add(participant.code)) {
      throw const FormatException('Duplicate review participant export');
    }
    final summary = participant.summary;
    if (summary['observedThroughUs'] ==
        ReviewPilotLog.duration.inMicroseconds) {
      completeWindows++;
    }
    final day7 = summary['day7'] as Map<String, Object?>;
    eligible += day7['eligibleCards'] as int;
    answers += day7['firstAnswersAtOrAfterDay7'] as int;
    correct += day7['correctFirstAnswers'] as int;
    if (day7['accuracy'] case final double accuracy) {
      participantAccuracies.add(accuracy);
    }
    final daily = summary['reviewsPerFullDay'] as List<int>;
    fullDays += daily.length;
    reviewsOnFullDays += daily.fold(0, (sum, count) => sum + count);
    partialDayReviews += summary['partialDayReviews'] as int;
    gateAttempts += summary['gateAttempts'] as int;
    consolidated += summary['consolidatedGateAttempts'] as int;
  }
  if (codes.isEmpty) throw const FormatException('No review exports');
  participantAccuracies.sort();
  final accuracySum = participantAccuracies.fold(0.0, (a, b) => a + b);
  return {
    'exports': codes.length,
    'completeWindows': completeWindows,
    'partialWindows': codes.length - completeWindows,
    'day7': {
      'eligibleCards': eligible,
      'answeredCards': answers,
      'correctFirstAnswers': correct,
      'eligibleCardsWithoutAnswer': eligible - answers,
      'participantsWithAnswers': participantAccuracies.length,
      'cardWeightedAccuracy': answers == 0 ? null : correct / answers,
      'participantWeightedAccuracy': participantAccuracies.isEmpty
          ? null
          : accuracySum / participantAccuracies.length,
    },
    'fullParticipantDays': fullDays,
    'reviewsOnFullDays': reviewsOnFullDays,
    'reviewsPerFullParticipantDay': fullDays == 0
        ? null
        : reviewsOnFullDays / fullDays,
    'partialDayReviews': partialDayReviews,
    'gateAttempts': gateAttempts,
    'consolidatedGateAttempts': consolidated,
    'gateConsolidatedRate': gateAttempts == 0
        ? null
        : consolidated / gateAttempts,
  };
}

Iterable<List<int>> _readExports(List<String> paths) sync* {
  for (final path in paths) {
    final file = File(path);
    if (file.statSync().type != FileSystemEntityType.file) {
      throw const FormatException('Expected a local export file');
    }
    final reader = file.openSync();
    try {
      yield reader.readSync(maxReviewExportBytes + 1);
    } finally {
      reader.closeSync();
    }
  }
}

Future<void> main(List<String> args) async {
  final cohort = args.length > 1 && args.first == '--cohort';
  if (args.isNotEmpty &&
      (!cohort || args.length > maxReviewCohortExports + 1)) {
    stderr.writeln(
      'Usage: dart tool/benchmark/review_pilot_analysis.dart '
      '< export.json OR --cohort export1.json export2.json ...',
    );
    exitCode = 64;
    return;
  }
  try {
    if (cohort) {
      stdout.writeln(
        const JsonEncoder.withIndent(
          '  ',
        ).convert(analyzeReviewPilotCohort(_readExports(args.sublist(1)))),
      );
      return;
    }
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
  } on FileSystemException {
    stderr.writeln('A local review pilot export could not be read.');
    exitCode = 66;
  }
}
