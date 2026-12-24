import 'package:flutter/material.dart';

import '../../domain/content/rhythm_patterns.dart';
import '../../domain/lang.dart';
import '../../domain/perception/famous_tunes.dart';
import '../../features/rhythm_imitation/rhythm_imitation_screen.dart';
import '../app/scope.dart';
import '../domain/curriculum.dart';
import '../domain/music.dart';
import '../domain/pro_plan.dart';
import '../domain/trainers.dart';
import '../exam/mock_exam_screen.dart';
import '../home/home_shell.dart' show focusTrainer, lessonShare;
import '../learn/lesson_flow.dart';
import '../learn/review_cards.dart';
import '../learn/skill_screen.dart';
import '../prepare/breath_screen.dart';
import '../prepare/warm_up_screen.dart';
import '../settings/premium_sheet.dart';
import '../state/trainer_store.dart';
import '../learn/phrase_lesson_screen.dart';
import '../ui/kit.dart';
import 'clap_rhythm.dart';
import 'dictation.dart';
import 'melody_echo.dart';
import 'range_test.dart';
import 'voice_count.dart';
import 'wrong_note_screen.dart';

/// The one exercise catalog behind the Exercises tab ([KoroHub]) and the
/// ten design studies (`exercise_designs/`): the same entries, keys, status
/// tags and destinations, so a layout can never drift from what the tab
/// really opens.

/// The main areas of the library (user decision 2026-11-15). The choir has
/// its own app mode and is not listed here. Ear first (STRAT-04 design 2).
enum ExerciseArea { all, ear, rhythm, voice, exam }

extension ExerciseAreaLabel on ExerciseArea {
  String get label => switch (this) {
    ExerciseArea.all => tr('Tümü', 'All'),
    ExerciseArea.ear => tr('Kulak', 'Ear'),
    ExerciseArea.rhythm => tr('Ritim', 'Rhythm'),
    ExerciseArea.voice => tr('Ses', 'Voice'),
    ExerciseArea.exam => tr('Sınav', 'Exam'),
  };
}

class ExerciseEntry {
  const ExerciseEntry({
    this.key,
    required this.category,
    required this.icon,
    required this.title,
    required this.subtitle,
    required this.onTap,
    this.tag,
    this.progress,
    this.skill,
    this.tone,
    this.lab = false,
    this.game = false,
  });
  final Key? key;
  final ExerciseArea category;
  final IconData icon;
  final String title;
  final String subtitle;
  final VoidCallback onTap;

  /// Status label (DENEYSEL, TASLAK …); null for measured lesson paths.
  final String? tag;

  /// Lesson-path completion; only ear-training paths have one.
  final double? progress;

  /// A lesson path: drawn as a coloured tile in the skill grid.
  final TrainerKind? skill;

  /// The exercise's family where it is not its [category]'s own.
  final StageTone? tone;

  /// Tagged DENEYSEL or TASLAK: listed under "Deneme aşamasında"
  /// heading, its tag kept (ENVATO-ADAPT-01).
  final bool lab;

  /// A short game: offered first in its area.
  final bool game;

  /// Practice work that is not finished yet (has a status tag, no path).
  bool get unfinished => tag != null && skill == null;
}

/// Opens an exercise screen. Device-only work does not open in widget tests
/// or previews without live audio.
void pushExercise(
  BuildContext context,
  Widget screen, {
  bool deviceOnly = false,
}) {
  final scope = TrainerScope.of(context);
  if (!scope.liveAudio && deviceOnly) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          tr(
            'Bu çalışma yalnız cihazda açılır.',
            'This exercise opens on a device only.',
          ),
        ),
      ),
    );
    return;
  }
  Navigator.of(context).push(MaterialPageRoute<void>(builder: (_) => screen));
}

/// Every exercise of the library, in the tab's order. [part] is the choir
/// part to sing in when a choir opens them.
List<ExerciseEntry> exerciseEntries(BuildContext context, {VoicePart? part}) {
  final scope = TrainerScope.of(context);
  final store = scope.store;
  void push(Widget screen, {bool deviceOnly = false}) =>
      pushExercise(context, screen, deviceOnly: deviceOnly);
  final focus = focusTrainer(store);
  final experimental = tr('DENEYSEL', 'EXPERIMENTAL');
  final draft = tr('TASLAK', 'DRAFT');
  return [
    ExerciseEntry(
      key: const Key('lib_breath'),
      category: ExerciseArea.voice,
      icon: Ic.lungs,
      title: tr('Nefes', 'Breath'),
      subtitle: tr('2 dk · mikrofonsuz', '2 min · no microphone'),
      onTap: () => push(const BreathScreen()),
    ),
    ExerciseEntry(
      key: const Key('lib_warmup'),
      category: ExerciseArea.voice,
      icon: Ic.music2,
      title: tr('Ses ısınması', 'Vocal warm-up'),
      subtitle: tr('3 kalıp · mikrofonsuz', '3 patterns · no microphone'),
      tag: draft,
      lab: true,
      onTap: () => push(WarmUpScreen(part: part)),
    ),
    for (final kind in TrainerKind.values)
      ExerciseEntry(
        key: Key('skill_${kind.id}'),
        category: ExerciseArea.ear,
        icon: trainerIcon(kind),
        title: kind.shortTitle,
        // The lesson Today would open next is named on its own path, so
        // "pick up where you left" needs no row of its own (ENVATO-ADAPT-01).
        subtitle: switch (kind == focus ? store.nextNode(kind) : null) {
          final next? => tr(
            '${store.completedCount(kind)} / '
                '${trainerPaths[kind]!.lessonCount} ders · '
                'Sıradaki: ${next.title}',
            '${store.completedCount(kind)} / '
                '${trainerPaths[kind]!.lessonCount} lessons · '
                'Next: ${next.title}',
          ),
          null => tr(
            '${store.completedCount(kind)} / '
                '${trainerPaths[kind]!.lessonCount} ders · '
                '${lessonShare(store, kind)}',
            '${store.completedCount(kind)} / '
                '${trainerPaths[kind]!.lessonCount} lessons · '
                '${lessonShare(store, kind)}',
          ),
        },
        progress: store.mastery(kind),
        skill: kind,
        onTap: () => openSkill(context, kind),
      ),
    // The standalone "Dinle ve söyle" lab entry is gone: the pitch lessons'
    // "Söyle" step does the same in the design language, with the target
    // moved into the learner's range. The mock exam keeps its own station.
    ExerciseEntry(
      key: const Key('koro_melody_echo'),
      category: ExerciseArea.voice,
      icon: Ic.music2,
      title: tr('Ezgi tekrarı', 'Melody echo'),
      subtitle: tr('Dinle, söyle, karşılaştır', 'Listen, sing, compare'),
      tag: experimental,
      lab: true,
      onTap: () => push(MelodyEchoScreen(part: part), deviceOnly: true),
    ),
    ExerciseEntry(
      key: const Key('koro_rhythm_echo'),
      category: ExerciseArea.rhythm,
      icon: Ic.pointer,
      title: tr('Ritim tekrarı', 'Rhythm echo'),
      subtitle: tr('Dokunarak tekrar et', 'Tap it back'),
      tag: draft,
      lab: true,
      onTap: () => push(
        RhythmImitationScreen(
          history: scope.history,
          passPercent: store.passPercent,
          initialPatternId:
              rhythmLadderPatterns[store.rhythmEchoLevel.clamp(
                    0,
                    store.playableRhythmLevel,
                  )]
                  .exercise
                  .exercise
                  .id,
          onLevelPassed: (index) {
            if (index + 1 > store.rhythmEchoLevel &&
                index + 1 < rhythmLadderPatterns.length) {
              store.rhythmEchoLevel = index + 1;
              store.save();
            }
          },
        ),
        deviceOnly: true,
      ),
    ),
    ExerciseEntry(
      key: const Key('lib_phrase_lessons'),
      category: ExerciseArea.exam,
      icon: Ic.music2,
      title: tr('Kısa cümle dersleri', 'Short phrase lessons'),
      subtitle: tr(
        '3 ders · çıkış-iniş, nefes, ritim',
        '3 lessons · up-down, breath, rhythm',
      ),
      tag: draft,
      lab: true,
      onTap: () => push(const PhraseLessonsScreen()),
    ),
    ExerciseEntry(
      key: const Key('koro_clap'),
      category: ExerciseArea.rhythm,
      icon: Ic.hand,
      title: tr('Alkışla ritim', 'Clap the rhythm'),
      subtitle: tr('Aksak ritimler dahil', 'Odd metres included'),
      tag: draft,
      lab: true,
      onTap: () => push(const ClapRhythmScreen()),
    ),
    ExerciseEntry(
      key: const Key('koro_melodic_dictation'),
      category: ExerciseArea.ear,
      tone: StageTone.writing,
      icon: Ic.music2,
      title: tr('Ezgi diktesi', 'Melodic dictation'),
      subtitle: tr('Notaları klavyeden seç', 'Tap the notes'),
      tag: draft,
      lab: true,
      onTap: () => push(const MelodicDictationScreen()),
    ),
    ExerciseEntry(
      key: const Key('koro_rhythm_dictation'),
      category: ExerciseArea.rhythm,
      icon: Ic.penLine,
      title: tr('Ritim diktesi', 'Rhythmic dictation'),
      subtitle: tr('Üç çizimden seç', 'Pick one of three'),
      tag: draft,
      lab: true,
      onTap: () => push(const RhythmDictationScreen()),
    ),
    ExerciseEntry(
      key: const Key('koro_wrong_note'),
      category: ExerciseArea.ear,
      tone: StageTone.writing,
      icon: Ic.crosshair,
      title: tr('Yanlış notayı bul', 'Find the wrong note'),
      subtitle: tr(
        '${famousTunes.length} bilinen ezgi · mikrofonsuz',
        '${famousTunes.length} well-known tunes · no microphone',
      ),
      game: true,
      onTap: () => push(const WrongNoteScreen()),
    ),
    ExerciseEntry(
      key: const Key('koro_voices'),
      category: ExerciseArea.ear,
      icon: Ic.layers,
      title: tr('Kaç ses duyuyorsun?', 'How many voices do you hear?'),
      subtitle: tr('2, 3 ya da 4 ses', '2, 3 or 4 parts'),
      tag: tr('DİNLEME', 'LISTENING'),
      game: true,
      onTap: () => push(const VoiceCountScreen()),
    ),
  ];
}

/// The learner's last measured range ("Do3 – Sol4"), or null.
String? rangeLabel(TrainerStore store) {
  final range = store.koroRange?.split('-').map(int.tryParse).toList();
  return range != null && range.length == 2 && range.every((m) => m != null)
      ? '${PitchClass.midiName(range[0]!, store.notation)} – '
            '${PitchClass.midiName(range[1]!, store.notation)}'
      : null;
}

/// The mock exam card's tap: the Premium sheet while it is locked.
void openMockExam(BuildContext context) {
  final store = TrainerScope.of(context).store;
  if (store.isFeatureLocked(ProFeature.mockExam)) {
    showPremiumSheet(context, lead: ProFeature.mockExam, source: 'mock_exam');
  } else {
    pushExercise(context, const MockExamScreen());
  }
}

void openRangeTest(BuildContext context) =>
    pushExercise(context, const RangeTestScreen());

Future<void> openReview(BuildContext context) => Navigator.of(
  context,
).push<void>(MaterialPageRoute(builder: (_) => const ReviewSession()));

/// The lesson to go on with: the skill the Today route would pick.
class ContinueInfo {
  ContinueInfo._(this.kind, this.next, this.done, this.total, this.share);

  factory ContinueInfo.of(TrainerStore store) {
    final kind = focusTrainer(store);
    return ContinueInfo._(
      kind,
      store.nextNode(kind),
      store.completedCount(kind),
      trainerPaths[kind]!.lessonCount,
      lessonShare(store, kind),
    );
  }

  final TrainerKind kind;
  final LessonNode? next;
  final int done;
  final int total;
  final String share;

  int? get stage => next == null ? null : ProPlan.lessonStage(next!) + 1;
  double get fraction => total == 0 ? 0 : done / total;

  String get title =>
      next == null ? kind.shortTitle : '${kind.shortTitle} · ${next!.title}';

  String get detail => stage == null
      ? tr(
          '$done / $total ders · tamamlandı',
          '$done / $total lessons · finished',
        )
      : tr(
          '$done / $total ders · $share · Basamak $stage',
          '$done / $total lessons · $share · Stage $stage',
        );

  String get action => next == null
      ? tr('Beceriyi aç', 'Open the skill')
      : tr('Derse devam et', 'Continue the lesson');

  Future<void> open(BuildContext context) async {
    if (next == null) {
      await openSkill(context, kind);
    } else {
      await Navigator.of(
        context,
      ).push<bool>(MaterialPageRoute(builder: (_) => LessonFlow(node: next!)));
    }
  }
}

/// Shown under any list that holds unfinished work.
String get draftNoteText => tr(
  'DENEYSEL ve TASLAK etiketli çalışmalar henüz bitmedi: mikrofon ölçümleri '
      'deneyseldir, sonuçları puan ya da sınav notu değildir.',
  'Work tagged EXPERIMENTAL or DRAFT is not finished yet: microphone '
      'measurements are experimental, their results are not scores or exam '
      'marks.',
);
