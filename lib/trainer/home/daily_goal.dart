import 'package:flutter/material.dart';

import '../../app/theme/resonia_theme.dart';
import '../../domain/lang.dart';
import '../domain/daily_goals.dart';
import '../state/trainer_store.dart';
import '../stats/streak_screen.dart';
import '../ui/kit.dart';

/// DESIGN-28: today's XP goal as a ring, the three quests under it and a
/// link to the streak calendar. A status card: it has no tap of its own and
/// no sun button (the daily route above holds the screen's one action).
class DailyGoalCard extends StatelessWidget {
  const DailyGoalCard({super.key, required this.store});
  final TrainerStore store;

  @override
  Widget build(BuildContext context) {
    final xp = store.todayXp;
    final goal = store.dailyXpGoal;
    final reached = xp >= goal;
    final quests = store.todayQuests;
    final doneCount = quests.where((q) => q.done).length;
    return AppCard(
      key: const Key('daily_goal'),
      hairline: false,
      radius: 20,
      padding: const EdgeInsets.fromLTRB(16, 16, 16, 6),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              GoalRing(xp: xp, goal: goal),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(tr('GÜNLÜK HEDEF', 'DAILY GOAL'), style: TT.caps),
                    const SizedBox(height: 4),
                    Text(
                      reached
                          ? tr('Bugünkü hedef tamam', 'Today\'s goal is done')
                          : tr(
                              'Hedefe ${goal - xp} XP kaldı',
                              '${goal - xp} XP to go',
                            ),
                      key: const Key('daily_goal_status'),
                      style: TT.title,
                    ),
                    const SizedBox(height: 2),
                    Text(
                      tr(
                        'Doğru cevap 10, her deneme 2 XP',
                        'A right answer is 10 XP, each try 2',
                      ),
                      style: TT.small,
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 14),
          Row(
            children: [
              Expanded(
                child: Text(
                  tr('GÜNÜN GÖREVLERİ', 'TODAY\'S QUESTS'),
                  style: TT.caps,
                ),
              ),
              Text(
                '$doneCount / ${quests.length}',
                style: TT.small.copyWith(fontWeight: FontWeight.w700),
              ),
            ],
          ),
          const SizedBox(height: 6),
          for (final q in quests) _QuestRow(quest: q),
          Align(
            alignment: Alignment.centerLeft,
            child: TextLink(
              tr('Seri takvimini aç', 'Open the streak calendar'),
              key: const Key('daily_goal_streak'),
              onTap: () => Navigator.of(context).push(
                MaterialPageRoute<void>(builder: (_) => const StreakScreen()),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

/// The goal as a ring with "xp / goal" inside.
class GoalRing extends StatelessWidget {
  const GoalRing({
    super.key,
    required this.xp,
    required this.goal,
    this.size = 72,
  });
  final int xp;
  final int goal;
  final double size;

  @override
  Widget build(BuildContext context) => Semantics(
    label: tr('Günlük hedef: $xp / $goal XP', 'Daily goal: $xp of $goal XP'),
    excludeSemantics: true,
    child: SizedBox.square(
      dimension: size,
      child: Stack(
        fit: StackFit.expand,
        children: [
          TweenAnimationBuilder<double>(
            tween: Tween(end: goal <= 0 ? 1 : (xp / goal).clamp(0.0, 1.0)),
            duration: ResoniaMotion.slow,
            curve: Curves.easeOutCubic,
            builder: (context, v, _) => CircularProgressIndicator(
              value: v,
              strokeWidth: 7,
              strokeCap: StrokeCap.round,
              color: TC.sunInk,
              backgroundColor: TC.line,
            ),
          ),
          Center(
            child: FittedBox(
              fit: BoxFit.scaleDown,
              child: Padding(
                padding: const EdgeInsets.all(10),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      '$xp',
                      style: TT.title.copyWith(fontWeight: FontWeight.w800),
                    ),
                    Text('/ $goal XP', style: TT.small),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    ),
  );
}

class _QuestRow extends StatelessWidget {
  const _QuestRow({required this.quest});
  final DailyQuest quest;

  @override
  Widget build(BuildContext context) => Semantics(
    label: tr(
      '${quest.title}: ${quest.progress} / ${quest.goal}'
          '${quest.done ? ', tamam' : ''}',
      '${quest.title}: ${quest.progress} of ${quest.goal}'
          '${quest.done ? ', done' : ''}',
    ),
    excludeSemantics: true,
    child: Padding(
      key: Key('quest_${quest.id}'),
      padding: const EdgeInsets.symmetric(vertical: 6),
      child: Row(
        children: [
          Icon(
            quest.done ? Ic.circleCheckFilled : Ic.circle,
            size: 20,
            color: quest.done ? TC.green : TC.muted,
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Expanded(child: Text(quest.title, style: TT.body)),
                    const SizedBox(width: 8),
                    Text('${quest.progress} / ${quest.goal}', style: TT.small),
                  ],
                ),
                const SizedBox(height: 5),
                ProgressBar(
                  value: quest.fraction,
                  color: quest.done ? TC.green : TC.sunInk,
                  track: TC.line,
                  height: 5,
                ),
              ],
            ),
          ),
        ],
      ),
    ),
  );
}
