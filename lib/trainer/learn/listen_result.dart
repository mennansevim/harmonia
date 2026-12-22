import 'package:flutter/material.dart';

import '../../application/listen_choice_controller.dart' show CompareSide;
import '../../domain/lang.dart';
import '../ui/kit.dart';
import '../ui/mascot_catalog.dart';
import 'compare_buttons.dart';
import 'tone_shape.dart';

/// How one question of the round went.
enum ListenMark { right, wrong, timeout }

/// The round against its exercise's own rule; a daily challenge has none.
enum ListenGrade { clean, below }

/// A question the round got wrong, to be heard once more.
class ListenMiss {
  const ListenMiss({
    required this.item,
    required this.notes,
    required this.correct,
    required this.chosen,
  });
  final int item;
  final List<double> notes;
  final String correct;

  /// Null = the time ran out.
  final String? chosen;
}

/// Around a programme step's page: on how many days its step has been clean
/// so far. The result says where the step stands from it; a check or a
/// challenge has no such days and shows nothing.
class StepDays extends InheritedWidget {
  const StepDays({super.key, required this.cleanDays, required super.child});

  /// Read when the result is drawn: the round itself may have added a day.
  final int Function() cleanDays;

  static StepDays? maybeOf(BuildContext context) =>
      context.getInheritedWidgetOfExactType<StepDays>();

  @override
  bool updateShouldNotify(StepDays old) => false;
}

/// A finished listening round (user decision 2026-12-22): the score first
/// and large, one mark per question, where the step stands, then what was
/// missed, to be heard again. The rule itself stays, in small type.
class ListenRoundResult extends StatelessWidget {
  const ListenRoundResult({
    super.key,
    required this.correct,
    required this.marks,
    required this.grade,
    required this.canRestart,
    required this.criterion,
    required this.saveFailed,
    required this.cleanDays,
    required this.misses,
    required this.playing,
    required this.onPlay,
    required this.onLeaveMiss,
    required this.rank,
  });

  final int correct;
  final List<ListenMark> marks;

  /// Null = compared, not graded: no pass/fail line.
  final ListenGrade? grade;
  final bool canRestart;
  final String criterion;
  final bool saveFailed;

  /// Clean days of the step, this round included; null = nothing to say.
  final int? cleanDays;
  final List<ListenMiss> misses;
  final CompareSide? playing;
  final void Function(int item, CompareSide side) onPlay;
  final VoidCallback onLeaveMiss;
  final Widget rank;

  @override
  Widget build(BuildContext context) {
    final clean = grade == ListenGrade.clean;
    final line = switch (grade) {
      null => null,
      ListenGrade.clean => tr('Temiz tur!', 'Clean round!'),
      ListenGrade.below =>
        tr(
              'Bu turda ölçüte ulaşmadın. İlk turlarda bu çok olağan; kulak '
                  'tekrarla alışır.',
              'Not at the criterion this round. That is common early on; the '
                  'ear gets there with practice.',
            ) +
            (canRestart
                ? tr(
                    ' Bir tur daha dene ya da yarın devam et.',
                    ' Try another round, or carry on tomorrow.',
                  )
                : ''),
    };
    final days = cleanDays;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        const SizedBox(height: 4),
        if (mascotEnabled(context))
          Center(
            child: MascotView(
              clean ? MascotState.celebrate : MascotState.progress,
              size: 84,
            ),
          ),
        Semantics(
          header: true,
          label: tr(
            '${marks.length} sorudan $correct doğru',
            '$correct of ${marks.length} correct',
          ),
          excludeSemantics: true,
          child: Text.rich(
            TextSpan(
              children: [
                TextSpan(
                  text: '$correct/${marks.length}',
                  style: TT.h1.copyWith(fontSize: 44, height: 1.1),
                ),
                TextSpan(text: tr('  doğru', '  correct'), style: TT.h3),
              ],
            ),
            key: const Key('listen_score'),
            textAlign: TextAlign.center,
          ),
        ),
        const SizedBox(height: 10),
        _Marks(marks),
        if (line != null) ...[
          const SizedBox(height: 12),
          Text(
            line,
            textAlign: TextAlign.center,
            style: clean ? TT.title.copyWith(color: TC.green) : TT.body,
          ),
        ],
        const SizedBox(height: 4),
        Text(
          criterion,
          key: const Key('listen_criterion'),
          textAlign: TextAlign.center,
          style: TT.small,
        ),
        if (saveFailed)
          Padding(
            padding: const EdgeInsets.only(top: 10),
            child: Text(
              tr(
                'Sonuç cihaza kaydedilemedi; bu tur ilerlemeye sayılmadı.',
                'The result could not be saved; this round did not count.',
              ),
              textAlign: TextAlign.center,
              style: TT.small.copyWith(color: TC.red),
            ),
          ),
        if (days != null && days > 0) ...[
          const SizedBox(height: 14),
          _DayCard(days: days),
        ],
        if (misses.isNotEmpty) ...[
          const SizedBox(height: 10),
          _MissCard(
            misses: misses,
            playing: playing,
            onPlay: onPlay,
            onLeave: onLeaveMiss,
          ),
        ],
        rank,
      ],
    );
  }
}

/// One small round mark per question, in order: a tick, a cross, or a clock
/// when the time ran out. Never by colour alone.
class _Marks extends StatelessWidget {
  const _Marks(this.marks);
  final List<ListenMark> marks;

  static String _word(ListenMark m) => switch (m) {
    ListenMark.right => tr('doğru', 'right'),
    ListenMark.wrong => tr('yanlış', 'wrong'),
    ListenMark.timeout => tr('süre doldu', 'time ran out'),
  };

  @override
  Widget build(BuildContext context) => Semantics(
    label: [
      for (final (i, m) in marks.indexed)
        tr('${i + 1}. soru ${_word(m)}', 'question ${i + 1} ${_word(m)}'),
    ].join(', '),
    child: ExcludeSemantics(
      child: Wrap(
        key: const Key('listen_marks'),
        alignment: WrapAlignment.center,
        spacing: 6,
        runSpacing: 6,
        children: [
          for (final m in marks)
            Container(
              width: 28,
              height: 28,
              decoration: BoxDecoration(
                color: m == ListenMark.right ? TC.greenSoft : TC.coralSoft,
                shape: BoxShape.circle,
              ),
              child: Icon(
                switch (m) {
                  ListenMark.right => Ic.check,
                  ListenMark.wrong => Ic.x,
                  ListenMark.timeout => Ic.clock,
                },
                size: 16,
                color: m == ListenMark.right ? TC.green : TC.coralDeep,
              ),
            ),
        ],
      ),
    ),
  );
}

/// The two-day rule, said at the moment it matters: the first clean day and
/// what is left, or that the step is finished.
class _DayCard extends StatelessWidget {
  const _DayCard({required this.days});
  final int days;

  @override
  Widget build(BuildContext context) {
    final finished = days >= 2;
    return AppCard(
      key: const Key('listen_days'),
      color: TC.greenSoft,
      child: Row(
        children: [
          ExcludeSemantics(
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                for (var i = 0; i < 2; i++)
                  Padding(
                    padding: EdgeInsets.only(left: i == 0 ? 0 : 4),
                    child: Icon(
                      i < days ? Ic.circleCheck : Ic.circle,
                      size: 22,
                      color: TC.green,
                    ),
                  ),
              ],
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  finished
                      ? tr('Bu çalışma tamam', 'This exercise is finished')
                      : tr('1. gün tamam', 'Day 1 done'),
                  style: TT.title,
                ),
                const SizedBox(height: 2),
                Text(
                  finished
                      ? tr(
                          'İki ayrı günde temiz yaptın.',
                          'You had a clean round on two different days.',
                        )
                      : tr(
                          'Başka bir gün bir kez daha böyle yap, bu çalışma '
                              'bitsin.',
                          'Do it like this once more on another day to finish '
                              'this exercise.',
                        ),
                  style: TT.small.copyWith(color: TC.ink),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

/// The missed questions, one at a time: what it was, what was answered, and
/// both to be heard. Not counted and never part of the result.
class _MissCard extends StatefulWidget {
  const _MissCard({
    required this.misses,
    required this.playing,
    required this.onPlay,
    required this.onLeave,
  });
  final List<ListenMiss> misses;
  final CompareSide? playing;
  final void Function(int item, CompareSide side) onPlay;
  final VoidCallback onLeave;

  @override
  State<_MissCard> createState() => _MissCardState();
}

class _MissCardState extends State<_MissCard> {
  int _i = 0;

  void _go(int step) {
    // The sound belongs to the question it was started from.
    widget.onLeave();
    setState(() => _i += step);
  }

  @override
  Widget build(BuildContext context) {
    final all = widget.misses;
    final m = all[_i];
    final chosen = m.chosen;
    final sides = chosen == null
        ? const [CompareSide.correct]
        : CompareSide.values;
    final rows = MediaQuery.textScalerOf(context).scale(10) > 13
        ? [
            for (final s in sides) [s],
          ]
        : [sides];
    return AppCard(
      key: const Key('listen_misses'),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  tr(
                    'Kaçırdığın: ${m.item + 1}. soru',
                    'You missed question ${m.item + 1}',
                  ),
                  key: const Key('listen_miss_title'),
                  style: TT.title,
                ),
              ),
              if (all.length > 1) ...[
                IconButton(
                  key: const Key('listen_miss_prev'),
                  tooltip: tr('Önceki', 'Previous'),
                  onPressed: _i == 0 ? null : () => _go(-1),
                  icon: const Icon(Ic.chevronLeft, size: 20),
                ),
                Text('${_i + 1}/${all.length}', style: TT.small),
                IconButton(
                  key: const Key('listen_miss_next'),
                  tooltip: tr('Sonraki', 'Next'),
                  onPressed: _i == all.length - 1 ? null : () => _go(1),
                  icon: const Icon(Ic.chevronRight, size: 20),
                ),
              ],
            ],
          ),
          const SizedBox(height: 4),
          Text(
            tr('Doğrusu: ${m.correct}', 'The answer: ${m.correct}') +
                (chosen == null
                    ? tr('\nSüre doldu', '\nTime ran out')
                    : tr('\nSenin cevabın: $chosen', '\nYou said: $chosen')),
            key: const Key('listen_miss_text'),
            style: TT.body,
          ),
          const SizedBox(height: 8),
          Center(
            child: ToneShape(notes: m.notes, color: TC.green),
          ),
          const SizedBox(height: 10),
          // Large text: one under the other, so no word is broken.
          for (final (n, sides) in rows.indexed) ...[
            if (n > 0) const SizedBox(height: 8),
            CompareButtons(
              playing: widget.playing,
              onPlay: (side) => widget.onPlay(m.item, side),
              sides: sides,
              chosenName: chosen,
              correctName: m.correct,
            ),
          ],
        ],
      ),
    );
  }
}
