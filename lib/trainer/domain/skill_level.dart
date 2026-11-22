import '../../domain/lang.dart';

/// DESIGN-30 path level of one skill: how far the learner walked its lesson
/// path, in five steps. Read only from finished nodes and the final exam's
/// gate evidence. It is a progress marker, not an educator-validated
/// proficiency standard (`GateEvidence.consolidated` says the same), so the
/// app calls it "Yol seviyesi" and never "ustalık" or a grade.
///
/// A level never drops. Fading is shown apart, as review cards that are
/// due ([dueCount] in the store), so coming back is asked for without
/// taking anything away.
const maxPathLevel = 4;

/// 0 nothing finished · 1 a first node · 2 half the path · 3 the whole path
/// (final exam passed) · 4 the final exam confirmed on two separate days.
int pathLevel({
  required int done,
  required int total,
  required bool finalConfirmed,
}) {
  if (total <= 0 || done <= 0) return 0;
  if (done >= total) return finalConfirmed ? 4 : 3;
  return done * 2 >= total ? 2 : 1;
}

String pathLevelName(int level) => switch (level) {
  0 => tr('Başlanmadı', 'Not started'),
  1 => tr('Yolda', 'On the way'),
  2 => tr('Yarı yolda', 'Halfway'),
  3 => tr('Yol tamam', 'Path done'),
  _ => tr('Doğrulandı', 'Confirmed'),
};
