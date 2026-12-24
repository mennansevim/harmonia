import 'package:flutter/material.dart';

import '../../app/ui/stage_tone.dart';
import '../../domain/lang.dart';
import '../app/scope.dart';
import '../state/trainer_store.dart';
import '../domain/phrase_lessons.dart';
import '../koro/clap_rhythm.dart';
import '../koro/exercise_catalog.dart';
import '../koro/melody_echo.dart';
import '../koro/melody_echo_levels.dart' show echoMelodyById;
import '../prepare/breath_screen.dart';
import '../prepare/stair_scene.dart' show StairScene;
import '../prepare/sung_pattern.dart' show SungPattern;
import '../ui/exercise_header.dart';
import '../ui/exercise_page.dart' show ExercisePage;
import '../ui/jelly_stage.dart';
import '../ui/kit.dart';

/// The phrase a lesson works towards, as a picture on its stage: the melody
/// it sings last. Nothing plays or listens here.
class _PhraseScene extends StatelessWidget {
  const _PhraseScene(this.lesson);
  final PhraseLesson lesson;

  @override
  Widget build(BuildContext context) {
    final id = lesson.steps
        .lastWhere((s) => s.kind == PhraseStepKind.echo)
        .contentId;
    final (_, melody) = echoMelodyById(id)!;
    return ExcludeSemantics(
      child: StairScene(
        pattern: SungPattern(
          id: melody.id,
          titleTr: '',
          titleEn: '',
          howTr: '',
          howEn: '',
          syllable: '',
          steps: melody.steps,
        ),
      ),
    );
  }
}

/// The three short phrase lessons (P4), each chosen on its own.
class PhraseLessonsScreen extends StatelessWidget {
  const PhraseLessonsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final store = TrainerScope.of(context).store;
    return ExercisePage(
      tone: StageTone.voice,
      header: ExerciseHeader(
        title: tr('Kısa cümle dersleri', 'Short phrase lessons'),
        category: tr('Ders · Ses', 'Lesson · Voice'),
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(16, 2, 16, 24),
        children: [
          JellyStage(
            fill: false,
            minScene: 170,
            titleLive: false,
            scene: _PhraseScene(phraseLessons.first),
            title: tr(
              'Bir kazanım, kısa bir cümle',
              'One aim, one short phrase',
            ),
            text: tr(
              'Perde, nefes ve ritim çalışmalarını kısa müzik cümlelerinde birleştir. Her ders tek oturumda biter.',
              'Bring pitch, breath and rhythm work together in short musical phrases. Each lesson fits one sitting.',
            ),
          ),
          const SizedBox(height: 12),
          for (final lesson in phraseLessons)
            Padding(
              padding: const EdgeInsets.only(bottom: 10),
              child: AppCard(
                key: Key('phrase_${lesson.id}'),
                onTap: () => Navigator.of(context).push(
                  MaterialPageRoute<void>(
                    builder: (_) => PhraseLessonScreen(lesson: lesson),
                  ),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(lesson.title, style: TT.title),
                    const SizedBox(height: 2),
                    Text(lesson.outcome, style: TT.small),
                    const SizedBox(height: 8),
                    Wrap(
                      spacing: 6,
                      runSpacing: 6,
                      children: [
                        Tag(
                          tr(
                            '${lesson.steps.length} ADIM',
                            '${lesson.steps.length} STEPS',
                          ),
                          color: StageTone.voice.of(dark: TC.isDark).ink,
                        ),
                        if (phraseLessonDoneDay(store.answers, lesson.id) !=
                            null)
                          Tag(
                            tr('YAPILDI', 'DONE'),
                            key: Key('phrase_done_${lesson.id}'),
                            color: TC.green,
                          ),
                      ],
                    ),
                  ],
                ),
              ),
            ),
          const SizedBox(height: 6),
          Text(
            tr(
              'Taslak içerik: dersler eğitimci onayı bekliyor. Mevcut ezgi, nefes ve ritim egzersizlerinden kuruldu; puan, XP veya seviye üretmez.',
              'Draft content: the lessons await educator approval. They are built from the existing melody, breath and rhythm exercises; they give no score, XP or level.',
            ),
            key: const Key('phrase_draft_note'),
            style: TT.small,
            textAlign: TextAlign.center,
          ),
        ],
      ),
    );
  }
}

/// One phrase lesson: its aim, the success condition, and the steps, each
/// opening an existing exercise with fixed content. Steps can be taken in
/// any order; "back to the phrase" reopens the return step.
class PhraseLessonScreen extends StatefulWidget {
  const PhraseLessonScreen({super.key, required this.lesson});
  final PhraseLesson lesson;
  @override
  State<PhraseLessonScreen> createState() => _PhraseLessonScreenState();
}

class _PhraseLessonScreenState extends State<PhraseLessonScreen> {
  late final List<bool> _done = List.filled(widget.lesson.steps.length, false);

  int get _next => _done.indexOf(false);

  void _markDone(int i) {
    if (!mounted || _done[i]) return;
    setState(() => _done[i] = true);
    if (_next < 0) {
      final store = TrainerScope.read(context).store;
      markPhraseLessonDone(store.answers, widget.lesson.id, dayKey(store.now));
      store.save();
    }
  }

  Future<void> _open(int i) async {
    final step = widget.lesson.steps[i];
    void done() => _markDone(i);
    switch (step.kind) {
      case PhraseStepKind.breath:
        final finished = await Navigator.of(context).push<bool>(
          MaterialPageRoute(
            builder: (_) => BreathScreen(
              totalSeconds: step.breathSeconds,
              stepLabel: step.title,
              lessonNext: false,
              countsForToday: false,
            ),
          ),
        );
        if (finished == true) done();
      case PhraseStepKind.echo || PhraseStepKind.drill:
        pushExercise(
          context,
          MelodyEchoScreen(
            lessonMelodyId: step.contentId,
            drillFirst: step.kind == PhraseStepKind.drill,
            onRoundFinished: done,
          ),
          deviceOnly: true,
        );
      case PhraseStepKind.clap:
        pushExercise(
          context,
          ClapRhythmScreen(
            lessonRhythmId: step.contentId,
            onRoundFinished: done,
          ),
        );
    }
  }

  @override
  Widget build(BuildContext context) {
    final lesson = widget.lesson;
    final next = _next;
    final doneCount = _done.where((d) => d).length;
    final store = TrainerScope.of(context).store;
    final tone = store.koroRange != null
        ? tr(
            'Ezgiler ölçtüğün ses aralığına yerleşir.',
            'The melodies sit in the range you measured.',
          )
        : tr(
            'Ses aralığını ölçmediğin için ezgiler sesine göre varsayılan bir tonda çalar. Aralık testini yaparsan sana taşınır; ezgi ekranında oktavını da değiştirebilirsin.',
            'Your range is not measured, so the melodies play in a default key for your voice. Take the range test to move them to you; the melody screen can also move them by an octave.',
          );
    final stage = StageTone.voice.of(dark: TC.isDark);
    return ExercisePage(
      tone: StageTone.voice,
      header: ExerciseHeader(
        title: lesson.title,
        category: tr('Kısa cümle dersi', 'Short phrase lesson'),
        progress: doneCount / lesson.steps.length,
        counter: '$doneCount / ${lesson.steps.length}',
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(16, 2, 16, 16),
        children: [
          JellyStage(
            fill: false,
            minScene: 150,
            titleSize: stageTitleSize(context, [lesson.outcome], most: 21),
            titleLive: false,
            title: lesson.outcome,
            text: lesson.success,
            scene: _PhraseScene(lesson),
          ),
          const SizedBox(height: 10),
          Text(tone, key: const Key('phrase_tone'), style: TT.small),
          const SizedBox(height: 12),
          for (final (i, step) in lesson.steps.indexed)
            Padding(
              padding: const EdgeInsets.only(bottom: 10),
              child: AppCard(
                key: Key('phrase_step_$i'),
                border: i == next ? stage.ink : TC.line,
                color: i == next ? stage.soft : TC.card,
                onTap: () => _open(i),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    SizedBox(width: 26, child: Text('${i + 1}', style: TT.h2)),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(step.title, style: TT.title),
                          const SizedBox(height: 2),
                          Text(step.cue, style: TT.small),
                          const SizedBox(height: 8),
                          Tag(
                            _done[i]
                                ? tr('YAPILDI', 'DONE')
                                : i == next
                                ? tr('SIRADAKİ', 'NEXT')
                                : tr('BEKLİYOR', 'WAITING'),
                            key: Key('phrase_step_state_$i'),
                            color: _done[i]
                                ? TC.green
                                : i == next
                                ? stage.ink
                                : TC.muted,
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
      pinned: [
        Padding(
          padding: const EdgeInsets.fromLTRB(20, 0, 20, 16),
          child: Column(
            children: [
              BigButton(
                key: const Key('phrase_go'),
                label: next < 0
                    ? tr('Dersi bitir', 'Finish the lesson')
                    : tr('Sıradaki adım', 'Next step'),
                icon: next < 0 ? Ic.check : Ic.play,
                onPressed: next < 0
                    ? () => Navigator.of(context).pop()
                    : () => _open(next),
              ),
              if (doneCount > 0)
                TextLink(
                  tr('Cümleye dön', 'Back to the phrase'),
                  key: const Key('phrase_return'),
                  onTap: () => _open(lesson.returnStep),
                ),
            ],
          ),
        ),
      ],
    );
  }
}
