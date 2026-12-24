import 'package:flutter/material.dart';

import '../../domain/content/rhythm_concepts.dart';
import '../../features/rhythm_imitation/rhythm_imitation_screen.dart';
import '../../trainer/app/scope.dart';
import '../../trainer/koro/clap_rhythm.dart';
import '../../trainer/koro/exercise_catalog.dart';
import '../../trainer/koro/exercise_tab_parts.dart';
import '../../trainer/sing/sing_note_station_screen.dart';
import '../../trainer/ui/kit.dart';
import '../domain/choir.dart';
import '../domain/choir_warm_ups.dart';
import '../domain/guided_blocks.dart';
import '../domain/guided_practice_blocks.dart';
import '../domain/pulse_measure.dart';
import 'choir_mode.dart';
import 'choir_routine_screen.dart';
import 'choir_scope.dart';
import 'choir_text.dart';
import 'choir_warm_up_screen.dart';
import 'choir_week_card.dart';
import 'guided_block_screen.dart';
import 'part_lesson_screen.dart';
import 'pulse_screen.dart';

/// The singer's "Egzersiz" tab in the choir mode (KORO-EX-01,
/// docs/product/KORO_EGZERSIZ_PLANI_2026-12-09.md): this week's work
/// (KORO-YIL-01) and the ready routines on top,
/// then the exercises grouped by what a chorister works on. Catalog rows
/// open the same screens; the guided blocks
/// (Faz 2a) play no sound and give no score. Nothing here is scored by the
/// choir. That it is all a draft is said once, at the top.
class ChoirExercisesTab extends StatelessWidget {
  const ChoirExercisesTab({super.key, required this.choirId});
  final String choirId;

  /// Existing screens the shared catalog does not list on their own: the
  /// voice side reaches them through its lessons (KORO-YIL-01 §10 step 2).
  static const _singleNote = 'single_note';
  static const _syncopation = 'syncopation';

  /// Catalog keys, guided blocks and pulse drills per group, in the order
  /// a session runs: get ready, voice, words, your part, ear, rhythm, cool
  /// down. Reading waits for staff rendering.
  static final _groups = <(String, List<Object>)>[
    (
      'prepare',
      [
        bodyBlock,
        ...practiceBlocksOf(BlockArea.prepare),
        'lib_breath',
        strawBlock,
        sirenBlock,
        'lib_warmup',
      ],
    ),
    ('voice', practiceBlocksOf(BlockArea.voice)),
    ('diction', practiceBlocksOf(BlockArea.diction)),
    ('part', practiceBlocksOf(BlockArea.part)),
    (
      'ear',
      [
        _singleNote,
        'koro_melody_echo',
        'koro_voices',
        'koro_melodic_dictation',
        'koro_wrong_note',
      ],
    ),
    (
      'rhythm',
      [
        'koro_rhythm_echo',
        'koro_clap',
        PulseDrill.attack,
        PulseDrill.count,
        PulseDrill.inner,
        'koro_rhythm_dictation',
        _syncopation,
        ...practiceBlocksOf(BlockArea.rhythm),
      ],
    ),
    ('cooldown', [coolDownBlock]),
  ];

  static IconData _blockIcon(GuidedBlock b) => switch (b.id) {
    _ when b.area == BlockArea.rhythm => Ic.timer,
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
      for (final e in exerciseEntries(context, part: part?.voice))
        if (e.key case ValueKey<String>(:final value)) value: e,
    };
    String title(String group) => switch (group) {
      'prepare' => text.exPrepare,
      'voice' => text.exVoice,
      'diction' => text.exDiction,
      'part' => text.exPart,
      'ear' => text.exEar,
      'rhythm' => text.exRhythm,
      _ => text.exCoolDown,
    };
    void push(Widget screen) => Navigator.of(
      context,
    ).push(MaterialPageRoute<Object?>(builder: (_) => screen));
    ExerciseRow blockRow(GuidedBlock b) => ExerciseRow(
      icon: _blockIcon(b),
      fill: TC.primarySoft,
      ink: TC.primary,
      title: text.blockTitle(b),
      subtitle: text.blockSub(b),
      onTap: () => push(GuidedBlockScreen(block: b)),
    );
    ExerciseRow partRow(ChoirPart p) => ExerciseRow(
      icon: Ic.micVocal,
      fill: TC.primarySoft,
      ink: TC.primary,
      title: text.blockTitle(partBlock(p)),
      subtitle: text.partLessonSub(partBlock(p).steps.length),
      onTap: () => push(PartLessonScreen(part: p, myPart: part)),
    );
    ExerciseRow plain(
      IconData icon,
      String title,
      String subtitle,
      VoidCallback onTap, {
      String? tag,
    }) => ExerciseRow(
      icon: icon,
      fill: TC.primarySoft,
      ink: TC.primary,
      title: title,
      subtitle: subtitle,
      tag: tag == null ? null : text.caps(tag),
      onTap: onTap,
    );
    ExerciseRow work(IconData icon, String title) => plain(
      icon,
      title,
      text.weekFromWork,
      () => push(ChoirWorkTab(choirId: choirId)),
    );
    // The one way from an exercise to its screen, shared by the groups and
    // the week card; null when it has none here.
    ExerciseRow? rowOf(Object item) => switch (item) {
      final GuidedBlock b => blockRow(b),
      final PulseDrill d => plain(
        d == PulseDrill.count ? Ic.hash : Ic.timer,
        pulseTitle(d),
        pulseSubtitle(d),
        () => push(ChoirPulseScreen(drill: d)),
        tag: d == PulseDrill.inner ? text.exExperimental : null,
      ),
      _singleNote => plain(
        Ic.micVocal,
        text.exSingleNote,
        text.exSingleNoteSub,
        () => pushExercise(
          context,
          SingNoteStationScreen(category: text.exEar),
          deviceOnly: true,
        ),
        tag: text.exExperimental,
      ),
      _syncopation => plain(
        Ic.pointer,
        text.exSyncopation,
        text.exSyncopationSub,
        () => push(
          RhythmImitationScreen(
            title: text.exSyncopation,
            patterns: [
              rhythmConceptPatterns.firstWhere(
                (p) => p.exercise.exercise.id == 'concept-syncopation',
              ),
            ],
            history: TrainerScope.read(context).history,
          ),
        ),
      ),
      'range' => plain(
        Ic.ruler,
        text.exRangeTitle,
        text.exRangeSub(part == null ? null : text.partName(part), range),
        () => openRangeTest(context),
        tag: text.exExperimental,
      ),
      'part' => part == null ? null : partRow(part),
      'work_ladder' => work(Ic.layers, text.weekLadder),
      'work_duet' => work(Ic.users, text.weekDuet),
      'work_self_duet' => work(Ic.users, text.weekSelfDuet),
      'work_record' => work(Ic.headphones, text.weekRecord),
      final String s when s.startsWith('clap_') => plain(
        Ic.hand,
        text.weekClap,
        '',
        () => push(ClapRhythmScreen(lessonRhythmId: s.substring(5))),
      ),
      final String s when s.startsWith('pulse_') => rowOf(
        PulseDrill.values.byName(s.substring(6)),
      ),
      _ when byKey[item] != null => ExerciseRow.entry(
        byKey[item]!,
        without: text.caps(text.exDraft),
      ),
      _ => switch (allGuidedBlocks.where((b) => b.id == item).firstOrNull) {
        final b? => blockRow(b),
        null => null,
      },
    };
    return ChoirPage(
      title: text.tabExercises,
      crumb: choir.name,
      subtitle: text.exSubtitle,
      children: [
        // Said once, first, for the whole tab (user decision 2026-12-22):
        // no DRAFT tag on every row. EXPERIMENTAL stays on its own rows,
        // and each exercise says it again on its own screen.
        Padding(
          key: const Key('choir_ex_draft_note'),
          padding: const EdgeInsets.only(top: 4, bottom: 4),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Icon(Ic.info, size: 18, color: TC.primary),
              const SizedBox(width: 8),
              Expanded(child: Text(text.exDraftNote, style: TT.small)),
            ],
          ),
        ),
        Caption(text.caps(text.weekCaption)),
        ChoirWeekCard(
          choirId: choirId,
          part: part,
          opener: plain(
            Ic.timer,
            text.weekOpener,
            text.weekOpenerSub(choirRoutines.first.minutes),
            () => push(
              ChoirRoutineScreen(routine: choirRoutines.first, part: part),
            ),
          ),
          rowFor: rowOf,
        ),
        const SizedBox(height: 18),
        Caption(text.caps(text.warmUpCaption)),
        for (final w in singerWarmUps)
          ExerciseRow(
            key: Key('choir_ex_${w.id}'),
            icon: Ic.audioLines,
            fill: TC.primarySoft,
            ink: TC.primary,
            title: text.warmUpTitle(w.minutes),
            subtitle: text.warmUpSub(w.steps.length),
            onTap: () => push(ChoirWarmUpScreen(warmUp: w, part: part)),
          ),
        const SizedBox(height: 8),
        Caption(text.caps(text.exRoutines)),
        for (final r in choirRoutines)
          ExerciseRow(
            key: Key('choir_ex_${r.id}'),
            icon: Ic.timer,
            fill: TC.primarySoft,
            ink: TC.primary,
            title: text.routineTitle(r.minutes),
            subtitle: text.routineSub(r.items.length),
            onTap: () => push(ChoirRoutineScreen(routine: r, part: part)),
          ),
        const SizedBox(height: 8),
        for (final (group, items) in _groups) ...[
          Caption(text.caps(title(group))),
          if (group == 'part') ...[
            KeyedSubtree(
              key: const Key('choir_ex_range'),
              child: rowOf('range')!,
            ),
            if (part != null)
              KeyedSubtree(
                key: Key('choir_ex_${partBlock(part).id}'),
                child: partRow(part),
              )
            else
              Padding(
                padding: const EdgeInsets.only(bottom: 10),
                child: Text(
                  text.exNoPart,
                  key: const Key('choir_ex_no_part'),
                  style: TT.small,
                ),
              ),
            // Women singing tenor work on both cards (KORO-YIL-01 §10/4).
            KeyedSubtree(
              key: const Key('choir_ex_other_parts'),
              child: plain(
                Ic.users,
                text.exOtherParts,
                text.exOtherPartsSub,
                () => push(
                  ChoirPage(
                    title: text.exOtherParts,
                    crumb: choir.name,
                    children: [
                      for (final p in ChoirPart.values)
                        if (p != part) ...[
                          Caption(text.caps(text.partName(p))),
                          KeyedSubtree(
                            key: Key('choir_ex_${partBlock(p).id}'),
                            child: partRow(p),
                          ),
                        ],
                    ],
                  ),
                ),
              ),
            ),
          ],
          for (final item in items)
            if (rowOf(item) case final row?)
              KeyedSubtree(
                key: Key(
                  'choir_ex_${switch (item) {
                    GuidedBlock(:final id) => id,
                    PulseDrill(:final name) => 'pulse_$name',
                    _ => item,
                  }}',
                ),
                child: row,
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
      ],
    );
  }
}
