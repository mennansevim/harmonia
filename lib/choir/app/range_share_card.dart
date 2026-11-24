import 'package:flutter/material.dart';

import '../../trainer/ui/kit.dart';
import '../online/online_section.dart' show runOnline;
import 'choir_scope.dart';
import '../../trainer/koro/range_leaderboard_view.dart';
import 'choir_text.dart';
import 'range_awards.dart';
import 'range_board_screen.dart';

/// Under a finished microphone range test: share it with one of my choirs,
/// then see my place in my part and in the choir (STRAT-03 Faz 3.3).
/// Hidden when I sing in no choir. Nothing is sent until I tap.
class RangeShareCard extends StatefulWidget {
  const RangeShareCard({
    super.key,
    required this.lowMidi,
    required this.highMidi,
    required this.matchScore,
    required this.modelVersion,
    required this.measuredAt,
  });
  final int lowMidi;
  final int highMidi;
  final int matchScore;
  final String modelVersion;
  final DateTime measuredAt;

  @override
  State<RangeShareCard> createState() => _RangeShareCardState();
}

class _RangeShareCardState extends State<RangeShareCard> {
  /// Choirs this result went to in this run.
  final _shared = <String>{};
  String? _busy;

  Future<void> _share(String choirId) async {
    final store = ChoirScope.read(context).store;
    setState(() => _busy = choirId);
    final ok = await runOnline(
      context,
      () => store.shareRange(
        choirId,
        lowMidi: widget.lowMidi,
        highMidi: widget.highMidi,
        matchScore: widget.matchScore,
        modelVersion: widget.modelVersion,
        measuredAt: widget.measuredAt,
      ),
    );
    if (!mounted) return;
    if (ok) {
      recordChoirRangeAwards(
        context,
        choirId,
        modelVersion: widget.modelVersion,
      );
    }
    setState(() {
      _busy = null;
      if (ok) _shared.add(choirId);
    });
  }

  @override
  Widget build(BuildContext context) {
    final store = ChoirScope.of(context).store;
    final text = CT.of(context);
    final choirs = store.rangeChoirs();
    if (choirs.isEmpty) return const SizedBox.shrink();
    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: AppCard(
        key: const Key('range_share_card'),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(text.rangeShareTitle, style: TT.h3),
            const SizedBox(height: 6),
            Text(text.rangeShareBody, style: TT.small),
            const SizedBox(height: 10),
            for (final c in choirs) ...[
              Text(c.name, style: TT.title),
              const SizedBox(height: 6),
              if (_shared.contains(c.id))
                TextButton(
                  key: Key('range_board_open_${c.id}'),
                  onPressed: () => Navigator.of(context).push(
                    MaterialPageRoute<void>(
                      builder: (_) => RangeBoardScreen(choirId: c.id),
                    ),
                  ),
                  child: Text(text.rangeBoard),
                )
              else
                OutlinedButton(
                  key: Key('range_share_${c.id}'),
                  onPressed: _busy == null ? () => _share(c.id) : null,
                  child: Text(text.rangeShareTitle),
                ),
              if (_shared.contains(c.id))
                if (myChoirRangeAwards(
                      context,
                      c.id,
                      modelVersion: widget.modelVersion,
                    )
                    case final a? when a.place != null || a.medals.isNotEmpty)
                  Padding(
                    padding: const EdgeInsets.only(bottom: 6),
                    child: Wrap(
                      key: Key('range_awards_${c.id}'),
                      spacing: 6,
                      runSpacing: 6,
                      crossAxisAlignment: WrapCrossAlignment.center,
                      children: [
                        if (a.place case final p?) ...[
                          RangeRankMedal(rank: p.index + 1, place: p, size: 26),
                          Text(rangePlaceName(p), style: TT.title),
                        ],
                        for (final m in a.medals) RangeMedalChip(m),
                      ],
                    ),
                  ),
              if (_shared.contains(c.id))
                if (_standing(c.id) case final line?)
                  Padding(
                    padding: const EdgeInsets.only(bottom: 6),
                    child: Text(
                      line,
                      key: Key('range_standing_${c.id}'),
                      style: TT.small.copyWith(color: TC.primary),
                    ),
                  ),
            ],
          ],
        ),
      ),
    );
  }

  /// "In your part 3 of 9 · in the choir 11 of 34", once shared.
  String? _standing(String choirId) {
    final store = ChoirScope.of(context).store;
    final me = store.meIn(choirId);
    if (me == null) return null;
    final all = store.rangeBoardOf(choirId, modelVersion: widget.modelVersion);
    final inChoir = all.where((s) => s.member.userId == me.userId).firstOrNull;
    if (inChoir == null) return null;
    final part = me.part == null
        ? all
        : store.rangeBoardOf(
            choirId,
            modelVersion: widget.modelVersion,
            part: me.part,
          );
    final inPart =
        part.where((s) => s.member.userId == me.userId).firstOrNull ?? inChoir;
    return CT
        .of(context)
        .rangeStanding(inPart.rank, part.length, inChoir.rank, all.length);
  }
}
