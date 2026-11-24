import 'package:flutter/material.dart';

import '../../choir/app/choir_scope.dart';
import '../../choir/app/range_board_screen.dart';
import '../../domain/lang.dart';
import '../app/scope.dart';
import '../domain/music.dart';
import '../domain/range_leaderboard.dart';
import '../state/trainer_store.dart';
import '../ui/kit.dart';
import 'range_podium.dart';

/// RANGE-LEADER views: the podium medal, the device leaderboard card under a
/// finished range test and the full leaderboard screen. The device board
/// ranks the learner's own saved tests (nothing is sent); the choir boards
/// are the results singers chose to share ([RangeBoardScreen]).

/// Gold, silver and bronze are fixed metal colours in both themes; the
/// number on them uses [TC.contrastOn].
Color rangePlaceColor(RangePlace p) => switch (p) {
  RangePlace.gold => const Color(0xFFE8B931),
  RangePlace.silver => const Color(0xFFB9C2CF),
  RangePlace.bronze => const Color(0xFFCB8650),
};

String rangePlaceName(RangePlace p) => switch (p) {
  RangePlace.gold => tr('Altın · 1.', 'Gold · 1st'),
  RangePlace.silver => tr('Gümüş · 2.', 'Silver · 2nd'),
  RangePlace.bronze => tr('Bronz · 3.', 'Bronze · 3rd'),
};

String rangeMedalName(RangeMedal m) => switch (m) {
  RangeMedal.highestNote => tr('En tiz ses', 'Highest note'),
  RangeMedal.lowestNote => tr('En pes ses', 'Lowest note'),
};

IconData rangeMedalIcon(RangeMedal m) => switch (m) {
  RangeMedal.highestNote => Ic.arrowUpToLine,
  RangeMedal.lowestNote => Ic.arrowDownToLine,
};

/// A round podium medal with the place number, or the plain rank in a
/// neutral circle off the podium.
class RangeRankMedal extends StatelessWidget {
  const RangeRankMedal({
    super.key,
    required this.rank,
    this.place,
    this.size = 34,
  });
  final int rank;
  final RangePlace? place;
  final double size;

  @override
  Widget build(BuildContext context) {
    final fill = place == null ? TC.primarySoft : rangePlaceColor(place!);
    return Semantics(
      label: place == null ? '$rank' : rangePlaceName(place!),
      child: Container(
        width: size,
        height: size,
        alignment: Alignment.center,
        decoration: BoxDecoration(
          color: fill,
          shape: BoxShape.circle,
          border: place == null
              ? null
              : Border.all(color: Colors.black.withValues(alpha: .12)),
        ),
        child: Text(
          '$rank',
          style: TextStyle(
            color: place == null ? TC.ink : TC.contrastOn(fill),
            fontWeight: FontWeight.w800,
            fontSize: size * .42,
          ),
        ),
      ),
    );
  }
}

/// A small pill naming a note medal.
class RangeMedalChip extends StatelessWidget {
  const RangeMedalChip(this.medal, {super.key, this.detail});
  final RangeMedal medal;
  final String? detail;

  @override
  Widget build(BuildContext context) => Container(
    padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 4),
    decoration: BoxDecoration(
      color: TC.coralSoft,
      borderRadius: BorderRadius.circular(20),
    ),
    child: Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Icon(rangeMedalIcon(medal), size: 14, color: TC.coralDeep),
        const SizedBox(width: 4),
        Text(
          detail == null
              ? rangeMedalName(medal)
              : '${rangeMedalName(medal)} · $detail',
          style: TextStyle(
            color: TC.coralDeep,
            fontSize: 12,
            fontWeight: FontWeight.w700,
          ),
        ),
      ],
    ),
  );
}

/// The device board: the learner's saved tests, id = index in
/// [TrainerStore.rangeTests] (the last one is the newest).
RangeLeaderboard<int> deviceRangeBoard(List<RangeTestRecord> tests) =>
    RangeLeaderboard.of([
      for (var i = tests.length - 1; i >= 0; i--)
        // Newest first, so an equal score ranks the newer test higher.
        RangeEntry(
          id: i,
          lowMidi: tests[i].lowMidi,
          highMidi: tests[i].highMidi,
          matchScore: tests[i].points,
        ),
    ]);

String _day(String key) {
  final d = DateTime.tryParse(key);
  if (d == null) return key;
  const tr_ = [
    'Oca', 'Şub', 'Mar', 'Nis', 'May', 'Haz', //
    'Tem', 'Ağu', 'Eyl', 'Eki', 'Kas', 'Ara',
  ];
  const en = [
    'Jan', 'Feb', 'Mar', 'Apr', 'May', 'Jun', //
    'Jul', 'Aug', 'Sep', 'Oct', 'Nov', 'Dec',
  ];
  return '${d.day} ${tr(tr_[d.month - 1], en[d.month - 1])}';
}

class _TestRow extends StatelessWidget {
  const _TestRow({
    required this.row,
    required this.test,
    required this.medals,
    required this.notation,
    required this.current,
    this.currentLabel,
  });
  final RangeLeaderRow<int> row;
  final RangeTestRecord test;
  final List<RangeMedal> medals;
  final NoteNotation notation;
  final bool current;

  /// "This test" under a result, "Latest test" on the board.
  final String? currentLabel;

  @override
  Widget build(BuildContext context) {
    String name(int m) => PitchClass.midiName(m, notation);
    return Container(
      key: Key('range_leader_row_${row.entry.id}'),
      margin: const EdgeInsets.only(bottom: 6),
      padding: const EdgeInsets.fromLTRB(10, 8, 12, 8),
      decoration: BoxDecoration(
        color: current ? TC.primarySoft : TC.card,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: current ? TC.primary : TC.line),
      ),
      child: Row(
        children: [
          RangeRankMedal(rank: row.rank, place: row.place),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  current && currentLabel != null
                      ? '$currentLabel · ${_day(test.day)}'
                      : _day(test.day),
                  style: TT.title.copyWith(fontSize: 14),
                ),
                Text(
                  '${name(test.lowMidi)}–${name(test.highMidi)} · '
                  '${tr('${test.highMidi - test.lowMidi} yarım ses', '${test.highMidi - test.lowMidi} semitones')}',
                  style: TT.small.copyWith(fontSize: 12),
                ),
                if (medals.isNotEmpty) ...[
                  const SizedBox(height: 4),
                  Wrap(
                    spacing: 4,
                    runSpacing: 4,
                    children: [for (final m in medals) RangeMedalChip(m)],
                  ),
                ],
              ],
            ),
          ),
          const SizedBox(width: 8),
          Column(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              Text(
                '${test.points}',
                style: TT.display.copyWith(fontSize: 22, height: 1.1),
              ),
              Text(
                tr('Eşleşme', 'Match'),
                style: TT.small.copyWith(fontSize: 11, color: TC.muted),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

/// Under a finished, saved range test: where this test stands among the
/// learner's own tests, its podium place and note records, and the way to
/// the full board. Hidden when nothing was saved.
class RangeLeaderboardCard extends StatelessWidget {
  const RangeLeaderboardCard({super.key, required this.savedThisRun});

  /// True when this run entered the device history (a progress-eligible
  /// microphone result); only then is the newest test "this test".
  final bool savedThisRun;

  @override
  Widget build(BuildContext context) {
    final store = TrainerScope.of(context).store;
    final tests = store.rangeTests;
    if (tests.isEmpty || !savedThisRun) return const SizedBox.shrink();
    final board = deviceRangeBoard(tests);
    final me = tests.length - 1;
    final mine = board.rowOf(me)!;
    final shown = [
      for (final r in board.rows.take(3)) r,
      if (mine.rank > 3 && !board.rows.take(3).contains(mine)) mine,
    ];
    final myMedals = board.medalsOf(me);
    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: AppCard(
        key: const Key('range_leaderboard_card'),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Row(
              children: [
                Icon(Ic.trophy, size: 18, color: TC.primary),
                const SizedBox(width: 6),
                Expanded(
                  child: Text(
                    tr(
                      'LİDERLİK · KENDİ TESTLERİN',
                      'LEADERBOARD · YOUR TESTS',
                    ),
                    style: TT.caps,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 6),
            Text(
              _headline(mine, myMedals, tests.length),
              key: const Key('range_leader_headline'),
              style: TT.body.copyWith(fontWeight: FontWeight.w700),
            ),
            const SizedBox(height: 10),
            for (final r in shown)
              _TestRow(
                row: r,
                test: tests[r.entry.id],
                medals: board.medalsOf(r.entry.id),
                notation: store.notation,
                current: r.entry.id == me,
                currentLabel: tr('Bu test', 'This test'),
              ),
            const SizedBox(height: 4),
            SoftButton(
              key: const Key('range_leaderboard_open'),
              label: tr('Liderlik tablosunu aç', 'Open the leaderboard'),
              onPressed: () => Navigator.of(context).push(
                MaterialPageRoute<void>(
                  builder: (_) => const RangeLeaderboardScreen(),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  static String _headline(
    RangeLeaderRow<int> mine,
    List<RangeMedal> medals,
    int count,
  ) {
    if (count < rangeMedalMinimum) {
      return tr(
        'İlk testin kaydedildi. Bir sonraki testte rekorların ve derecelerin burada görünür.',
        'Your first test is saved. From the next test your records and places show here.',
      );
    }
    final parts = <String>[
      if (mine.place case final p?)
        tr(
          'Kendi testlerin arasında ${rangePlaceName(p)}',
          '${rangePlaceName(p)} among your own tests',
        )
      else
        tr(
          '$count testin arasında ${mine.rank}. sırada',
          'Place ${mine.rank} of your $count tests',
        ),
      if (medals.contains(RangeMedal.highestNote))
        tr('en tiz rekorun', 'your highest-note record'),
      if (medals.contains(RangeMedal.lowestNote))
        tr('en pes rekorun', 'your lowest-note record'),
    ];
    return parts.join(' · ');
  }
}

/// The full board: every saved test on this device with its place and
/// records, and the choir boards this learner shared a result with.
class RangeLeaderboardScreen extends StatelessWidget {
  const RangeLeaderboardScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final store = TrainerScope.of(context).store;
    final tests = store.rangeTests;
    final board = deviceRangeBoard(tests);
    final latest = tests.length - 1;
    String name(int m) => PitchClass.midiName(m, store.notation);
    final choir = ChoirScope.maybeOf(context)?.store;
    final shared = [
      if (choir != null)
        for (final c in choir.rangeChoirs())
          if (choir.myRange(c.id) != null) c,
    ];
    return Scaffold(
      appBar: AppBar(title: Text(tr('Liderlik tablosu', 'Leaderboard'))),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(18, 8, 18, 32),
        children: [
          Text(
            tr(
              'Sıra eşleşme puanına göre: ulaştığın notaları ne kadar temiz tuttun. Aralık genişliği sırayı değiştirmez; en tiz ve en pes ses ayrı madalya alır. Yalnız aynı oktavda tutturulan notalar sayılır. Taslak ölçüm; ses tipi ya da yetenek belgesi değildir.',
              'Ranked by match score: how cleanly you held the notes you reached. Range width does not change the order; the highest and lowest notes earn their own medals. Only notes matched in the same octave count. Draft measurement; not a voice type or a skill grade.',
            ),
            style: TT.small,
          ),
          const SizedBox(height: 14),
          // The podium: real names from a shared choir board, else three
          // labelled samples that never rank the learner.
          ...() {
            for (final c in shared) {
              final slots = choirPodiumSlots(choir!, c.id);
              if (slots.isNotEmpty) {
                return [
                  Text(
                    tr('PODYUM · ${c.name}', 'PODIUM · ${c.name}'),
                    style: TT.caps,
                  ),
                  const SizedBox(height: 8),
                  RangePodium(
                    slots: slots,
                    banner: choirPodiumBanner(choir, c.id),
                  ),
                ];
              }
            }
            return [
              Text(tr('PODYUM', 'PODIUM'), style: TT.caps),
              const SizedBox(height: 8),
              const RangePodium(slots: rangePodiumSamples, sample: true),
              const SizedBox(height: 6),
              Text(
                tr(
                  'Bu isimler örnektir. Sonucunu koronla paylaşınca ilk 3 gerçek isimlerle burada görünür.',
                  'These names are samples. Share your result with your choir to see its real top 3 here.',
                ),
                key: const Key('range_podium_sample_note'),
                style: TT.small,
              ),
            ];
          }(),
          const SizedBox(height: 18),
          if (shared.isNotEmpty) ...[
            Text(tr('KORO TABLOLARI', 'CHOIR BOARDS'), style: TT.caps),
            const SizedBox(height: 6),
            for (final c in shared)
              Padding(
                padding: const EdgeInsets.only(bottom: 6),
                child: AppCard(
                  key: Key('range_leader_choir_${c.id}'),
                  padding: const EdgeInsets.fromLTRB(14, 12, 14, 12),
                  onTap: () => Navigator.of(context).push(
                    MaterialPageRoute<void>(
                      builder: (_) => RangeBoardScreen(choirId: c.id),
                    ),
                  ),
                  child: Row(
                    children: [
                      Icon(Ic.users, size: 18, color: TC.primary),
                      const SizedBox(width: 8),
                      Expanded(child: Text(c.name, style: TT.title)),
                      Icon(Ic.chevronRight, size: 18, color: TC.muted),
                    ],
                  ),
                ),
              ),
            const SizedBox(height: 10),
          ],
          Text(tr('KENDİ TESTLERİN', 'YOUR TESTS'), style: TT.caps),
          const SizedBox(height: 6),
          if (tests.isEmpty)
            Text(
              tr(
                'Henüz kayıtlı test yok. Mikrofonla bir aralık testi bitirince burada sıralanır.',
                'No saved test yet. Finish a microphone range test to see it ranked here.',
              ),
              key: const Key('range_leader_empty'),
              style: TT.small,
            )
          else ...[
            if (board.medals.isNotEmpty)
              Padding(
                padding: const EdgeInsets.only(bottom: 10),
                child: Wrap(
                  spacing: 6,
                  runSpacing: 6,
                  children: [
                    for (final m in RangeMedal.values)
                      if (board.medals[m] case final holders?)
                        RangeMedalChip(
                          m,
                          key: Key('range_leader_medal_${m.name}'),
                          detail: name(
                            m == RangeMedal.highestNote
                                ? tests[holders.first].highMidi
                                : tests[holders.first].lowMidi,
                          ),
                        ),
                  ],
                ),
              ),
            for (final r in board.rows)
              _TestRow(
                row: r,
                test: tests[r.entry.id],
                medals: board.medalsOf(r.entry.id),
                notation: store.notation,
                current: r.entry.id == latest,
                currentLabel: tr('Son test', 'Latest test'),
              ),
            if (tests.length < rangePodiumMinimum)
              Padding(
                padding: const EdgeInsets.only(top: 6),
                child: Text(
                  tr(
                    'Altın, gümüş ve bronz dereceler $rangePodiumMinimum test olunca verilir.',
                    'Gold, silver and bronze places start at $rangePodiumMinimum tests.',
                  ),
                  style: TT.small,
                ),
              ),
          ],
        ],
      ),
    );
  }
}
