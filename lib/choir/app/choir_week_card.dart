import 'package:flutter/material.dart';

import '../../trainer/app/scope.dart';
import '../../trainer/koro/exercise_tab_parts.dart';
import '../../trainer/ui/kit.dart';
import '../domain/choir.dart';
import '../domain/year_program.dart';
import 'choir_text.dart';

/// "Bu hafta" on top of the exercises tab (KORO-YIL-01 §10 step 3): the daily
/// opener, the week's work and the section's task in one place. The singer
/// picks the week; it is kept on this device and moves on every Monday. One
/// draft tag covers the whole card; experimental rows keep their own.
class ChoirWeekCard extends StatelessWidget {
  const ChoirWeekCard({
    super.key,
    required this.choirId,
    required this.part,
    required this.opener,
    required this.rowFor,
  });
  final String choirId;
  final ChoirPart? part;

  /// The ready routine that opens a singing day.
  final ExerciseRow opener;

  /// The tab's own row for a programme target; null when it has none (the
  /// part card before a part is set).
  final ExerciseRow? Function(String target) rowFor;

  @override
  Widget build(BuildContext context) {
    final text = CT.of(context);
    final store = TrainerScope.of(context).store;
    final number = chosenProgramWeek(store.answers, choirId, store.now);
    void pick() => _pickWeek(context, number);
    if (number == null) {
      return ExerciseRow(
        key: const Key('choir_week_empty'),
        icon: Ic.calendarDays,
        fill: TC.primarySoft,
        ink: TC.primary,
        title: text.weekPick,
        subtitle: text.weekPickSub,
        onTap: pick,
      );
    }
    final week = choirYearProgram[number - 1];
    final part = this.part;
    final task = week.tasks[part];
    final targets = [
      ...week.items,
      if (part != null &&
          week.taskUsesCard(part) &&
          !week.items.any((i) => i.target == 'part'))
        const ProgramItem('part'),
    ];
    ExerciseRow row(ExerciseRow r, String target, [String? detail]) =>
        ExerciseRow(
          key: Key('choir_week_$target'),
          icon: r.icon,
          fill: r.fill,
          ink: r.ink,
          title: r.title,
          subtitle: detail ?? r.subtitle,
          tag: r.tag,
          face: TC.canvas,
          onTap: r.onTap,
        );
    return AppCard(
      key: const Key('choir_week_card'),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(text.weekNumber(number), style: TT.small),
          const SizedBox(height: 4),
          Semantics(
            header: true,
            child: Text(text.weekTitle(week), style: TT.h3),
          ),
          const SizedBox(height: 4),
          Text(text.weekAim(week), style: TT.small),
          const SizedBox(height: 14),
          if (week.singing) row(opener, 'opener'),
          for (final item in targets)
            if (rowFor(item.target) case final r?)
              row(r, item.target, text.weekDetail(item)),
          if (targets.isEmpty)
            Padding(
              padding: const EdgeInsets.only(bottom: 10),
              child: Text(
                text.weekEmpty,
                key: const Key('choir_week_rest'),
                style: TT.body,
              ),
            ),
          if (part != null && task != null)
            Padding(
              key: const Key('choir_week_task'),
              padding: const EdgeInsets.only(top: 4, bottom: 6),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(text.caps(text.partName(part)), style: TT.crumb),
                  const SizedBox(height: 4),
                  Text(
                    text.weekTask(task, rowFor('part')?.title ?? ''),
                    style: TT.body,
                  ),
                ],
              ),
            ),
          Align(
            alignment: AlignmentDirectional.centerStart,
            child: TextLink(
              text.weekChange,
              key: const Key('choir_week_change'),
              onTap: pick,
            ),
          ),
        ],
      ),
    );
  }

  Future<void> _pickWeek(BuildContext context, int? current) async {
    final text = CT.of(context);
    final store = TrainerScope.read(context).store;
    final picked = await showTrainerSheet<int>(
      context,
      (context) => ConstrainedBox(
        constraints: BoxConstraints(
          maxHeight: MediaQuery.sizeOf(context).height * 0.65,
        ),
        child: SingleChildScrollView(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Semantics(header: true, child: Text(text.weekPick, style: TT.h3)),
              const SizedBox(height: 6),
              Text(text.weekPickNote, style: TT.small),
              for (final (i, week) in choirYearProgram.indexed)
                if (i == 0 ||
                    choirYearProgram[i - 1].titleTr != week.titleTr) ...[
                  const SizedBox(height: 16),
                  Text(text.weekTitle(week), style: TT.body),
                  const SizedBox(height: 8),
                  Wrap(
                    spacing: 8,
                    runSpacing: 8,
                    children: [
                      for (final w
                          in choirYearProgram
                              .skip(i)
                              .takeWhile((w) => w.titleTr == week.titleTr))
                        OptionChip(
                          key: Key('choir_week_n_${w.number}'),
                          label: '${w.number}',
                          selected: w.number == current,
                          onTap: () => Navigator.pop(context, w.number),
                        ),
                    ],
                  ),
                ],
            ],
          ),
        ),
      ),
    );
    if (picked == null) return;
    chooseProgramWeek(store.answers, choirId, picked, store.now);
    store.save();
  }
}
