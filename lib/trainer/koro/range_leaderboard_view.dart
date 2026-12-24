import 'package:flutter/material.dart';

import '../../app/theme/resonia_theme.dart';
import '../../choir/app/choir_scope.dart';
import '../../choir/app/range_board_screen.dart';
import '../../domain/lang.dart';
import '../app/scope.dart';
import '../domain/music.dart';
import '../domain/range_leaderboard.dart';
import '../state/trainer_store.dart';
import '../ui/kit.dart';
import 'range_podium.dart';
import 'range_score.dart';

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
      color: TC.card,
      borderRadius: BorderRadius.circular(20),
      border: Border.all(color: TC.pillLine),
    ),
    child: Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Icon(rangeMedalIcon(medal), size: 14, color: TC.primary),
        const SizedBox(width: 4),
        Text(
          detail == null
              ? rangeMedalName(medal)
              : '${rangeMedalName(medal)} · $detail',
          style: TextStyle(
            color: TC.ink,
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
          matchScore: rangePoints(
            semitones: tests[i].highMidi - tests[i].lowMidi,
            matchScore: tests[i].points,
          ),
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
    required this.axis,
    this.currentLabel,
  });
  final RangeLeaderRow<int> row;

  /// Lowest and highest MIDI note across the shown tests, so every bar sits
  /// on the same pitch line and ranges compare at a glance.
  final (int, int) axis;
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
      padding: const EdgeInsets.fromLTRB(10, 10, 14, 10),
      decoration: BoxDecoration(
        color: current ? TC.primarySoft : TC.card,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: current ? TC.primary : TC.line),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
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
                const SizedBox(height: 6),
                _RangeBar(
                  low: test.lowMidi,
                  high: test.highMidi,
                  axis: axis,
                  lowRecord: medals.contains(RangeMedal.lowestNote),
                  highRecord: medals.contains(RangeMedal.highestNote),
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
                '${row.entry.matchScore}',
                style: TT.display.copyWith(fontSize: 24, height: 1.1),
              ),
              Text(
                tr('Puan', 'Points'),
                style: TT.small.copyWith(fontSize: 11, color: TC.muted),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

(int, int) _axisOf(Iterable<RangeTestRecord> tests) {
  var lo = 127, hi = 0;
  for (final t in tests) {
    if (t.lowMidi < lo) lo = t.lowMidi;
    if (t.highMidi > hi) hi = t.highMidi;
  }
  // A little air at both ends so the record dots never touch the edge.
  return (lo - 1, hi + 1);
}

/// One test's range on the shared pitch line: low note left, high right.
/// A record end gets a gold dot.
class _RangeBar extends StatelessWidget {
  const _RangeBar({
    required this.low,
    required this.high,
    required this.axis,
    required this.lowRecord,
    required this.highRecord,
  });
  final int low, high;
  final (int, int) axis;
  final bool lowRecord, highRecord;

  @override
  Widget build(BuildContext context) => ExcludeSemantics(
    child: SizedBox(
      height: 10,
      child: LayoutBuilder(
        builder: (context, c) {
          final (lo, hi) = axis;
          final span = (hi - lo).clamp(1, 127);
          double x(int m) => (m - lo) / span * c.maxWidth;
          final gold = rangePlaceColor(RangePlace.gold);
          Widget dot(double left, bool record) => Positioned(
            left: left - 5,
            top: 0,
            child: Container(
              width: 10,
              height: 10,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: record ? gold : TC.primary,
                border: Border.all(color: TC.card, width: 2),
              ),
            ),
          );
          return Stack(
            clipBehavior: Clip.none,
            children: [
              Positioned(
                left: 0,
                right: 0,
                top: 4,
                child: Container(height: 2, color: TC.line),
              ),
              Positioned(
                left: x(low),
                width: x(high) - x(low),
                top: 3,
                child: Container(
                  height: 4,
                  decoration: BoxDecoration(
                    color: TC.primary,
                    borderRadius: BorderRadius.circular(2),
                  ),
                ),
              ),
              dot(x(low), lowRecord),
              dot(x(high), highRecord),
            ],
          );
        },
      ),
    ),
  );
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
                axis: _axisOf([for (final r in shown) tests[r.entry.id]]),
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

/// The ranking as a story page under a finished test (light text on the
/// primary card): this test's place among the learner's own saved tests by
/// range points, its note records, and the way to the full board.
class RangeRankStory extends StatelessWidget {
  const RangeRankStory({super.key});

  @override
  Widget build(BuildContext context) {
    final store = TrainerScope.of(context).store;
    final tests = store.rangeTests;
    const on = Colors.white; // The story card is the stage's dark plum.
    if (tests.isEmpty) return const SizedBox.shrink();
    final board = deviceRangeBoard(tests);
    final me = tests.length - 1;
    final mine = board.rowOf(me)!;
    final medals = board.medalsOf(me);
    return Column(
      key: const Key('range_leaderboard_card'),
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          tr('Sıralama · kendi testlerin', 'Ranking · your tests'),
          style: TT.small.copyWith(
            color: on.withValues(alpha: .8),
            fontWeight: FontWeight.w700,
          ),
        ),
        const SizedBox(height: 8),
        Row(
          children: [
            RangeRankMedal(rank: mine.rank, place: mine.place, size: 44),
            const SizedBox(width: 12),
            Expanded(
              child: Text(
                RangeLeaderboardCard._headline(mine, medals, tests.length),
                key: const Key('range_leader_headline'),
                style: TT.body.copyWith(
                  color: on,
                  fontWeight: FontWeight.w700,
                  height: 1.3,
                ),
                maxLines: 3,
                overflow: TextOverflow.ellipsis,
              ),
            ),
          ],
        ),
        const Spacer(),
        Align(
          alignment: Alignment.centerLeft,
          child: TextButton(
            key: const Key('range_leaderboard_open'),
            style: TextButton.styleFrom(
              foregroundColor: on,
              padding: EdgeInsets.zero,
              minimumSize: const Size(48, 40),
            ),
            onPressed: () => Navigator.of(context).push(
              MaterialPageRoute<void>(
                builder: (_) => const RangeLeaderboardScreen(),
              ),
            ),
            child: Text(
              tr('Tabloyu aç', 'Open the board'),
              style: const TextStyle(
                fontWeight: FontWeight.w800,
                decoration: TextDecoration.underline,
              ),
            ),
          ),
        ),
      ],
    );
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
    final axis = _axisOf(tests);
    String name(int m) => PitchClass.midiName(m, store.notation);
    final choir = ChoirScope.maybeOf(context)?.store;
    final shared = [
      if (choir != null)
        for (final c in choir.rangeChoirs())
          if (choir.myRange(c.id) != null) c,
    ];
    Widget heading(String text, {Widget? trailing}) => Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: Row(
        children: [
          Expanded(child: Text(text, style: TT.section)),
          ?trailing,
        ],
      ),
    );
    return Scaffold(
      appBar: AppBar(title: Text(tr('Liderlik tablosu', 'Leaderboard'))),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(18, 4, 18, 32),
        children: [
          // The podium: real names from a shared choir board, else three
          // labelled samples that never rank the learner.
          ...() {
            for (final c in shared) {
              final slots = choirPodiumSlots(choir!, c.id);
              if (slots.isNotEmpty) {
                return [
                  heading(tr('${c.name} podyumu', '${c.name} podium')),
                  RangePodium(
                    slots: slots,
                    banner: choirPodiumBanner(choir, c.id),
                  ),
                ];
              }
            }
            return [
              heading(tr('Koro podyumu', 'Choir podium')),
              const RangePodium(slots: rangePodiumSamples, sample: true),
              const SizedBox(height: 8),
              Text(
                tr(
                  'Sonucunu koronla paylaşınca ilk 3 gerçek isimlerle burada görünür.',
                  'Share your result with your choir to see its real top 3 here.',
                ),
                key: const Key('range_podium_sample_note'),
                style: TT.small,
              ),
            ];
          }(),
          const SizedBox(height: 26),
          if (shared.isNotEmpty) ...[
            heading(
              shared.length == 1
                  ? tr('Koro tablon', 'Your choir board')
                  : tr('Koro tabloların', 'Your choir boards'),
            ),
            for (final c in shared)
              Padding(
                padding: const EdgeInsets.only(bottom: 8),
                child: AppCard(
                  key: Key('range_leader_choir_${c.id}'),
                  padding: const EdgeInsets.fromLTRB(14, 12, 12, 12),
                  onTap: () => Navigator.of(context).push(
                    MaterialPageRoute<void>(
                      builder: (_) => RangeBoardScreen(choirId: c.id),
                    ),
                  ),
                  child: Row(
                    children: [
                      Container(
                        width: 34,
                        height: 34,
                        decoration: BoxDecoration(
                          color: TC.primarySoft,
                          borderRadius: BorderRadius.circular(10),
                        ),
                        child: Icon(Ic.users, size: 18, color: TC.primary),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(c.name, style: TT.title),
                            Text(
                              tr(
                                'Tüm koronun sıralaması',
                                'The whole choir, ranked',
                              ),
                              style: TT.small,
                            ),
                          ],
                        ),
                      ),
                      Icon(Ic.chevronRight, size: 18, color: TC.muted),
                    ],
                  ),
                ),
              ),
            const SizedBox(height: 18),
          ],
          heading(
            tr('Kendi testlerin', 'Your tests'),
            trailing: tests.isEmpty
                ? null
                : Text(
                    tr('${tests.length} test', '${tests.length} tests'),
                    style: TT.small,
                  ),
          ),
          if (tests.isEmpty)
            Text(
              tr(
                'Henüz kayıtlı test yok. Mikrofonla bir aralık testi bitirince burada sıralanır.',
                'No saved test yet. Finish a microphone range test to see it ranked here.',
              ),
              key: const Key('range_leader_empty'),
              style: TT.body,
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
                axis: axis,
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
          const SizedBox(height: 18),
          const _HowRanked(),
        ],
      ),
    );
  }
}

/// How the order is made, folded away: the board leads, the rules wait.
class _HowRanked extends StatefulWidget {
  const _HowRanked();

  @override
  State<_HowRanked> createState() => _HowRankedState();
}

class _HowRankedState extends State<_HowRanked> {
  var _open = false;

  @override
  Widget build(BuildContext context) {
    final reduce = ResoniaMotion.reduced(context);
    return Container(
      key: const Key('range_leader_how'),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: TC.line),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Semantics(
            button: true,
            expanded: _open,
            child: InkWell(
              borderRadius: BorderRadius.circular(14),
              onTap: () => setState(() => _open = !_open),
              child: Padding(
                padding: const EdgeInsets.fromLTRB(14, 12, 12, 12),
                child: Row(
                  children: [
                    Icon(Ic.info, size: 18, color: TC.primary),
                    const SizedBox(width: 10),
                    Expanded(
                      child: Text(
                        tr('Sıralama nasıl belirlenir?', 'How is it ranked?'),
                        style: TT.title,
                      ),
                    ),
                    AnimatedRotation(
                      turns: _open ? .5 : 0,
                      duration: reduce ? Duration.zero : ResoniaMotion.quick,
                      child: Icon(Ic.chevronDown, size: 18, color: TC.muted),
                    ),
                  ],
                ),
              ),
            ),
          ),
          AnimatedSize(
            duration: reduce ? Duration.zero : ResoniaMotion.medium,
            curve: Curves.easeOutCubic,
            alignment: Alignment.topCenter,
            child: !_open
                ? const SizedBox(width: double.infinity)
                : Padding(
                    padding: const EdgeInsets.fromLTRB(42, 0, 14, 14),
                    child: Text(
                      tr(
                        'Kendi testlerin aralık puanına göre sıralanır: yarısı genişlik (3 oktav tam puan), yarısı notaları ne kadar temiz tuttuğun. Koro tablosu yalnız eşleşme puanına göre. En tiz ve en pes ses ayrı madalya alır. Yalnız aynı oktavda tutturulan notalar sayılır. Taslak ölçüm; ses tipi ya da yetenek belgesi değildir.',
                        'Your tests are ranked by range points: half width (three octaves is full), half how cleanly you held the notes. The choir board uses the match score only. The highest and lowest notes earn their own medals. Only notes matched in the same octave count. Draft measurement; not a voice type or a skill grade.',
                      ),
                      style: TT.small.copyWith(color: TC.body, fontSize: 13),
                    ),
                  ),
          ),
        ],
      ),
    );
  }
}
