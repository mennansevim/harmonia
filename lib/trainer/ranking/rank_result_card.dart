import 'package:flutter/material.dart';

import '../../application/ranking/ranking_backend.dart';
import '../../application/ranking/ranking_controller.dart';
import '../../domain/lang.dart';
import '../../domain/models/exercise_result.dart';
import '../ui/kit.dart';
import 'rank_texts.dart';
import 'ranking_scope.dart';
import 'ranking_screen.dart';

/// Under a finished round: this round's accuracy and time, the learner's
/// best, and — once joined — where they stand among those who tried
/// ("Deneyenler arasında 4. · 27 kişi"). Shows nothing for a round the
/// rankings do not take (unmeasured, microphone, no answer times).
class RankResultCard extends StatefulWidget {
  const RankResultCard({
    super.key,
    required this.result,
    this.dailyChallengeId,
    this.compact = false,
  });
  final ExerciseResult result;
  final String? dailyChallengeId;

  /// One line until tapped (a programme round: the comparison is a side
  /// note there). The round is recorded and ranked either way.
  final bool compact;

  @override
  State<RankResultCard> createState() => _RankResultCardState();
}

class _RankResultCardState extends State<RankResultCard> {
  RankRecord? _rec;
  Future<(BoardStanding?, BoardStanding?)>? _standing;
  late bool _open = !widget.compact;

  @override
  void initState() {
    super.initState();
    final c = RankingScope.maybeRead(context);
    _rec = c?.record(widget.result, dailyChallengeId: widget.dailyChallengeId);
    _load(c);
  }

  void _load(RankingController? c) {
    final rec = _rec;
    if (c == null || rec == null || !c.canRank) {
      _standing = null;
      return;
    }
    _standing = () async {
      final all = await c.standingFor(rec);
      final friends = all == null
          ? null
          : await c.boardStanding(rec.board, friendsOnly: true);
      return (all, friends);
    }();
  }

  Future<void> _openBoards(RankingController c) async {
    await Navigator.of(
      context,
    ).push(MaterialPageRoute<void>(builder: (_) => const RankingScreen()));
    if (!mounted) return;
    setState(() => _load(c));
  }

  @override
  Widget build(BuildContext context) {
    final c = RankingScope.maybeOf(context);
    final rec = _rec;
    if (c == null || rec == null) return const SizedBox.shrink();
    final best = rec.improved
        ? tr(
            'Yeni en iyin: ${attemptText(rec.personalBest)}',
            'New personal best: ${attemptText(rec.personalBest)}',
          )
        : tr(
            'En iyin: ${attemptText(rec.personalBest)}',
            'Your best: ${attemptText(rec.personalBest)}',
          );
    if (!_open) {
      return Padding(
        padding: const EdgeInsets.only(top: 10),
        child: AppCard(
          key: const Key('rank_line'),
          onTap: () => setState(() => _open = true),
          child: Row(
            children: [
              Icon(Ic.trophy, size: 18, color: TC.primary),
              const SizedBox(width: 10),
              Expanded(
                child: Text(
                  best,
                  key: const Key('rank_best'),
                  style: TT.small.copyWith(color: TC.ink),
                ),
              ),
              Icon(Ic.chevronDown, size: 18, color: TC.muted),
            ],
          ),
        ),
      );
    }
    return Padding(
      padding: const EdgeInsets.only(top: 10),
      child: AppCard(
        key: const Key('rank_card'),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(Ic.trophy, size: 18, color: TC.primary),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    tr('Doğruluk ve süre', 'Accuracy and time'),
                    style: TT.title,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 6),
            Text(
              tr(
                'Bu tur: ${attemptText(rec.attempt)}',
                'This round: ${attemptText(rec.attempt)}',
              ),
              style: TT.body,
            ),
            Text(best, key: const Key('rank_best'), style: TT.small),
            if (rec.daily)
              Text(
                rec.ranked
                    ? tr(
                        'Günün ilk denemesi: sıralamaya bu giriyor.',
                        "The day's first attempt: this one is ranked.",
                      )
                    : tr(
                        'Tekrar turu: sıralamada günün ilk denemen duruyor.',
                        "A replay: the day's first attempt stays ranked.",
                      ),
                style: TT.small,
              ),
            const SizedBox(height: 8),
            ..._boards(c),
          ],
        ),
      ),
    );
  }

  List<Widget> _boards(RankingController c) {
    if (c.backend == null) return const [];
    if (!c.online) {
      return [
        Text(
          tr(
            'Başkalarıyla karşılaştırmak için hesabınla giriş yap.',
            'Sign in to compare with others.',
          ),
          style: TT.small,
        ),
      ];
    }
    if (!c.joined) {
      return [
        Text(
          tr(
            'Takma adla sıralamaya katılırsan bu sonucu deneyenlerle '
                'karşılaştırırsın.',
            'Join the rankings with a nickname to compare this result.',
          ),
          style: TT.small,
        ),
        const SizedBox(height: 8),
        SoftButton(
          key: const Key('rank_join'),
          label: tr('Sıralamaya katıl', 'Join the rankings'),
          onPressed: () => _openBoards(c),
        ),
      ];
    }
    return [
      FutureBuilder<(BoardStanding?, BoardStanding?)>(
        future: _standing,
        builder: (context, snap) {
          if (snap.connectionState != ConnectionState.done) {
            return Text(
              tr('Sıralama alınıyor…', 'Loading the ranking…'),
              style: TT.small,
            );
          }
          final (all, friends) = snap.data ?? (null, null);
          if (all == null || all.myRank == null) {
            return Text(
              rankingErrorText(c.lastError ?? 'offline', tr),
              style: TT.small,
            );
          }
          return Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                standingLine(all.myRank!, all.count),
                key: const Key('rank_standing'),
                style: TT.h3,
              ),
              if (friends != null &&
                  friends.myRank != null &&
                  friends.count > 1)
                Text(
                  standingLine(friends.myRank!, friends.count, friends: true),
                  key: const Key('rank_friends_standing'),
                  style: TT.small,
                ),
              const SizedBox(height: 6),
              for (final e in all.top.take(3))
                Text(
                  '${e.rank}. ${e.me ? tr('Sen', 'You') : e.nickname} · '
                  '${attemptLine(e.correct ?? 0, e.total ?? 1, e.answerMs ?? 0)}',
                  style: TT.small.copyWith(
                    fontWeight: e.me ? FontWeight.w700 : null,
                  ),
                ),
            ],
          );
        },
      ),
    ];
  }
}
