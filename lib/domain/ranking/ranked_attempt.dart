import '../models/exercise_result.dart';
import '../models/measurement_provenance.dart';

/// One finished round as the rankings see it: accuracy first, then the time
/// spent answering (from the moment answers opened to each answer). It sits
/// beside the exercise's own rubric and never changes whether a round is
/// clean, a step is learned or a level passed.
class RankedAttempt {
  RankedAttempt({
    required this.correct,
    required this.total,
    required this.answerMs,
    required this.at,
  }) {
    if (total <= 0 || correct < 0 || correct > total || answerMs < 0) {
      throw ArgumentError('Invalid attempt');
    }
  }

  final int correct;
  final int total;

  /// Summed answer time of the round's items, milliseconds.
  final int answerMs;
  final DateTime at;

  double get accuracy => correct / total;

  /// A ranked attempt from a finished touch round: valid, the learner's own
  /// answers, with its item count and answer times. Anything else (an
  /// unmeasured round, a microphone round, a mock) is never ranked.
  static RankedAttempt? fromResult(ExerciseResult r) {
    if (!r.isValid || r.provenance.source != MeasurementSource.touch) {
      return null;
    }
    final m = r.measurements;
    final correct = m['correct'], total = m['total'], ms = m['totalAnswerMs'];
    if (correct is! int || total is! int || ms is! int) return null;
    if (total <= 0 || correct < 0 || correct > total || ms < 0) return null;
    return RankedAttempt(
      correct: correct,
      total: total,
      answerMs: ms,
      at: r.createdAt.toUtc(),
    );
  }

  Map<String, Object?> toJson() => {
    'correct': correct,
    'total': total,
    'answerMs': answerMs,
    'at': at.toUtc().toIso8601String(),
  };

  static RankedAttempt? fromJson(Object? json) {
    if (json is! Map) return null;
    final c = json['correct'], t = json['total'], ms = json['answerMs'];
    final at = DateTime.tryParse('${json['at']}');
    if (c is! int || t is! int || ms is! int || at == null) return null;
    if (t <= 0 || c < 0 || c > t || ms < 0) return null;
    return RankedAttempt(correct: c, total: t, answerMs: ms, at: at);
  }
}

/// Better first: higher accuracy, then less answer time, then earlier.
/// The server orders the same way (`rank_board`).
int compareAttempts(RankedAttempt a, RankedAttempt b) {
  final byAccuracy = (b.correct * a.total).compareTo(a.correct * b.total);
  if (byAccuracy != 0) return byAccuracy;
  final byTime = a.answerMs.compareTo(b.answerMs);
  if (byTime != 0) return byTime;
  return a.at.compareTo(b.at);
}

bool isBetter(RankedAttempt a, RankedAttempt? than) =>
    than == null || compareAttempts(a, than) < 0;

/// "38 sn" / "1 dk 05 sn" style seconds for a total answer time.
({int minutes, int seconds}) splitAnswerTime(int ms) {
  final s = (ms / 1000).round();
  return (minutes: s ~/ 60, seconds: s % 60);
}

/// The board an exercise's attempts are ranked on: one per exercise and
/// content version, so a changed item set is never compared with the old.
/// Null when the ids hold characters a board id cannot.
String? exerciseBoard(String exerciseId, String contentVersion) {
  final board =
      'ex:${exerciseId.toLowerCase()}:${contentVersion.toLowerCase()}';
  return boardPattern.hasMatch(board) ? board : null;
}

/// Board ids the server accepts (the same pattern as `rank_scores.board`).
final boardPattern = RegExp(r'^(ex|daily):[a-z0-9:._-]{1,100}$');
