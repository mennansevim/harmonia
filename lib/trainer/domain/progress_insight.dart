import '../../domain/coach/coach_contract.dart';
import '../../domain/lang.dart';
import 'trainers.dart';

/// F4 strengths and weaknesses (ADR-047): computed only from the five
/// tap-based listening trainers, first-try accuracy, at least
/// [insightAnswerFloor] answers each. Deterministic: the AI coach may only
/// explain this, never pick or score it. Ritim and Hafıza have no measured
/// data (practice steps only), so they never appear here.
const insightAnswerFloor = 10;

typedef SkillEvidence = ({TrainerKind kind, int correct, int answers});

class ProgressInsight {
  const ProgressInsight._({
    required this.measured,
    this.strongest,
    this.weakest,
  });

  /// Trainers with enough answers, weakest first.
  final List<SkillEvidence> measured;
  final SkillEvidence? strongest;
  final SkillEvidence? weakest;

  /// [evidence] is every trainer's all-time first-try pair.
  factory ProgressInsight.from(List<SkillEvidence> evidence) {
    double acc(SkillEvidence e) => e.correct / e.answers;
    final m =
        [
          for (final e in evidence)
            if (e.answers >= insightAnswerFloor) e,
        ]..sort((a, b) {
          final d = acc(a).compareTo(acc(b));
          return d != 0 ? d : a.kind.index.compareTo(b.kind.index);
        });
    return ProgressInsight._(
      measured: List.unmodifiable(m),
      weakest: m.isEmpty ? null : m.first,
      strongest: m.length < 2 ? null : m.last,
    );
  }

  bool get hasEvidence => weakest != null;

  static int _pct(SkillEvidence e) => (e.correct / e.answers * 100).round();

  /// The app's own text, shown first and whenever the AI is not available.
  String get fallbackText {
    final w = weakest;
    if (w == null) {
      return tr(
        'Güçlü ve zayıf yönlerini görmek için bir dinleme becerisinde en az '
            '$insightAnswerFloor cevap ver.',
        'Answer at least $insightAnswerFloor questions in a listening skill '
            'to see your strengths and weaknesses.',
      );
    }
    final s = strongest;
    final weak = tr(
      'En çok çalışılacak: ${w.kind.shortTitle} (ilk denemede %${_pct(w)}).',
      'Most to work on: ${w.kind.shortTitle} (${_pct(w)}% first try).',
    );
    final strong = s == null
        ? tr(
            'Karşılaştırma için ikinci bir beceride de $insightAnswerFloor '
                'cevap gerekiyor.',
            'A second skill with $insightAnswerFloor answers is needed to '
                'compare.',
          )
        : tr(
            'En güçlü: ${s.kind.shortTitle} (%${_pct(s)}).',
            'Strongest: ${s.kind.shortTitle} (${_pct(s)}%).',
          );
    return '$weak $strong';
  }

  /// The payload the coach may see; null without measured evidence (no
  /// call is made then).
  CoachInput? coachInput() {
    final w = weakest;
    if (w == null) return null;
    return CoachInput.progressSummary(
      skill: w.kind.id,
      accuracy: _pct(w),
      matched: w.correct,
      missed: w.answers - w.correct,
      allowedExerciseIds: {for (final e in measured) e.kind.id},
    );
  }
}
