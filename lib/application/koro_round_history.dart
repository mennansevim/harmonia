import 'dart:math';

import '../domain/models/exercise_result.dart';
import 'result_history.dart';

/// Persists one Koro microphone indicator through the shared local history.
/// Diagnostic/mock/unscored results are deliberately ignored.
String newKoroRoundId() =>
    '${DateTime.now().microsecondsSinceEpoch}-'
    '${Random.secure().nextInt(1 << 32).toRadixString(16)}';

Future<RecordOutcome?> recordKoroRound(
  ResultHistoryRepository? history,
  ExerciseResult result, {
  String? attemptId,
}) async {
  if (history == null || !result.isProgressEligible) return null;
  final id = attemptId ?? newKoroRoundId();
  try {
    return await history.record(
      ResultHistoryEntry(attemptId: id, result: result),
    );
  } catch (_) {
    // History is secondary to the just-finished local round. The existing
    // progression path remains available; a storage failure cannot turn the
    // learner's measured result into a crash or a second write.
    return null;
  }
}
