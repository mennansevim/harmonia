import 'package:flutter/material.dart';

import '../../domain/lang.dart';
import '../app/scope.dart';
import '../domain/badges.dart';
import '../state/trainer_store.dart';
import '../ui/kit.dart';
import '../ui/mascot_catalog.dart';

/// Streak lengths the badges celebrate, in order.
final streakMilestones = [
  for (final b in PracticeBadge.values)
    if (b.name.startsWith('streak')) b.goal,
];

/// DESIGN-28: the streak page. The run, the longest run, this month's
/// practice days and the next streak badge. Read only from the learner's
/// own days; nothing here can change the streak.
class StreakScreen extends StatelessWidget {
  const StreakScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final store = TrainerScope.of(context).store;
    final streak = store.streak;
    final best = store.bestStreak;
    final next = streakMilestones.where((m) => m > streak).firstOrNull;
    final today = store.practicedToday;
    return Scaffold(
      backgroundColor: TC.canvas,
      body: SafeArea(
        child: Column(
          children: [
            CrumbBar(
              crumb: trCaps(tr('Gelişim / Seri', 'Progress / Streak')),
              onBack: () => Navigator.of(context).pop(),
            ),
            Expanded(
              child: ListView(
                padding: const EdgeInsets.fromLTRB(24, 8, 24, 32),
                children: [
                  PageTitle(
                    tr('Seri', 'Streak'),
                    subtitle: store.quietToday && !today
                        ? tr(
                            'Bugün sessiz gün: serin korunuyor.',
                            'Today is a quiet day; your run is kept.',
                          )
                        : today
                        ? tr(
                            'Bugün çalıştın, serin sürüyor.',
                            'You practised today; the run goes on.',
                          )
                        : streak > 0
                        ? tr(
                            'Bugün kısa bir çalışma serini korur.',
                            'A short practice today keeps your run.',
                          )
                        : tr(
                            'Bugün bir soru cevapla, seri başlasın.',
                            'Answer one question today to start a run.',
                          ),
                  ),
                  const SizedBox(height: 18),
                  _StreakHero(streak: streak, best: best, today: today),
                  const SizedBox(height: 14),
                  _MonthCard(store: store),
                  const SizedBox(height: 14),
                  _QuietDayCard(store: store),
                  const SizedBox(height: 14),
                  _Milestones(best: best, streak: streak, next: next),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _StreakHero extends StatelessWidget {
  const _StreakHero({
    required this.streak,
    required this.best,
    required this.today,
  });
  final int streak;
  final int best;
  final bool today;

  @override
  Widget build(BuildContext context) {
    final helper = mascotEnabled(context);
    return HeroCard(
      child: Row(
        children: [
          Expanded(
            child: Semantics(
              label: tr(
                '$streak günlük seri, en uzun $best gün',
                '$streak-day streak, longest $best days',
              ),
              excludeSemantics: true,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    '$streak',
                    key: const Key('streak_count'),
                    style: TT.display.copyWith(
                      color: TC.onHero,
                      fontSize: 52,
                      height: 1,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    tr('günlük seri', 'day streak'),
                    style: TT.title.copyWith(color: TC.onHero),
                  ),
                  const SizedBox(height: 6),
                  Text(
                    tr('En uzun: $best gün', 'Longest: $best days'),
                    key: const Key('streak_best'),
                    style: TextStyle(color: TC.heroMuted, fontSize: 13),
                  ),
                ],
              ),
            ),
          ),
          if (helper)
            MascotView(
              today ? MascotState.celebrate : MascotState.encourage,
              size: 96,
              badge: true,
            ),
        ],
      ),
    );
  }
}

/// This month as a calendar: practised days filled, today ringed.
class _MonthCard extends StatelessWidget {
  const _MonthCard({required this.store});
  final TrainerStore store;

  static const _trMonths = [
    'Ocak', 'Şubat', 'Mart', 'Nisan', 'Mayıs', 'Haziran', 'Temmuz', //
    'Ağustos', 'Eylül', 'Ekim', 'Kasım', 'Aralık',
  ];
  static const _enMonths = [
    'January', 'February', 'March', 'April', 'May', 'June', 'July', //
    'August', 'September', 'October', 'November', 'December',
  ];

  @override
  Widget build(BuildContext context) {
    final now = store.now;
    final first = DateTime(now.year, now.month);
    final daysInMonth = DateTime(now.year, now.month + 1, 0).day;
    final lead = first.weekday - 1;
    var active = 0;
    for (var d = 1; d <= daysInMonth; d++) {
      if (store.activeOn(DateTime(now.year, now.month, d))) active++;
    }
    final heads = tr('PSÇPCCP', 'MTWTFSS').split('');
    return AppCard(
      key: const Key('streak_month'),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  tr(_trMonths[now.month - 1], _enMonths[now.month - 1]),
                  style: TT.title,
                ),
              ),
              Text(
                tr('$active çalışma günü', '$active practice days'),
                style: TT.small,
              ),
            ],
          ),
          const SizedBox(height: 12),
          ExcludeSemantics(
            child: GridView.count(
              crossAxisCount: 7,
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              mainAxisSpacing: 6,
              crossAxisSpacing: 6,
              children: [
                for (final h in heads) Center(child: Text(h, style: TT.caps)),
                for (var i = 0; i < lead; i++) const SizedBox.shrink(),
                for (var d = 1; d <= daysInMonth; d++)
                  _DayDot(
                    day: d,
                    active: store.activeOn(DateTime(now.year, now.month, d)),
                    quiet: store.quietOn(DateTime(now.year, now.month, d)),
                    today: d == now.day,
                  ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _DayDot extends StatelessWidget {
  const _DayDot({
    required this.day,
    required this.active,
    required this.today,
    this.quiet = false,
  });
  final int day;
  final bool active;
  final bool today;

  /// A quiet day the learner took (DESIGN-29); practice on it wins.
  final bool quiet;

  @override
  Widget build(BuildContext context) => !active && quiet
      ? Container(
          key: Key('streak_quiet_$day'),
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            color: TC.primarySoft,
            border: today ? Border.all(color: TC.primary, width: 2) : null,
          ),
          alignment: Alignment.center,
          child: Icon(Ic.shield, size: 14, color: TC.primary),
        )
      : Container(
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            color: active ? TC.streak : Colors.transparent,
            border: today ? Border.all(color: TC.onStreak, width: 2) : null,
          ),
          alignment: Alignment.center,
          child: FittedBox(
            fit: BoxFit.scaleDown,
            child: Text(
              '$day',
              style: TextStyle(
                fontSize: 12,
                fontWeight: active ? FontWeight.w800 : FontWeight.w500,
                color: active ? TC.onStreak : TC.muted,
              ),
            ),
          ),
        );
}

/// The streak badges as a row, and how far the next one is.
class _Milestones extends StatelessWidget {
  const _Milestones({
    required this.best,
    required this.streak,
    required this.next,
  });
  final int best;
  final int streak;
  final int? next;

  @override
  Widget build(BuildContext context) => AppCard(
    key: const Key('streak_milestones'),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text(tr('SERİ ROZETLERİ', 'STREAK BADGES'), style: TT.caps),
        const SizedBox(height: 10),
        Wrap(
          spacing: 8,
          runSpacing: 8,
          children: [
            for (final m in streakMilestones)
              Semantics(
                label: tr(
                  '$m gün${best >= m ? ', kazanıldı' : ''}',
                  '$m days${best >= m ? ', earned' : ''}',
                ),
                excludeSemantics: true,
                child: Container(
                  key: Key('streak_milestone_$m'),
                  padding: const EdgeInsets.symmetric(
                    horizontal: 12,
                    vertical: 7,
                  ),
                  decoration: BoxDecoration(
                    color: best >= m ? TC.streak : TC.card,
                    border: Border.all(color: best >= m ? TC.streak : TC.line),
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(
                        Ic.flame,
                        size: 14,
                        color: best >= m ? TC.onStreak : TC.muted,
                      ),
                      const SizedBox(width: 4),
                      Text(
                        '$m',
                        style: TextStyle(
                          fontWeight: FontWeight.w800,
                          color: best >= m ? TC.onStreak : TC.muted,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
          ],
        ),
        if (next != null) ...[
          const SizedBox(height: 12),
          ProgressBar(
            value: streak / next!,
            color: TC.onStreak,
            track: TC.line,
            height: 6,
          ),
          const SizedBox(height: 6),
          Text(
            tr(
              '$next günlük seriye ${next! - streak} gün kaldı',
              '${next! - streak} days to a $next-day streak',
            ),
            key: const Key('streak_next'),
            style: TT.small,
          ),
        ],
      ],
    ),
  );
}

/// DESIGN-29 (user decision 2026-11-22): one quiet day a week, chosen for
/// today. It keeps the run but is not a practice day: the count does not
/// grow, the practice-day badges do not count it.
class _QuietDayCard extends StatelessWidget {
  const _QuietDayCard({required this.store});
  final TrainerStore store;

  static const _trDays = [
    'Pazartesi', 'Salı', 'Çarşamba', 'Perşembe', 'Cuma', 'Cumartesi', //
    'Pazar',
  ];
  static const _enDays = [
    'Monday', 'Tuesday', 'Wednesday', 'Thursday', 'Friday', 'Saturday', //
    'Sunday',
  ];

  @override
  Widget build(BuildContext context) {
    final used = store.quietDayThisWeek;
    final today = store.quietToday;
    final (String status, Widget? action) = today && !store.practicedToday
        ? (
            tr(
              'Bugün sessiz gün. Sesini dinlendir; serin korunuyor.',
              'Today is a quiet day. Rest your voice; your run is kept.',
            ),
            TextLink(
              tr('Geri al', 'Undo'),
              key: const Key('quiet_undo'),
              onTap: store.undoQuietDay,
            ),
          )
        : used != null
        ? (
            tr(
              'Bu haftanın sessiz günü kullanıldı '
                  '(${_trDays[used.weekday - 1]}). Pazartesi yenilenir.',
              'This week\'s quiet day is used '
                  '(${_enDays[used.weekday - 1]}). It renews on Monday.',
            ),
            null,
          )
        : store.practicedToday
        ? (
            tr(
              'Bugün çalıştın; sessiz güne gerek yok. Haftada bir hakkın var.',
              'You practised today, no quiet day needed. You have one a week.',
            ),
            null,
          )
        : store.streak == 0
        ? (
            tr(
              'Korunacak bir seri olunca kullanabilirsin.',
              'You can use it once you have a run to keep.',
            ),
            null,
          )
        : (
            tr(
              'Sesin yorgun ya da hastaysan bugün dinlen: seri kopmaz ama '
                  'bu gün çalışma günü sayılmaz.',
              'Voice tired or ill? Rest today: the run does not break, but '
                  'the day is not a practice day.',
            ),
            SoftButton(
              key: const Key('quiet_take'),
              label: tr('Bugünü sessiz gün yap', 'Make today a quiet day'),
              onPressed: store.takeQuietDay,
            ),
          );
    return AppCard(
      key: const Key('streak_quiet'),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              TintIcon(Ic.shield, tint: 0, size: 36),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(tr('Sessiz gün', 'Quiet day'), style: TT.title),
                    Text(
                      tr('Haftada 1 · ücretsiz', 'Once a week · free'),
                      style: TT.small,
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),
          Text(status, key: const Key('quiet_status'), style: TT.body),
          if (action != null) ...[const SizedBox(height: 10), action],
        ],
      ),
    );
  }
}
