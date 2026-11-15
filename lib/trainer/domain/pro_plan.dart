import '../../domain/content/rhythm_patterns.dart';
import '../koro/melody_echo_levels.dart';

/// What the free tier holds and what Pro adds (user decision 2026-11-15:
/// Pro is built around conservatory exam preparation; general ear training
/// and the daily habit stay free).
///
/// A product rule only. There is no purchase, entitlement check, price or
/// store product behind it, and [gateEnabled] is off: nothing is locked for
/// anyone until the exam content has its recordings and educator sign-off
/// and the user authorises payments.
enum ProFeature { rhythmLadder, melodyEcho, mockExam, chordEcho, detailedStats }

class ProPlan {
  const ProPlan._();

  /// Master switch for showing locks. Off until launch is authorised.
  static const gateEnabled = false;

  /// Rhythm echo: the levels with beat dots (4–10 beats) are free.
  static int get freeRhythmLevels =>
      rhythmLadderPatterns.where((p) => p.showsBeats).length;

  /// Melody echo: everything up to five flowing notes is free.
  static const freeMelodyLevels = 6;

  /// Whether [feature] at 0-based [level] belongs to Pro. Level is ignored
  /// for features without levels.
  static bool isPro(ProFeature feature, {int level = 0}) => switch (feature) {
    ProFeature.rhythmLadder => level >= freeRhythmLevels,
    ProFeature.melodyEcho => level >= freeMelodyLevels,
    ProFeature.mockExam ||
    ProFeature.chordEcho ||
    ProFeature.detailedStats => true,
  };

  /// Whether the learner is stopped at this content right now.
  static bool isLocked(
    ProFeature feature, {
    int level = 0,
    bool hasPro = false,
  }) => gateEnabled && !hasPro && isPro(feature, level: level);

  static int get rhythmLevels => rhythmLadderPatterns.length;
  static int get melodyLevels => echoLevels.length;
}
