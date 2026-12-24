import 'package:flutter/material.dart';

import '../choir/app/choir_warm_up_screen.dart';
import '../choir/app/guided_block_screen.dart';
import '../choir/app/part_lesson_screen.dart';
import '../choir/app/rehearsal_warm_up_screen.dart';
import '../choir/domain/choir.dart';
import '../choir/domain/choir_warm_ups.dart';
import '../choir/domain/guided_blocks.dart';
import '../choir/domain/guided_practice_blocks.dart';
import '../domain/content/rhythm_patterns.dart';
import '../domain/lang.dart';
import '../domain/perception/famous_tunes.dart';
import '../features/rhythm_imitation/rhythm_imitation_screen.dart';
import '../trainer/app/scope.dart';
import '../trainer/domain/curriculum.dart';
import '../trainer/domain/learning_package.dart';
import '../trainer/domain/phrase_lessons.dart';
import '../trainer/domain/trainers.dart';
import '../trainer/exam/mock_exam_screen.dart';
import '../trainer/koro/clap_rhythm.dart';
import '../trainer/koro/dictation.dart';
import '../trainer/koro/melody_echo.dart';
import '../trainer/koro/melody_echo_levels.dart';
import '../trainer/koro/range_test.dart';
import '../trainer/koro/voice_count.dart';
import '../trainer/koro/wrong_note_screen.dart';
import '../trainer/learn/lesson_flow.dart';
import '../trainer/learn/package_flow.dart';
import '../trainer/learn/phrase_lesson_screen.dart';
import '../trainer/prepare/breath_screen.dart';
import '../trainer/prepare/mic_check_screen.dart';
import '../trainer/prepare/warm_up_screen.dart';

/// Teacher review dashboard (REVIEW-01): every training screen of the app
/// as one flat list, each row opening the real screen. The list is derived
/// from the same data the app uses (programme levels, skill paths, echo
/// levels, clap and rhythm ladders), never written out by hand, so a new
/// step shows up here without an edit.
///
/// A teacher's order and notes are a proposal kept next to this list
/// ([ReviewNotes]); they never change the curriculum.

/// What the learner does on the screen: listen and tap, or use the mic.
enum ReviewInput { screen, microphone, none }

/// A section heading of the flat list (the programme's packages, the skill
/// paths, the library …).
class ReviewGroup {
  const ReviewGroup(this.id, this.title);
  final String id;
  final String title;
}

class ReviewItem {
  const ReviewItem({
    required this.id,
    required this.group,
    required this.path,
    required this.title,
    required this.subtitle,
    required this.kind,
    required this.input,
    required this.open,
    this.parts = const [],
  });

  /// Stable id: the app's own step / node / melody id with a prefix, so a
  /// note stays on its step whatever the order is.
  final String id;
  final ReviewGroup group;

  /// Where the step sits in the app ("Seviye 3 · Adım 2").
  final String path;
  final String title;
  final String subtitle;

  /// Short type label ("Uygulama", "Kontrol", "Ders" …).
  final String kind;
  final ReviewInput input;

  /// Builds the real screen. Called inside the phone frame's navigator.
  final WidgetBuilder open;

  /// A level check's parts, each openable on its own.
  final List<ReviewPart> parts;
}

class ReviewPart {
  const ReviewPart(this.title, this.input, this.open);
  final String title;
  final ReviewInput input;
  final WidgetBuilder open;
}

/// A screen of the app that the dashboard does not open, with the reason.
class ReviewExclusion {
  const ReviewExclusion(this.title, this.reason);
  final String title;
  final String reason;
}

ReviewInput _inputOf(PackageTask task) => switch (task.kind) {
  PackageTaskKind.sing => ReviewInput.microphone,
  // Rhythm echo is tapped on the screen; nothing is measured by the mic.
  _ => ReviewInput.screen,
};

String _taskKindLabel(PackageTaskKind kind) => switch (kind) {
  PackageTaskKind.pitchPair => tr('Tiz / pes', 'Higher / lower'),
  PackageTaskKind.contour => tr('Ezgi yönü', 'Contour'),
  PackageTaskKind.rhythm => tr('Ritim tekrarı', 'Rhythm echo'),
  PackageTaskKind.stepSize => tr('Aralık', 'Interval'),
  PackageTaskKind.scaleDegree => tr('Derece', 'Degree'),
  PackageTaskKind.scaleChoice => tr('Dizi', 'Scale'),
  PackageTaskKind.melodicDictation => tr('Ezgi diktesi', 'Melodic dictation'),
  PackageTaskKind.rhythmDictation => tr('Ritim diktesi', 'Rhythm dictation'),
  PackageTaskKind.mixed => tr('Karma', 'Mixed'),
  PackageTaskKind.sing => tr('Söyleme', 'Singing'),
  PackageTaskKind.meterChoice => tr('Ölçü', 'Metre'),
};

/// [text] with the tags it does not already say ("Puansız, isteğe bağlı"
/// already covers both).
String _withTags(String text, List<String> tags) {
  final lower = text.toLowerCase();
  final missing = [
    for (final t in tags)
      if (!lower.contains(t.toLowerCase()) &&
          !(t == tr('puanlanmaz', 'unscored') &&
              lower.contains(tr('puansız', 'unscored'))))
        t,
  ];
  return [text, ...missing].join(' · ');
}

Widget _taskPage(BuildContext context, PackageTask task, String title) =>
    packageExercise(
      task,
      title: title,
      history: TrainerScope.read(context).history ?? fallbackPackageHistory,
    );

String _nodeKindLabel(NodeKind kind) => switch (kind) {
  NodeKind.intro => tr('Giriş', 'Intro'),
  NodeKind.lesson => tr('Ders', 'Lesson'),
  NodeKind.checkpoint => tr('Ara sınav', 'Checkpoint'),
  NodeKind.finalExam => tr('Final', 'Final'),
};

/// Every reviewable screen, in the app's own order.
List<ReviewItem> buildReviewCatalog() {
  final items = <ReviewItem>[];

  // 1. Before the lessons: microphone, range, breath, warm-up.
  final prep = ReviewGroup('prep', tr('Hazırlık', 'Preparation'));
  items.addAll([
    ReviewItem(
      id: 'prep.mic-check',
      group: prep,
      path: tr('Hazırlık', 'Preparation'),
      title: tr('Mikrofon kontrolü', 'Microphone check'),
      subtitle: tr(
        'Ortam sesi ve mikrofon seviyesi',
        'Room noise and microphone level',
      ),
      kind: tr('Kontrol', 'Check'),
      input: ReviewInput.microphone,
      open: (_) => const MicCheckScreen(),
    ),
    ReviewItem(
      id: 'prep.range-test',
      group: prep,
      path: tr('Hazırlık', 'Preparation'),
      title: tr('Ses aralığı testi', 'Range test'),
      subtitle: tr(
        'Söyleme adımları bu aralığı kullanır',
        'The singing steps use this range',
      ),
      kind: tr('Test', 'Test'),
      input: ReviewInput.microphone,
      open: (_) => const RangeTestScreen(),
    ),
    ReviewItem(
      id: 'prep.breath',
      group: prep,
      path: tr('Hazırlık', 'Preparation'),
      title: tr('Nefes', 'Breath'),
      subtitle: tr('2 dk · mikrofonsuz', '2 min · no microphone'),
      kind: tr('Rehber', 'Guide'),
      input: ReviewInput.none,
      open: (_) => const BreathScreen(),
    ),
    ReviewItem(
      id: 'prep.warm-up',
      group: prep,
      path: tr('Hazırlık', 'Preparation'),
      title: tr('Ses ısınması', 'Vocal warm-up'),
      subtitle: tr('3 kalıp · mikrofonsuz', '3 patterns · no microphone'),
      kind: tr('Rehber', 'Guide'),
      input: ReviewInput.none,
      open: (_) => const WarmUpScreen(),
    ),
  ]);

  // 2. The levelled programme: package → level → step, check last.
  for (final package in learningPackages) {
    final group = ReviewGroup('pkg.${package.id}', package.title);
    for (final level in package.levels) {
      var n = 0;
      for (final step in level.steps) {
        final where = tr('Seviye ${level.number}', 'Level ${level.number}');
        if (step.isCheck) {
          items.add(_checkItem(package, level, step, group, where));
          continue;
        }
        n++;
        final task = step.task!;
        items.add(
          ReviewItem(
            id: 'step.${step.id}',
            group: group,
            path: tr('$where · Adım $n', '$where · Step $n'),
            title: step.title,
            subtitle: _withTags(step.subtitle, [
              if (step.optional) tr('isteğe bağlı', 'optional'),
              if (task.kind == PackageTaskKind.sing)
                tr('puanlanmaz', 'unscored'),
            ]),
            kind: _taskKindLabel(task.kind),
            input: _inputOf(task),
            open: (context) => packageStepPage(package, step),
          ),
        );
      }
      // The consolidation re-check: the same parts, 7 days after passing.
      final firm = consolidationOf(level);
      items.add(
        _checkItem(
          package,
          level,
          firm,
          group,
          tr('Seviye ${level.number}', 'Level ${level.number}'),
          consolidation: true,
        ),
      );
    }
  }

  // 3. The skill paths (Nota, Aralık, Akor, Dizi, Akor yürüyüşü).
  for (final kind in TrainerKind.values) {
    final path = trainerPaths[kind]!;
    final group = ReviewGroup('path.${kind.id}', kind.title);
    for (final (i, node) in path.nodes.indexed) {
      items.add(
        ReviewItem(
          id: 'node.${kind.id}.${node.id}',
          group: group,
          path: tr(
            'Basamak ${path.stageOf(node.id)} · ${i + 1}/${path.lessonCount}',
            'Stage ${path.stageOf(node.id)} · ${i + 1}/${path.lessonCount}',
          ),
          title: node.title,
          subtitle: node.subtitle,
          kind: _nodeKindLabel(node.kind),
          // Note lessons have a "Söyle" step; the rest are listen-and-tap.
          input: kind == TrainerKind.pitch && !node.isGate
              ? ReviewInput.microphone
              : ReviewInput.screen,
          open: (_) => LessonFlow(node: node),
        ),
      );
    }
  }

  // 4. Melody echo: every melody of every level.
  final echo = ReviewGroup('echo', tr('Ezgi tekrarı', 'Melody echo'));
  for (final (li, level) in echoLevels.indexed) {
    for (final melody in level.melodies) {
      items.add(
        ReviewItem(
          id: 'echo.${melody.id}',
          group: echo,
          path: tr(
            'Seviye ${li + 1} · ${level.title}',
            'Level ${li + 1} · ${level.title}',
          ),
          title: melody.name,
          subtitle: tr(
            '${melody.steps.length} ses · dinle, söyle, karşılaştır',
            '${melody.steps.length} notes · listen, sing, compare',
          ),
          kind: tr('Ezgi', 'Melody'),
          input: ReviewInput.microphone,
          open: (_) => MelodyEchoScreen(lessonMelodyId: melody.id),
        ),
      );
    }
  }

  // 5. Rhythm: the tap-back ladder and the clap ladder.
  final rhythm = ReviewGroup('rhythm', tr('Ritim', 'Rhythm'));
  for (final (i, p) in rhythmLadderPatterns.indexed) {
    final id = p.exercise.exercise.id;
    items.add(
      ReviewItem(
        id: 'rhythm-echo.$id',
        group: rhythm,
        path: tr(
          'Ritim tekrarı · Seviye ${i + 1}',
          'Rhythm echo · Level ${i + 1}',
        ),
        title: p.title,
        subtitle: p.description,
        kind: tr('Dokunarak', 'Tap'),
        input: ReviewInput.screen,
        open: (context) => RhythmImitationScreen(
          history: TrainerScope.read(context).history,
          initialPatternId: id,
        ),
      ),
    );
  }
  for (final (i, r) in clapLadder.indexed) {
    items.add(
      ReviewItem(
        id: 'clap.${r.id}',
        group: rhythm,
        path: tr('Alkışla ritim · Seviye ${i + 1}', 'Clap · Level ${i + 1}'),
        title: r.title,
        subtitle: tr(
          '${r.beats.length} vuruş · ${r.bpm.round()} BPM',
          '${r.beats.length} beats · ${r.bpm.round()} BPM',
        ),
        kind: tr('Alkış', 'Clap'),
        input: ReviewInput.microphone,
        open: (_) => ClapRhythmScreen(lessonRhythmId: r.id),
      ),
    );
  }

  // 6. The rest of the library.
  final library = ReviewGroup('library', tr('Kütüphane', 'Library'));
  final lib = tr('Kütüphane', 'Library');
  items.addAll([
    for (final lesson in phraseLessons)
      ReviewItem(
        id: 'phrase.${lesson.id}',
        group: library,
        path: tr('Kısa cümle dersleri', 'Short phrase lessons'),
        title: lesson.title,
        subtitle: tr(
          '${lesson.steps.length} adım',
          '${lesson.steps.length} steps',
        ),
        kind: tr('Ders', 'Lesson'),
        input: ReviewInput.microphone,
        open: (_) => PhraseLessonScreen(lesson: lesson),
      ),
    ReviewItem(
      id: 'library.melodic-dictation',
      group: library,
      path: lib,
      title: tr('Ezgi diktesi', 'Melodic dictation'),
      subtitle: tr('Notaları klavyeden seç', 'Tap the notes'),
      kind: tr('Dikte', 'Dictation'),
      input: ReviewInput.screen,
      open: (_) => const MelodicDictationScreen(),
    ),
    ReviewItem(
      id: 'library.rhythm-dictation',
      group: library,
      path: lib,
      title: tr('Ritim diktesi', 'Rhythmic dictation'),
      subtitle: tr('Üç çizimden seç', 'Pick one of three'),
      kind: tr('Dikte', 'Dictation'),
      input: ReviewInput.screen,
      open: (_) => const RhythmDictationScreen(),
    ),
    ReviewItem(
      id: 'library.voice-count',
      group: library,
      path: lib,
      title: tr('Kaç ses duyuyorsun?', 'How many voices do you hear?'),
      subtitle: tr('2, 3 ya da 4 ses', '2, 3 or 4 parts'),
      kind: tr('Dinleme', 'Listening'),
      input: ReviewInput.screen,
      open: (_) => const VoiceCountScreen(),
    ),
    ReviewItem(
      id: 'library.wrong-note',
      group: library,
      path: lib,
      title: tr('Yanlış notayı bul', 'Find the wrong note'),
      subtitle: tr(
        '${famousTunes.length} bilinen ezgi, dört zorluk',
        '${famousTunes.length} well-known tunes, four difficulties',
      ),
      kind: tr('Oyun', 'Game'),
      input: ReviewInput.screen,
      open: (_) => const WrongNoteScreen(),
    ),
    ReviewItem(
      id: 'library.mock-exam',
      group: library,
      path: lib,
      title: tr('Deneme sınavı', 'Mock exam'),
      subtitle: tr(
        'Kulak, ritim ve söyleme bölümleri',
        'Ear, rhythm and singing parts',
      ),
      kind: tr('Sınav', 'Exam'),
      input: ReviewInput.microphone,
      open: (_) => const MockExamScreen(),
    ),
  ]);

  final choir = ReviewGroup(
    'choir-guided',
    tr('Koro · rehberli çalışmalar', 'Choir · guided exercises'),
  );
  for (final p in ChoirPart.values) {
    final b = partBlock(p);
    items.add(
      ReviewItem(
        id: 'guided.${b.id}',
        group: choir,
        path: tr('Koro · Egzersiz', 'Choir · Exercises'),
        title: '${p.voice.title} · ${tr(b.titleTr, b.titleEn)}',
        subtitle: tr(
          '${b.steps.length} adım · piyanolu · ölçüm yok',
          '${b.steps.length} steps · with piano · not measured',
        ),
        kind: tr('Rehber', 'Guide'),
        input: ReviewInput.none,
        open: (_) => PartLessonScreen(part: p),
      ),
    );
  }
  for (final b in allGuidedBlocks) {
    if (b.area == BlockArea.part && b.id.startsWith('part-')) continue;
    items.add(
      ReviewItem(
        id: 'guided.${b.id}',
        group: choir,
        path: tr('Koro · Egzersiz', 'Choir · Exercises'),
        title: tr(b.titleTr, b.titleEn),
        subtitle: tr(
          '${b.steps.length} adım · ${b.minutes} dk · ölçüm yok',
          '${b.steps.length} steps · ${b.minutes} min · not measured',
        ),
        kind: tr('Rehber', 'Guide'),
        input: ReviewInput.none,
        open: (_) => GuidedBlockScreen(block: b),
      ),
    );
  }
  // KORO-REF-01 F1: the sung warm-ups, singer's and conductor's.
  items.addAll([
    for (final w in singerWarmUps)
      ReviewItem(
        id: 'choir.${w.id}',
        group: choir,
        path: tr('Koro · Isınmaya başla', 'Choir · Start warming up'),
        title: tr(
          '${w.minutes} dakikalık sesli ısınma',
          '${w.minutes}-minute sung warm-up',
        ),
        subtitle: tr(
          '${w.steps.length} adım · kesintisiz · mikrofonsuz',
          '${w.steps.length} steps · runs on · no microphone',
        ),
        kind: tr('Rehber', 'Guide'),
        input: ReviewInput.none,
        open: (_) => ChoirWarmUpScreen(warmUp: w),
      ),
    ReviewItem(
      id: 'choir.warmup-rehearsal',
      group: choir,
      path: tr('Koro · Prova', 'Choir · Rehearsal'),
      title: tr('Prova ısınması (şef)', 'Rehearsal warm-up (conductor)'),
      subtitle: tr(
        '${rehearsalWarmUp.steps.length} adım · tonu şef yürütür',
        '${rehearsalWarmUp.steps.length} steps · the conductor moves the key',
      ),
      kind: tr('Rehber', 'Guide'),
      input: ReviewInput.none,
      open: (_) => const RehearsalWarmUpScreen(),
    ),
  ]);
  return items;
}

ReviewItem _checkItem(
  LearningPackage package,
  PackageLevel level,
  PackageStep check,
  ReviewGroup group,
  String where, {
  bool consolidation = false,
}) => ReviewItem(
  id: 'step.${check.id}',
  group: group,
  path: consolidation
      ? tr(
          '$where · Pekiştirme (7 gün sonra)',
          '$where · Consolidation (day 7)',
        )
      : tr('$where · Kontrol', '$where · Check'),
  title: check.title,
  subtitle: consolidation
      ? tr(
          'Kontrolün aynı bölümleri; seviyenin geçilip geçilmediğini değiştirmez',
          'The check\'s parts again; never changes whether the level passed',
        )
      : check.subtitle,
  kind: consolidation
      ? tr('Pekiştirme', 'Consolidation')
      : tr('Kontrol', 'Check'),
  input: check.parts.any((p) => _inputOf(p.task) == ReviewInput.microphone)
      ? ReviewInput.microphone
      : ReviewInput.screen,
  open: (_) => PackageCheckFlow(package: package, check: check),
  parts: [
    for (final (i, part) in check.parts.indexed)
      ReviewPart(
        tr(
          '${i + 1}. ${part.task.skill.title} · ${_taskKindLabel(part.task.kind)}',
          '${i + 1}. ${part.task.skill.title} · ${_taskKindLabel(part.task.kind)}',
        ),
        _inputOf(part.task),
        (context) => _taskPage(context, part.task, check.title),
      ),
  ],
);

/// Screens of the app the dashboard leaves out, shown with the reason so
/// nothing is dropped silently.
List<ReviewExclusion> get reviewExclusions => [
  ReviewExclusion(
    tr('Kayıtlı akor çalışmaları', 'Recorded chord steps'),
    tr(
      'Piyano kayıtları onaylanana kadar uygulamada da kapalı.',
      'Closed in the app too until the piano recordings are approved.',
    ),
  ),
  ReviewExclusion(
    tr(
      'Koro modu (Nabız, Kayıt, Ödev)',
      'Choir mode (Pulse, Takes, Assignments)',
    ),
    tr(
      'Koro hesabı ve sunucu ister; ayrı bir inceleme olarak ele alınmalı. '
          'Rehberli çalışma metinleri yukarıdaki listede.',
      'Needs a choir account and the server; a separate review. The guided '
          'texts are in the list above.',
    ),
  ),
  ReviewExclusion(
    tr('Günlük meydan okuma ve düello', 'Daily challenge and duel'),
    tr(
      'Sunucu ve sıralama hesabı ister; içerikleri yukarıdaki adımlarla aynı.',
      'Need the server and a ranking account; same content as the steps above.',
    ),
  ),
  ReviewExclusion(
    tr('Tekrar kartları', 'Review cards'),
    tr(
      'Öğrencinin çalıştığı derslerden oluşur; ilerlemesi olmayan bu panoda '
          'kart çıkmaz. Kartlar Nota/Aralık/Akor derslerindeki soruların '
          'aynısıdır.',
      'Built from the lessons a learner studied; with no progress there are '
          'no cards. The cards are the lesson questions above.',
    ),
  ),
  ReviewExclusion(
    tr('Yerleştirme ve tanıtım akışı', 'Placement and onboarding'),
    tr(
      'Öğretim adımı değil; uygulamanın ilk açılışında görülür.',
      'Not a teaching step; seen on the app\'s first launch.',
    ),
  ),
];
