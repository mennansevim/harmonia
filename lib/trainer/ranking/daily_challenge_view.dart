import 'package:flutter/material.dart';

import '../../domain/lang.dart';
import '../../domain/ranking/daily_challenge.dart';
import '../../domain/ranking/seeded_random.dart';
import '../app/scope.dart';
import '../domain/learning_package.dart';
import '../learn/package_flow.dart';
import '../state/trainer_store.dart';
import '../ui/kit.dart';
import 'rank_texts.dart';
import 'ranking_scope.dart';

/// The learner's tier: from the level they are on (the last one once the
/// programme is done); a learner without a package starts at the first.
/// The ladder, not today's step: a consolidation re-check or a review of an
/// earlier level never lowers it.
ChallengeTier challengeTierOf(TrainerStore store) => ChallengeTierInfo.forLevel(
  store.packageCursor == null
      ? 1
      : programmeCursor(store.ledgerOf).level.number,
);

String challengeTierName(ChallengeTier t) => switch (t) {
  ChallengeTier.beginner => tr('Başlangıç', 'Beginner'),
  ChallengeTier.middle => tr('Orta', 'Intermediate'),
  ChallengeTier.advanced => tr('İleri', 'Advanced'),
};

Future<void> openDailyChallenge(BuildContext context) {
  final store = TrainerScope.read(context).store;
  return Navigator.of(context).push(
    MaterialPageRoute<void>(
      builder: (_) =>
          DailyChallengePage(day: store.now, tier: challengeTierOf(store)),
    ),
  );
}

/// Today's challenge: the same items for every learner of the tier, its
/// rounds count for the day (streak, XP), nothing else.
class DailyChallengePage extends StatefulWidget {
  const DailyChallengePage({super.key, required this.day, required this.tier});
  final DateTime day;
  final ChallengeTier tier;

  @override
  State<DailyChallengePage> createState() => _DailyChallengePageState();
}

class _DailyChallengePageState extends State<DailyChallengePage> {
  late final Widget _page;

  @override
  void initState() {
    super.initState();
    final scope = TrainerScope.read(context);
    final level = dailyChallengeLevel(widget.day, widget.tier);
    final seed = challengeSeed(widget.day, widget.tier);
    _page = mixedChoiceScreen(
      level: level,
      title: tr('Günün meydan okuması', "Today's challenge"),
      stepLabel: challengeTierName(widget.tier),
      history: PackageHistoryTap(
        scope.history ?? fallbackPackageHistory,
        (e) => scope.store.recordChallengeRound(e.result),
      ),
      // No pass or fail: the round is compared, not graded.
      isClean: (_) => true,
      criterion: tr(
        'Herkese aynı ${level.items} soru. Sıralama: önce doğruluk, '
            'eşitlikte cevap süresi. Günün ilk denemesi sıralamaya girer.',
        'The same ${level.items} items for everyone. Ranked by accuracy, '
            "then answer time. The day's first attempt is ranked.",
      ),
      rngFor: (_) => SeededRandom(seed),
    );
  }

  @override
  Widget build(BuildContext context) => _page;
}

/// The Today / programme-end card: what today's challenge is and how the
/// learner did on it.
class DailyChallengeCard extends StatelessWidget {
  const DailyChallengeCard({super.key});

  @override
  Widget build(BuildContext context) {
    final store = TrainerScope.of(context).store;
    final ranking = RankingScope.maybeOf(context);
    final tier = challengeTierOf(store);
    final id = challengeId(store.now, tier);
    final first = ranking?.dailyFirst[id];
    return AppCard(
      key: const Key('daily_challenge_card'),
      onTap: () => openDailyChallenge(context),
      child: Row(
        children: [
          Icon(Ic.zap, color: TC.sunInk, size: 28),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  tr('Günün meydan okuması', "Today's challenge"),
                  style: TT.title,
                ),
                const SizedBox(height: 2),
                Text(
                  first == null
                      ? tr(
                          '${challengeTierName(tier)} · $dailyChallengeItems '
                              'soru · herkese aynı sorular',
                          '${challengeTierName(tier)} · $dailyChallengeItems '
                              'items · the same for everyone',
                        )
                      : tr(
                          'Bugünkü sonucun: ${attemptText(first)}',
                          'Today: ${attemptText(first)}',
                        ),
                  key: const Key('daily_challenge_line'),
                  style: TT.small,
                ),
              ],
            ),
          ),
          Icon(Ic.chevronRight, color: TC.muted),
        ],
      ),
    );
  }
}
