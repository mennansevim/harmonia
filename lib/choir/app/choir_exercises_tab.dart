import 'package:flutter/material.dart';

import '../../trainer/app/scope.dart';
import '../../trainer/koro/exercise_catalog.dart';
import '../../trainer/koro/exercise_tab_parts.dart';
import '../../trainer/ui/kit.dart';
import '../domain/guided_blocks.dart';
import '../domain/pulse_measure.dart';
import 'choir_routine_screen.dart';
import 'choir_scope.dart';
import 'choir_text.dart';
import 'guided_block_screen.dart';
import 'pulse_screen.dart';

/// The singer's "Egzersiz" tab in the choir mode (KORO-EX-01,
/// docs/product/KORO_EGZERSIZ_PLANI_2026-12-09.md): ready routines on top,
/// then the exercises grouped by what a chorister works on. Catalog rows
/// open the same screens with the same status tags; the guided blocks
/// (Faz 2a) play no sound and give no score. Nothing here is scored by the
/// choir.
class ChoirExercisesTab extends StatelessWidget {
  const ChoirExercisesTab({super.key, required this.choirId});
  final String choirId;

  /// Catalog keys, guided blocks and pulse drills per group, in the order
  /// a session runs: get ready, your part, ear, rhythm, cool down. Reading
  /// waits for staff rendering.
  static const _groups = <(String, List<Object>)>[
    (
      'prepare',
      [bodyBlock, 'lib_breath', strawBlock, sirenBlock, 'lib_warmup'],
    ),
    ('part', []),
    ('ear', ['koro_melody_echo', 'koro_voices', 'koro_melodic_dictation']),
    (
      'rhythm',
      [
        'koro_rhythm_echo',
        'koro_clap',
        PulseDrill.attack,
        PulseDrill.count,
        PulseDrill.inner,
        'koro_rhythm_dictation',
      ],
    ),
    ('cooldown', [coolDownBlock]),
  ];

  static IconData _blockIcon(GuidedBlock b) => switch (b.id) {
    'body' => Ic.user,
    'straw' => Ic.wind,
    'siren' => Ic.audioLines,
    'cooldown' => Ic.moon,
    _ => Ic.micVocal,
  };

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
      'rhythm' => text.exRhythm,
      _ => text.exCoolDown,
    };
    void push(Widget screen) => Navigator.of(
      context,
    ).push(MaterialPageRoute<Object?>(builder: (_) => screen));
    Widget blockRow(GuidedBlock b) => ExerciseRow(
      key: Key('choir_ex_${b.id}'),
      icon: _blockIcon(b),
      fill: TC.primarySoft,
      ink: TC.primary,
      title: text.blockTitle(b),
      subtitle: text.blockSub(b),
      tag: text.caps(text.exDraft),
      onTap: () => push(GuidedBlockScreen(block: b)),
    );
    return ChoirPage(
      title: text.tabExercises,
      crumb: choir.name,
      subtitle: text.exSubtitle,
      children: [
        Caption(text.caps(text.exRoutines)),
        for (final r in choirRoutines)
          ExerciseRow(
            key: Key('choir_ex_${r.id}'),
            icon: Ic.timer,
            fill: TC.primarySoft,
            ink: TC.primary,
            title: text.routineTitle(r.minutes),
            subtitle: text.routineSub(r.items.length),
            tag: text.caps(text.exDraft),
            onTap: () => push(ChoirRoutineScreen(routine: r)),
          ),
        const SizedBox(height: 8),
        for (final (group, items) in _groups) ...[
          Caption(text.caps(title(group))),
          if (group == 'part') ...[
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
            if (part != null)
              blockRow(partBlock(part))
            else
              Padding(
                padding: const EdgeInsets.only(bottom: 10),
                child: Text(
                  text.exNoPart,
                  key: const Key('choir_ex_no_part'),
                  style: TT.small,
                ),
              ),
          ],
          for (final item in items)
            if (item is GuidedBlock)
              blockRow(item)
            else if (item is PulseDrill)
              ExerciseRow(
                key: Key('choir_ex_pulse_${item.name}'),
                icon: item == PulseDrill.count ? Ic.hash : Ic.timer,
                fill: TC.primarySoft,
                ink: TC.primary,
                title: pulseTitle(item),
                subtitle: pulseSubtitle(item),
                tag: text.caps(
                  item == PulseDrill.inner ? text.exExperimental : text.exDraft,
                ),
                onTap: () => push(ChoirPulseScreen(drill: item)),
              )
            else if (byKey[item] case final e?)
              KeyedSubtree(
                key: Key('choir_ex_$item'),
                child: ExerciseRow.entry(e),
              ),
          if (group == 'cooldown')
            Padding(
              padding: const EdgeInsets.only(bottom: 10),
              child: Row(
                key: const Key('choir_ex_health'),
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Icon(Ic.heart, size: 18, color: TC.warn),
                  const SizedBox(width: 8),
                  Expanded(child: Text(text.exHealth, style: TT.small)),
                ],
              ),
            ),
          const SizedBox(height: 8),
        ],
        Text(draftNoteText, style: TT.small),
      ],
    );
  }
}
