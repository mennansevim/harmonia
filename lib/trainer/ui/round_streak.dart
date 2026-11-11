import 'package:flutter/material.dart';

import '../../domain/lang.dart';
import 'kit.dart';

/// Success bars the learner can pick in Settings (percent of a round's
/// events that must be right). 100 is the original all-right rule.
const passPercentChoices = [60, 70, 80, 90, 100];

/// Share of a round that was right: right events over expected plus extra
/// events, so an extra clap or note costs like a miss. Null when nothing
/// was expected and nothing came.
double? roundRatio({required int right, required int expected, int extra = 0}) {
  final total = expected + extra;
  if (total <= 0) return null;
  return (right / total).clamp(0.0, 1.0);
}

/// Whether [ratio] reaches the [percent] bar. 100 needs every event right.
bool meetsPassBar(double? ratio, int percent) =>
    ratio != null && ratio * 100 >= percent - 1e-9;

/// Whole percent shown to the learner.
int ratioPercent(double ratio) => (ratio * 100).round();

/// Rounds passed in a row on one exercise screen. In memory only: it never
/// feeds the daily streak, XP, mastery or history.
class RoundStreak {
  int _count = 0;
  int _best = 0;
  int get count => _count;
  int get best => _best;

  /// A streak shows from this many passes in a row.
  static const opensAt = 2;
  bool get active => _count >= opensAt;

  void record(bool passed) {
    _count = passed ? _count + 1 : 0;
    if (_count > _best) _best = _count;
  }
}

/// Encouragement for a streak of [count]; grows with the run.
String streakMessage(int count) {
  if (count >= 10) return tr('Durdurulamıyorsun!', 'You are unstoppable!');
  if (count >= 7) return tr('Ustalık serisi!', 'A master run!');
  if (count >= 5) return tr('Beşte beş, harika!', 'Five in a row, superb!');
  if (count >= 3) return tr('Ritim sende, devam!', 'You have it, keep going!');
  return tr('Seri başladı!', 'Streak started!');
}

/// Praise for the round's score.
String scorePraise(int percent) {
  if (percent >= 100) return tr('kusursuz', 'flawless');
  if (percent >= 90) return tr('çok iyi', 'excellent');
  if (percent >= 75) return tr('iyi', 'good');
  return tr('geçti', 'passed');
}

/// Banner shown on a result while a streak is open: the run length, a
/// message, and this round's success percent when the exercise has one.
class StreakBanner extends StatelessWidget {
  const StreakBanner({super.key, required this.count, this.percent});
  final int count;
  final int? percent;

  @override
  Widget build(BuildContext context) {
    final p = percent;
    return Semantics(
      liveRegion: true,
      child: Container(
        key: const Key('streak_banner'),
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
        decoration: BoxDecoration(
          color: TC.streak,
          borderRadius: BorderRadius.circular(18),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(Ic.flame, color: TC.onStreak, size: 22),
            const SizedBox(width: 8),
            Flexible(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    tr(
                      '$count üst üste · ${streakMessage(count)}',
                      '$count in a row · ${streakMessage(count)}',
                    ),
                    style: const TextStyle(
                      color: TC.onStreak,
                      fontSize: 14,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  if (p != null)
                    Text(
                      tr(
                        'Bu tur %$p · ${scorePraise(p)}',
                        'This round $p% · ${scorePraise(p)}',
                      ),
                      style: const TextStyle(color: TC.onStreak, fontSize: 12),
                    ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
