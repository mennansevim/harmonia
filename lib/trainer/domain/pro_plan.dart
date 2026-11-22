import '../../domain/content/rhythm_patterns.dart';
import '../koro/melody_echo_levels.dart';
import 'curriculum.dart';

/// What the free tier holds and what Pro adds (user decision 2026-11-15:
/// Pro is built around conservatory exam preparation; general ear training
/// and the daily habit stay free).
///
/// User decision 2026-11-16 (ADR-042): Premium is also the continuation of
/// the lessons. Each skill's first stage ("Basamak 1", through its first
/// checkpoint) stays free; the later stages belong to Premium. This narrows
/// the 2026-11-15 line for the lesson paths only: free practice and the
/// daily habit stay free. The user confirmed the one-free-stage boundary on
/// 2026-11-16.
///
/// Since PAY-02a (2026-11-16) a store purchase and a server-verified
/// entitlement exist (`PremiumEntitlement`), but [salesEnabled] and
/// [gateEnabled] are off: nothing is sold and nothing is locked for anyone
/// until the exam content has its recordings and educator sign-off and the
/// user authorises payments. Prices live only in the stores.
enum ProFeature {
  rhythmLadder,
  melodyEcho,
  mockExam,
  chordEcho,
  detailedStats,
  lessonPath,

  /// AI explanation of the progress card (ADR-047 personal coaching).
  coach,
}

class ProPlan {
  const ProPlan._();

  /// Master switch for showing locks. Off until launch is authorised.
  static const gateEnabled = false;

  /// Master switch for selling (PAY-02a): while off, the membership screen
  /// keeps its "not on sale yet" state even when the store returns products,
  /// so nobody can pay for a Premium that unlocks nothing. Opening sales is
  /// a separate user decision, like [gateEnabled].
  static const salesEnabled = false;

  /// Rhythm echo: the levels with beat dots (4–10 beats) are free.
  static int get freeRhythmLevels =>
      rhythmLadderPatterns.where((p) => p.showsBeats).length;

  /// Melody echo: everything up to five flowing notes is free.
  static const freeMelodyLevels = 6;

  /// Lesson paths: the stages before this 0-based stage index are free.
  static const freeLessonStages = 1;

  /// The 0-based stage ("Basamak") a lesson sits in: the number of
  /// checkpoints before it on its skill's path. A checkpoint closes its own
  /// stage, so it counts with the lessons it tests.
  static int lessonStage(LessonNode node) {
    final nodes = trainerPaths[node.trainer]!.nodes;
    var stage = 0;
    for (final n in nodes) {
      if (n.id == node.id) return stage;
      if (n.kind == NodeKind.checkpoint) stage++;
    }
    return stage;
  }

  /// Whether [node] lies past the free stages of its skill.
  static bool isProLesson(LessonNode node) =>
      isPro(ProFeature.lessonPath, level: lessonStage(node));

  /// Whether [feature] at 0-based [level] belongs to Pro. Level is ignored
  /// for features without levels; for [ProFeature.lessonPath] it is the
  /// stage from [lessonStage].
  static bool isPro(ProFeature feature, {int level = 0}) => switch (feature) {
    ProFeature.rhythmLadder => level >= freeRhythmLevels,
    ProFeature.melodyEcho => level >= freeMelodyLevels,
    ProFeature.lessonPath => level >= freeLessonStages,
    ProFeature.mockExam ||
    ProFeature.chordEcho ||
    ProFeature.detailedStats ||
    ProFeature.coach => true,
  };

  /// Whether the learner is stopped at this content right now. [gate]
  /// replaces [gateEnabled] so the locked screens can be tested while the
  /// shipped switch stays off.
  static bool isLocked(
    ProFeature feature, {
    int level = 0,
    bool hasPro = false,
    bool? gate,
  }) => (gate ?? gateEnabled) && !hasPro && isPro(feature, level: level);

  static int get rhythmLevels => rhythmLadderPatterns.length;
  static int get melodyLevels => echoLevels.length;
}
