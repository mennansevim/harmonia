import 'package:flutter/material.dart';

import '../app/scope.dart';
import '../domain/curriculum.dart';
import '../domain/trainers.dart';
import '../quiz/quiz.dart';
import '../quiz/quiz_view.dart';
import '../ui/celebration.dart';
import '../state/trainer_store.dart';
import '../ui/kit.dart';
import '../ui/motion.dart';
import '../../domain/lang.dart';
import '../ui/mascot_catalog.dart';

/// End of a lesson, gate or free session in two layers: a headline result
/// with what was measured, not measured or experimental, then the per-item
/// details on demand. "Karışanları tekrar et" runs a short, unrecorded
/// retry on fresh examples of the missed items.
///
/// WIDE-03: completing a lesson, a wrong answer, an unmeasured step and a
/// skill gain are different statements. The headline says what happened
/// (completed / answers measured); XP is practice volume and stays in the
/// details; one "next step" card names the single suggested follow-up.
///
/// PATH-01: a passed lesson or gate celebrates by tier ([celebrationFor])
/// and, when [onContinue] is set and the skill has a next node, offers
/// "Devam et" so the path keeps going without a trip back to Today.
class SessionEnd extends StatelessWidget {
  const SessionEnd({
    super.key,
    required this.summary,
    required this.onDone,
    this.node,
    this.passed = true,
    this.title,
    this.retryConfig,
    this.onContinue,
    this.onReviewPrevious,
    this.onRetryGate,
  });
  final LessonNode? node;
  final QuizSummary summary;
  final bool passed;
  final String? title;
  final VoidCallback onDone;

  /// How the session sounded; enables the short retry when set.
  final QuizConfig? retryConfig;

  /// Opens the skill's next node in place of this one; null hides
  /// "Devam et".
  final VoidCallback? onContinue;

  /// A failed gate: opens the lesson right before it again.
  final VoidCallback? onReviewPrevious;

  /// A failed gate: runs the same gate again.
  final VoidCallback? onRetryGate;

  @override
  Widget build(BuildContext context) {
    final store = TrainerScope.of(context).store;
    final s = summary;
    final kind =
        node?.trainer ??
        s.records.firstOrNull?.question.trainer ??
        TrainerKind.pitch;
    final color = trainerColor(kind);
    final gate = node?.isGate ?? false;
    final strong = s.accuracy >= 0.7;
    // No answered question: nothing was measured, so no score or verdict.
    final measured = s.total > 0;
    final verdict = !measured
        ? tr('Bu turda yanıt kaydedilmedi', 'No answers were recorded')
        : gate && passed && node?.kind == NodeKind.finalExam
        ? tr('Final sınavı geçildi', 'Final exam passed')
        : gate
        ? (passed
              ? tr('Ara durak geçildi', 'Checkpoint passed')
              : tr('Ara durak için %80 gerekiyor', 'The checkpoint needs 80%'))
        : node == null
        ? tr('Serbest çalışma bitti', 'Free practice finished')
        // Every finished lesson is complete (completeNode); accuracy is told
        // apart in the note, never as a pass/fail or skill verdict.
        : tr('Ders tamamlandı', 'Lesson complete');
    final note =
        measured && passed && node != null && store.nextNode(kind) == null
        ? tr(
            'Bu becerinin tüm dersleri tamamlandı.',
            'Every lesson of this skill is complete.',
          )
        : !measured
        ? tr(
            'Puan ya da ilerleme yazılmadı. İstediğin zaman yeniden dene.',
            'No score or progress was written. Try again whenever you like.',
          )
        : gate
        ? (passed
              ? tr(
                  'Öncesindeki dersler de tamamlandı.',
                  'The lessons before it are complete too.',
                )
              : tr(
                  'Dersleri sırayla çalışıp tekrar deneyebilirsin.',
                  'Work through the lessons in order and try again.',
                ))
        : node == null
        ? tr(
            'Sonuçlar Gelişim sekmesine eklendi.',
            'Results were added to the Progress tab.',
          )
        : (strong
              ? tr('Sıradaki ders açıldı.', 'The next lesson is open.')
              : tr(
                  'Sıradaki ders açıldı. Bu turda karışan sesler oldu; '
                      'önce kısa bir tekrar iyi gelebilir.',
                  'The next lesson is open. Some sounds got mixed up this '
                      'round; a quick retry first may help.',
                ));
    final xp = s.correct * 10 + (s.total - s.correct) * 2;
    final items = s.byItem().entries.toList()
      ..sort(
        (a, b) => (a.value.$1 / a.value.$2).compareTo(b.value.$1 / b.value.$2),
      );
    final tonal = retryConfig?.tonal == true && kind == TrainerKind.pitch;
    String label(String id) => tonal
        ? degreeLabel(int.parse(id))
        : itemLabel(
            kind,
            id,
            notation: store.notation,
            transposition: store.transposition,
            long: true,
          );
    final missed = [
      for (final e in items)
        if (e.value.$1 < e.value.$2) e.key,
    ];
    final weakest = missed.isEmpty ? null : items.first;
    final sang = node != null && !gate && kind == TrainerKind.pitch;
    final upNext = store.nextNode(kind);
    final canContinue =
        onContinue != null &&
        node != null &&
        measured &&
        passed &&
        upNext != null;
    final tier = celebrationFor(
      node: node,
      measured: measured,
      passed: passed,
      skillDone: node != null && upNext == null,
    );
    // One suggested follow-up, in this order: retry today's misses, else the
    // next lesson. A failed checkpoint already says what to do in its note.
    final failedGate = gate && measured && !passed;
    final (String, String, (String, VoidCallback)?)? nextStep =
        failedGate && onReviewPrevious != null
        ? (
            tr('Önceki dersi tekrar et', 'Repeat the previous lesson'),
            tr(
              'Kapıdan hemen önceki dersi yeniden aç; hazır olunca kapıyı yeniden dene.',
              'Reopen the lesson right before the gate; try the gate again when ready.',
            ),
            (
              tr('Önceki dersi aç', 'Open the previous lesson'),
              onReviewPrevious!,
            ),
          )
        : measured && weakest != null && retryConfig != null
        ? (
            tr('Karışanları kısa tekrarla çalış', 'Practise the mix-ups'),
            tr(
              '3 soru · puanına ve istatistiklerine sayılmaz',
              '3 questions · not added to your progress or statistics',
            ),
            (
              tr('Karışanları tekrar et', 'Retry the mix-ups'),
              () => _retry(context, missed),
            ),
          )
        : upNext != null && !gate && measured && !canContinue
        ? (
            tr('Sıradaki: ${upNext.title}', 'Next: ${upNext.title}'),
            tr(
              'Bugün sekmesindeki rotadan başlar',
              'Starts from the route in the Today tab',
            ),
            null,
          )
        : null;
    // What was measured, not measured or experimental: one card, one row each.
    final evidence = <_EvidenceRow>[
      _EvidenceRow(
        key: const Key('evidence_measured'),
        status: measured
            ? tr('BU TURDA', 'THIS ROUND')
            : tr('PUANSIZ', 'UNSCORED'),
        statusColor: measured ? TC.green : TC.muted,
        title: !measured
            ? tr('Dinleme yanıtları', 'Listening answers')
            : weakest == null
            ? tr(
                'Tüm sesler ilk denemede doğru',
                'Every sound right on the first try',
              )
            : tr(
                '${label(weakest.key)} ayrımı',
                'Telling ${label(weakest.key)} apart',
              ),
        body: !measured
            ? tr(
                'Yanıt olmadığı için doğru ya da yanlış sayılmadı.',
                'With no answers, nothing counted as right or wrong.',
              )
            : weakest == null
            ? tr(
                'Bu turda karışan ses yok.',
                'Nothing got mixed up this round.',
              )
            : missed.length == 1
            ? tr(
                '${weakest.value.$2 - weakest.value.$1} soruda karıştı',
                'Mixed up in ${weakest.value.$2 - weakest.value.$1} questions',
              )
            : tr(
                '${weakest.value.$2 - weakest.value.$1} soruda karıştı · '
                    'toplam ${missed.length} seste ayrım karıştı',
                'Mixed up in ${weakest.value.$2 - weakest.value.$1} questions · '
                    '${missed.length} sound distinctions mixed up in all',
              ),
      ),
      if (sang)
        _EvidenceRow(
          key: const Key('evidence_sing'),
          status: tr('DENEYSEL', 'EXPERIMENTAL'),
          statusColor: TC.amber,
          title: tr('Söyle adımı', 'Singing step'),
          body: tr(
            'Söylemek puana sayılmaz. Mikrofonla gördüğün sapma '
                'yalnız sana yol göstermek içindi.',
            'Singing is not scored. If you turned the microphone on, '
                'the cent difference you saw was diagnostic only.',
          ),
        ),
      if (store.breathedToday)
        _EvidenceRow(
          key: const Key('evidence_breath'),
          status: tr('PUANSIZ', 'UNSCORED'),
          statusColor: TC.muted,
          title: tr('Nefes', 'Breath'),
          body: tr(
            'Nefes çalışmasını bitirdin. Bu adıma puan verilmez.',
            'Guidance completed; no quality score was produced.',
          ),
        ),
    ];
    return Scaffold(
      backgroundColor: TC.canvas,
      body: Stack(
        children: [
          SafeArea(
            child: Column(
              children: [
                Expanded(
                  child: ListView(
                    padding: const EdgeInsets.fromLTRB(18, 16, 18, 16),
                    children: [
                      // DESIGN-46: the result as one white card on a hero
                      // frame: mascot, what happened, three counts, the
                      // way into the mistakes.
                      _ResultCard(
                        mascot: mascotEnabled(context)
                            ? MascotView(
                                measured
                                    ? MascotState.celebrate
                                    : MascotState.progress,
                                size: 132,
                                playClip: true,
                              )
                            : null,
                        verdict: verdict,
                        subtitle: (title ?? node?.title ?? kind.title),
                        subtitleColor: color,
                        note: note,
                        summary: measured ? s : null,
                        kindTitle: kind.shortTitle,
                        onMistakes: measured && s.correct < s.total
                            ? () => _showMistakes(
                                context,
                                [
                                  for (final e in items)
                                    if (e.value.$1 < e.value.$2) e,
                                ],
                                label,
                                color,
                              )
                            : null,
                      ),
                      const SizedBox(height: 14),
                      if (store.practicedToday && store.streak > 0)
                        Padding(
                          key: const Key('session_streak'),
                          padding: const EdgeInsets.only(top: 2, bottom: 6),
                          child: Row(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              Icon(Ic.sun, color: TC.green, size: 18),
                              const SizedBox(width: 6),
                              Flexible(
                                child: Text(
                                  tr(
                                    '${store.streak} gün üst üste çalıştın',
                                    store.streak == 1
                                        ? 'You practised today'
                                        : 'You practised ${store.streak} days in a row',
                                  ),
                                  style: TT.small.copyWith(
                                    color: TC.ink,
                                    fontWeight: FontWeight.w700,
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                      const SizedBox(height: 8),
                      AppCard(
                        radius: 18,
                        padding: const EdgeInsets.symmetric(horizontal: 16),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.stretch,
                          children: [
                            for (var i = 0; i < evidence.length; i++) ...[
                              if (i > 0) Divider(height: 1, color: TC.line),
                              evidence[i],
                            ],
                          ],
                        ),
                      ),
                      if (nextStep != null) ...[
                        const SizedBox(height: 10),
                        _NextStep(
                          title: nextStep.$1,
                          body: nextStep.$2,
                          action: nextStep.$3,
                        ),
                      ],
                      // DESIGN-28: below the result and the next step.
                      if (measured)
                        _DayGoal(
                          xp: store.todayXp,
                          goal: store.dailyXpGoal,
                          roundXp: xp,
                          store: store,
                        ),
                      const SizedBox(height: 4),
                      Theme(
                        data: Theme.of(
                          context,
                        ).copyWith(dividerColor: Colors.transparent),
                        child: ExpansionTile(
                          key: const Key('session_details'),
                          tilePadding: const EdgeInsets.symmetric(
                            horizontal: 4,
                          ),
                          childrenPadding: const EdgeInsets.symmetric(
                            horizontal: 4,
                          ),
                          title: Text(
                            tr(
                              'AYRINTILI KANIT · SORU BAZINDA',
                              'DETAILED EVIDENCE · BY QUESTION',
                            ),
                            style: TT.caps,
                          ),
                          subtitle: Text(
                            tr(
                              '+$xp XP · pratik puanı, beceri ölçümü değil',
                              '+$xp XP · practice points, not a skill measure',
                            ),
                            style: TT.small,
                          ),
                          children: [
                            for (final e in items)
                              _ItemRow(
                                label: label(e.key),
                                correct: e.value.$1,
                                total: e.value.$2,
                                color: color,
                              ),
                            Padding(
                              padding: EdgeInsets.only(top: 6, bottom: 4),
                              child: Text(
                                tr(
                                  'Yalnız ilk denemeler sayılır. Kısa tekrar bu '
                                      'sonuçları ve ilerlemeyi değiştirmez.',
                                  'Only first tries count. A quick retry does not change '
                                      'these results or your progress.',
                                ),
                                style: TT.small,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
                Padding(
                  padding: const EdgeInsets.fromLTRB(16, 4, 16, 16),
                  child: failedGate && onRetryGate != null
                      ? Column(
                          crossAxisAlignment: CrossAxisAlignment.stretch,
                          children: [
                            BigButton(
                              key: const Key('session_retry_gate'),
                              label: tr('Yeniden dene', 'Try again'),
                              icon: Ic.rotateCcw,
                              onPressed: onRetryGate,
                            ),
                            TextButton(
                              key: const Key('session_done'),
                              onPressed: onDone,
                              child: Text(tr('Şimdilik bitir', 'Stop for now')),
                            ),
                          ],
                        )
                      : canContinue
                      ? Column(
                          crossAxisAlignment: CrossAxisAlignment.stretch,
                          children: [
                            BigButton(
                              key: const Key('session_continue'),
                              label: tr(
                                'Devam et: ${upNext.title}',
                                'Continue: ${upNext.title}',
                              ),
                              icon: Ic.play,
                              onPressed: onContinue,
                            ),
                            TextButton(
                              key: const Key('session_done'),
                              onPressed: onDone,
                              child: Text(tr('Şimdilik bitir', 'Stop for now')),
                            ),
                          ],
                        )
                      : BigButton(
                          key: const Key('session_done'),
                          label: tr('Bitti', 'Done'),
                          onPressed: onDone,
                        ),
                ),
              ],
            ),
          ),
          if (tier != CelebrationTier.none)
            Positioned.fill(child: Celebration(tier: tier, sound: true)),
        ],
      ),
    );
  }

  /// "Hatalara bak": the items that were missed on a first try, weakest
  /// first. Read-only; the quick retry stays in the next-step card.
  void _showMistakes(
    BuildContext context,
    List<MapEntry<String, (int, int)>> missed,
    String Function(String) label,
    Color color,
  ) {
    showModalBottomSheet<void>(
      context: context,
      backgroundColor: TC.card,
      showDragHandle: true,
      builder: (sheetContext) => SafeArea(
        child: Padding(
          key: const Key('session_mistakes_sheet'),
          padding: const EdgeInsets.fromLTRB(20, 0, 20, 16),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text(tr('Karışan sesler', 'Mixed-up sounds'), style: TT.h2),
              const SizedBox(height: 4),
              Text(
                tr(
                  'İlk denemede kaçanlar. Sayılar ilk denemedeki doğruları gösterir.',
                  'Missed on the first try. Counts show first-try answers.',
                ),
                style: TT.small,
              ),
              const SizedBox(height: 10),
              for (final e in missed)
                _ItemRow(
                  label: label(e.key),
                  correct: e.value.$1,
                  total: e.value.$2,
                  color: color,
                ),
            ],
          ),
        ),
      ),
    );
  }

  /// Three fresh questions on the missed items, weakest first. Unrecorded:
  /// nothing reaches stats, XP, streak or lesson progress.
  Future<void> _retry(BuildContext context, List<String> missed) async {
    final config = retryConfig!;
    final gen = QuizGenerator(config);
    final questions = [
      for (var i = 0; i < 3; i++)
        () {
          final target = missed[i % missed.length];
          return config.pool.length > 1 && config.pool.contains(target)
              ? QuizQuestion.identify(
                  trainer: config.trainer,
                  answer: target,
                  options: config.pool,
                  sound: gen.soundOf(target),
                )
              : gen.find(target: target, choices: 3);
        }(),
    ];
    final messenger = ScaffoldMessenger.of(context);
    final result = await Navigator.of(context).push<QuizSummary>(
      MaterialPageRoute(
        builder: (routeContext) => QuizView(
          title: tr('Kısa tekrar', 'Quick retry'),
          questions: questions,
          record: false,
          showCounter: true,
          onExit: () => Navigator.of(routeContext).pop(),
          onFinished: (summary) => Navigator.of(routeContext).pop(summary),
        ),
      ),
    );
    if (result == null) return;
    messenger.showSnackBar(
      SnackBar(
        key: const Key('retry_result'),
        content: Text(
          tr(
            'Kısa tekrar: ${result.correct}/${result.total} · '
                'ilerlemene ve istatistiklerine yazılmadı.',
            'Quick retry: ${result.correct}/${result.total} · '
                'not added to your progress or statistics.',
          ),
        ),
      ),
    );
  }
}

/// The single suggested follow-up after a session (WIDE-03): one tappable
/// row when it has an action, a plain line when it only informs.
class _NextStep extends StatelessWidget {
  const _NextStep({required this.title, required this.body, this.action});
  final String title;
  final String body;
  final (String, VoidCallback)? action;
  @override
  Widget build(BuildContext context) {
    final row = Padding(
      padding: const EdgeInsets.fromLTRB(14, 12, 10, 12),
      child: Row(
        children: [
          Icon(Ic.sparkles, color: TC.primary, size: 22),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  tr('SONRAKİ ADIM', 'NEXT STEP'),
                  style: TT.caps.copyWith(fontSize: 10),
                ),
                const SizedBox(height: 2),
                Text(
                  title,
                  style: TT.title.copyWith(color: TC.primary, fontSize: 14.5),
                ),
                Text(body, style: TT.small),
              ],
            ),
          ),
          if (action != null) ...[
            const SizedBox(width: 8),
            Icon(Ic.chevronRight, color: TC.primary, size: 20),
          ],
        ],
      ),
    );
    return Material(
      key: const Key('session_next'),
      color: TC.primarySoft,
      borderRadius: BorderRadius.circular(16),
      clipBehavior: Clip.antiAlias,
      child: action == null
          ? row
          : InkWell(
              key: const Key('retry_missed'),
              onTap: action!.$2,
              child: Semantics(button: true, label: action!.$1, child: row),
            ),
    );
  }
}

/// One line of the evidence card: a status tag, what it is about, the fact.
class _EvidenceRow extends StatelessWidget {
  const _EvidenceRow({
    super.key,
    required this.status,
    required this.statusColor,
    required this.title,
    required this.body,
  });
  final String status;
  final Color statusColor;
  final String title;
  final String body;
  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.symmetric(vertical: 13),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(status, style: TT.caps.copyWith(fontSize: 10, color: statusColor)),
        const SizedBox(height: 3),
        Text(title, style: TT.title.copyWith(fontSize: 14.5)),
        const SizedBox(height: 1),
        Text(body, style: TT.small.copyWith(fontSize: 12.5)),
      ],
    ),
  );
}

class _ItemRow extends StatelessWidget {
  const _ItemRow({
    required this.label,
    required this.correct,
    required this.total,
    required this.color,
  });
  final String label;
  final int correct;
  final int total;
  final Color color;
  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.symmetric(vertical: 6),
    child: Row(
      children: [
        SizedBox(width: 120, child: Text(label, style: TT.title)),
        Expanded(
          child: ProgressBar(
            value: total == 0 ? 0 : correct / total,
            color: correct == total ? TC.green : color,
            height: 8,
          ),
        ),
        const SizedBox(width: 10),
        Text(
          '$correct/$total',
          style: TT.small.copyWith(fontWeight: FontWeight.w800),
        ),
      ],
    ),
  );
}

/// DESIGN-28: today's goal after a measured round: the bar, whether this
/// round reached it, and this week's practice days. XP stays practice
/// volume (WIDE-03): the round's own XP remains in the details.
class _DayGoal extends StatelessWidget {
  const _DayGoal({
    required this.xp,
    required this.goal,
    required this.roundXp,
    required this.store,
  });
  final int xp;
  final int goal;
  final int roundXp;
  final TrainerStore store;

  @override
  Widget build(BuildContext context) {
    final reached = xp >= goal;
    // Counted once: only the round that crossed the line says so.
    final reachedNow = reached && xp - roundXp < goal;
    final now = store.now;
    final monday = DateTime(now.year, now.month, now.day - (now.weekday - 1));
    final heads = tr('PSÇPCCP', 'MTWTFSS').split('');
    return Padding(
      key: const Key('session_goal'),
      padding: const EdgeInsets.only(top: 6, bottom: 4),
      child: AppCard(
        radius: 18,
        padding: const EdgeInsets.fromLTRB(16, 14, 16, 14),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Row(
              children: [
                Expanded(
                  child: Text(
                    reachedNow
                        ? tr('Günlük hedef tamam!', 'Daily goal reached!')
                        : reached
                        ? tr(
                            'Günlük hedef zaten tamam',
                            'Daily goal already met',
                          )
                        : tr('Günlük hedef', 'Daily goal'),
                    key: const Key('session_goal_title'),
                    style: TT.title.copyWith(
                      color: reachedNow ? TC.green : TC.ink,
                    ),
                  ),
                ),
                Text(
                  '${xp.clamp(0, goal)} / $goal XP',
                  style: TT.small.copyWith(fontWeight: FontWeight.w700),
                ),
              ],
            ),
            const SizedBox(height: 8),
            ProgressBar(
              value: goal <= 0 ? 1 : xp / goal,
              color: reached ? TC.green : TC.sunInk,
              track: TC.line,
              height: 7,
            ),
            const SizedBox(height: 12),
            Semantics(
              label: tr(
                'Bu hafta ${_activeThisWeek(monday)} gün çalıştın',
                'You practised ${_activeThisWeek(monday)} days this week',
              ),
              excludeSemantics: true,
              child: Row(
                children: [
                  for (var i = 0; i < 7; i++)
                    Expanded(
                      child: Column(
                        children: [
                          Text(heads[i], style: TT.caps),
                          const SizedBox(height: 4),
                          _WeekDot(
                            active: store.activeOn(
                              DateTime(
                                monday.year,
                                monday.month,
                                monday.day + i,
                              ),
                            ),
                            today: i == now.weekday - 1,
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

  int _activeThisWeek(DateTime monday) => [
    for (var i = 0; i < 7; i++)
      if (store.activeOn(DateTime(monday.year, monday.month, monday.day + i)))
        i,
  ].length;
}

class _WeekDot extends StatelessWidget {
  const _WeekDot({required this.active, required this.today});
  final bool active;
  final bool today;

  @override
  Widget build(BuildContext context) => Container(
    width: 26,
    height: 26,
    decoration: BoxDecoration(
      shape: BoxShape.circle,
      color: active ? TC.streak : TC.canvas,
      border: Border.all(
        color: today ? TC.onStreak : TC.line,
        width: today ? 2 : 1,
      ),
    ),
    child: active ? Icon(Ic.flame, size: 14, color: TC.onStreak) : null,
  );
}

/// DESIGN-46: the headline result. A hero frame holds one white card with
/// the mascot, the verdict, the lesson, three first-try counts and the way
/// into the mistakes. "2. denemede" is display only: those answers stay
/// wrong for the score, statistics and progress.
class _ResultCard extends StatelessWidget {
  const _ResultCard({
    required this.mascot,
    required this.verdict,
    required this.subtitle,
    required this.subtitleColor,
    required this.note,
    required this.summary,
    required this.kindTitle,
    required this.onMistakes,
  });
  final Widget? mascot;
  final String verdict;
  final String subtitle;
  final Color subtitleColor;
  final String note;
  final QuizSummary? summary;
  final String kindTitle;
  final VoidCallback? onMistakes;

  @override
  Widget build(BuildContext context) {
    final s = summary;
    return Container(
      key: const Key('session_result_card'),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(30),
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          // The navy stage of the dark palette in both themes, so the
          // white card reads as the reference frame.
          colors: [TrainerPalette.dark.heroFrom, TrainerPalette.dark.heroTo],
        ),
      ),
      clipBehavior: Clip.antiAlias,
      child: Stack(
        children: [
          // Two soft circles, like the reference frame.
          Positioned(
            left: -40,
            top: -40,
            child: _Halo(size: 140, color: TrainerPalette.dark.heroGlass),
          ),
          Positioned(
            right: -50,
            bottom: -60,
            child: _Halo(size: 170, color: TrainerPalette.dark.heroGlass),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 28, 16, 28),
            child: Container(
              padding: const EdgeInsets.fromLTRB(18, 18, 18, 10),
              decoration: BoxDecoration(
                color: TC.card,
                borderRadius: BorderRadius.circular(22),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withValues(alpha: 0.18),
                    blurRadius: 24,
                    offset: const Offset(0, 10),
                  ),
                ],
              ),
              child: Column(
                children: [
                  if (mascot != null) ...[
                    PopIn(child: mascot!),
                    const SizedBox(height: 8),
                  ],
                  Entrance(
                    child: Text(
                      verdict,
                      textAlign: TextAlign.center,
                      style: TT.h2,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    subtitle,
                    textAlign: TextAlign.center,
                    style: TT.small.copyWith(
                      color: subtitleColor,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  const SizedBox(height: 6),
                  Entrance(
                    index: 1,
                    child: Text(
                      note,
                      textAlign: TextAlign.center,
                      style: TT.body,
                    ),
                  ),
                  if (s != null) ...[
                    const SizedBox(height: 16),
                    Entrance(
                      index: 2,
                      child: Semantics(
                        label: tr(
                          '${s.total} sorudan ${s.correct} ilk denemede doğru, '
                              '${s.recovered} ikinci denemede, ${s.missed} yanlış',
                          '${s.correct} of ${s.total} right on the first try, '
                              '${s.recovered} on a retry, ${s.missed} wrong',
                        ),
                        excludeSemantics: true,
                        child: Row(
                          children: [
                            Expanded(
                              child: _CountTile(
                                countKey: const Key('session_score'),
                                count: s.correct,
                                label: tr('doğru', 'right'),
                                ink: TC.green,
                                fill: TC.greenSoft,
                              ),
                            ),
                            const SizedBox(width: 8),
                            Expanded(
                              child: _CountTile(
                                countKey: const Key('session_recovered'),
                                count: s.recovered,
                                label: tr('2. denemede', 'on retry'),
                                ink: TC.warn,
                                fill: TC.warnSoft,
                              ),
                            ),
                            const SizedBox(width: 8),
                            Expanded(
                              child: _CountTile(
                                countKey: const Key('session_missed'),
                                count: s.missed,
                                label: tr('yanlış', 'wrong'),
                                ink: TC.red,
                                fill: TC.red.withValues(alpha: 0.10),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                    const SizedBox(height: 10),
                    Text(
                      tr(
                        '${percent(s.accuracy)} ilk denemede doğru',
                        '${percent(s.accuracy)} right on the first try',
                      ),
                      key: const Key('session_accuracy'),
                      textAlign: TextAlign.center,
                      style: TT.small,
                    ),
                  ],
                  if (onMistakes != null)
                    TextButton(
                      key: const Key('session_mistakes'),
                      onPressed: onMistakes,
                      child: Text(
                        tr('Hatalara bak', 'See mistakes'),
                        style: TextStyle(
                          color: TC.primary,
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                    )
                  else
                    const SizedBox(height: 8),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _Halo extends StatelessWidget {
  const _Halo({required this.size, required this.color});
  final double size;
  final Color color;
  @override
  Widget build(BuildContext context) => IgnorePointer(
    child: Container(
      width: size,
      height: size,
      decoration: BoxDecoration(shape: BoxShape.circle, color: color),
    ),
  );
}

/// One of the three counts: a big number over its word, on a soft fill.
class _CountTile extends StatelessWidget {
  const _CountTile({
    required this.countKey,
    required this.count,
    required this.label,
    required this.ink,
    required this.fill,
  });
  final Key countKey;
  final int count;
  final String label;
  final Color ink;
  final Color fill;
  @override
  Widget build(BuildContext context) => Container(
    padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 4),
    decoration: BoxDecoration(
      color: fill,
      borderRadius: BorderRadius.circular(14),
    ),
    child: Column(
      children: [
        Text(
          '$count',
          key: countKey,
          style: TextStyle(
            color: ink,
            fontSize: 24,
            fontWeight: FontWeight.w800,
            height: 1.1,
            fontFeatures: const [FontFeature.tabularFigures()],
          ),
        ),
        const SizedBox(height: 2),
        FittedBox(
          fit: BoxFit.scaleDown,
          child: Text(
            label,
            maxLines: 1,
            style: TextStyle(
              color: ink,
              fontSize: 12,
              fontWeight: FontWeight.w700,
            ),
          ),
        ),
      ],
    ),
  );
}
