import 'package:flutter/material.dart';

import '../../trainer/domain/music.dart';
import '../../trainer/domain/range_leaderboard.dart';
import '../../trainer/koro/range_leaderboard_view.dart';
import '../../trainer/koro/range_podium.dart';
import '../../trainer/koro/range_score.dart' show rangeScoreModelVersion;
import '../../trainer/ui/kit.dart';
import '../domain/choir.dart';
import '../domain/range_result.dart';
import 'choir_scope.dart';
import 'choir_text.dart';
import 'range_awards.dart';
import '../online/online_section.dart' show runOnline;

/// The choir's vocal range board (STRAT-03 Faz 3.3): the results singers
/// chose to share, ranked by the RANGE-04 match score by default (K4), with
/// width and the top and bottom notes as other orders and as badges. Draft
/// measurement; never a voice type or a grade.
class RangeBoardScreen extends StatefulWidget {
  const RangeBoardScreen({super.key, required this.choirId});
  final String choirId;
  @override
  State<RangeBoardScreen> createState() => _RangeBoardScreenState();
}

class _RangeBoardScreenState extends State<RangeBoardScreen> {
  var _sort = RangeSort.match;
  ChoirPart? _part;
  var _busy = false;

  String _note(int midi) => PitchClass.midiName(midi, NoteNames.current);

  @override
  void initState() {
    super.initState();
    // Opening the board keeps any podium place or note medal I hold as a
    // badge (RANGE-LEADER); an event, not a build side effect.
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      recordChoirRangeAwards(
        context,
        widget.choirId,
        modelVersion: rangeScoreModelVersion,
      );
    });
  }

  @override
  Widget build(BuildContext context) {
    final store = ChoirScope.of(context).store;
    final text = CT.of(context);
    final choir = store.choir(widget.choirId);
    if (choir == null) return const ChoirPage(title: '', children: []);
    final conductor = store.isConductor(choir);
    final mine = store.myRange(choir.id);
    final board = store.rangeBoardOf(
      choir.id,
      modelVersion: rangeScoreModelVersion,
      sort: _sort,
      part: _part,
    );
    // The whole-choir podium and note medals (RANGE-LEADER): match order
    // only, every part, as this viewer may see the board.
    final leaders = rangeLeaderboardOf(
      store.rangeBoardOf(choir.id, modelVersion: rangeScoreModelVersion),
    );
    final podium = _sort == RangeSort.match && _part == null;
    final badges = mine == null && !conductor
        ? const <ChoirPart, Map<RangeBadge, List<ChoirMember>>>{}
        : rangeBadges(
            results: [
              for (final s in store.rangeBoardOf(
                choir.id,
                modelVersion: rangeScoreModelVersion,
              ))
                s.result,
            ],
            members: [
              for (final m in store.members)
                if (m.choirId == choir.id) m,
            ],
            modelVersion: rangeScoreModelVersion,
          );

    Widget chip(String label, bool on, VoidCallback onTap, Key key) => Padding(
      padding: const EdgeInsets.only(right: 6, bottom: 6),
      child: ChoiceChip(
        key: key,
        label: Text(label),
        selected: on,
        // On the dark selected colour the label is white.
        showCheckmark: false,
        labelStyle: TextStyle(
          fontWeight: FontWeight.w700,
          color: on ? TC.onSun : TC.ink,
        ),
        onSelected: (_) => setState(onTap),
      ),
    );

    return ChoirPage(
      title: text.rangeBoard,
      crumb: choir.name,
      children: [
        AppCard(
          color: TC.primarySoft,
          child: Text(text.rangeDraft, style: TT.small),
        ),
        const SizedBox(height: 12),
        if (!store.isOnline(choir.id)) ...[
          Text(text.rangeDeviceOnly, style: TT.small),
          const SizedBox(height: 8),
        ],
        Wrap(
          children: [
            for (final s in RangeSort.values)
              chip(
                text.rangeSortName(s),
                _sort == s,
                () => _sort = s,
                Key('range_sort_${s.name}'),
              ),
          ],
        ),
        Wrap(
          children: [
            chip(
              text.allParts,
              _part == null,
              () => _part = null,
              const Key('range_part_all'),
            ),
            for (final p in ChoirPart.values)
              chip(
                text.partName(p),
                _part == p,
                () => _part = p,
                Key('range_part_${p.name}'),
              ),
          ],
        ),
        const SizedBox(height: 6),
        if (!conductor && mine == null)
          AppCard(
            key: const Key('range_share_first'),
            child: Text(text.rangeShareFirst, style: TT.body),
          )
        else if (board.isEmpty)
          Text(text.rangeEmpty, style: TT.small),
        if (podium && board.isNotEmpty)
          if (choirPodiumSlots(store, choir.id) case final slots
              when slots.isNotEmpty)
            Padding(
              padding: const EdgeInsets.only(bottom: 12),
              child: RangePodium(
                slots: slots,
                banner: choirPodiumBanner(store, choir.id),
              ),
            ),
        for (final s in board)
          ChoirRow(
            key: Key('range_row_${s.member.userId}'),
            color: s.member.userId == mine?.memberId ? TC.primarySoft : TC.card,
            icon: Ic.userRound,
            // Figma 89: serif rank on the left, the match score on the right.
            leading: SizedBox(
              width: 36,
              child: podium && leaders.rowOf(s.member.userId)?.place != null
                  ? Center(
                      child: RangeRankMedal(
                        key: Key('range_place_${s.member.userId}'),
                        rank: s.rank,
                        place: leaders.rowOf(s.member.userId)!.place,
                      ),
                    )
                  : Text(
                      '${s.rank}',
                      textAlign: TextAlign.center,
                      style: TT.display.copyWith(
                        fontSize: 26,
                        height: 1,
                        color: s.rank == 1 ? TC.primary : TC.ink,
                      ),
                    ),
            ),
            title: s.member.displayName,
            // The right side carries the value the board is sorted by; the
            // line under the name keeps the rest.
            subtitle: [
              if (s.member.part != null) text.partName(s.member.part!),
              '${_note(s.result.lowMidi)}–${_note(s.result.highMidi)}',
              if (_sort != RangeSort.width)
                text.rangeSemitones(s.result.semitones),
              if (_sort != RangeSort.match)
                text.rangeScoreLabel(s.result.matchScore),
            ].join(' · '),
            trailing: Padding(
              padding: const EdgeInsets.only(left: 10),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  Text(
                    switch (_sort) {
                      RangeSort.match => '${s.result.matchScore}',
                      RangeSort.width => '${s.result.semitones}',
                      RangeSort.highest => _note(s.result.highMidi),
                      RangeSort.lowest => _note(s.result.lowMidi),
                    },
                    key: Key('range_value_${s.member.userId}'),
                    style: TT.display.copyWith(fontSize: 22, height: 1.1),
                  ),
                  Text(
                    text.rangeSortName(_sort),
                    style: TT.small.copyWith(fontSize: 11, color: TC.muted),
                  ),
                ],
              ),
            ),
          ),
        if (board.isNotEmpty && leaders.medals.isNotEmpty) ...[
          Caption(text.caps(text.rangeMedals)),
          for (final m in RangeMedal.values)
            if (leaders.medals[m] case final holders?)
              ChoirRow(
                key: Key('range_medal_${m.name}'),
                icon: rangeMedalIcon(m),
                title: [
                  rangeMedalName(m),
                  _note(
                    m == RangeMedal.highestNote
                        ? leaders.rowOf(holders.first)!.entry.highMidi
                        : leaders.rowOf(holders.first)!.entry.lowMidi,
                  ),
                ].join(' · '),
                subtitle: [
                  for (final id in holders)
                    store.members
                        .firstWhere(
                          (m) => m.choirId == choir.id && m.userId == id,
                        )
                        .displayName,
                ].join(', '),
              ),
        ],
        if (badges.isNotEmpty) ...[
          Caption(text.caps(text.rangeBadges)),
          for (final part in badges.entries)
            for (final badge in part.value.entries)
              ChoirRow(
                key: Key('range_badge_${part.key.name}_${badge.key.name}'),
                icon: Ic.award,
                title: text.rangeBadgeName(badge.key, part.key),
                subtitle: [
                  for (final m in badge.value) m.displayName,
                ].join(', '),
              ),
        ],
        if (mine != null)
          TextLink(
            text.rangeUnshare,
            onTap: _busy
                ? () {}
                : () async {
                    setState(() => _busy = true);
                    await runOnline(
                      context,
                      () => store.unshareRange(choir.id),
                    );
                    if (mounted) setState(() => _busy = false);
                  },
          ),
      ],
    );
  }
}
