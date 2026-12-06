/// Optional, local-only event target for an explicitly enabled trainer pilot.
abstract interface class ReviewPilotSink {
  Future<void> recordIntroduction({
    required DateTime at,
    required String cardCode,
  });

  Future<void> recordReview({
    required DateTime at,
    required String cardCode,
    required bool firstAttemptCorrect,
    required double halfLifeDaysBefore,
    required double halfLifeDaysAfter,
  });

  Future<void> recordGate({
    required DateTime at,
    required String gateCode,
    required int correct,
    required int total,
    required bool consolidated,
  });

  Future<void> revoke();
}
