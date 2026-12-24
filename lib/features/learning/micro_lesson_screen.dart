import 'package:flutter/material.dart';

import '../../domain/learning/micro_lesson.dart';
import '../../domain/learning/skill_graph.dart';
import '../../domain/lang.dart';
import '../../trainer/ui/exercise_header.dart';
import '../../trainer/ui/exercise_page.dart';
import '../../trainer/ui/kit.dart';
import '../../trainer/ui/result_stage.dart';

/// Text draft reader only. No recorder/player, completion marker or history.
class MicroLessonScreen extends StatelessWidget {
  const MicroLessonScreen({super.key, required this.lesson});
  final MicroLesson lesson;

  @override
  Widget build(BuildContext context) => ExercisePage(
    tone: _tone,
    header: ExerciseHeader(
      category: lesson.dimension == SkillDimension.perception
          ? tr('Hedef boyutu: Algı', 'Target dimension: Perception')
          : tr('Hedef boyutu: Üretim', 'Target dimension: Production'),
      title: tr('Mikroders', 'Micro-lesson'),
      backKey: const Key('lesson_close'),
      backLabel: tr('Mikroders okumasını kapat', 'Close the micro-lesson'),
      chips: [
        ExerciseChip(
          tr(
            'Metin taslağı • Eğitimci onayı bekliyor',
            'Draft text • Awaiting educator approval',
          ),
          key: const Key('lesson_review_notice'),
          warn: true,
        ),
      ],
    ),
    body: SingleChildScrollView(
      padding: const EdgeInsets.fromLTRB(20, 4, 20, 16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Semantics(header: true, child: Text(lesson.title, style: TT.h2)),
          const SizedBox(height: 8),
          Text(lesson.objective, style: TT.body),
          const SizedBox(height: 8),
          Text(
            tr(
              'Yalnız metin okuma. Ses, mikrofon, puan ve ilerleme kaydı yok. Okumak, öğrenme kanıtı değildir.',
              'Reading only. No sound, microphone, score or progress record. Reading is not proof of learning.',
            ),
            key: const Key('lesson_no_mastery_notice'),
            style: TT.small,
          ),
          Material(
            type: MaterialType.transparency,
            child: ExpansionTile(
              key: const Key('lesson_content_info'),
              tilePadding: EdgeInsets.zero,
              shape: const Border(),
              iconColor: TC.body,
              collapsedIconColor: TC.body,
              title: Text(tr('Ders bilgisi', 'Lesson info'), style: TT.title),
              expandedCrossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  tr(
                    'İçerik sürümü: ${lesson.contentVersion}',
                    'Content version: ${lesson.contentVersion}',
                  ),
                  style: TT.small,
                ),
                const SizedBox(height: 4),
                Text(
                  tr(
                    'Ses örnekleri ve eğitimci onayı doğrulanmadan çalışmalar açılmaz. Bu metin bir sınav veya tamamlanmış ders değildir.',
                    'Exercises stay closed until sound examples and educator approval are verified. This text is not an exam or a completed lesson.',
                  ),
                  style: TT.small,
                ),
                const SizedBox(height: 8),
              ],
            ),
          ),
          for (final step in lesson.steps) ...[
            const SizedBox(height: 10),
            AppCard(
              key: Key('lesson_phase_${step.phase.name}'),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Semantics(
                    header: true,
                    child: Text(
                      '${step.phase.index + 1}. ${_phaseTitle(step.phase)}',
                      style: TT.title.copyWith(color: familyTint(_tone).$2),
                    ),
                  ),
                  const SizedBox(height: 6),
                  Text(step.instruction, style: TT.body),
                  if (step.phase != LessonPhase.explanation) ...[
                    const SizedBox(height: 8),
                    Text(
                      step.awaitsExamples
                          ? tr(
                              'Ses örnekleri henüz eklenmedi.',
                              'Sound examples have not been added yet.',
                            )
                          : tr(
                              'Örnek kimlikleri tanımlı; sesler ve eğitimci onayı doğrulanmadı.',
                              'Example IDs are defined; the sounds and educator approval are not verified.',
                            ),
                      style: TT.small,
                    ),
                    const SizedBox(height: 10),
                    SoftButton(
                      key: Key('lesson_practice_${step.phase.name}'),
                      label: tr(
                        'Çalışma henüz açılamıyor',
                        'The exercise cannot open yet',
                      ),
                      onPressed: null,
                    ),
                  ],
                ],
              ),
            ),
          ],
        ],
      ),
    ),
    pinned: [
      StageActions([
        SoftButton(
          key: const Key('lesson_reader_back'),
          label: tr('Geri dön', 'Go back'),
          onPressed: () => Navigator.of(context).maybePop(),
        ),
      ]),
    ],
  );

  /// The family of the exercise the lesson talks about.
  StageTone get _tone => switch (lesson.skillId) {
    'pulse-tap' => StageTone.rhythm,
    'tonic-degree' => StageTone.distance,
    _ => StageTone.direction,
  };
}

String _phaseTitle(LessonPhase phase) => switch (phase) {
  LessonPhase.explanation => tr('Kavramı anla', 'Understand the idea'),
  LessonPhase.contrast => tr('Örnekleri karşılaştır', 'Compare examples'),
  LessonPhase.guidedPractice => tr('Destekli çalış', 'Practise with support'),
  LessonPhase.independentCheck => tr(
    'Yeni örnekle kontrol et',
    'Check with a new example',
  ),
  LessonPhase.delayedCheck => tr(
    'Daha sonra yeniden kontrol et',
    'Check again later',
  ),
};
