import 'package:flutter/material.dart';

import '../../app/theme/resonia_theme.dart';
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

/// The podium as three piano keys standing on a light staff: the app's own
/// ivory key material (DESIGN.md piano-ivory) with a metal cap per place.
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
    RangePlace.gold: 128.0,
    RangePlace.silver: 96.0,
    RangePlace.bronze: 72.0,
  };

  @override
  Widget build(BuildContext context) {
    if (slots.isEmpty) return const SizedBox.shrink();
    // Silver left, gold centre, bronze right; a missing place stays empty.
    final ordered = <PodiumSlot?>[
      slots.length > 1 ? slots[1] : null,
      slots[0],
      slots.length > 2 ? slots[2] : null,
    ];
    final reduce = ResoniaMotion.reduced(context);
    return Container(
      key: Key(sample ? 'range_podium_sample' : 'range_podium'),
      clipBehavior: Clip.antiAlias,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(22),
        gradient: LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [TC.heroFrom, TC.heroTo],
        ),
        border: Border.all(color: TC.heroLine),
      ),
      child: Stack(
        children: [
          // Five staff lines behind the singers: they stand on the music.
          Positioned.fill(
            child: CustomPaint(painter: _StaffPainter(TC.heroLine)),
          ),
          Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              if (sample || banner != null)
                Padding(
                  padding: const EdgeInsets.fromLTRB(14, 14, 14, 0),
                  child: Row(
                    children: [
                      if (banner case (final rank, final text))
                        Expanded(
                          child: _Banner(rank: rank, text: text),
                        )
                      else ...[
                        Container(
                          key: const Key('range_podium_sample_tag'),
                          padding: const EdgeInsets.symmetric(
                            horizontal: 10,
                            vertical: 4,
                          ),
                          decoration: BoxDecoration(
                            color: TC.card,
                            borderRadius: BorderRadius.circular(20),
                            border: Border.all(color: TC.heroLine),
                          ),
                          child: Text(
                            tr('Örnek isimler', 'Sample names'),
                            style: TT.small.copyWith(
                              color: TC.body,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                        ),
                        const Spacer(),
                      ],
                    ],
                  ),
                ),
              const SizedBox(height: 18),
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 14),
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
        ],
      ),
    );
  }
}

/// My own place: a big rank figure and one plain sentence.
class _Banner extends StatelessWidget {
  const _Banner({required this.rank, required this.text});
  final int rank;
  final String text;

  @override
  Widget build(BuildContext context) => Container(
    key: const Key('range_podium_banner'),
    padding: const EdgeInsets.fromLTRB(12, 8, 14, 8),
    decoration: BoxDecoration(
      color: TC.card,
      borderRadius: BorderRadius.circular(14),
      border: Border.all(color: TC.heroLine),
    ),
    child: Row(
      children: [
        Text(
          '#$rank',
          style: TT.h2.copyWith(color: TC.orangeDeep, letterSpacing: -0.5),
        ),
        const SizedBox(width: 10),
        Expanded(
          child: Text(
            text,
            style: TT.small.copyWith(
              color: TC.ink,
              fontSize: 13,
              fontWeight: FontWeight.w600,
            ),
          ),
        ),
      ],
    ),
  );
}

class _StaffPainter extends CustomPainter {
  const _StaffPainter(this.color);
  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = color
      ..strokeWidth = 1;
    // The staff runs through the singers, just above the tallest key.
    const gap = 11.0;
    final bottom = size.height - 128 - 74;
    for (var i = 0; i < 5; i++) {
      final y = bottom - i * gap;
      canvas.drawLine(Offset(0, y), Offset(size.width, y), paint);
    }
  }

  @override
  bool shouldRepaint(_StaffPainter old) => old.color != color;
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
    final size = gold ? 60.0 : 50.0;
    final face = slot.me ? TC.orange : Color.lerp(metal, TC.ivory, .45)!;
    return Padding(
      key: Key('range_podium_${slot.place.name}'),
      padding: const EdgeInsets.symmetric(horizontal: 2),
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
                    color: face,
                    border: Border.all(color: TC.card, width: 3),
                    boxShadow: [
                      BoxShadow(
                        color: TC.heroShadow,
                        blurRadius: 8,
                        offset: const Offset(0, 3),
                      ),
                    ],
                  ),
                  child: Text(
                    initial,
                    style: TextStyle(
                      fontFamily: 'Manrope',
                      fontSize: gold ? 24 : 20,
                      fontWeight: FontWeight.w800,
                      color: TC.contrastOn(face),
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
                        color: TC.ink,
                        borderRadius: BorderRadius.circular(10),
                        border: Border.all(color: TC.card, width: 1.5),
                      ),
                      child: Text(
                        tr('SEN', 'YOU'),
                        style: TextStyle(
                          color: TC.canvas,
                          fontSize: 9.5,
                          letterSpacing: .6,
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                    ),
                  ),
                if (gold)
                  Positioned(
                    top: -4,
                    child: Container(
                      padding: const EdgeInsets.all(4),
                      decoration: BoxDecoration(
                        color: metal,
                        shape: BoxShape.circle,
                        border: Border.all(color: TC.card, width: 2),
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
          const SizedBox(height: 4),
          Text(
            slot.name,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            textAlign: TextAlign.center,
            style: TT.title.copyWith(fontWeight: FontWeight.w700, height: 1.3),
          ),
          Text(
            tr('${slot.score} puan', '${slot.score} pts'),
            key: slot.me ? const Key('range_podium_me') : null,
            maxLines: 1,
            style: TT.small.copyWith(
              color: slot.me ? TC.orangeDeep : TC.body,
              fontWeight: slot.me ? FontWeight.w800 : FontWeight.w600,
            ),
          ),
          const SizedBox(height: 10),
          // One orchestrated moment: the keys rise once on open.
          TweenAnimationBuilder<double>(
            tween: Tween(begin: animate ? 0 : 1, end: 1),
            duration: const Duration(milliseconds: 700),
            curve: Curves.easeOutCubic,
            builder: (context, t, _) => SizedBox(
              height: height * t,
              width: double.infinity,
              child: _Key(
                metal: metal,
                place: slot.place.index + 1,
                gold: gold,
                showNumber: t > .5,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

/// An ivory piano key with a metal cap and the place engraved near its foot.
class _Key extends StatelessWidget {
  const _Key({
    required this.metal,
    required this.place,
    required this.gold,
    required this.showNumber,
  });
  final Color metal;
  final int place;
  final bool gold;
  final bool showNumber;

  @override
  Widget build(BuildContext context) => Container(
    clipBehavior: Clip.hardEdge,
    decoration: BoxDecoration(
      borderRadius: const BorderRadius.vertical(top: Radius.circular(6)),
      gradient: LinearGradient(
        begin: Alignment.topCenter,
        end: Alignment.bottomCenter,
        colors: [TC.ivory, Color.lerp(TC.ivory, TC.ivoryEdge, .45)!],
      ),
      border: Border(
        left: BorderSide(color: TC.ivoryEdge),
        right: BorderSide(color: TC.ivoryEdge),
      ),
    ),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Container(height: 5, color: metal),
        Expanded(
          child: Align(
            alignment: const Alignment(0, .55),
            child: showNumber
                ? Text(
                    '$place',
                    style: TextStyle(
                      fontFamily: 'Manrope',
                      fontSize: gold ? 46 : 36,
                      height: 1,
                      fontWeight: FontWeight.w800,
                      color: TC.onIvory.withValues(alpha: .82),
                    ),
                  )
                : null,
          ),
        ),
      ],
    ),
  );
}
