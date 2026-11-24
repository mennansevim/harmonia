import 'package:flutter/material.dart';

import '../../choir/data/choir_store.dart';
import '../../choir/domain/range_result.dart';
import '../../domain/lang.dart';
import '../domain/range_leaderboard.dart';
import '../koro/range_score.dart' show rangeScoreModelVersion;
import '../ui/kit.dart';
import 'range_leaderboard_view.dart' show rangePlaceColor;

/// RANGE-LEADER podium: the top three as bars (silver · gold · bronze) with
/// names and match scores.
class PodiumSlot {
  const PodiumSlot({
    required this.name,
    required this.score,
    required this.place,
    this.me = false,
  });
  final String name;
  final int score;
  final RangePlace place;
  final bool me;
}

/// Three made-up singers shown only while there is no real board, always
/// under an "Örnek" label. They are never ranked against the learner, never
/// stored and never sent.
const rangePodiumSamples = [
  PodiumSlot(name: 'Elif', score: 92, place: RangePlace.gold),
  PodiumSlot(name: 'Deniz', score: 85, place: RangePlace.silver),
  PodiumSlot(name: 'Mert', score: 78, place: RangePlace.bronze),
];

/// The whole-choir podium of [choirId] as this viewer may see it; empty
/// under [rangePodiumMinimum] singers (no podium yet).
List<PodiumSlot> choirPodiumSlots(ChoirStore store, String choirId) {
  final board = store.rangeBoardOf(
    choirId,
    modelVersion: rangeScoreModelVersion,
  );
  final leaders = rangeLeaderboardOf(board);
  final me = store.meIn(choirId)?.userId;
  return [
    for (final s in board)
      if (leaders.rowOf(s.member.userId)?.place case final place?)
        PodiumSlot(
          name: s.member.displayName,
          score: s.result.matchScore,
          place: place,
          me: s.member.userId == me,
        ),
  ].take(3).toList();
}

/// My place on [choirId]'s whole-choir board for the podium banner, or
/// null when my result is not on it.
(int, String)? choirPodiumBanner(ChoirStore store, String choirId) {
  final me = store.meIn(choirId)?.userId;
  final board = store.rangeBoardOf(
    choirId,
    modelVersion: rangeScoreModelVersion,
  );
  final mine = board.where((s) => s.member.userId == me).firstOrNull;
  if (mine == null) return null;
  return (
    mine.rank,
    mine.rank <= 3
        ? tr(
            'Koroda ilk 3\'tesin! ${board.length} kişi arasında ${mine.rank}. sıradasın.',
            'You are in the top 3! Place ${mine.rank} of ${board.length}.',
          )
        : tr(
            'Koroda ${board.length} kişi arasında ${mine.rank}. sıradasın.',
            'Place ${mine.rank} of ${board.length} in your choir.',
          ),
  );
}

class RangePodium extends StatelessWidget {
  const RangePodium({
    super.key,
    required this.slots,
    this.sample = false,
    this.banner,
  });

  /// Best first, at most three.
  final List<PodiumSlot> slots;

  /// Dummy data: an "Örnek" tag on the card.
  final bool sample;

  /// My own place on a real board, e.g. (2, 'Koroda 2. sıradasın'). Never a
  /// percentile (no comparison beyond the visible board).
  final (int, String)? banner;

  static const _heights = {
    RangePlace.gold: 132.0,
    RangePlace.silver: 98.0,
    RangePlace.bronze: 74.0,
  };

  /// Deep brand surface; white text stays above 4.5:1 on both stops.
  static const _top = Color(0xFF2B3A8C);
  static const _bottom = Color(0xFF4F5BD5);

  @override
  Widget build(BuildContext context) {
    if (slots.isEmpty) return const SizedBox.shrink();
    // Silver left, gold centre, bronze right; a missing place stays empty.
    final ordered = <PodiumSlot?>[
      slots.length > 1 ? slots[1] : null,
      slots[0],
      slots.length > 2 ? slots[2] : null,
    ];
    final reduce = MediaQuery.maybeOf(context)?.disableAnimations ?? false;
    return Container(
      key: Key(sample ? 'range_podium_sample' : 'range_podium'),
      clipBehavior: Clip.antiAlias,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(26),
        gradient: const LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [_top, _bottom],
        ),
        boxShadow: [
          BoxShadow(
            color: _top.withValues(alpha: .28),
            blurRadius: 24,
            offset: const Offset(0, 10),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 16, 16, 0),
            child: Row(
              children: [
                if (sample)
                  _Pill(
                    key: const Key('range_podium_sample_tag'),
                    text: tr('ÖRNEK', 'SAMPLE'),
                    fill: Colors.white.withValues(alpha: .18),
                    bold: true,
                  ),
                const Spacer(),
                const Icon(Ic.trophy, size: 18, color: Colors.white70),
              ],
            ),
          ),
          if (banner case (final rank, final text)) ...[
            const SizedBox(height: 12),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              child: Container(
                key: const Key('range_podium_banner'),
                padding: const EdgeInsets.fromLTRB(10, 10, 14, 10),
                decoration: BoxDecoration(
                  color: const Color(0xFFFFA36C),
                  borderRadius: BorderRadius.circular(16),
                ),
                child: Row(
                  children: [
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 9,
                        vertical: 6,
                      ),
                      decoration: BoxDecoration(
                        color: const Color(0xFFFF8B47),
                        borderRadius: BorderRadius.circular(10),
                      ),
                      child: Text(
                        '#$rank',
                        style: const TextStyle(
                          color: Colors.white,
                          fontWeight: FontWeight.w900,
                          fontSize: 16,
                        ),
                      ),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: Text(
                        text,
                        style: const TextStyle(
                          color: Color(0xFF3A1A06),
                          fontWeight: FontWeight.w700,
                          fontSize: 13.5,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ],
          const SizedBox(height: 10),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 12),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                for (final s in ordered)
                  Expanded(
                    flex: s?.place == RangePlace.gold ? 6 : 5,
                    child: s == null
                        ? const SizedBox.shrink()
                        : _Column(
                            slot: s,
                            height: _heights[s.place]!,
                            animate: !reduce,
                          ),
                  ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _Pill extends StatelessWidget {
  const _Pill({
    super.key,
    required this.text,
    required this.fill,
    this.bold = false,
  });
  final String text;
  final Color fill;
  final bool bold;

  @override
  Widget build(BuildContext context) => Container(
    padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
    decoration: BoxDecoration(
      color: key == const Key('range_podium_me')
          ? const Color(0xFFFF8B47)
          : fill,
      borderRadius: BorderRadius.circular(20),
    ),
    child: Text(
      text,
      maxLines: 1,
      overflow: TextOverflow.ellipsis,
      style: TextStyle(
        color: Colors.white,
        fontSize: bold ? 10.5 : 12,
        letterSpacing: bold ? 1.2 : 0,
        fontWeight: bold ? FontWeight.w800 : FontWeight.w700,
      ),
    ),
  );
}

class _Column extends StatelessWidget {
  const _Column({
    required this.slot,
    required this.height,
    required this.animate,
  });
  final PodiumSlot slot;
  final double height;
  final bool animate;

  @override
  Widget build(BuildContext context) {
    final metal = rangePlaceColor(slot.place);
    final initial = slot.name.trim().isEmpty
        ? '?'
        : slot.name.trim().characters.first.toUpperCase();
    final gold = slot.place == RangePlace.gold;
    final size = gold ? 64.0 : 52.0;
    return Padding(
      key: Key('range_podium_${slot.place.name}'),
      padding: const EdgeInsets.symmetric(horizontal: 3),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          SizedBox(
            width: size + 8,
            height: size + 12,
            child: Stack(
              clipBehavior: Clip.none,
              alignment: Alignment.center,
              children: [
                Container(
                  width: size,
                  height: size,
                  alignment: Alignment.center,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    gradient: LinearGradient(
                      begin: Alignment.topLeft,
                      end: Alignment.bottomRight,
                      colors: slot.me
                          ? const [Color(0xFFFFC27A), Color(0xFFFF8B47)]
                          : [
                              Color.lerp(metal, Colors.white, .55)!,
                              Color.lerp(metal, Colors.white, .2)!,
                            ],
                    ),
                    border: Border.all(color: Colors.white, width: 3),
                    boxShadow: [
                      BoxShadow(
                        color: Colors.black.withValues(alpha: .22),
                        blurRadius: 10,
                        offset: const Offset(0, 4),
                      ),
                    ],
                  ),
                  child: Text(
                    initial,
                    style: TextStyle(
                      fontSize: gold ? 26 : 21,
                      fontWeight: FontWeight.w800,
                      color: const Color(0xFF1B2250),
                    ),
                  ),
                ),
                if (slot.me)
                  Positioned(
                    bottom: 0,
                    child: Container(
                      key: const Key('range_podium_me_tag'),
                      padding: const EdgeInsets.symmetric(
                        horizontal: 7,
                        vertical: 2,
                      ),
                      decoration: BoxDecoration(
                        color: const Color(0xFFFF8B47),
                        borderRadius: BorderRadius.circular(10),
                        border: Border.all(color: Colors.white, width: 1.5),
                      ),
                      child: Text(
                        tr('SEN', 'YOU'),
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 9.5,
                          letterSpacing: .8,
                          fontWeight: FontWeight.w900,
                        ),
                      ),
                    ),
                  ),
                if (gold)
                  Positioned(
                    top: -6,
                    child: Container(
                      padding: const EdgeInsets.all(4),
                      decoration: BoxDecoration(
                        color: metal,
                        shape: BoxShape.circle,
                        border: Border.all(color: Colors.white, width: 2),
                      ),
                      child: const Icon(
                        Ic.crown,
                        size: 12,
                        color: Color(0xFF5A3D00),
                      ),
                    ),
                  ),
              ],
            ),
          ),
          const SizedBox(height: 6),
          Text(
            slot.name,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            textAlign: TextAlign.center,
            style: const TextStyle(
              color: Colors.white,
              fontSize: 14,
              fontWeight: FontWeight.w700,
            ),
          ),
          const SizedBox(height: 5),
          _Pill(
            key: slot.me ? const Key('range_podium_me') : null,
            text: tr('${slot.score} puan', '${slot.score} pts'),
            fill: Colors.white.withValues(alpha: .16),
          ),
          const SizedBox(height: 10),
          TweenAnimationBuilder<double>(
            tween: Tween(begin: animate ? 0 : 1, end: 1),
            duration: const Duration(milliseconds: 750),
            curve: Curves.easeOutCubic,
            builder: (context, t, _) => SizedBox(
              height: (height + 10) * t,
              child: Column(
                children: [
                  // The lit top face of the block.
                  Container(
                    height: 10 * t,
                    margin: const EdgeInsets.symmetric(horizontal: 6),
                    decoration: BoxDecoration(
                      color: Colors.white.withValues(alpha: .42),
                      borderRadius: const BorderRadius.vertical(
                        top: Radius.circular(8),
                      ),
                    ),
                  ),
                  Expanded(
                    child: Container(
                      clipBehavior: Clip.hardEdge,
                      width: double.infinity,
                      alignment: Alignment.topCenter,
                      padding: const EdgeInsets.only(top: 12),
                      decoration: BoxDecoration(
                        gradient: LinearGradient(
                          begin: Alignment.topCenter,
                          end: Alignment.bottomCenter,
                          colors: [
                            Colors.white.withValues(alpha: .30),
                            Colors.white.withValues(alpha: .12),
                          ],
                        ),
                        border: Border(top: BorderSide(color: metal, width: 3)),
                      ),
                      child: t < .5
                          ? null
                          : Text(
                              '${slot.place.index + 1}',
                              style: TextStyle(
                                fontSize: gold ? 54 : 44,
                                height: 1,
                                fontWeight: FontWeight.w900,
                                color: Colors.white,
                              ),
                            ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}
