import 'package:flutter/material.dart';

import '../../trainer/app/scope.dart';
import '../../trainer/koro/exercise_catalog.dart';
import '../../trainer/koro/exercise_tab_parts.dart';
import '../../trainer/ui/kit.dart';
import 'choir_scope.dart';
import 'choir_text.dart';

/// The singer's "Egzersiz" tab in the choir mode (KORO-EX-01 Faz 1,
/// docs/product/KORO_EGZERSIZ_PLANI_2026-12-09.md): the exercises that
/// already exist, grouped by what a chorister works on. The rows come from
/// the one exercise catalog, so they open the same screens with the same
/// status tags; nothing here is scored by the choir.
class ChoirExercisesTab extends StatelessWidget {
  const ChoirExercisesTab({super.key, required this.choirId});
  final String choirId;

  /// Catalog keys per group, in the order a session runs: get ready, your
  /// part, ear, rhythm. Reading and cool-down wait for Faz 2.
  static const _groups = <(String, List<String>)>[
    ('prepare', ['lib_breath', 'lib_warmup']),
    ('part', []),
    ('ear', ['koro_melody_echo', 'koro_voices', 'koro_melodic_dictation']),
    ('rhythm', ['koro_rhythm_echo', 'koro_clap', 'koro_rhythm_dictation']),
  ];

  @override
  Widget build(BuildContext context) {
    final store = ChoirScope.of(context).store;
    final text = CT.of(context);
    final choir = store.choir(choirId);
    if (choir == null) return const ChoirPage(title: '', children: []);
    final trainer = TrainerScope.of(context).store;
    final part = store.meIn(choirId)?.part;
    final range = rangeLabel(trainer);
    final byKey = {
      for (final e in exerciseEntries(context))
        if (e.key case ValueKey<String>(:final value)) value: e,
    };
    String title(String group) => switch (group) {
      'prepare' => text.exPrepare,
      'part' => text.exPart,
      'ear' => text.exEar,
      _ => text.exRhythm,
    };
    return ChoirPage(
      title: text.tabExercises,
      crumb: choir.name,
      subtitle: text.exSubtitle,
      children: [
        for (final (group, keys) in _groups) ...[
          Caption(text.caps(title(group))),
          if (group == 'part')
            ExerciseRow(
              key: const Key('choir_ex_range'),
              icon: Ic.ruler,
              fill: TC.primarySoft,
              ink: TC.primary,
              title: text.exRangeTitle,
              subtitle: text.exRangeSub(
                part == null ? null : text.partName(part),
                range,
              ),
              tag: text.caps(text.exExperimental),
              onTap: () => openRangeTest(context),
            ),
          for (final k in keys)
            if (byKey[k] case final e?)
              KeyedSubtree(
                key: Key('choir_ex_$k'),
                child: ExerciseRow.entry(e),
              ),
          const SizedBox(height: 8),
        ],
        Text(draftNoteText, style: TT.small),
      ],
    );
  }
}
