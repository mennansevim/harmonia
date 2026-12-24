import '../../application/coach_service.dart';
import '../domain/pro_plan.dart';
import '../domain/skill_axes.dart';
import '../domain/skill_level.dart';
import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../app/scope.dart';
import '../domain/music.dart';
import '../domain/trainers.dart';
import '../koro/range_test.dart';
import '../learn/skill_screen.dart';
import '../state/trainer_store.dart';
import '../settings/premium_sheet.dart';
import '../settings/settings_tab.dart';
import '../ui/glass.dart';
import '../ranking/ranking_screen.dart';
import '../koro/kept_takes_view.dart';
import '../ui/kit.dart';
import 'badge_shelf.dart';
import 'skill_radar.dart';
import '../ui/range_dial.dart';
import '../../domain/lang.dart';
import '../ui/mascot_catalog.dart';

/// Progress tab: a choir-themed level from local XP, then the learner's own
/// evidence (no unlock gate, no leaderboard: there is no account server).
class StatsTab extends StatelessWidget {
  const StatsTab({super.key, this.onStart});

  /// Empty state button: sends the learner to the Exercises tab.
  final VoidCallback? onStart;

  /// Nothing practised or measured yet: one invitation instead of a screen
  /// of grey "not measured" rows.
  static bool _isEmpty(TrainerStore store) =>
      store.totalQuestions == 0 &&
      store.activeDayCount == 0 &&
      store.koroRange == null &&
      TrainerKind.values.every((k) => store.completedCount(k) == 0);

  @override
  Widget build(BuildContext context) {
    final store = TrainerScope.of(context).store;
    final empty = _isEmpty(store);
    // DESIGN-47: the soft corner light of the Today page.
    return SoftHaze(
      child: SafeArea(
        bottom: false,
        child: ListView(
          padding: EdgeInsets.zero,
          children: [
            _Header(
              tr('Çalışmaların', 'Your practice'),
              tr('Gelişim', 'Progress'),
              '',
              const ProfileButton(),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 14, 20, 24),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  if (empty) ...[
                    _EmptyProgress(onStart: onStart),
                    const SizedBox(height: 24),
                  ] else ...[
                    // 0. PROGRESS-RADAR: the vocal muscles, weakest named.
                    SkillRadarCard(
                      axes: store.skillAxisSummary,
                      onAxisTap: (axis) => switch (axis) {
                        SkillAxis.ear => () => Navigator.of(context).push(
                          MaterialPageRoute<void>(
                            builder: (_) => const EarTrendScreen(),
                          ),
                        ),
                        SkillAxis.voice => () => Navigator.of(context).push(
                          MaterialPageRoute<void>(
                            builder: (_) => const RangeTestScreen(),
                          ),
                        ),
                        _ => null,
                      },
                    ),
                    const SizedBox(height: 18),
                    // 1. What to do next.
                    if (_suggestion(store) case final k?) ...[
                      Text(
                        tr('Sana önerilen', 'Suggested for you'),
                        style: TT.section,
                      ),
                      const SizedBox(height: 8),
                      _SuggestionCard(store: store, kind: k),
                      const SizedBox(height: 24),
                    ],
                    // 2. This week.
                    SectionHead(
                      eyebrow: tr('Alışkanlık', 'Routine'),
                      title: tr('Bu hafta', 'This week'),
                    ),
                    Row(
                      children: [
                        Expanded(
                          child: StatTile(
                            // The last seven days, like the chart below;
                            // was the all-time count under "Bu hafta".
                            value: '${store.questionsInLastDays(7)}',
                            label: tr('soru', 'questions'),
                            icon: Ic.circleCheck,
                            tint: 1,
                          ),
                        ),
                        const SizedBox(width: 8),
                        Expanded(
                          child: StatTile(
                            value: '${store.streak}',
                            label: tr('gün seri', 'day streak'),
                            icon: Ic.flame,
                            tint: 3,
                          ),
                        ),
                        const SizedBox(width: 8),
                        Expanded(
                          child: StatTile(
                            value: '${store.activeDaysInLast(7)}',
                            label: tr('aktif gün', 'active days'),
                            icon: Ic.calendarDays,
                            tint: 0,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 16),
                    _WeekChart(store: store),
                    const SizedBox(height: 24),
                    // 3. Skills: the four axes and, under them, the lesson
                    // paths; one section instead of two separate lists.
                    _AxisSummary(store: store),
                    const SizedBox(height: 16),
                    _SkillMap(store: store),
                    const SizedBox(height: 16),
                    ProgressCoachCard(store: store),
                    const SizedBox(height: 24),
                  ],
                  // P3: two kept takes, by ear. Shown once a take is kept.
                  const TwoTakesCard(),
                  // 4. Effort: level and badges.
                  SectionHead(
                    eyebrow: tr('Emeklerin', 'Your effort'),
                    title: tr('Seviye ve rozetler', 'Level and badges'),
                  ),
                  _LevelCard(store: store),
                  const SizedBox(height: 16),
                  BadgeShelf(store: store),
                  const SizedBox(height: 16),
                  // 5. Others: rankings, the weekly league and friends.
                  AppCard(
                    key: const Key('stats_rankings'),
                    onTap: () => Navigator.of(context).push(
                      MaterialPageRoute<void>(
                        builder: (_) => const RankingScreen(),
                      ),
                    ),
                    child: Row(
                      children: [
                        Icon(Ic.trophy, color: TC.primary, size: 26),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                tr(
                                  'Sıralama ve arkadaşlar',
                                  'Rankings and friends',
                                ),
                                style: TT.title,
                              ),
                              Text(
                                tr(
                                  'Haftalık lig, en iyi sonuçların, '
                                      'arkadaş kodu',
                                  'Weekly league, your bests, friend code',
                                ),
                                style: TT.small,
                              ),
                            ],
                          ),
                        ),
                        Icon(Ic.chevronRight, color: TC.muted),
                      ],
                    ),
                  ),
                  const SizedBox(height: 16),
                  Text(
                    tr(
                      'Çalışmaların bu cihazda saklanır.',
                      'Your practice is saved on this device.',
                    ),
                    style: TT.small,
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

/// A "how is this worked out?" line that opens its explanation on tap.
class _InfoNote extends StatefulWidget {
  const _InfoNote({
    required this.toggleKey,
    required this.noteKey,
    required this.label,
    required this.text,
  });
  final Key toggleKey;
  final Key noteKey;
  final String label;
  final String text;
  @override
  State<_InfoNote> createState() => _InfoNoteState();
}

class _InfoNoteState extends State<_InfoNote> {
  var _open = false;
  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      Semantics(
        button: true,
        expanded: _open,
        child: TextButton(
          key: widget.toggleKey,
          onPressed: () => setState(() => _open = !_open),
          style: TextButton.styleFrom(
            minimumSize: const Size(48, 48),
            padding: EdgeInsets.zero,
          ),
          child: Text(widget.label),
        ),
      ),
      if (_open) Text(widget.text, key: widget.noteKey, style: TT.small),
    ],
  );
}

class _EmptyProgress extends StatelessWidget {
  const _EmptyProgress({this.onStart});
  final VoidCallback? onStart;
  @override
  Widget build(BuildContext context) => AppCard(
    key: const Key('stats_empty'),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Semantics(
          header: true,
          child: Text(
            tr(
              'İlk dersini bitir, profilin burada görünür',
              'Finish your first lesson and your profile appears here',
            ),
            style: TT.title,
          ),
        ),
        const SizedBox(height: 6),
        Text(
          tr(
            'Dinleme, ritim ve ses becerilerin ayrı ayrı burada izlenir. '
                'Ölçülmeyen bir şey puan gibi gösterilmez.',
            'Your listening, rhythm and voice skills are tracked here '
                'separately. Anything not measured is never shown as a score.',
          ),
          style: TT.small,
        ),
        if (onStart != null) ...[
          const SizedBox(height: 12),
          FilledButton(
            key: const Key('stats_empty_start'),
            onPressed: onStart,
            style: FilledButton.styleFrom(minimumSize: const Size(48, 48)),
            child: Text(tr('Egzersizlere git', 'Go to exercises')),
          ),
        ],
      ],
    ),
  );
}

/// Practice ladder derived from total XP (10 per correct answer, 2 per
/// try). Role-neutral apprentice → master names: Personal is for everyone
/// (ADR-035), not only choir singers.
List<(int, String, IconData)> get practiceLevels => [
  (0, tr('Dinleyici', 'Listener'), Ic.ear),
  (500, tr('Çırak', 'Apprentice'), Ic.mic),
  (1500, tr('Kalfa', 'Journeyman'), Ic.speech),
  (4000, tr('Usta', 'Master'), Ic.star),
  (8000, tr('Üstat', 'Virtuoso'), Ic.fileMusic),
  (15000, 'Maestro', Ic.crown),
];

class _LevelCard extends StatelessWidget {
  const _LevelCard({required this.store});
  final TrainerStore store;
  @override
  Widget build(BuildContext context) {
    final xp = store.xp;
    var i = 0;
    while (i + 1 < practiceLevels.length && xp >= practiceLevels[i + 1].$1) {
      i++;
    }
    final level = practiceLevels[i];
    final next = i + 1 < practiceLevels.length ? practiceLevels[i + 1] : null;
    final progress = next == null
        ? 1.0
        : (xp - level.$1) / (next.$1 - level.$1);
    return HeroCard(
      key: const Key('level_card'),
      orbs: HeroOrbs.none,
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      tr(
                        'PRATİK SEVİYESİ ${i + 1} · $xp XP',
                        'PRACTICE LEVEL ${i + 1} · $xp XP',
                      ),
                      style: TT.heroCaps,
                    ),
                    const SizedBox(height: 8),
                    Row(
                      children: [
                        Icon(level.$3, color: TC.sunInk, size: 22),
                        const SizedBox(width: 8),
                        Flexible(
                          child: Text(
                            level.$2,
                            style: TT.display.copyWith(fontSize: 26),
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
              if (mascotEnabled(context)) ...[
                const SizedBox(width: 8),
                const MascotView(MascotState.progress, size: 84, badge: true),
              ],
            ],
          ),
          const SizedBox(height: 16),
          // The whole path with today's place on it (moved from Today,
          // 2026-12-22): the line below says the same in words.
          ExcludeSemantics(
            child: _LadderTrack(
              levels: practiceLevels,
              at: i,
              progress: progress.clamp(0.0, 1.0),
            ),
          ),
          const SizedBox(height: 12),
          Text(
            next == null
                ? tr(
                    'En üst seviyedesin · bu hafta ${store.weeklyXp()} XP',
                    'You are at the top level · ${store.weeklyXp()} XP this week',
                  )
                : tr(
                    '${next.$2} için ${next.$1 - xp} XP · bu hafta ${store.weeklyXp()} XP',
                    '${next.$1 - xp} XP to ${next.$2} · ${store.weeklyXp()} XP this week',
                  ),
            style: TextStyle(
              color: TC.ink,
              fontSize: 13,
              fontWeight: FontWeight.w600,
              height: 1.4,
            ),
          ),
          const SizedBox(height: 8),
          // WIDE-03: the ladder counts practice, not ability.
          Text(
            tr('XP çalıştığın kadar artar.', 'XP grows with your practice.'),
            key: const Key('level_scope'),
            style: TextStyle(color: TC.heroMuted, fontSize: 12, height: 1.4),
          ),
        ],
      ),
    );
  }
}

/// The ladder's nodes, the bars between them and the labels under the
/// current, the next and the last level.
class _LadderTrack extends StatelessWidget {
  const _LadderTrack({
    required this.levels,
    required this.at,
    required this.progress,
  });
  final List<(int, String, IconData)> levels;
  final int at;
  final double progress;

  @override
  Widget build(BuildContext context) {
    const node = 28.0;
    const labelWidth = 76.0;
    final n = levels.length;
    final gold = TC.amber;
    final labelStyle = TT.small.copyWith(fontSize: 12);
    final labelHeight = MediaQuery.textScalerOf(context).scale(12) * 1.4;
    return LayoutBuilder(
      builder: (context, box) {
        final w = box.maxWidth;
        final step = (w - node) / (n - 1);
        double center(int k) => node / 2 + k * step;
        Widget label(int k, String text) {
          final left = (center(k) - labelWidth / 2).clamp(0.0, w - labelWidth);
          final align = left <= 0
              ? TextAlign.left
              : left >= w - labelWidth
              ? TextAlign.right
              : TextAlign.center;
          return Positioned(
            left: left,
            top: node + 8,
            width: labelWidth,
            child: Text(
              text,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              textAlign: align,
              style: labelStyle,
            ),
          );
        }

        final labels = <int, String>{
          at: tr('Şimdi', 'Now'),
          if (at + 1 < n) at + 1: levels[at + 1].$2,
          if (at + 1 < n - 1) n - 1: levels[n - 1].$2,
        };
        return SizedBox(
          height: node + 8 + labelHeight,
          child: Stack(
            children: [
              for (var k = 0; k + 1 < n; k++)
                Positioned(
                  left: center(k) + node / 2 + 4,
                  width: step - node - 8,
                  top: node / 2 - 2,
                  height: 4,
                  child: ClipRRect(
                    borderRadius: BorderRadius.circular(2),
                    child: LinearProgressIndicator(
                      value: k < at ? 1 : (k == at ? progress : 0),
                      minHeight: 4,
                      color: gold,
                      backgroundColor: TC.heroTrack,
                    ),
                  ),
                ),
              for (var k = 0; k < n; k++)
                Positioned(
                  left: center(k) - node / 2,
                  top: 0,
                  width: node,
                  height: node,
                  child: _LadderNode(
                    number: k + 1,
                    last: k == n - 1,
                    reached: k < at,
                    current: k == at,
                    next: k == at + 1,
                  ),
                ),
              for (final e in labels.entries) label(e.key, e.value),
            ],
          ),
        );
      },
    );
  }
}

class _LadderNode extends StatelessWidget {
  const _LadderNode({
    required this.number,
    required this.last,
    required this.reached,
    required this.current,
    required this.next,
  });
  final int number;
  final bool last;
  final bool reached;
  final bool current;
  final bool next;

  @override
  Widget build(BuildContext context) {
    final gold = TC.amber;
    final onGold = TC.contrastOn(gold);
    final lit = reached || current;
    final fill = lit ? gold : (last ? TC.ink : (next ? TC.card : TC.heroTrack));
    final ink = lit
        ? onGold
        : last
        ? gold
        : next
        ? gold
        : TC.heroMuted;
    return Container(
      decoration: BoxDecoration(
        color: fill,
        shape: BoxShape.circle,
        border: next && !last ? Border.all(color: gold, width: 2) : null,
        boxShadow: current
            ? [BoxShadow(color: gold.withValues(alpha: 0.25), spreadRadius: 4)]
            : null,
      ),
      alignment: Alignment.center,
      child: last
          ? Icon(Ic.crown, size: 15, color: ink)
          : reached
          ? Icon(Ic.check, size: 15, color: ink)
          : Text(
              '$number',
              textScaler: TextScaler.noScaling,
              style: TextStyle(
                color: ink,
                fontSize: 12,
                fontWeight: FontWeight.w800,
              ),
            ),
    );
  }
}

/// The last range-test result on a C2–C6 strip, always marked as a draft;
/// an honest empty state when it was never measured.
class _RangeCard extends StatelessWidget {
  const _RangeCard({required this.store});
  final TrainerStore store;

  @override
  Widget build(BuildContext context) {
    final parts = store.koroRange?.split('-').map(int.tryParse).toList();
    final range =
        parts != null && parts.length == 2 && parts.every((m) => m != null)
        ? (parts[0]!, parts[1]!)
        : null;
    void open() => Navigator.of(
      context,
    ).push(MaterialPageRoute<void>(builder: (_) => const RangeTestScreen()));
    if (range == null) {
      return AppCard(
        key: const Key('stats_range'),
        onTap: open,
        child: Row(
          children: [
            Icon(Ic.audioLines, color: TC.muted),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(tr('Ölçülmedi', 'Not measured'), style: TT.title),
                  Text(
                    tr('Deneysel test', 'Experimental test'),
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
    final (lo, hi) = range;
    String name(int m) => PitchClass.midiName(m, store.notation);
    return AppCard(
      key: const Key('stats_range'),
      onTap: open,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(child: Text('${name(lo)} – ${name(hi)}', style: TT.h3)),
              Tag(tr('TASLAK ÖLÇÜM', 'DRAFT MEASUREMENT'), color: TC.koro),
            ],
          ),
          const SizedBox(height: 8),
          Center(
            child: RangeDial(
              low: lo,
              high: hi,
              notation: store.notation,
              size: 220,
              center: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    tr('${hi - lo} yarım ses', '${hi - lo} semitones'),
                    style: TT.title,
                  ),
                  if (store.part case final part?)
                    Text(part.title, style: TT.small),
                ],
              ),
            ),
          ),
          const SizedBox(height: 6),
          Text(
            tr(
              'Deneysel aralık testinin son sonucu; doğrulanmış ses aralığı değildir.',
              'Last result of the experimental range test; not a validated range.',
            ),
            style: TT.small,
          ),
        ],
      ),
    );
  }
}

/// Skill with the lowest first-try accuracy among those with at least
/// 10 answers; null until there is enough evidence.
TrainerKind? _suggestion(TrainerStore store) {
  TrainerKind? pick;
  double? low;
  for (final k in TrainerKind.values) {
    final n = store.itemStats(k).values.fold(0, (s, i) => s + i.attempts);
    final a = _accuracy(store, k);
    if (n < 10 || a == null) continue;
    if (low == null || a < low) {
      low = a;
      pick = k;
    }
  }
  return pick;
}

class _SuggestionCard extends StatelessWidget {
  const _SuggestionCard({required this.store, required this.kind});
  final TrainerStore store;
  final TrainerKind kind;
  @override
  Widget build(BuildContext context) => AppCard(
    key: const Key('stats_suggest'),
    color: TC.primarySoft,
    onTap: () => openSkill(context, kind),
    child: Row(
      children: [
        Container(
          width: 40,
          height: 40,
          decoration: BoxDecoration(
            color: TC.primary,
            borderRadius: BorderRadius.circular(12),
          ),
          child: Icon(trainerIcon(kind), color: Colors.white, size: 20),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                tr('${kind.shortTitle} çalış', 'Practise ${kind.shortTitle}'),
                style: TT.title,
              ),
              Text(
                tr(
                  'İlk deneme doğruluğun en düşük burada · '
                      '${percent(_accuracy(store, kind)!)}',
                  'Your lowest first-try accuracy · '
                      '${percent(_accuracy(store, kind)!)}',
                ),
                style: TT.small.copyWith(color: TC.body),
              ),
            ],
          ),
        ),
        Icon(Ic.chevronRight, color: TC.primary),
      ],
    ),
  );
}

class _Header extends StatelessWidget {
  const _Header(this.eyebrow, this.title, this.subtitle, this.trailing);
  final String eyebrow;
  final String title;
  final String subtitle;
  final Widget? trailing;
  @override
  Widget build(BuildContext context) => Container(
    width: double.infinity,
    padding: const EdgeInsets.fromLTRB(20, 20, 20, 10),
    child: Row(
      crossAxisAlignment: CrossAxisAlignment.center,
      children: [
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(trCaps(eyebrow), style: TT.crumb),
              const SizedBox(height: 6),
              // One line, shrunk to fit: at large text sizes a long title
              // ("Egzersizler") must not break inside the word.
              Semantics(
                header: true,
                child: FittedBox(
                  fit: BoxFit.scaleDown,
                  alignment: Alignment.centerLeft,
                  child: Text(title, maxLines: 1, style: TT.h1),
                ),
              ),
              if (subtitle.isNotEmpty) ...[
                const SizedBox(height: 4),
                Text(subtitle, style: TT.small),
              ],
            ],
          ),
        ),
        if (trailing != null) ...[const SizedBox(width: 12), trailing!],
      ],
    ),
  );
}

/// Shared tab header: a violet eyebrow, the tab's title, one muted line and
/// an optional widget top right (the profile button on tabs).
Widget tabHeader(
  String eyebrow,
  String title,
  String subtitle, {
  Widget? trailing,
}) => _Header(eyebrow, title, subtitle, trailing);

/// DESIGN-19 week card: questions answered on each of the last seven
/// days, today in blue. Questions, not minutes: practice time is not
/// measured.
class _WeekChart extends StatelessWidget {
  const _WeekChart({required this.store});
  final TrainerStore store;
  @override
  Widget build(BuildContext context) {
    final now = store.now;
    final today = DateTime(now.year, now.month, now.day);
    final week = [
      for (var i = 6; i >= 0; i--) today.subtract(Duration(days: i)),
    ];
    final counts = [
      for (final d in week) store.days[dayKey(d)]?.questions ?? 0,
    ];
    final total = counts.fold(0, (a, b) => a + b);
    final peak = counts.fold(1, math.max);
    final labels = Lang.en
        ? const ['Mo', 'Tu', 'We', 'Th', 'Fr', 'Sa', 'Su']
        : const ['Pt', 'Sa', 'Ça', 'Pe', 'Cu', 'Ct', 'Pz'];
    return Container(
      key: const Key('week_chart'),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: TC.card,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: TC.line),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(tr('Son 7 gün', 'Last 7 days'), style: TT.section),
              ),
              Text(
                tr(
                  '$total soru',
                  total == 1 ? '1 question' : '$total questions',
                ),
                style: TT.small.copyWith(fontWeight: FontWeight.w700),
              ),
            ],
          ),
          const SizedBox(height: 16),
          Semantics(
            label: [
              for (var i = 0; i < 7; i++)
                '${labels[week[i].weekday - 1]} ${counts[i]}',
            ].join(', '),
            excludeSemantics: true,
            child: SizedBox(
              // 112 at normal text; the two caption lines grow with the
              // system text size, the 60-unit bar area does not.
              height: 76 + 36 * MediaQuery.textScalerOf(context).scale(11) / 11,
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  for (var i = 0; i < 7; i++)
                    Expanded(
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.end,
                        children: [
                          // The count only over a day with answers; today's
                          // sits in an ink pill (DESIGN-41).
                          if (i == 6 && counts[i] > 0)
                            // One line at any text size: two digits would wrap.
                            FittedBox(
                              fit: BoxFit.scaleDown,
                              child: Container(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 6,
                                  vertical: 1,
                                ),
                                decoration: BoxDecoration(
                                  color: TC.ink,
                                  borderRadius: BorderRadius.circular(99),
                                ),
                                child: Text(
                                  '${counts[i]}',
                                  style: TT.small.copyWith(
                                    fontSize: 11,
                                    color: TC.canvas,
                                    fontWeight: FontWeight.w700,
                                  ),
                                ),
                              ),
                            )
                          else
                            FittedBox(
                              fit: BoxFit.scaleDown,
                              child: Text(
                                counts[i] > 0 ? '${counts[i]}' : '',
                                style: TT.small.copyWith(
                                  fontSize: 11,
                                  color: TC.muted,
                                  fontWeight: FontWeight.w700,
                                ),
                              ),
                            ),
                          const SizedBox(height: 4),
                          // A pale full-height rail with the day's bar on it.
                          Container(
                            margin: const EdgeInsets.symmetric(horizontal: 4),
                            height: 60,
                            alignment: Alignment.bottomCenter,
                            decoration: BoxDecoration(
                              color: TC.canvas,
                              borderRadius: BorderRadius.circular(10),
                            ),
                            child: Container(
                              height: math.max(8, 60 * counts[i] / peak),
                              decoration: BoxDecoration(
                                color: i == 6 ? TC.sky : TC.bar,
                                borderRadius: BorderRadius.circular(10),
                              ),
                            ),
                          ),
                          const SizedBox(height: 8),
                          FittedBox(
                            fit: BoxFit.scaleDown,
                            child: Text(
                              labels[week[i].weekday - 1],
                              style: TT.small.copyWith(
                                fontSize: 11,
                                color: i == 6 ? TC.ink : TC.muted,
                              ),
                            ),
                          ),
                        ],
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

/// Fewest answers before a skill shows a first-try figure; the same floor
/// as the suggestion below.
const _skillFloor = 10;

/// Musical skill map: first-try accuracy per listening skill, apart from
/// how much was practised, and the draft range. A skill with too few
/// answers stays unmeasured; nothing here is a voice or talent score.
/// ADR-047 four-axis summary. Every axis says where its value comes from;
/// nothing is averaged across sources and unmeasured axes stay unmeasured.
class _AxisSummary extends StatelessWidget {
  const _AxisSummary({required this.store});
  final TrainerStore store;

  @override
  Widget build(BuildContext context) => Column(
    key: const Key('axis_summary'),
    crossAxisAlignment: CrossAxisAlignment.stretch,
    children: [
      SectionHead(
        eyebrow: tr('Beceriler', 'Skills'),
        title: tr('Müzikal profil', 'Musical profile'),
      ),
      const SizedBox(height: 4),
      RowGroup(
        children: [
          for (final a in store.skillAxisSummary)
            KeyedSubtree(
              key: Key('axis_${a.axis.name}'),
              child: GroupRow(
                title: a.axis.title,
                leading: TintIcon(_axisIcon(a.axis), tone: axisTone(a.axis)),
                subtitle: axisLine(a, lessonAnswers: store.totalQuestions > 0),
                subtitleMaxLines: null,
                onTap: switch (a.axis) {
                  SkillAxis.ear => () => Navigator.of(context).push(
                    MaterialPageRoute<void>(
                      builder: (_) => const EarTrendScreen(),
                    ),
                  ),
                  // No range yet: the row opens the test itself.
                  SkillAxis.voice => () => Navigator.of(context).push(
                    MaterialPageRoute<void>(
                      builder: (_) => const RangeTestScreen(),
                    ),
                  ),
                  _ => null,
                },
                trailing: Tag(
                  axisStatusLabel(a, lessonAnswers: store.totalQuestions > 0),
                  color: switch (a.status) {
                    AxisStatus.measured => TC.primary,
                    AxisStatus.indicator => TC.warn,
                    _ => TC.body,
                  },
                ),
              ),
            ),
        ],
      ),
      if (weeklyReport(store.skillAxisSummary) case final lines
          when lines.isNotEmpty) ...[
        const SizedBox(height: 12),
        AppCard(
          key: const Key('weekly_report'),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(tr('BU HAFTA', 'THIS WEEK'), style: TT.caps),
              const SizedBox(height: 6),
              for (final l in lines)
                Padding(
                  padding: const EdgeInsets.only(bottom: 4),
                  child: Text(l, style: TT.body),
                ),
            ],
          ),
        ),
      ],
    ],
  );
}

/// F4 coach card: the app's own strengths/weaknesses text first; with a
/// server, consent and (once the gate opens) Premium, an AI explanation of
/// the same evidence replaces it. The AI never sees audio or identity and
/// never sets a value; its text is labelled as such.
class ProgressCoachCard extends StatefulWidget {
  const ProgressCoachCard({super.key, required this.store});
  final TrainerStore store;

  @override
  State<ProgressCoachCard> createState() => _ProgressCoachCardState();
}

class _ProgressCoachCardState extends State<ProgressCoachCard> {
  CoachMessage? _message;
  String? _asked;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _ask();
  }

  @override
  void didUpdateWidget(ProgressCoachCard old) {
    super.didUpdateWidget(old);
    _ask();
  }

  void _ask() {
    final insight = widget.store.progressInsight;
    final input = insight.coachInput();
    final coach = TrainerScope.of(context).coach;
    final locked = widget.store.isFeatureLocked(ProFeature.coach);
    if (input == null || coach == null || locked) return;
    // One question per day and evidence: the card rebuilds on every store
    // change, and the server allows only a few calls a day.
    final key = '${dayKey(widget.store.now)}|${input.payload}';
    if (key == _asked) return;
    _asked = key;
    coach
        .explain(
          input,
          fallback: insight.fallbackText,
          locale: Lang.code,
          cacheKey: key,
        )
        .then((m) {
          if (mounted && _asked == key) setState(() => _message = m);
        });
  }

  @override
  Widget build(BuildContext context) {
    final insight = widget.store.progressInsight;
    final ai = _message?.source == CoachSource.ai ? _message : null;
    return AppCard(
      key: const Key('progress_coach'),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(Ic.sparkles, size: 18, color: TC.primary),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  tr('Güçlü ve zayıf yönler', 'Strengths and weaknesses'),
                  style: TT.title,
                ),
              ),
              if (ai != null)
                Tag(tr('AI AÇIKLAMASI', 'AI EXPLANATION'), color: TC.primary),
            ],
          ),
          const SizedBox(height: 8),
          Text(
            ai?.text ?? insight.fallbackText,
            key: Key(ai != null ? 'progress_coach_ai' : 'progress_coach_own'),
            style: TT.body,
          ),
          if (ai != null || insight.hasEvidence) ...[
            const SizedBox(height: 6),
            Text(
              ai != null
                  ? tr(
                      'Yapay zekâ yalnız dinleme derslerindeki ilk deneme '
                          'özetini açıklar; ses kaydı veya ad görmez, puan '
                          'vermez, ölçüm yapmaz. Eğitmen değildir.',
                      'The AI only explains your first-try listening summary; '
                          'it sees no recording or name, gives no score and '
                          'measures nothing. It is not a teacher.',
                    )
                  : tr(
                      'Dinleme derslerindeki ilk deneme doğruluğundan '
                          'hesaplanır; ritim ve hafıza henüz ölçülmüyor.',
                      'From first-try accuracy in listening lessons; rhythm '
                          'and memory are not measured yet.',
                    ),
              style: TT.small,
            ),
          ],
          if (widget.store.isFeatureLocked(ProFeature.coach) &&
              insight.hasEvidence &&
              TrainerScope.of(context).coach != null)
            TextButton.icon(
              key: const Key('progress_coach_premium'),
              onPressed: () => showPremiumSheet(
                context,
                lead: ProFeature.coach,
                source: 'progress_coach',
              ),
              icon: Icon(Ic.gem, size: 16),
              label: Text(
                tr('Premium’la AI açıklaması', 'AI explanation with Premium'),
              ),
            ),
        ],
      ),
    );
  }
}

/// F4 trend: weekly first-try accuracy of the listening trainers together
/// for the last [earTrendWeeks] weeks, with week and month comparisons.
/// Weeks under the answer floor show as empty, never as zero.
class EarTrendScreen extends StatelessWidget {
  const EarTrendScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final store = TrainerScope.of(context).store;
    final ear = store.skillAxisSummary.firstWhere(
      (a) => a.axis == SkillAxis.ear,
    );
    String delta(int? d, String trName, String enName) => d == null
        ? tr('$trName: yeterli veri yok', '$enName: not enough data')
        : tr(
            '$trName: ${d > 0 ? '+' : ''}$d puan',
            '$enName: ${d > 0 ? '+' : ''}$d points',
          );
    return Scaffold(
      appBar: AppBar(title: Text(tr('Kulak gelişimi', 'Ear progress'))),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(20, 8, 20, 32),
        children: [
          Text(
            tr(
              'Beş dinleme eğitiminde ilk denemede doğru oranı, haftalık. '
                  'Bir hafta $axisAnswerFloor cevaptan azsa boş kalır.',
              'First-try accuracy across the five listening trainers, by '
                  'week. A week under $axisAnswerFloor answers stays empty.',
            ),
            style: TT.small,
          ),
          const SizedBox(height: 16),
          AppCard(
            key: const Key('ear_trend_chart'),
            child: SizedBox(
              height: 160,
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  for (final (i, w) in ear.weeks.indexed)
                    Expanded(
                      child: Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 4),
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.end,
                          children: [
                            Text(w == null ? '–' : percent(w), style: TT.small),
                            const SizedBox(height: 4),
                            Container(
                              key: Key('ear_week_$i'),
                              height: w == null ? 4 : 4 + 100 * w,
                              decoration: BoxDecoration(
                                color: w == null ? TC.line : TC.primary,
                                borderRadius: BorderRadius.circular(6),
                              ),
                            ),
                            const SizedBox(height: 4),
                            Text(
                              i == ear.weeks.length - 1
                                  ? tr('bu', 'now')
                                  : '-${ear.weeks.length - 1 - i}',
                              style: TT.small,
                            ),
                          ],
                        ),
                      ),
                    ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 16),
          Text(
            delta(ear.weekDelta, 'Bu hafta / geçen hafta', 'This week / last'),
            key: const Key('ear_trend_week'),
            style: TT.body,
          ),
          const SizedBox(height: 4),
          Text(
            delta(
              ear.monthDelta,
              'Son 30 gün / önceki 30',
              'Last 30 days / prior 30',
            ),
            key: const Key('ear_trend_month'),
            style: TT.body,
          ),
        ],
      ),
    );
  }
}

IconData _axisIcon(SkillAxis a) => switch (a) {
  SkillAxis.voice => Ic.mic,
  SkillAxis.rhythm => Ic.hand,
  SkillAxis.ear => Ic.ear,
  SkillAxis.memory => Ic.repeat,
};

/// Short status tag of one axis. [lessonAnswers]: questions were answered
/// (lessons, checks) though none fed this axis, so "no data" would read as
/// lost work (dogfood 2026-12-07).
@visibleForTesting
String axisStatusLabel(AxisSummary a, {bool lessonAnswers = false}) =>
    switch (a.status) {
      AxisStatus.measured => tr('ÖLÇÜLDÜ', 'MEASURED'),
      AxisStatus.notEnoughData => tr('AZ VERİ', 'LITTLE DATA'),
      AxisStatus.indicator => tr('GÖSTERGE', 'INDICATOR'),
      AxisStatus.practiceOnly => tr('ÖLÇÜLMÜYOR', 'NOT MEASURED'),
      AxisStatus.none =>
        a.source == AxisSource.practiceLadder
            ? tr('ÖLÇÜLMÜYOR', 'NOT MEASURED')
            : a.source == AxisSource.tap && lessonAnswers
            ? tr('ÖLÇÜM YOK', 'NOT MEASURED YET')
            : tr('VERİ YOK', 'NO DATA'),
    };

/// One line under an axis: the value with its source, or why there is none.
/// [lessonAnswers]: see [axisStatusLabel]. Package lessons deliberately do
/// not feed the ear measure (`_creditPackageRound`); the line says so
/// instead of "no answers yet".
@visibleForTesting
String axisLine(AxisSummary a, {bool lessonAnswers = false}) {
  switch (a.source) {
    case AxisSource.tap:
      if (a.status == AxisStatus.none && lessonAnswers) {
        return tr(
          'Ders soruların haftaya sayıldı · kulak ölçümü dinleme '
              'alıştırmalarından gelir',
          'Lesson questions count for the week · the ear measure comes '
              'from listening practice',
        );
      }
      if (a.status == AxisStatus.none) {
        return tr(
          'Henüz cevap yok · dinleme dersleri',
          'No answers yet · listening lessons',
        );
      }
      if (a.accuracy == null) {
        return tr(
          'Yeterli veri yok · ${a.answers}/$axisAnswerFloor cevap',
          'Not enough data · ${a.answers}/$axisAnswerFloor answers',
        );
      }
      final base = tr(
        '${percent(a.accuracy!)} ilk denemede · ${a.answers} cevap',
        '${percent(a.accuracy!)} first try · ${a.answers} answers',
      );
      String signed(int d) => d > 0 ? '+$d' : '$d';
      final parts = [
        base,
        if (a.weekDelta case final d?)
          tr('hafta ${signed(d)} puan', 'week ${signed(d)} pts')
        else if (a.thisWeek case final w?)
          tr('bu hafta ${percent(w)}', 'this week ${percent(w)}'),
        if (a.monthDelta case final d?)
          tr('ay ${signed(d)} puan', 'month ${signed(d)} pts'),
      ];
      return parts.join(' · ');
    case AxisSource.microphone:
      if (a.rangeSemitones case final n?) {
        return tr(
          'Son aralık testi: $n yarım ses · deneysel, cihazda doğrulanmadı',
          'Last range test: $n semitones · experimental, not device-verified',
        );
      }
      if (a.rounds > 0) {
        String signed(int d) => d > 0 ? '+$d' : '$d';
        return [
          if (a.accuracy case final r?)
            tr('Eşleşme ${percent(r)}', 'Match ${percent(r)}')
          else
            tr(
              'Yeterli tur yok · ${a.rounds}/$axisRoundFloor',
              'Not enough rounds · ${a.rounds}/$axisRoundFloor',
            ),
          tr('${a.rounds} mikrofon turu', '${a.rounds} microphone rounds'),
          if (a.weekDelta case final d?)
            tr('hafta ${signed(d)} puan', 'week ${signed(d)} pts'),
          tr(
            'gösterge, cihazda doğrulanmadı',
            'indicator, not device-verified',
          ),
        ].join(' · ');
      }
      return tr('Aralık testi yapılmadı', 'No range test yet');
    case AxisSource.practiceLadder:
      final reached = [
        for (final s in a.steps)
          if (s.level > 0)
            tr(
              '${s.name} basamak ${s.level + 1}',
              '${s.name} step ${s.level + 1}',
            ),
      ];
      // A reached step still says it is not a score (ADR: no score here).
      return reached.isEmpty
          ? tr('Henüz basamak açılmadı', 'No step unlocked yet')
          : tr(
              '${reached.join(' · ')} · puan değil',
              '${reached.join(' · ')} · not a score',
            );
  }
}

class _SkillMap extends StatelessWidget {
  const _SkillMap({required this.store});
  final TrainerStore store;
  @override
  Widget build(BuildContext context) => Column(
    key: const Key('skill_map'),
    crossAxisAlignment: CrossAxisAlignment.stretch,
    children: [
      Semantics(
        header: true,
        child: Text(tr('Ders yolları', 'Lesson paths'), style: TT.section),
      ),
      const SizedBox(height: 4),
      // DESIGN-30: what the badge on the right says, once; folded away so
      // the list stays readable.
      _InfoNote(
        toggleKey: const Key('path_level_info'),
        noteKey: const Key('path_level_note'),
        label: tr('Bu nasıl hesaplanır?', 'How is this worked out?'),
        text: tr(
          'Oran, en az $_skillFloor cevaptan sonra görünür ve çalışma '
              'miktarından bağımsızdır. Sağdaki seviye ders yolundaki '
              'ilerlemendir (0–$maxPathLevel); $maxPathLevel, final '
              'sınavının iki ayrı günde geçilmesidir. Düşmez; tekrar zamanı '
              'gelen beceride kırmızı nokta çıkar.',
          'The share appears after $_skillFloor answers and does not depend '
              'on how much you practise. The level on the right is your '
              'progress on the lesson path (0–$maxPathLevel); $maxPathLevel '
              'means the final exam passed on two separate days. It never '
              'drops; a red dot marks a skill whose review is due.',
        ),
      ),
      const SizedBox(height: 16),
      RowGroup(
        children: [
          for (final k in TrainerKind.values)
            KeyedSubtree(
              key: Key('stats_${k.id}'),
              child: GroupRow(
                title: k.shortTitle,
                leading: TintIcon(trainerIcon(k), tone: StageTone.distance),
                trailing: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    PathLevelBadge(
                      key: Key('path_level_${k.id}'),
                      level: store.pathLevelOf(k),
                      fading: store.dueCountOf(k) > 0,
                    ),
                    const SizedBox(width: 6),
                    Icon(Ic.chevronRight, size: 18, color: TC.muted),
                  ],
                ),
                onTap: () => Navigator.of(context).push(
                  MaterialPageRoute<void>(
                    builder: (_) => TrainerStatsScreen(trainer: k),
                  ),
                ),
                subtitle: _skillLine(store, k),
              ),
            ),
        ],
      ),
      const SizedBox(height: 16),
      Text(tr('Ses aralığı', 'Vocal range'), style: TT.section),
      const SizedBox(height: 8),
      _RangeCard(store: store),
    ],
  );
}

/// "%72 ilk denemede · 34 cevap", or how many answers are still missing;
/// due review cards are added in every case (DESIGN-30).
String _skillLine(TrainerStore store, TrainerKind k) {
  final line = _answerLine(store, k);
  final due = store.dueCountOf(k);
  return due == 0
      ? line
      : tr(
          '$line · $due kart tekrar bekliyor',
          '$line · $due cards due for review',
        );
}

String _answerLine(TrainerStore store, TrainerKind k) {
  final n = store.itemStats(k).values.fold(0, (s, i) => s + i.attempts);
  final a = _accuracy(store, k);
  if (n < _skillFloor || a == null) {
    return n == 0
        ? tr('Henüz cevap yok', 'No answers yet')
        : tr(
            'Yeterli veri yok · $n/$_skillFloor cevap',
            'Not enough data · $n/$_skillFloor answers',
          );
  }
  return tr(
    '${percent(a)} ilk denemede · $n cevap',
    '${percent(a)} first try · $n answers',
  );
}

double? _accuracy(TrainerStore store, TrainerKind k) {
  final stats = store.itemStats(k).values;
  final n = stats.fold(0, (s, i) => s + i.attempts);
  if (n == 0) return null;
  return stats.fold(0, (s, i) => s + i.correct) / n;
}

/// Per-skill evidence table: every item with first-attempt accuracy and
/// attempt count, weakest first. Local listening answers only.
class TrainerStatsScreen extends StatelessWidget {
  const TrainerStatsScreen({super.key, required this.trainer});
  final TrainerKind trainer;

  @override
  Widget build(BuildContext context) {
    final store = TrainerScope.of(context).store;
    final color = trainerColor(trainer);
    final stats = store.itemStats(trainer);
    final rows = [for (final id in trainer.allItems) (id, stats[id])]
      ..sort((a, b) {
        final x = a.$2?.accuracy;
        final y = b.$2?.accuracy;
        if (x == null) return y == null ? 0 : 1;
        if (y == null) return -1;
        return x.compareTo(y);
      });
    final attempts = stats.values.fold(0, (n, s) => n + s.attempts);
    final correct = stats.values.fold(0, (n, s) => n + s.correct);
    final week = store.trend(trainer, span: 7).whereType<double>().toList();
    return Scaffold(
      backgroundColor: TC.canvas,
      body: SafeArea(
        child: Column(
          children: [
            CrumbBar(crumb: tr('İLERLEME / BECERİ', 'PROGRESS / SKILL')),
            Expanded(
              child: ListView(
                padding: const EdgeInsets.fromLTRB(24, 4, 24, 32),
                children: [
                  PageTitle(trainer.title),
                  const SizedBox(height: 26),
                  Padding(
                    padding: EdgeInsets.zero,
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        AppCard(
                          child: Row(
                            children: [
                              _Figure(
                                attempts == 0
                                    ? '—'
                                    : percent(correct / attempts),
                                tr('doğruluk', 'accuracy'),
                                color,
                              ),
                              _Figure(
                                '$attempts',
                                tr('cevap', 'answers'),
                                TC.ink,
                              ),
                              _Figure(
                                week.isEmpty ? '—' : percent(week.last),
                                tr('son gün', 'last day'),
                                TC.ink,
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(height: 20),
                        Text(
                          tr(
                            'ÖĞE BAZINDA · ZAYIFTAN GÜÇLÜYE',
                            'BY ITEM · WEAKEST TO STRONGEST',
                          ),
                          style: TT.caps,
                        ),
                        const SizedBox(height: 8),
                        AppCard(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 14,
                            vertical: 6,
                          ),
                          child: Column(
                            children: [
                              for (final (id, st) in rows)
                                Padding(
                                  padding: const EdgeInsets.symmetric(
                                    vertical: 8,
                                  ),
                                  child: Row(
                                    children: [
                                      SizedBox(
                                        // Fits "Dominant 7'li" on one line.
                                        width: 124,
                                        child: Text(
                                          itemLabel(
                                            trainer,
                                            id,
                                            notation: store.notation,
                                            long: true,
                                          ),
                                          style: TT.title.copyWith(
                                            color: st == null
                                                ? TC.muted
                                                : TC.ink,
                                          ),
                                        ),
                                      ),
                                      Expanded(
                                        child: ProgressBar(
                                          value: st?.accuracy ?? 0,
                                          color: (st?.accuracy ?? 0) >= 0.8
                                              ? TC.green
                                              : color,
                                          height: 8,
                                        ),
                                      ),
                                      const SizedBox(width: 10),
                                      SizedBox(
                                        width: 44,
                                        child: Text(
                                          st == null
                                              ? '—'
                                              : '${st.correct}/${st.attempts}',
                                          textAlign: TextAlign.right,
                                          style: TT.small.copyWith(
                                            fontWeight: FontWeight.w800,
                                          ),
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                            ],
                          ),
                        ),
                        const SizedBox(height: 14),
                        Text(
                          tr(
                            'Yalnız bu cihazdaki dinleme cevapları; sınav ya da eğitimci değerlendirmesi değildir.',
                            'Listening answers on this device only; not an exam or an educator\'s assessment.',
                          ),
                          style: TT.small,
                        ),
                      ],
                    ),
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

class _Figure extends StatelessWidget {
  const _Figure(this.value, this.label, this.color);
  final String value;
  final String label;
  final Color color;
  @override
  Widget build(BuildContext context) => Expanded(
    child: Column(
      children: [
        Text(
          value,
          style: TextStyle(
            fontSize: 22,
            fontWeight: FontWeight.w800,
            color: color,
          ),
        ),
        Text(label, style: TT.small),
      ],
    ),
  );
}

/// DESIGN-30: the path level as a small tile with level pips; a coral dot
/// when review cards of the skill are due. The level itself never drops.
class PathLevelBadge extends StatelessWidget {
  const PathLevelBadge({super.key, required this.level, this.fading = false});
  final int level;
  final bool fading;

  @override
  Widget build(BuildContext context) => Semantics(
    label: tr(
      'Yol seviyesi $level / $maxPathLevel, ${pathLevelName(level)}'
          '${fading ? ', tekrar zamanı' : ''}',
      'Path level $level of $maxPathLevel, ${pathLevelName(level)}'
          '${fading ? ', review due' : ''}',
    ),
    excludeSemantics: true,
    child: Stack(
      clipBehavior: Clip.none,
      children: [
        Container(
          padding: const EdgeInsets.fromLTRB(8, 5, 8, 6),
          decoration: BoxDecoration(
            color: level >= maxPathLevel ? TC.streak : TC.primarySoft,
            borderRadius: BorderRadius.circular(10),
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                '$level',
                style: TextStyle(
                  fontSize: 15,
                  fontWeight: FontWeight.w800,
                  height: 1,
                  color: level >= maxPathLevel ? TC.onStreak : TC.primary,
                ),
              ),
              const SizedBox(height: 4),
              Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  for (var i = 0; i < maxPathLevel; i++)
                    Container(
                      width: 6,
                      height: 3,
                      margin: const EdgeInsets.symmetric(horizontal: 1),
                      decoration: BoxDecoration(
                        color: i < level ? TC.sunInk : TC.line,
                        borderRadius: BorderRadius.circular(2),
                      ),
                    ),
                ],
              ),
            ],
          ),
        ),
        if (fading)
          Positioned(
            right: -3,
            top: -3,
            child: Container(
              key: const Key('path_level_fading'),
              width: 11,
              height: 11,
              decoration: BoxDecoration(
                color: TC.coral,
                shape: BoxShape.circle,
                border: Border.all(color: TC.card, width: 2),
              ),
            ),
          ),
      ],
    ),
  );
}
