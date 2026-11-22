import '../../domain/lang.dart';

/// DESIGN-28 daily XP goal and quests. Everything here is read from the
/// learner's own record: XP comes only from recorded first answers
/// (`TrainerStore.recordAnswer`, +10 right, +2 tried), so unmeasured steps
/// (breath, the experimental sing step, a played demo) never move a goal.
/// Quests grant nothing themselves: no XP, no streak, no badge.

/// Goals the learner can pick in Settings.
const dailyXpGoalChoices = [20, 30, 50, 80, 100];

/// XP a day's answers earned; the same rule as `TrainerStore.xp`.
int xpFor({required int questions, required int correct}) =>
    correct * 10 + (questions - correct) * 2;

/// The default goal follows the daily minutes the learner already chose,
/// so the Today header's "~10 dakika" and the goal ring agree. A lesson is
/// 5–8 questions (`lessonRoundLength`), i.e. about 40–80 XP: 10 minutes
/// ≈ one lesson ≈ 50 XP.
int xpGoalForMinutes(int minutes) => switch (minutes) {
  <= 3 => 20,
  <= 5 => 30,
  <= 10 => 50,
  <= 15 => 80,
  _ => 100,
};

/// One of today's three small aims.
class DailyQuest {
  const DailyQuest({
    required this.id,
    required this.title,
    required this.progress,
    required this.goal,
  });
  final String id;
  final String title;

  /// Toward [goal], capped at it.
  final int progress;
  final int goal;
  bool get done => progress >= goal;
  double get fraction => goal <= 0 ? 1 : progress / goal;
}

/// Right answers the third quest asks for.
const questCorrectGoal = 10;

/// Today's quests: a fixed set, so none turns into another during the day.
List<DailyQuest> dailyQuests({
  required int todayXp,
  required int xpGoal,
  required int sessions,
  required int correct,
}) => [
  DailyQuest(
    id: 'goal',
    title: tr('Günlük hedefe ulaş', 'Reach your daily goal'),
    progress: todayXp.clamp(0, xpGoal),
    goal: xpGoal,
  ),
  DailyQuest(
    id: 'round',
    title: tr('Bir çalışma turu bitir', 'Finish a practice round'),
    progress: sessions.clamp(0, 1),
    goal: 1,
  ),
  DailyQuest(
    id: 'correct',
    title: tr(
      '$questCorrectGoal doğru cevap',
      '$questCorrectGoal right answers',
    ),
    progress: correct.clamp(0, questCorrectGoal),
    goal: questCorrectGoal,
  ),
];
