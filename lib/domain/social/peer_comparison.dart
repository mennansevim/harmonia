import '../models/exercise.dart';
import '../models/exercise_result.dart';
import '../models/measurement_provenance.dart';

/// Explicit local consent for an alias-only peer comparison submission.
///
/// The participant token is opaque and the alias is a handle, not a verified
/// identity. This object does not create an account or publish anything.
final class PeerComparisonConsent {
  PeerComparisonConsent({
    required String participantToken,
    required String alias,
    required String consentVersion,
    required this.optedIn,
    required this.decidedAt,
  }) : participantToken = _token(participantToken),
       alias = _alias(alias),
       consentVersion = _token(consentVersion) {
    _requireUtc(decidedAt, 'decidedAt');
  }

  final String participantToken;
  final String alias;
  final String consentVersion;
  final bool optedIn;
  final DateTime decidedAt;
}

/// Exact evidence cohort allowed to be compared.
final class PeerComparisonCohort {
  const PeerComparisonCohort._({
    required this.exerciseId,
    required this.skill,
    required this.mode,
    required this.difficulty,
    required this.contentVersion,
    required this.scoringVersion,
    required this.source,
    required this.analyzerVersion,
  });

  factory PeerComparisonCohort.fromResult(ExerciseResult result) =>
      PeerComparisonCohort._(
        exerciseId: _token(result.exerciseId),
        skill: result.skill,
        mode: result.exerciseMode,
        difficulty: result.difficulty,
        contentVersion: _token(result.contentVersion),
        scoringVersion: _token(result.scoringVersion),
        source: result.provenance.source,
        analyzerVersion: _token(result.provenance.analyzerVersion),
      );

  final String exerciseId;
  final Skill skill;
  final ExerciseMode mode;
  final int difficulty;
  final String contentVersion;
  final String scoringVersion;
  final MeasurementSource source;
  final String analyzerVersion;

  bool matches(PeerComparisonCohort other) =>
      exerciseId == other.exerciseId &&
      skill == other.skill &&
      mode == other.mode &&
      difficulty == other.difficulty &&
      contentVersion == other.contentVersion &&
      scoringVersion == other.scoringVersion &&
      source == other.source &&
      analyzerVersion == other.analyzerVersion;
}

/// Minimized one-participant submission.
///
/// It intentionally carries no session id, target, measurements, errors,
/// timestamp, raw audio or display name beyond the opted-in alias.
final class PeerComparisonSubmission {
  PeerComparisonSubmission._({
    required this.participantToken,
    required this.alias,
    required this.consentVersion,
    required this.cohort,
    required this.scoreBasisPoints,
  });

  factory PeerComparisonSubmission.fromResult({
    required PeerComparisonConsent consent,
    required ExerciseResult result,
  }) {
    if (!consent.optedIn) {
      throw StateError('Peer comparison requires explicit opt-in');
    }
    if (!result.isValid || !result.scores.overall.isMeasured) {
      throw StateError('Peer comparison requires a valid measured result');
    }
    if (result.skill == Skill.range) {
      throw StateError('Voice range must not be used for peer ranking');
    }
    if (result.provenance.source != MeasurementSource.microphone &&
        result.provenance.source != MeasurementSource.touch) {
      throw StateError('Mock, synthetic and unverified results are excluded');
    }
    final score = result.scores.overall.value!;
    final scoreBasisPoints = (score * 100).round();
    if (scoreBasisPoints < 0 || scoreBasisPoints > 10000) {
      throw StateError('Peer comparison score is outside bounds');
    }
    return PeerComparisonSubmission._(
      participantToken: consent.participantToken,
      alias: consent.alias,
      consentVersion: consent.consentVersion,
      cohort: PeerComparisonCohort.fromResult(result),
      scoreBasisPoints: scoreBasisPoints,
    );
  }

  final String participantToken;
  final String alias;
  final String consentVersion;
  final PeerComparisonCohort cohort;
  final int scoreBasisPoints;
}

enum PeerComparisonBoardStatus { insufficientSample, ready }

final class PeerComparisonEntry {
  const PeerComparisonEntry._({
    required this.rank,
    required this.alias,
    required this.scoreBasisPoints,
  });

  final int rank;
  final String alias;
  final int scoreBasisPoints;
}

/// Deterministic local board preview for one exact cohort.
///
/// Fewer than [minimumParticipants] distinct opt-in participants never exposes
/// entries. This preview does not establish fairness, anti-cheat or a real
/// leaderboard because there is no authenticated backend.
final class PeerComparisonBoard {
  PeerComparisonBoard._({
    required this.cohort,
    required this.status,
    required this.sampleSize,
    required this.entries,
  });

  static const minimumParticipants = 10;
  static const maximumParticipants = 1000;

  factory PeerComparisonBoard.build(
    List<PeerComparisonSubmission> submissions,
  ) {
    if (submissions.isEmpty || submissions.length > maximumParticipants) {
      throw ArgumentError('Peer comparison sample size is outside bounds');
    }
    final cohort = submissions.first.cohort;
    final participantTokens = <String>{};
    final aliases = <String>{};
    for (final submission in submissions) {
      if (!cohort.matches(submission.cohort)) {
        throw StateError('Peer comparison cohorts cannot be mixed');
      }
      if (!participantTokens.add(submission.participantToken)) {
        throw StateError('Peer comparison participant must be unique');
      }
      if (!aliases.add(submission.alias.toLowerCase())) {
        throw StateError('Peer comparison alias must be unique');
      }
    }
    if (submissions.length < minimumParticipants) {
      return PeerComparisonBoard._(
        cohort: cohort,
        status: PeerComparisonBoardStatus.insufficientSample,
        sampleSize: submissions.length,
        entries: const [],
      );
    }

    final ordered = [...submissions]
      ..sort((left, right) {
        final score = right.scoreBasisPoints.compareTo(left.scoreBasisPoints);
        if (score != 0) return score;
        return left.alias.toLowerCase().compareTo(right.alias.toLowerCase());
      });
    var rank = 0;
    int? previousScore;
    final entries = <PeerComparisonEntry>[];
    for (var index = 0; index < ordered.length; index++) {
      final submission = ordered[index];
      if (submission.scoreBasisPoints != previousScore) rank = index + 1;
      entries.add(
        PeerComparisonEntry._(
          rank: rank,
          alias: submission.alias,
          scoreBasisPoints: submission.scoreBasisPoints,
        ),
      );
      previousScore = submission.scoreBasisPoints;
    }
    return PeerComparisonBoard._(
      cohort: cohort,
      status: PeerComparisonBoardStatus.ready,
      sampleSize: submissions.length,
      entries: List.unmodifiable(entries),
    );
  }

  final PeerComparisonCohort cohort;
  final PeerComparisonBoardStatus status;
  final int sampleSize;
  final List<PeerComparisonEntry> entries;
}

abstract interface class PeerComparisonGateway {
  Future<void> submit(
    PeerComparisonSubmission submission, {
    required String idempotencyKey,
  });
}

final class UnavailablePeerComparisonGateway implements PeerComparisonGateway {
  const UnavailablePeerComparisonGateway();

  @override
  Future<void> submit(
    PeerComparisonSubmission submission, {
    required String idempotencyKey,
  }) => Future.error(
    StateError('Peer comparison is not available in this build'),
  );
}

String _token(String value) {
  final normalized = value.trim();
  if (normalized.isEmpty ||
      normalized.length > 100 ||
      !RegExp(r'^[a-zA-Z0-9._-]+$').hasMatch(normalized)) {
    throw ArgumentError.value(value, 'value');
  }
  return normalized;
}

String _alias(String value) {
  final normalized = value.trim();
  if (normalized.length < 3 ||
      normalized.length > 24 ||
      !RegExp(r'^[a-zA-Z0-9_]+$').hasMatch(normalized)) {
    throw ArgumentError.value(value, 'alias');
  }
  return normalized;
}

void _requireUtc(DateTime value, String name) {
  if (!value.isUtc) throw ArgumentError.value(value, name, 'must be UTC');
}
