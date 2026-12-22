import 'assignment.dart';
import 'submission.dart';

/// Why a change to a published assignment is refused.
enum AssignmentEditProblem {
  /// What a sent take was sung to would change (measures, MIDI, wording).
  passage,

  /// A piece or part with sent takes would disappear.
  removed,

  /// A sent take would be longer than the new limit allows.
  shorter,

  /// It has sent takes, so it can be closed but not deleted.
  hasTakes,

  /// It is no longer there (deleted from another device).
  gone,
}

class AssignmentEditRefused implements Exception {
  const AssignmentEditRefused(this.problems);
  final List<AssignmentEditProblem> problems;
  @override
  String toString() => 'AssignmentEditRefused($problems)';
}

/// The two ask for the same singing: a take of one is a take of the other.
/// The title and the voicing label may differ.
bool samePassage(AssignmentPiece a, AssignmentPiece b) =>
    a.mode == b.mode &&
    a.fromMeasure == b.fromMeasure &&
    a.toMeasure == b.toMeasure &&
    a.sectionNote == b.sectionNote &&
    a.withAccompaniment == b.withAccompaniment &&
    a.midiReferenceId == b.midiReferenceId;

/// What stands in the way of replacing [before] with [after], given the
/// takes singers already [sent]. Wording, dates and additions are always
/// fine; anything a sent take rests on stays as it was.
List<AssignmentEditProblem> assignmentEditProblems({
  required Assignment before,
  required Assignment after,
  required Iterable<Submission> sent,
}) {
  final problems = <AssignmentEditProblem>{};
  for (final s in sent) {
    final old = before.piece(s.pieceId);
    if (old == null) continue;
    final next = after.piece(s.pieceId);
    if (next == null || !after.includes(s.part)) {
      problems.add(AssignmentEditProblem.removed);
    } else if (!samePassage(old, next)) {
      problems.add(AssignmentEditProblem.passage);
    }
    if (after.maxRecordingSeconds < before.maxRecordingSeconds) {
      problems.add(AssignmentEditProblem.shorter);
    }
  }
  return problems.toList();
}
