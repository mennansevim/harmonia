import '../../domain/content/rhythm_concepts.dart';
import '../../domain/perception/meter_choice.dart';
import '../../domain/content/rhythm_patterns.dart';
import '../../domain/lang.dart';
import '../../domain/learning/measured_exercise.dart';
import '../../domain/models/exercise.dart';
import '../../domain/models/exercise_result.dart';
import '../../domain/models/measurement_provenance.dart';
import '../../domain/models/result_cohort.dart';
import '../../domain/perception/melodic_contour.dart';
import '../../domain/perception/melodic_dictation.dart';
import '../../domain/perception/mixed_round.dart';
import '../../domain/perception/pitch_comparison.dart';
import '../../domain/perception/rhythm_dictation.dart';
import '../../domain/perception/scale_choice.dart';
import '../../domain/perception/scale_degree.dart';
import '../../domain/perception/step_size.dart';
import 'step_review.dart';

/// PKG-01 levelled learning packages. A package is a short programme of
/// levels; each level has a few practice steps and one level check. Every
/// step is one concrete, playable exercise (one pitch-comparison level, one
/// contour level or one rhythm pattern), never "open a screen".
///
/// Package progress is its own ledger ([PackageLedger]), apart from the
/// skill-path progress (`TrainerStore.nodes`): passing a level check never
/// marks practice steps done, and no XP, total or result of another task is
/// turned into package success. Content is a developer draft, not
/// educator-approved.

/// What a step's exercise trains; a check part names the skill it measures.
enum PackageSkill {
  direction,
  beat,
  interval,
  degree,
  scale,
  dictation,
  mixed,
  voice,
}

extension PackageSkillInfo on PackageSkill {
  String get title => switch (this) {
    PackageSkill.direction => tr('Sesin yönü', 'Pitch direction'),
    PackageSkill.beat => tr('Vuruş', 'Beat'),
    PackageSkill.interval => tr('Aralık', 'Interval'),
    PackageSkill.degree => tr('Derece', 'Scale degree'),
    PackageSkill.scale => tr('Dizi', 'Scale'),
    PackageSkill.dictation => tr('Dikte', 'Dictation'),
    PackageSkill.mixed => tr('Karma tur', 'Mixed round'),
    PackageSkill.voice => tr('Söyleme', 'Singing'),
  };
}

/// [stepSize]: PKG-02 interval choice ([stepSizeLevels]): whole or half
/// step, then the thirds, the fifth and the fourth; from Seviye 6 also
/// down, mixed, low/high and up to all twelve.
/// [scaleDegree]: the degree after a melodic context ([scaleDegreeLevels]).
/// [scaleChoice]: which scale was played ([scaleChoiceLevels]).
/// [melodicDictation] / [rhythmDictation]: practice only, never a check
/// part (D3). [mixed]: interval, degree and scale in one round (S17).
/// [sing]: the singing line (2026-12-09 revision): an optional, unscored
/// step that has the learner sing the level's material back
/// ([singLineHoldId] or an echo melody id). Never a check part, never
/// written to the ledger, never counted until a real-device microphone
/// benchmark and educator approval (AGENTS.md).
enum PackageTaskKind {
  pitchPair,
  contour,
  rhythm,
  stepSize,
  scaleDegree,
  scaleChoice,
  melodicDictation,
  rhythmDictation,
  mixed,
  sing,
  meterChoice,
}

/// Task kinds a level check may never contain (D3; the unscored singing
/// line).
const practiceOnlyKinds = {
  PackageTaskKind.melodicDictation,
  PackageTaskKind.rhythmDictation,
  PackageTaskKind.sing,
  PackageTaskKind.meterChoice,
};

/// The singing line's level 1 exercise: hear one piano note and hold it
/// (the single-note station). Every other singing step is an echo melody.
const singLineHoldId = 'sing-hold';

/// One concrete exercise: the kind and the exercise id of the content.
class PackageTask {
  const PackageTask(this.kind, this.exerciseId);
  final PackageTaskKind kind;
  final String exerciseId;

  PackageSkill get skill => switch (kind) {
    PackageTaskKind.rhythm || PackageTaskKind.meterChoice => PackageSkill.beat,
    PackageTaskKind.stepSize => PackageSkill.interval,
    PackageTaskKind.pitchPair ||
    PackageTaskKind.contour => PackageSkill.direction,
    PackageTaskKind.scaleDegree => PackageSkill.degree,
    PackageTaskKind.scaleChoice => PackageSkill.scale,
    PackageTaskKind.melodicDictation ||
    PackageTaskKind.rhythmDictation => PackageSkill.dictation,
    PackageTaskKind.mixed => PackageSkill.mixed,
    PackageTaskKind.sing => PackageSkill.voice,
  };

  /// The app's existing evaluation rule for this content (cohort and the
  /// "clean attempt" criterion). The package adds no rubric of its own.
  MeasuredExercise get measured => switch (kind) {
    PackageTaskKind.pitchPair => PitchComparisonMeasuredExercise(
      draftPitchLevels.firstWhere((l) => l.exerciseId == exerciseId),
    ),
    PackageTaskKind.contour => ContourMeasuredExercise(
      contourLevel(exerciseId),
    ),
    PackageTaskKind.rhythm => RhythmMeasuredExercise(rhythmPattern),
    PackageTaskKind.stepSize => StepSizeMeasuredExercise(stepSizeLevel),
    PackageTaskKind.scaleDegree => ScaleDegreeMeasuredExercise(
      scaleDegreeLevel,
    ),
    PackageTaskKind.scaleChoice => ScaleChoiceMeasuredExercise(
      scaleChoiceLevel,
    ),
    PackageTaskKind.melodicDictation => MelodicDictationMeasuredExercise(
      melodicDictationLevel,
    ),
    PackageTaskKind.rhythmDictation => RhythmDictationMeasuredExercise(
      rhythmDictationLevel,
    ),
    PackageTaskKind.mixed => MixedMeasuredExercise(mixedLevel),
    PackageTaskKind.sing => UnscoredSingExercise(exerciseId),
    PackageTaskKind.meterChoice => const MeterChoiceMeasuredExercise(),
  };

  StepSizeLevel get stepSizeLevel =>
      stepSizeLevels.firstWhere((l) => l.exerciseId == exerciseId);
  ScaleDegreeLevel get scaleDegreeLevel =>
      scaleDegreeLevels.firstWhere((l) => l.exerciseId == exerciseId);
  ScaleChoiceLevel get scaleChoiceLevel =>
      scaleChoiceLevels.firstWhere((l) => l.exerciseId == exerciseId);
  MelodicDictationLevel get melodicDictationLevel =>
      melodicDictationLevels.firstWhere((l) => l.exerciseId == exerciseId);
  RhythmDictationLevel get rhythmDictationLevel =>
      rhythmDictationLevels.firstWhere((l) => l.exerciseId == exerciseId);
  MixedLevel get mixedLevel =>
      mixedLevels.firstWhere((l) => l.exerciseId == exerciseId);

  RhythmPattern get rhythmPattern => [
    ...draftRhythmPatterns,
    ...rhythmLadderPatterns,
    ...rhythmConceptPatterns,
  ].firstWhere((p) => p.exercise.exercise.id == exerciseId);

  /// A result of this exact exercise under the same conditions.
  bool matches(ExerciseResult r) => measured.cohort.matches(r);
  bool isClean(ExerciseResult r) => matches(r) && measured.isClean(r);
}

/// The singing line's stand-in for a measured exercise: it names a cohort
/// so the shared code stays total, and nothing it sees is ever clean. The
/// singing step writes no package result; this only guards against one.
class UnscoredSingExercise implements MeasuredExercise {
  UnscoredSingExercise(this.exerciseId);
  @override
  final String exerciseId;
  @override
  String get title => exerciseId;
  @override
  String get contentVersion => 'draft-1';
  @override
  String get analyzerVersion => 'unscored';
  @override
  ResultCohort get cohort => ResultCohort(
    exerciseId: exerciseId,
    skill: Skill.pitch,
    mode: ExerciseMode.learning,
    difficulty: 1,
    contentVersion: contentVersion,
    scoringVersion: 'unscored',
    source: MeasurementSource.microphone,
    analyzerVersion: analyzerVersion,
  );
  @override
  int get draftMinutes => 2;
  @override
  bool isClean(ExerciseResult r) => false;
}

enum PackageStepKind { practice, check }

/// One part of a level check: the exercise, and the practice step to
/// review when this part is not passed.
class CheckPart {
  const CheckPart(this.task, {required this.reviewStepId});
  final PackageTask task;
  final String reviewStepId;
}

class PackageStep {
  const PackageStep.practice({
    required this.id,
    required this.title,
    required this.subtitle,
    required PackageTask this.task,
    this.optional = false,
  }) : kind = PackageStepKind.practice,
       parts = const [];

  const PackageStep.check({
    required this.id,
    required this.title,
    required this.subtitle,
    required this.parts,
  }) : kind = PackageStepKind.check,
       task = null,
       optional = false;

  /// Stable id ("music-intro.l1.s1"); stored in the ledger.
  final String id;
  final PackageStepKind kind;
  final String title;
  final String subtitle;

  /// The practice step's exercise; null on a check.
  final PackageTask? task;

  /// The check's parts, each run once per check attempt; empty on practice.
  final List<CheckPart> parts;

  /// A warm-up the level does not wait for: never next, never in a check.
  final bool optional;

  bool get isCheck => kind == PackageStepKind.check;

  /// The consolidation re-check of a passed level ([consolidationOf]).
  bool get isConsolidation => isCheck && id.endsWith(consolidationSuffix);
}

const consolidationSuffix = '.firm';

/// Days between passing a level check and its consolidation re-check (user
/// decision 2026-12-04; the 168-hour spacing of the review-card pilot).
const consolidationDays = 7;

/// The consolidation re-check of [level]: the same parts as its check,
/// stored under its own id so it never changes whether the level is passed.
PackageStep consolidationOf(PackageLevel level) => PackageStep.check(
  id: '${level.check.id}$consolidationSuffix',
  title: tr(
    'Seviye ${level.number} pekiştirme',
    'Level ${level.number} consolidation',
  ),
  subtitle: tr(
    'Geçtiğin seviyeyi hatırlıyor musun? Kontrolün iki bölümü yeniden.',
    'Do you still have this level? The two check parts again.',
  ),
  parts: level.check.parts,
);

class PackageLevel {
  const PackageLevel({
    required this.id,
    required this.number,
    required this.title,
    required this.goal,
    required this.steps,
  });
  final String id;

  /// 1-based and continuous over the whole programme (one ladder): the
  /// first level of the second package follows the last of the first.
  final int number;
  final String title;

  /// What the level is for, in one sentence.
  final String goal;

  /// Practice steps in order, then the level check last.
  final List<PackageStep> steps;

  /// Practice steps with an exercise of their own (the singing step left
  /// out: it is unscored and has no ledger marks).
  List<PackageStep> get practice => [
    for (final s in steps)
      if (!s.isCheck && s.task?.kind != PackageTaskKind.sing) s,
  ];

  /// The level's optional, unscored singing step, if it has one.
  PackageStep? get singStep =>
      steps.where((s) => s.task?.kind == PackageTaskKind.sing).firstOrNull;
  PackageStep get check => steps.lastWhere((s) => s.isCheck);

  /// Practice steps the level waits for (optional warm-ups left out).
  List<PackageStep> get required => [
    for (final s in practice)
      if (!s.optional) s,
  ];
}

class LearningPackage {
  const LearningPackage({
    required this.id,
    required this.title,
    required this.levels,
    this.premium = false,
    this.startLabel,
    this.moreLevelsLater = false,
  });
  final String id;
  final String title;
  final List<PackageLevel> levels;

  /// The button that starts this package from the previous one's end
  /// ("Tam ses ve yarım sese başla"); null = a plain "start".
  final String? startLabel;

  /// A pilot slice: its last level is not the package's end, so finishing
  /// it never says the package is complete.
  final bool moreLevelsLater;

  /// Whether the package belongs to Premium. Kept apart from level
  /// unlocking: a passed check opens the next level whatever this says, and
  /// nothing here sells or locks (ProPlan's switches stay off). Müziğe
  /// Başlangıç is free (user decision 2026-12-02).
  final bool premium;

  /// Shown to learners only when it has playable content.
  bool get isEmpty => levels.every((l) => l.steps.isEmpty);

  PackageStep? stepById(String id) {
    for (final l in levels) {
      for (final s in l.steps) {
        if (s.id == id) return s;
      }
    }
    return null;
  }

  PackageLevel levelOf(String stepId) {
    final id = stepId.endsWith(consolidationSuffix)
        ? stepId.substring(0, stepId.length - consolidationSuffix.length)
        : stepId;
    return levels.firstWhere((l) => l.steps.any((s) => s.id == id));
  }
}

const musicIntroId = 'music-intro';
const stepsLeapsId = 'steps-leaps';
const tonalCentreId = 'tonal-centre';
const coloursId = 'colours';
const progressionsModesId = 'progressions-modes';
const mixedRehearsalId = 'mixed-rehearsal';

/// Built once per wording language: titles are part of the data.
final _packages = <String, List<LearningPackage>>{};

/// Packages learners can see: empty ones are never listed. Level numbers
/// run on from package to package (one ladder, user decision 2026-12-04).
List<LearningPackage> get learningPackages =>
    (_packages[Lang.code] ??= _buildProgramme())
        .where((p) => !p.isEmpty)
        .toList();

List<LearningPackage> _buildProgramme() {
  final intro = _musicIntro(1);
  final stepsLeaps = _stepsLeaps(1 + intro.levels.length);
  final tonal = _tonalCentre(stepsLeaps.levels.last.number + 1);
  final colours = _colours(tonal.levels.last.number + 1);
  final modes = _progressionsModes(colours.levels.last.number + 1);
  final mixed = _mixedRehearsal(modes.levels.last.number + 1);
  return [intro, stepsLeaps, tonal, colours, modes, mixed];
}

String _checkTitle(int n) => tr('Seviye $n kontrolü', 'Level $n check');

/// Every built level in programme order: Seviye 1, 2, 3 …
List<PackageLevel> get programmeLevels => [
  for (final p in learningPackages) ...p.levels,
];

/// The number of the first level not built yet ("Seviye 4 hazırlanıyor").
int get comingLevelNumber => programmeLevels.length + 1;

/// Every level of the programme is built (the last package is not a
/// pilot slice): after the last check nothing is "on the way".
bool get programmeComplete => !learningPackages.last.moreLevelsLater;

/// After the last open level: "Seviye 4 hazırlanıyor", or the end.
String get comingLevelTitle => programmeComplete
    ? tr('Bütün seviyeleri geçtin', 'You passed every level')
    : tr(
        'Seviye $comingLevelNumber hazırlanıyor',
        'Level $comingLevelNumber is on the way',
      );

/// One short line for lists: "Seviye 4 · hazırlanıyor", or the end.
String get comingLevelLine => programmeComplete
    ? tr('Programın sonu', 'End of the programme')
    : tr(
        'Seviye $comingLevelNumber · hazırlanıyor',
        'Level $comingLevelNumber · on the way',
      );

/// The paragraph after the last open level is passed.
String get comingLevelParagraph => programmeComplete
    ? tr(
        'Programın ${programmeLevels.length} seviyesini de geçtin. Kayıtlı '
            'akor çalışmaları, kayıtlar onaylanınca eklenecek. '
            'Çalışmaların açık kalır, istediğini tekrar edebilirsin.',
        'You passed all ${programmeLevels.length} levels of the programme. '
            'Recorded chord steps join once the recordings are approved. '
            'Every step stays open for review.',
      )
    : tr(
        'Şimdilik açık olan tüm seviyeleri geçtin. Seviye '
            '$comingLevelNumber hazırlanıyor; çalışmaların açık kalır, '
            'istediğini tekrar edebilirsin.',
        'You passed every level open for now. Level $comingLevelNumber '
            'is on the way; every step stays open for review.',
      );

/// The package a programme level belongs to (packages are chapters).
LearningPackage packageOfLevel(PackageLevel level) =>
    learningPackages.firstWhere((p) => p.levels.any((l) => l.id == level.id));

/// Where the learner stands on the whole ladder. Never goes back: the
/// current level is the one after the highest passed level check, in
/// whichever package it lies. Ledgers stay per package (ids unchanged).
///
/// With [reviews] and [today], a due spaced review of a finished step
/// ([StepReviews]) comes before new work: at most [spacedPerDayInProgramme]
/// a day while levels are open, after consolidation re-checks, failed-check
/// reviews and two-day reviews; once every level is passed, today's
/// [spacedPerDayAfterProgramme] review rounds (the weakest step when none
/// is due).
PackageCursor programmeCursor(
  PackageLedger Function(String) ledgerOf, {
  String? today,
  StepReviews? reviews,
}) {
  if (today != null) {
    // A due consolidation re-check in any package comes first.
    for (final p in learningPackages) {
      final firm = PackageCursor._dueConsolidation(p, ledgerOf(p.id), today);
      if (firm != null) return firm;
    }
  }
  final levels = programmeLevels;
  var highest = -1;
  for (var i = 0; i < levels.length; i++) {
    final p = packageOfLevel(levels[i]);
    if (ledgerOf(p.id).checkPassed(levels[i].check.id)) highest = i;
  }
  final next = highest + 1;
  final package = next < levels.length
      ? packageOfLevel(levels[next])
      : learningPackages.last;
  final base = PackageCursor.of(
    package,
    ledgerOf(package.id),
    today: today,
    skip: next < levels.length
        ? package.levels.indexWhere((l) => l.id == levels[next].id)
        : package.levels.length,
  );
  if (today == null || reviews == null) return base;
  return PackageCursor._spacedOn(base, ledgerOf, today, reviews) ?? base;
}

/// Whole days from day key [from] to day key [to] (yyyy-mm-dd).
int daysBetween(String from, String to) {
  final a = DateTime.tryParse(from), b = DateTime.tryParse(to);
  if (a == null || b == null) return 0;
  return DateTime.utc(
    b.year,
    b.month,
    b.day,
  ).difference(DateTime.utc(a.year, a.month, a.day)).inDays;
}

/// The package after [package] in the programme, if any.
LearningPackage? nextPackageAfter(LearningPackage package) {
  final all = learningPackages;
  final i = all.indexWhere((p) => p.id == package.id);
  return i >= 0 && i + 1 < all.length ? all[i + 1] : null;
}

LearningPackage? packageById(String? id) =>
    learningPackages.where((p) => p.id == id).firstOrNull;

LearningPackage get musicIntro => packageById(musicIntroId)!;

/// "Müziğe Başlangıç" (PKG-01, Model 1: one skill at a time, then the
/// check). Level 1: tell the direction of two tones and the basic beat in
/// a short example. Level 2: use both on a short motif.
LearningPackage _musicIntro(int first) {
  const p = PackageTaskKind.pitchPair;
  const c = PackageTaskKind.contour;
  const r = PackageTaskKind.rhythm;
  return LearningPackage(
    id: musicIntroId,
    title: tr('Müziğe Başlangıç', 'Music Basics'),
    levels: [
      PackageLevel(
        id: 'music-intro.l1',
        number: first,
        title: tr('Yön ve vuruş', 'Direction and beat'),
        goal: tr(
          'Kısa bir örnekte sesin yönünü ve temel vuruşu ayırt et.',
          'Tell the direction of a sound and the basic beat in a short example.',
        ),
        steps: [
          PackageStep.practice(
            id: 'music-intro.l1.s1',
            title: tr(
              'İki sesin yönünü bul',
              'Find the direction of two tones',
            ),
            subtitle: tr(
              'İkinci nota daha tiz mi, daha pes mi? Aralarında bir tam ses var.',
              'Did the second tone get higher or lower? A whole tone apart.',
            ),
            task: const PackageTask(p, 'draft-perc-highlow-200'),
          ),
          PackageStep.practice(
            id: 'music-intro.l1.s2',
            title: tr('Daha yakın iki ses', 'Two closer tones'),
            subtitle: tr(
              'Aynı soru, yarım ses farkla.',
              'The same question, a semitone apart.',
            ),
            task: const PackageTask(p, 'draft-perc-highlow-100'),
          ),
          PackageStep.practice(
            id: 'music-intro.l1.s3',
            title: tr('Vuruşu duy ve dokun', 'Hear the beat and tap it'),
            subtitle: tr(
              'Eşit aralıklı dört vuruşu dokunarak tekrar et.',
              'Tap back four evenly spaced beats.',
            ),
            task: const PackageTask(r, 'draft-rhythm-quarters'),
          ),
          PackageStep.practice(
            id: 'music-intro.l1.s4',
            title: tr('Vuruşu sürdür', 'Keep the beat going'),
            subtitle: tr(
              'Üçüncü vuruşta iki hızlı dokunuş.',
              'Two quick taps on the third beat.',
            ),
            task: const PackageTask(r, 'draft-rhythm-eighths'),
          ),
          PackageStep.practice(
            id: 'music-intro.l1.s5',
            title: tr('Altı vuruşluk ritim', 'A six-beat rhythm'),
            subtitle: tr(
              'Dörtlük ve sekizlik karışık altı vuruş.',
              'Six beats mixing quarters and eighths.',
            ),
            task: const PackageTask(r, 'ladder-rhythm-6'),
          ),
          _singStep(
            'music-intro.l1',
            tr('Söyle: tek sesi tut', 'Sing: hold one note'),
            tr(
              'Piyanodaki sesi dinle, aynısını söyle ve tut. Puansız, isteğe bağlı; mikrofon gerekir.',
              'Hear the piano note, sing it and hold it. Unscored, optional; needs the microphone.',
            ),
            singLineHoldId,
          ),
          PackageStep.check(
            id: 'music-intro.l1.check',
            title: _checkTitle(first),
            subtitle: tr(
              'İki bölüm: yarım ses farkta yön, ardından iki hızlı dokunuşlu ritim.',
              'Two parts: direction a semitone apart, then the rhythm with two quick taps.',
            ),
            parts: [
              CheckPart(
                PackageTask(p, 'draft-perc-highlow-100'),
                reviewStepId: 'music-intro.l1.s2',
              ),
              CheckPart(
                PackageTask(r, 'draft-rhythm-eighths'),
                reviewStepId: 'music-intro.l1.s4',
              ),
            ],
          ),
        ],
      ),
      PackageLevel(
        id: 'music-intro.l2',
        number: first + 1,
        title: tr('Kısa motifler', 'Short motifs'),
        goal: tr(
          'Yönü ve vuruşu kısa bir motifte kullan.',
          'Use direction and beat on a short motif.',
        ),
        steps: [
          PackageStep.practice(
            id: 'music-intro.l2.s1',
            title: tr('Üç notalık ezgi', 'A three-note tune'),
            subtitle: tr(
              'Ezgi tizleşiyor mu, pesleşiyor mu?',
              'Does the tune go up or down?',
            ),
            task: const PackageTask(c, 'draft-contour-3'),
          ),
          PackageStep.practice(
            id: 'music-intro.l2.s2',
            title: tr('Yeni: dörtlük sus', 'New: the quarter rest'),
            subtitle: tr(
              'Sesin olmadığı vuruşta dokunma.',
              'Do not tap on the silent beat.',
            ),
            task: const PackageTask(r, 'concept-rest-a'),
          ),
          PackageStep.practice(
            id: 'music-intro.l2.s3',
            title: tr(
              'Dört notalık ezginin şekli',
              'The shape of a four-note tune',
            ),
            subtitle: tr(
              'Çıkan, inen, tepe ya da çukur?',
              'Rising, falling, a peak or a dip?',
            ),
            task: const PackageTask(c, 'draft-contour-4'),
          ),
          PackageStep.practice(
            id: 'music-intro.l2.s4',
            title: tr('Susla başlayan ölçü', 'A bar that starts with a rest'),
            subtitle: tr(
              'Susları sayarak sekiz dokunuş.',
              'Eight taps, counting the rests.',
            ),
            task: const PackageTask(r, 'concept-rest-b'),
          ),
          PackageStep.practice(
            id: 'music-intro.l2.s5',
            title: tr('Sus ve sekizlik', 'Rests and eighths'),
            subtitle: tr(
              'Susların yanında sekizlik çiftleri.',
              'Eighth-note pairs beside the rests.',
            ),
            task: const PackageTask(r, 'concept-rest-c'),
          ),
          _singStep(
            'music-intro.l2',
            tr('Söyle: üç notalık çıkış', 'Sing: a three-note rise'),
            tr(
              "Do Re Mi'yi dinle, sonra sen söyle. Puansız, isteğe bağlı.",
              'Hear Do Re Mi, then sing it back. Unscored, optional.',
            ),
            'sing-s2-rise',
          ),
          PackageStep.check(
            id: 'music-intro.l2.check',
            title: _checkTitle(first + 1),
            subtitle: tr(
              'İki bölüm: dört notalık ezginin şekli, ardından susla başlayan '
                  'ölçü.',
              'Two parts: the shape of a four-note tune, then the bar that '
                  'starts with a rest.',
            ),
            parts: [
              CheckPart(
                PackageTask(c, 'draft-contour-4'),
                reviewStepId: 'music-intro.l2.s3',
              ),
              CheckPart(
                PackageTask(r, 'concept-rest-b'),
                reviewStepId: 'music-intro.l2.s4',
              ),
            ],
          ),
        ],
      ),
    ],
  );
}

/// "Adımlar ve Atlamalar" (PKG-02, docs/product/PAKET_PROGRAMI_2026-12-03.md):
/// whole and half steps, then the thirds, then the fifth and the fourth.
/// The 50-cent warm-up is optional. Melodic and rhythm dictation wait for
/// their own task kinds, so those planned steps are not in the levels yet.
/// The wider interval rounds have 6 items and pass at 5 of 6 (user decision
/// 2026-12-04); all content is a draft awaiting educator review.
LearningPackage _stepsLeaps(int first) {
  const p = PackageTaskKind.pitchPair;
  const st = PackageTaskKind.stepSize;
  const r = PackageTaskKind.rhythm;
  return LearningPackage(
    id: stepsLeapsId,
    title: tr('Adımlar ve Atlamalar', 'Steps and Leaps'),
    startLabel: tr('Tam ses ve yarım sese başla', 'Start whole and half steps'),
    levels: [
      PackageLevel(
        id: 'steps-leaps.l1',
        number: first,
        title: tr('Tam ses, yarım ses', 'Whole step, half step'),
        goal: tr(
          'En küçük iki adımı, tam sesi ve yarım sesi, birbirinden ayır.',
          'Tell the two smallest steps, a whole step and a half step, apart.',
        ),
        steps: [
          PackageStep.practice(
            id: 'steps-leaps.l1.s1',
            title: tr(
              'Isınma: daha tiz mi, daha pes mi?',
              'Warm-up: higher or lower?',
            ),
            subtitle: tr(
              'İsteğe bağlı · iki ses çok yakın, çeyrek ton farkla.',
              'Optional · two very close tones, a quarter tone apart.',
            ),
            task: const PackageTask(p, 'draft-perc-highlow-50'),
            optional: true,
          ),
          PackageStep.practice(
            id: 'steps-leaps.l1.s2',
            title: tr('Tam ses mi, yarım ses mi?', 'Whole step or half step?'),
            subtitle: tr(
              'Önce Do–Re♭ ve Do–Re örneklerini dinle; sonra başlangıç notası değişir.',
              'First hear Do–Re♭ and Do–Re; then the starting note changes.',
            ),
            task: const PackageTask(st, 'draft-step-size-12'),
          ),
          PackageStep.practice(
            id: 'steps-leaps.l1.s3',
            title: tr('Yeni: ikilik ve birlik', 'New: half and whole notes'),
            subtitle: tr(
              'Uzun seslerde iki ve dört vuruş bekle.',
              'Wait two and four beats on the long notes.',
            ),
            task: const PackageTask(r, 'concept-long'),
          ),
          _singStep(
            'steps-leaps.l1',
            tr('Söyle: tam ses, yarım ses', 'Sing: whole step, half step'),
            tr(
              'Do Re Do Re♭ Do: iki adımı sesinle ayır. Puansız, isteğe bağlı.',
              'Do Re Do Re♭ Do: tell the two steps apart with your voice. Unscored, optional.',
            ),
            'sing-s3-steps',
          ),
          PackageStep.check(
            id: 'steps-leaps.l1.check',
            title: _checkTitle(first),
            subtitle: tr(
              'İki bölüm: tam ses mi yarım ses mi, ardından ikilik ve birlik.',
              'Two parts: whole or half step, then half and whole notes.',
            ),
            parts: [
              CheckPart(
                PackageTask(st, 'draft-step-size-12'),
                reviewStepId: 'steps-leaps.l1.s2',
              ),
              CheckPart(
                PackageTask(r, 'concept-long'),
                reviewStepId: 'steps-leaps.l1.s3',
              ),
            ],
          ),
        ],
      ),
      PackageLevel(
        id: 'steps-leaps.l2',
        number: first + 1,
        title: tr('Üçlüler', 'Thirds'),
        goal: tr(
          'Majör ve minör rengin çekirdeğini, büyük ve küçük 3\'lüyü tanı.',
          'Hear the core of major and minor: the major and minor third.',
        ),
        steps: [
          PackageStep.practice(
            id: 'steps-leaps.l2.s1',
            title: tr(
              'Yeni: büyük ve küçük 3\'lü',
              'New: major and minor third',
            ),
            subtitle: tr(
              'Önce Do–Mi♭ ve Do–Mi örneklerini dinle; tam ve yarım ses de '
                  'seçeneklerde.',
              'First hear Do–Mi♭ and Do–Mi; whole and half steps are '
                  'still among the answers.',
            ),
            task: const PackageTask(st, 'draft-interval-thirds'),
          ),
          PackageStep.practice(
            id: 'steps-leaps.l2.s2',
            title: tr('Vuruş arasına düşen giriş', 'An entry between beats'),
            subtitle: tr(
              'Dört vuruşluk motif; bir giriş vuruşun arasına düşer.',
              'A four-beat motif with one entry between the beats.',
            ),
            task: const PackageTask(r, 'draft-rhythm-syncopation'),
          ),
          PackageStep.practice(
            id: 'steps-leaps.l2.s3',
            title: tr('Vuruş arası giriş, uzun', 'Entry between beats, longer'),
            subtitle: tr(
              'Aynı kavram on dokunuşluk bir motifte; kontrolde yok.',
              'The same idea in a ten-tap motif; not in the check.',
            ),
            task: const PackageTask(r, 'concept-offbeat'),
          ),
          _singStep(
            'steps-leaps.l2',
            tr('Söyle: tonik üçlüsü', 'Sing: the tonic triad'),
            tr(
              '1-3-5-3-1 (Do Mi Sol Mi Do): tonun iskeleti. Puansız, isteğe bağlı.',
              '1-3-5-3-1 (Do Mi Sol Mi Do): the frame of the key. Unscored, optional.',
            ),
            'sing-s4-triad',
          ),
          PackageStep.check(
            id: 'steps-leaps.l2.check',
            title: _checkTitle(first + 1),
            subtitle: tr(
              'İki bölüm: büyük ve küçük 3\'lü, ardından vuruş arasına düşen '
                  'giriş.',
              'Two parts: major and minor third, then the entry between '
                  'beats.',
            ),
            parts: [
              CheckPart(
                PackageTask(st, 'draft-interval-thirds'),
                reviewStepId: 'steps-leaps.l2.s1',
              ),
              CheckPart(
                PackageTask(r, 'draft-rhythm-syncopation'),
                reviewStepId: 'steps-leaps.l2.s2',
              ),
            ],
          ),
        ],
      ),
      PackageLevel(
        id: 'steps-leaps.l3',
        number: first + 2,
        title: tr('Beşli ve dörtlü', 'Fifth and fourth'),
        goal: tr(
          'Ezgilerin en sık iki sıçramasını, tam 5\'li ve tam 4\'lüyü tanı.',
          'Hear the two most common leaps in tunes: the fifth and the '
              'fourth.',
        ),
        steps: [
          PackageStep.practice(
            id: 'steps-leaps.l3.s1',
            title: tr('Yeni: tam 5\'li', 'New: perfect fifth'),
            subtitle: tr(
              'Do–Sol örneğini dinle; önceki dört aralık da seçeneklerde.',
              'Hear Do–Sol; the four earlier intervals are still answers.',
            ),
            task: const PackageTask(st, 'draft-interval-fifth'),
          ),
          PackageStep.practice(
            id: 'steps-leaps.l3.s2',
            title: tr('Yeni: tam 4\'lü', 'New: perfect fourth'),
            subtitle: tr(
              'Do–Fa ve Do–Sol\'ü karşılaştır; altı aralıktan seç.',
              'Compare Do–Fa with Do–Sol; choose from six intervals.',
            ),
            task: const PackageTask(st, 'draft-interval-fourth'),
          ),
          PackageStep.practice(
            id: 'steps-leaps.l3.s3',
            title: tr('Yeni: noktalı dörtlük', 'New: the dotted quarter'),
            subtitle: tr(
              'Uzun–kısa: bir buçuk vuruş, sonra yarım.',
              'Long–short: one and a half beats, then a half.',
            ),
            task: const PackageTask(r, 'concept-dotted'),
          ),
          _singStep(
            'steps-leaps.l3',
            tr('Söyle: beşli ve dörtlü', 'Sing: the fifth and the fourth'),
            tr(
              '1-5-1-4-1 (Do Sol Do Fa Do). Puansız, isteğe bağlı.',
              '1-5-1-4-1 (Do Sol Do Fa Do). Unscored, optional.',
            ),
            'sing-s5-fifth',
          ),
          PackageStep.check(
            id: 'steps-leaps.l3.check',
            title: _checkTitle(first + 2),
            subtitle: tr(
              'İki bölüm: altı aralıktan seçim, ardından noktalı dörtlük.',
              'Two parts: choose from six intervals, then the dotted quarter.',
            ),
            parts: [
              CheckPart(
                PackageTask(st, 'draft-interval-fourth'),
                reviewStepId: 'steps-leaps.l3.s2',
              ),
              CheckPart(
                PackageTask(r, 'concept-dotted'),
                reviewStepId: 'steps-leaps.l3.s3',
              ),
            ],
          ),
        ],
      ),
    ],
  );
}

// ---- Seviye 6–17 (docs/product/SEVIYE_6_17_ARASTIRMA_TASARIM_2026-12-04.md
// §5.2; decisions D1–D4, K1–K9, 2026-12-04) ----
//
// Recorded chord and progression steps wait for approved recordings
// (K2a): they are left out of the levels entirely, never a placeholder,
// and the level does not wait for them. Their step ids are kept free
// (a level's missing "s3" is the chord step) so they can join later
// without renumbering stored progress. No check part is a dictation, a
// chord or a progression (D3, K2b). Timed rounds give 15 s per item once
// the sound ended; a timeout counts as wrong. All content is a developer
// draft awaiting educator review.

PackageStep _step(
  String id,
  String title,
  String subtitle,
  PackageTaskKind kind,
  String exerciseId,
) => PackageStep.practice(
  id: id,
  title: title,
  subtitle: subtitle,
  task: PackageTask(kind, exerciseId),
);

/// An optional rhythm-concept step on a level that has no rhythm step of
/// its own (2026-12-09 revision): `<level id>.rhythm`. Optional, so the
/// level's requirements stay as they were for learners already on it.
PackageStep _conceptStep(
  String levelId,
  String title,
  String subtitle,
  String exerciseId,
) => PackageStep.practice(
  id: '$levelId.rhythm',
  title: title,
  subtitle: subtitle,
  task: PackageTask(PackageTaskKind.rhythm, exerciseId),
  optional: true,
);

/// The level's optional, unscored singing step (2026-12-09 revision):
/// `<level id>.sing`, never next, never in a check, never in the ledger.
PackageStep _singStep(
  String levelId,
  String title,
  String subtitle,
  String exerciseId,
) => PackageStep.practice(
  id: '$levelId.sing',
  title: title,
  subtitle: subtitle,
  task: PackageTask(PackageTaskKind.sing, exerciseId),
  optional: true,
);

PackageStep _check(
  String id,
  int number,
  String subtitle,
  List<(PackageTaskKind, String, String)> parts,
) => PackageStep.check(
  id: id,
  title: _checkTitle(number),
  subtitle: subtitle,
  parts: [
    for (final (kind, exerciseId, review) in parts)
      CheckPart(PackageTask(kind, exerciseId), reviewStepId: review),
  ],
);

const _deg = PackageTaskKind.scaleDegree;
const _int = PackageTaskKind.stepSize;
const _scale = PackageTaskKind.scaleChoice;
const _mel = PackageTaskKind.melodicDictation;
const _rd = PackageTaskKind.rhythmDictation;
const _rhy = PackageTaskKind.rhythm;
const _mix = PackageTaskKind.mixed;

String _dictationTitle(int notes) =>
    tr('Ezgi diktesi: $notes nota', 'Melodic dictation: $notes notes');
String _dictationSubtitle(int notes) => tr(
  'Do ile başlayan $notes notalık dört ezgiyi dinle ve klavyeden yaz.',
  'Hear four $notes-note melodies from Do and write them on the keys.',
);

/// P3 "Tonal Merkez": degrees after a melodic context, intervals going
/// down, the octave; dictation starts at three notes (D1).
LearningPackage _tonalCentre(int first) => LearningPackage(
  id: tonalCentreId,
  title: tr('Tonal Merkez', 'Tonal Centre'),
  levels: [
    PackageLevel(
      id: 'tonal-centre.l1',
      number: first,
      title: tr('Tonun 1., 3. ve 5. derecesi', 'Degrees 1, 3 and 5'),
      goal: tr(
        'Ton kurulduktan sonra tek bir notanın 1, 3 ya da 5 olduğunu duy; '
            'aralıkları inerken de tanı.',
        'After the key is set, hear whether one note is 1, 3 or 5; know '
            'the intervals going down too.',
      ),
      steps: [
        _step(
          'tonal-centre.l1.s1',
          tr('Yeni: derece 1, 3, 5', 'New: degrees 1, 3, 5'),
          tr(
            'Ton her soruda değişir; Do–Mi–Sol çıkıp iner, sonra tek nota.',
            'The key changes every item; Do–Mi–Sol up and down, then one '
                'note.',
          ),
          _deg,
          'draft-degree-135',
        ),
        _step(
          'tonal-centre.l1.s2',
          tr('Altı aralık, bu kez inerek', 'Six intervals, now going down'),
          tr(
            'Tanıdığın altı aralık; ikinci ses aşağıda.',
            'The six intervals you know; the second tone is lower.',
          ),
          _int,
          'draft-interval-six-down',
        ),
        _step(
          'tonal-centre.l1.s3',
          _dictationTitle(3),
          _dictationSubtitle(3),
          _mel,
          'draft-dictation-3',
        ),
        _step(
          'tonal-centre.l1.s4',
          tr('Yeni: 3/4 ölçü', 'New: 3/4 time'),
          tr(
            'Üçer vuruşluk gruplar: ikilik ve dörtlük.',
            'Groups of three beats: half and quarter.',
          ),
          _rhy,
          'concept-three-four',
        ),
        PackageStep.practice(
          id: 'tonal-centre.l1.meter',
          title: tr('Ölçüyü tanı: 2/4 veya 3/4', 'Hear the metre: 2/4 or 3/4'),
          subtitle: tr(
            'Tiz tıklar arasındaki vuruşları say. İsteğe bağlı, taslak.',
            'Count beats between higher clicks. Optional draft.',
          ),
          task: const PackageTask(
            PackageTaskKind.meterChoice,
            MeterChoice.exerciseId,
          ),
          optional: true,
        ),
        _singStep(
          'tonal-centre.l1',
          tr('Söyle: 1, 5, 3, 1', 'Sing: 1, 5, 3, 1'),
          tr(
            'Tonun 1., 5. ve 3. derecesi, sonra yine 1. Puansız, isteğe bağlı.',
            'Degrees 1, 5 and 3 of the key, then 1 again. Unscored, optional.',
          ),
          'sing-s6-degrees',
        ),
        _check(
          'tonal-centre.l1.check',
          first,
          tr(
            'İki bölüm: derece 1, 3, 5, ardından inen altı aralık.',
            'Two parts: degrees 1, 3, 5, then six intervals going down.',
          ),
          [
            (_deg, 'draft-degree-135', 'tonal-centre.l1.s1'),
            (_int, 'draft-interval-six-down', 'tonal-centre.l1.s2'),
          ],
        ),
      ],
    ),
    PackageLevel(
      id: 'tonal-centre.l2',
      number: first + 1,
      title: tr('Dizinin basamakları', 'The steps of the scale'),
      goal: tr(
        'Dizinin altı derecesini tanı; ilk ritim diktesini yaz.',
        'Know six degrees of the scale; write your first rhythm '
            'dictation.',
      ),
      steps: [
        _step(
          'tonal-centre.l2.s1',
          tr('Yeni: derece 2, 4, 6', 'New: degrees 2, 4, 6'),
          tr('Altı dereceden seç.', 'Choose from six degrees.'),
          _deg,
          'draft-degree-six',
        ),
        _step(
          'tonal-centre.l2.s2',
          tr('Ritim diktesi: hangi çizim?', 'Rhythm dictation: which one?'),
          tr(
            'Bir ölçü çalar; üç çizimden çalınanı seç.',
            'One measure plays; pick it from three drawings.',
          ),
          _rd,
          'draft-rhythm-dictation-b1',
        ),
        _step(
          'tonal-centre.l2.s3',
          _dictationTitle(4),
          _dictationSubtitle(4),
          _mel,
          'draft-dictation-4',
        ),
        _step(
          'tonal-centre.l2.s4',
          tr('Yeni: on altılıklar', 'New: sixteenth notes'),
          tr('Bir vuruşta dört hızlı dokunuş.', 'Four quick taps in one beat.'),
          _rhy,
          'concept-sixteenths',
        ),
        _singStep(
          'tonal-centre.l2',
          tr("Söyle: 1'den 6'ya", 'Sing: from 1 to 6'),
          tr(
            '1-2-3-4-5-6-5: dizinin basamakları. Puansız, isteğe bağlı.',
            '1-2-3-4-5-6-5: the steps of the scale. Unscored, optional.',
          ),
          'sing-s7-scale',
        ),
        _check(
          'tonal-centre.l2.check',
          first + 1,
          tr(
            'İki bölüm: altı derece, ardından on altılıklar.',
            'Two parts: six degrees, then sixteenth notes.',
          ),
          [
            (_deg, 'draft-degree-six', 'tonal-centre.l2.s1'),
            (_rhy, 'concept-sixteenths', 'tonal-centre.l2.s4'),
          ],
        ),
      ],
    ),
    PackageLevel(
      id: 'tonal-centre.l3',
      number: first + 2,
      title: tr('Yeden ses ve oktav', 'Leading tone and octave'),
      goal: tr(
        'Yedi dereceyi ve oktavı tanı. Akor rengi kayıtlar onaylanınca '
            'eklenecek.',
        'Know all seven degrees and the octave. Chord colour joins once '
            'the recordings are approved.',
      ),
      steps: [
        _step(
          'tonal-centre.l3.s1',
          tr('Yeni: derece 7, yeden ses', 'New: degree 7, the leading tone'),
          tr('Yedi dereceden seç.', 'Choose from seven degrees.'),
          _deg,
          'draft-degree-seven',
        ),
        _step(
          'tonal-centre.l3.s2',
          tr('Yeni: oktav', 'New: the octave'),
          tr(
            'Do–Do\' örneğini dinle; yedi aralıktan seç.',
            "Hear Do–Do'; choose from seven intervals.",
          ),
          _int,
          'draft-interval-octave',
        ),
        // s3: recorded chord colour (maj/min), closed until approved.
        _step(
          'tonal-centre.l3.s4',
          _dictationTitle(5),
          _dictationSubtitle(5),
          _mel,
          'draft-dictation-5',
        ),
        _conceptStep(
          'tonal-centre.l3',
          tr('Ritim: 6/8', 'Rhythm: 6/8'),
          tr(
            'İki büyük vuruş, her biri üç sekizlik. İsteğe bağlı.',
            'Two big beats of three eighths each. Optional.',
          ),
          'concept-six-eight',
        ),
        _singStep(
          'tonal-centre.l3',
          tr('Söyle: yeden ses', 'Sing: the leading note'),
          tr(
            '8-7-8-5-1: yeden ses yukarı çözülür. Puansız, isteğe bağlı.',
            '8-7-8-5-1: the leading note resolves up. Unscored, optional.',
          ),
          'sing-s8-leading',
        ),
        _check(
          'tonal-centre.l3.check',
          first + 2,
          tr(
            'İki bölüm: yedi derece, ardından oktavlı yedi aralık.',
            'Two parts: seven degrees, then seven intervals with the '
                'octave.',
          ),
          [
            (_deg, 'draft-degree-seven', 'tonal-centre.l3.s1'),
            (_int, 'draft-interval-octave', 'tonal-centre.l3.s2'),
          ],
        ),
      ],
    ),
  ],
);

/// P4 "Renkler": sixths and sevenths, the first scales, mixed direction.
LearningPackage _colours(int first) => LearningPackage(
  id: coloursId,
  title: tr('Renkler', 'Colours'),
  levels: [
    PackageLevel(
      id: 'colours.l1',
      number: first,
      title: tr('Altılılar ve ilk diziler', 'Sixths and the first scales'),
      goal: tr(
        'Büyük ve küçük 6\'lıyı, majör ve doğal minör diziyi tanı.',
        'Know the major and minor sixth, the major and natural minor '
            'scale.',
      ),
      steps: [
        _step(
          'colours.l1.s1',
          tr('Yeni: büyük ve küçük 6\'lı', 'New: major and minor sixth'),
          tr('Dokuz aralıktan seç.', 'Choose from nine intervals.'),
          _int,
          'draft-interval-sixths',
        ),
        _step(
          'colours.l1.s2',
          tr('Majör mü, minör mü?', 'Major or minor?'),
          tr(
            'Dizi yukarı çıkar; majör mü doğal minör mü? Sekiz soru.',
            'The scale goes up; major or natural minor? Eight items.',
          ),
          _scale,
          'draft-scale-major-minor',
        ),
        // s3: recorded chord colour (+ dim, aug), closed until approved.
        _step(
          'colours.l1.s4',
          tr('Yeni: senkop', 'New: syncopation'),
          tr(
            'Kısa–uzun–kısa; yalnız kulağınla.',
            'Short–long–short; by ear only.',
          ),
          _rhy,
          'concept-syncopation',
        ),
        _singStep(
          'colours.l1',
          tr('Söyle: minör beşli', 'Sing: the minor five'),
          tr(
            '1-2-♭3-4-5 (Do Re Mi♭ Fa Sol). Puansız, isteğe bağlı.',
            '1-2-♭3-4-5 (Do Re Mi♭ Fa Sol). Unscored, optional.',
          ),
          'sing-s9-minor',
        ),
        _check(
          'colours.l1.check',
          first,
          tr(
            'İki bölüm: dokuz aralık, ardından majör ya da minör dizi.',
            'Two parts: nine intervals, then major or minor scale.',
          ),
          [
            (_int, 'draft-interval-sixths', 'colours.l1.s1'),
            (_scale, 'draft-scale-major-minor', 'colours.l1.s2'),
          ],
        ),
      ],
    ),
    PackageLevel(
      id: 'colours.l2',
      number: first + 1,
      title: tr('Armonik minör, iki yön', 'Harmonic minor, both ways'),
      goal: tr(
        'Armonik minörü ayır; aralığı yön her soruda değişirken tanı.',
        'Tell harmonic minor apart; know the interval when the '
            'direction changes every item.',
      ),
      steps: [
        _step(
          'colours.l2.s1',
          tr('Yeni: armonik minör', 'New: harmonic minor'),
          tr('Üç diziden seç.', 'Choose from three scales.'),
          _scale,
          'draft-scale-harmonic',
        ),
        _step(
          'colours.l2.s2',
          tr('Dokuz aralık, yön karışık', 'Nine intervals, either way'),
          tr(
            'İkinci ses bazen yukarıda, bazen aşağıda.',
            'The second tone is sometimes higher, sometimes lower.',
          ),
          _int,
          'draft-interval-nine-mixed',
        ),
        // s3: recorded major inversions, closed until approved.
        _step(
          'colours.l2.s4',
          _dictationTitle(6),
          _dictationSubtitle(6),
          _mel,
          'draft-dictation-6',
        ),
        _conceptStep(
          'colours.l2',
          tr('Ritim: 5/8 · 2+3', 'Rhythm: 5/8 · 2+3'),
          tr(
            'Kısa–uzun gruplar. İsteğe bağlı.',
            'Short–long groups. Optional.',
          ),
          'concept-aksak-5-8',
        ),
        _singStep(
          'colours.l2',
          tr('Söyle: inen aralıklar', 'Sing: falling intervals'),
          tr(
            '8-5-3-1: oktavdan aşağı. Puansız, isteğe bağlı.',
            '8-5-3-1: down from the octave. Unscored, optional.',
          ),
          'sing-s10-down',
        ),
        _check(
          'colours.l2.check',
          first + 1,
          tr(
            'İki bölüm: üç dizi, ardından yön karışık dokuz aralık.',
            'Two parts: three scales, then nine intervals either way.',
          ),
          [
            (_scale, 'draft-scale-harmonic', 'colours.l2.s1'),
            (_int, 'draft-interval-nine-mixed', 'colours.l2.s2'),
          ],
        ),
      ],
    ),
    PackageLevel(
      id: 'colours.l3',
      number: first + 2,
      title: tr('Yedililer', 'Sevenths'),
      goal: tr(
        'Küçük ve büyük 7\'liyi, iki pentatoniği tanı; ritim merdivenini '
            'bitir.',
        'Know the minor and major seventh and both pentatonics; finish '
            'the rhythm ladder.',
      ),
      steps: [
        _step(
          'colours.l3.s1',
          tr('Yeni: küçük ve büyük 7\'li', 'New: minor and major seventh'),
          tr('On bir aralıktan seç.', 'Choose from eleven intervals.'),
          _int,
          'draft-interval-sevenths',
        ),
        _step(
          'colours.l3.s2',
          tr('Yeni: pentatonik diziler', 'New: pentatonic scales'),
          tr('Beş diziden seç.', 'Choose from five scales.'),
          _scale,
          'draft-scale-pentatonic',
        ),
        // s3: recorded dominant 7th, closed until approved.
        _step(
          'colours.l3.s4',
          tr('Yeni: 7/8 · 2+2+3 ve 3+2+2', 'New: 7/8 · 2+2+3 and 3+2+2'),
          tr(
            'Kısa–kısa–uzun, sonra uzun–kısa–kısa gruplar.',
            'Short–short–long, then long–short–short groups.',
          ),
          _rhy,
          'concept-aksak-7-8',
        ),
        _singStep(
          'colours.l3',
          tr('Söyle: pentatonik', 'Sing: the pentatonic'),
          tr(
            '1-2-3-5-6 (Do Re Mi Sol La). Puansız, isteğe bağlı.',
            '1-2-3-5-6 (Do Re Mi Sol La). Unscored, optional.',
          ),
          'sing-s11-penta',
        ),
        _check(
          'colours.l3.check',
          first + 2,
          tr(
            'İki bölüm: on bir aralık, ardından 7/8 gruplaması.',
            'Two parts: eleven intervals, then the 7/8 grouping.',
          ),
          [
            (_int, 'draft-interval-sevenths', 'colours.l3.s1'),
            (_rhy, 'concept-aksak-7-8', 'colours.l3.s4'),
          ],
        ),
      ],
    ),
  ],
);

/// P5 "Yürüyüşler ve Modlar": the tritone, modes, altered degrees, low and
/// high. Progression steps wait for recordings.
LearningPackage _progressionsModes(int first) => LearningPackage(
  id: progressionsModesId,
  title: tr('Yürüyüşler ve Modlar', 'Progressions and Modes'),
  levels: [
    PackageLevel(
      id: 'progressions-modes.l1',
      number: first,
      title: tr('Triton ve iki mod', 'The tritone and two modes'),
      goal: tr(
        'On iki aralığı tamamla; Dor ve Miksolidya\'yı tanı; ritmi kutulardan '
            'kur.',
        'Complete the twelve intervals; know Dorian and Mixolydian; build '
            'a rhythm from boxes.',
      ),
      steps: [
        _step(
          'progressions-modes.l1.s1',
          tr('Yeni: triton', 'New: the tritone'),
          tr('On iki aralıktan seç.', 'Choose from twelve intervals.'),
          _int,
          'draft-interval-tritone',
        ),
        _step(
          'progressions-modes.l1.s2',
          tr('Yeni: Dor ve Miksolidya', 'New: Dorian and Mixolydian'),
          tr('Yedi diziden seç.', 'Choose from seven scales.'),
          _scale,
          'draft-scale-modes',
        ),
        // s3: recorded progressions, closed until approved.
        _step(
          'progressions-modes.l1.s4',
          tr('Ritim diktesi: kutulardan kur', 'Rhythm dictation: build it'),
          tr(
            'Dörtlük, sekizlik, ikilik ve sus kutularıyla ölçüyü kur.',
            'Build the measure from quarter, eighth, half and rest boxes.',
          ),
          _rd,
          'draft-rhythm-dictation-b2',
        ),
        _conceptStep(
          'progressions-modes.l1',
          tr('Ritim: 9/8 · 2+2+2+3', 'Rhythm: 9/8 · 2+2+2+3'),
          tr(
            'Üç kısa grup, bir uzun grup. İsteğe bağlı.',
            'Three short groups, one long group. Optional.',
          ),
          'concept-aksak-9-8',
        ),
        _singStep(
          'progressions-modes.l1',
          tr('Söyle: uzun dalga', 'Sing: a long wave'),
          tr(
            'Altı notalık bir dalga: çık, in. Puansız, isteğe bağlı.',
            'A six-note wave: up, then down. Unscored, optional.',
          ),
          'l11-wave',
        ),
        _check(
          'progressions-modes.l1.check',
          first,
          tr(
            'İki bölüm: on iki aralık, ardından yedi dizi.',
            'Two parts: twelve intervals, then seven scales.',
          ),
          [
            (_int, 'draft-interval-tritone', 'progressions-modes.l1.s1'),
            (_scale, 'draft-scale-modes', 'progressions-modes.l1.s2'),
          ],
        ),
      ],
    ),
    PackageLevel(
      id: 'progressions-modes.l2',
      number: first + 1,
      title: tr('Değiştirilmiş dereceler', 'Altered degrees'),
      goal: tr(
        '♭3, ♯4 ve ♭7 dereceleri ile Lidya ve Frig\'i tanı; ritmi tek '
            'dinlemede yakala.',
        'Know the ♭3, ♯4 and ♭7 degrees, Lydian and Phrygian; catch a '
            'rhythm in one listen.',
      ),
      steps: [
        _step(
          'progressions-modes.l2.s1',
          tr('Yeni: ♭3, ♯4, ♭7', 'New: ♭3, ♯4, ♭7'),
          tr('On dereceden seç.', 'Choose from ten degrees.'),
          _deg,
          'draft-degree-altered',
        ),
        _step(
          'progressions-modes.l2.s2',
          tr('Yeni: Lidya ve Frig', 'New: Lydian and Phrygian'),
          tr('Dokuz diziden seç.', 'Choose from nine scales.'),
          _scale,
          'draft-scale-nine',
        ),
        // s3: recorded maj7/min7, closed until approved.
        _step(
          'progressions-modes.l2.s4',
          tr('Yeni: üçleme', 'New: triplets'),
          tr(
            'Bir vuruşa üç eşit dokunuş; yalnız kulağınla.',
            'Three even taps in one beat; by ear only.',
          ),
          _rhy,
          'concept-triplets',
        ),
        _singStep(
          'progressions-modes.l2',
          tr('Söyle: minör altılı', 'Sing: the minor six'),
          tr(
            '1-2-♭3-4-5-♭6 (Do Re Mi♭ Fa Sol La♭). Puansız, isteğe bağlı.',
            '1-2-♭3-4-5-♭6 (Do Re Mi♭ Fa Sol La♭). Unscored, optional.',
          ),
          'l11-minor',
        ),
        _check(
          'progressions-modes.l2.check',
          first + 1,
          tr(
            'İki bölüm: on derece, ardından üçleme.',
            'Two parts: ten degrees, then triplets.',
          ),
          [
            (_deg, 'draft-degree-altered', 'progressions-modes.l2.s1'),
            (_rhy, 'concept-triplets', 'progressions-modes.l2.s4'),
          ],
        ),
      ],
    ),
    PackageLevel(
      id: 'progressions-modes.l3',
      number: first + 2,
      title: tr('Pes ve tiz', 'Low and high'),
      goal: tr(
        'Dereceleri ve dizileri ton pes ya da tizken de tanı.',
        'Know degrees and scales when the key is low or high.',
      ),
      steps: [
        _step(
          'progressions-modes.l3.s1',
          tr('On derece, pes ve tiz', 'Ten degrees, low and high'),
          tr(
            'Ton bazen pes, bazen tiz bölgede.',
            'The key is sometimes low, sometimes high.',
          ),
          _deg,
          'draft-degree-register',
        ),
        _step(
          'progressions-modes.l3.s2',
          tr('Dokuz dizi, pes ve tiz', 'Nine scales, low and high'),
          tr(
            'Dizi bazen pes, bazen tiz bölgede.',
            'The scale is sometimes low, sometimes high.',
          ),
          _scale,
          'draft-scale-register',
        ),
        // s3: recorded ø7/°7, closed until approved.
        _step(
          'progressions-modes.l3.s4',
          _dictationTitle(7),
          _dictationSubtitle(7),
          _mel,
          'draft-dictation-7',
        ),
        _conceptStep(
          'progressions-modes.l3',
          tr('Ritim: değişen ölçü', 'Rhythm: changing metre'),
          tr(
            '2/4 ile 3/4 arasında geçişi dinle. İsteğe bağlı.',
            'Hear the switch between 2/4 and 3/4. Optional.',
          ),
          changingMeterConceptId,
        ),
        _singStep(
          'progressions-modes.l3',
          tr('Söyle: çanak', 'Sing: the bowl'),
          tr(
            '5-3-1, sonra yine yukarı: atlamalı altı nota. Puansız, isteğe bağlı.',
            '5-3-1, then back up: six notes with leaps. Unscored, optional.',
          ),
          'l12-bowl',
        ),
        _check(
          'progressions-modes.l3.check',
          first + 2,
          tr(
            'İki bölüm: pes ve tiz derece, ardından pes ve tiz dizi.',
            'Two parts: degrees low and high, then scales low and high.',
          ),
          [
            (_deg, 'draft-degree-register', 'progressions-modes.l3.s1'),
            (_scale, 'draft-scale-register', 'progressions-modes.l3.s2'),
          ],
        ),
      ],
    ),
  ],
);

/// P6 "Karma Prova": nothing new, everything mixed, then timed. The last
/// package: after Seviye 17 the programme is complete.
LearningPackage _mixedRehearsal(int first) => LearningPackage(
  id: mixedRehearsalId,
  title: tr('Karma Prova', 'Mixed Rehearsal'),
  levels: [
    PackageLevel(
      id: 'mixed-rehearsal.l1',
      number: first,
      title: tr('Karışık havuz', 'The mixed pool'),
      goal: tr(
        'On iki aralığı her yönde ve her bölgede tanı; senkoplu ritmi kur.',
        'Know all twelve intervals either way in every register; build a '
            'syncopated rhythm.',
      ),
      steps: [
        _step(
          'mixed-rehearsal.l1.s1',
          tr('On iki aralık, her yerde', 'Twelve intervals, everywhere'),
          tr(
            'Yön ve bölge her soruda değişir.',
            'Direction and register change every item.',
          ),
          _int,
          'draft-interval-twelve-mixed',
        ),
        // s2: recorded mixed chords, closed until approved.
        _step(
          'mixed-rehearsal.l1.s3',
          tr('Usta ritim: on iki vuruş', 'Master rhythm: twelve beats'),
          tr(
            'Sus, noktalı ve senkop. Tek dinleme.',
            'Rests, dotted rhythm and syncopation. One listen.',
          ),
          _rhy,
          masterConcept12,
        ),
        _step(
          'mixed-rehearsal.l1.s4',
          tr(
            'Ritim diktesi: senkop ve noktalı',
            'Rhythm dictation: syncopation and dots',
          ),
          tr(
            'Senkop ve noktalı dörtlük kutuları da var.',
            'Syncopation and dotted-quarter boxes join.',
          ),
          _rd,
          'draft-rhythm-dictation-b3',
        ),
        _singStep(
          'mixed-rehearsal.l1',
          tr('Söyle: çık ve dön', 'Sing: up and turn'),
          tr(
            'Yedi nota: beşliye çık, geri dön. Puansız, isteğe bağlı.',
            'Seven notes: up to the fifth and back. Unscored, optional.',
          ),
          'l13-turn',
        ),
        _check(
          'mixed-rehearsal.l1.check',
          first,
          tr(
            'İki bölüm: on iki aralık, ardından on iki vuruşluk usta ritim.',
            'Two parts: twelve intervals, then the twelve-beat master '
                'rhythm.',
          ),
          [
            (_int, 'draft-interval-twelve-mixed', 'mixed-rehearsal.l1.s1'),
            (_rhy, masterConcept12, 'mixed-rehearsal.l1.s3'),
          ],
        ),
      ],
    ),
    PackageLevel(
      id: 'mixed-rehearsal.l2',
      number: first + 1,
      title: tr('Süreli', 'Against the clock'),
      goal: tr(
        'Dereceyi ve diziyi ses bittikten sonra 15 saniyede bul.',
        'Name the degree and the scale within 15 seconds of the sound.',
      ),
      steps: [
        _step(
          'mixed-rehearsal.l2.s1',
          tr('On derece, süreli', 'Ten degrees, timed'),
          tr(
            'Ses bittikten sonra her soruda 15 saniye.',
            '15 seconds per item once the sound ends.',
          ),
          _deg,
          'draft-degree-timed',
        ),
        _step(
          'mixed-rehearsal.l2.s2',
          tr('Dokuz dizi, süreli', 'Nine scales, timed'),
          tr(
            'Ses bittikten sonra her soruda 15 saniye.',
            '15 seconds per item once the sound ends.',
          ),
          _scale,
          'draft-scale-timed',
        ),
        // s3: recorded progressions, timed; closed until approved.
        _step(
          'mixed-rehearsal.l2.s4',
          tr('Usta ritim: on dört vuruş', 'Master rhythm: fourteen beats'),
          tr(
            'Uzun değer ve on altılıklar. Tek dinleme.',
            'Long values and sixteenths. One listen.',
          ),
          _rhy,
          masterConcept14,
        ),
        _singStep(
          'mixed-rehearsal.l2',
          tr('Söyle: büyük kemer', 'Sing: the great arch'),
          tr(
            '1-3-5-6-5-3-1. Puansız, isteğe bağlı.',
            '1-3-5-6-5-3-1. Unscored, optional.',
          ),
          'l13-arch',
        ),
        _check(
          'mixed-rehearsal.l2.check',
          first + 1,
          tr(
            'İki bölüm: süreli derece, ardından süreli dizi.',
            'Two parts: timed degrees, then timed scales.',
          ),
          [
            (_deg, 'draft-degree-timed', 'mixed-rehearsal.l2.s1'),
            (_scale, 'draft-scale-timed', 'mixed-rehearsal.l2.s2'),
          ],
        ),
      ],
    ),
    PackageLevel(
      id: 'mixed-rehearsal.l3',
      number: first + 2,
      title: tr('Karma işitme denemesi', 'Mixed hearing trial'),
      goal: tr(
        'Aralık, derece ve diziyi tek turda karışık tanı; önce süresiz, '
            'sonra süreli.',
        'Know intervals, degrees and scales mixed in one round; first '
            'untimed, then timed.',
      ),
      steps: [
        _step(
          'mixed-rehearsal.l3.s1',
          tr('Karma tur', 'Mixed round'),
          tr(
            'Aralık, derece ve dizi soruları karışık; süre yok.',
            'Interval, degree and scale items mixed; no time limit.',
          ),
          _mix,
          'draft-mixed',
        ),
        _step(
          'mixed-rehearsal.l3.s2',
          tr('Karma tur, süreli', 'Mixed round, timed'),
          tr(
            'Aynı tur; ses bittikten sonra her soruda 15 saniye.',
            'The same round; 15 seconds per item once the sound ends.',
          ),
          _mix,
          'draft-mixed-timed',
        ),
        _step(
          'mixed-rehearsal.l3.s3',
          tr('Usta ritim: on altı vuruş', 'Master rhythm: sixteen beats'),
          tr(
            'Üçleme ve senkop, tek dinleme.',
            'Triplets and syncopation, one listen.',
          ),
          _rhy,
          masterConcept16,
        ),
        _step(
          'mixed-rehearsal.l3.s4',
          tr(
            'Ezgi diktesi: 7 nota, iki dinleme',
            'Melodic dictation: 7 notes, two listens',
          ),
          tr(
            'Her ezgiyi en fazla iki kez dinleyebilirsin.',
            'You can hear each melody at most twice.',
          ),
          _mel,
          'draft-dictation-7-two-listens',
        ),
        _singStep(
          'mixed-rehearsal.l3',
          tr('Söyle: majör gam', 'Sing: the major scale'),
          tr(
            "Do'dan Do'ya sekiz nota. Puansız, isteğe bağlı.",
            'Eight notes from Do to Do. Unscored, optional.',
          ),
          'l14-major',
        ),
        _check(
          'mixed-rehearsal.l3.check',
          first + 2,
          tr(
            'İki bölüm: süreli karma tur, ardından on altı vuruşluk usta '
                'ritim.',
            'Two parts: the timed mixed round, then the sixteen-beat master '
                'rhythm.',
          ),
          [
            (_mix, 'draft-mixed-timed', 'mixed-rehearsal.l3.s2'),
            (_rhy, masterConcept16, 'mixed-rehearsal.l3.s3'),
          ],
        ),
      ],
    ),
  ],
);

// ---- Ledger ----

/// One finished practice attempt: a valid result of the step's exercise.
class PracticeMark {
  const PracticeMark({
    required this.attemptId,
    required this.day,
    required this.seq,
    required this.clean,
    this.imported = false,
  });
  final String attemptId;

  /// Reused from history at the one-time migration, not done in the
  /// package: it counts for the step but never ticks a day's route.
  final bool imported;

  /// Local day key the attempt finished on.
  final String day;

  /// Ledger order (monotonic), to compare with check attempts.
  final int seq;

  /// Met the exercise's own clean criterion.
  final bool clean;

  Map<String, Object?> toJson() => {
    'a': attemptId,
    'd': day,
    'n': seq,
    'c': clean,
    if (imported) 'i': true,
  };

  static PracticeMark? fromJson(Object? j) {
    if (j is! Map) return null;
    final a = j['a'], d = j['d'], n = j['n'], c = j['c'];
    if (a is! String || d is! String || n is! int || c is! bool) return null;
    return PracticeMark(
      attemptId: a,
      day: d,
      seq: n,
      clean: c,
      imported: j['i'] == true,
    );
  }
}

/// One finished level check: every part ran with a valid result in one go.
class CheckMark {
  const CheckMark({
    required this.attemptIds,
    required this.day,
    required this.seq,
    required this.partsPassed,
  });
  final List<String> attemptIds;
  final String day;
  final int seq;

  /// Per part, in the check's order: met its clean criterion.
  final List<bool> partsPassed;

  bool get passed => partsPassed.every((p) => p);

  Map<String, Object?> toJson() => {
    'a': attemptIds,
    'd': day,
    'n': seq,
    'p': partsPassed,
  };

  static CheckMark? fromJson(Object? j) {
    if (j is! Map) return null;
    final a = j['a'], d = j['d'], n = j['n'], p = j['p'];
    if (a is! List || d is! String || n is! int || p is! List) return null;
    if (a.any((e) => e is! String) || p.any((e) => e is! bool)) return null;
    if (a.isEmpty || a.length != p.length) return null;
    return CheckMark(
      attemptIds: a.cast<String>(),
      day: d,
      seq: n,
      partsPassed: p.cast<bool>(),
    );
  }
}

/// A package's own progress, stored apart from skill-path progress.
/// Idempotent: an attempt id is counted once, wherever it arrives from.
class PackageLedger {
  final Map<String, List<PracticeMark>> practice = {};
  final Map<String, List<CheckMark>> checks = {};

  /// Whether old history results were looked at once (migration).
  bool imported = false;
  int _seq = 0;

  static const maxMarksPerStep = 20;

  bool knows(String attemptId) =>
      practice.values.any((l) => l.any((m) => m.attemptId == attemptId)) ||
      checks.values.any((l) => l.any((m) => m.attemptIds.contains(attemptId)));

  /// Records a practice attempt; false when the attempt was already known.
  bool addPractice(
    String stepId, {
    required String attemptId,
    required String day,
    required bool clean,
    bool imported = false,
  }) {
    if (knows(attemptId)) return false;
    final list = practice.putIfAbsent(stepId, () => []);
    list.add(
      PracticeMark(
        attemptId: attemptId,
        day: day,
        seq: ++_seq,
        clean: clean,
        imported: imported,
      ),
    );
    if (list.length > maxMarksPerStep) _trim(list);
    return true;
  }

  /// Drops the oldest mark that is not the first clean mark of one of the
  /// step's first two clean days, so many later misses never undo
  /// "learned" or "finished" (two-day rule).
  static void _trim(List<PracticeMark> list) {
    final keep = <PracticeMark>{};
    final days = <String>{};
    for (final m in list) {
      if (!m.clean || days.contains(m.day)) continue;
      days.add(m.day);
      keep.add(m);
      if (days.length == 2) break;
    }
    final i = list.indexWhere((m) => !keep.contains(m));
    list.removeAt(i < 0 ? 0 : i);
  }

  /// Records a check attempt; false when any of its attempts was known.
  bool addCheck(
    String stepId, {
    required List<String> attemptIds,
    required String day,
    required List<bool> partsPassed,
  }) {
    if (attemptIds.isEmpty || attemptIds.length != partsPassed.length) {
      return false;
    }
    if (attemptIds.any(knows) ||
        attemptIds.toSet().length != attemptIds.length) {
      return false;
    }
    final list = checks.putIfAbsent(stepId, () => []);
    list.add(
      CheckMark(
        attemptIds: attemptIds,
        day: day,
        seq: ++_seq,
        partsPassed: partsPassed,
      ),
    );
    if (list.length > maxMarksPerStep) list.removeAt(0);
    return true;
  }

  /// The step was tried with a valid result (any score).
  bool practiced(String stepId) => (practice[stepId] ?? const []).isNotEmpty;

  /// The step is learned: one attempt met its exercise's own clean
  /// criterion (user decision 2026-12-02: a round below it, e.g. 4/8 at
  /// chance, does not move the learner on). Learned is enough to move on
  /// to the next step; [mastered] needs a second day.
  bool passed(String stepId) =>
      (practice[stepId] ?? const []).any((m) => m.clean);

  /// Days with a clean attempt of the step, oldest first.
  List<String> cleanDays(String stepId) {
    final days = <String>{
      for (final m in practice[stepId] ?? const <PracticeMark>[])
        if (m.clean) m.day,
    }.toList()..sort();
    return days;
  }

  /// Two-day rule (user decision 2026-12-04): a step is finished only when
  /// it was clean on two different days.
  bool mastered(String stepId) => cleanDays(stepId).length >= 2;

  /// Learned on an earlier day and not yet mastered: due today.
  bool reviewDue(String stepId, String today) {
    final days = cleanDays(stepId);
    return days.length == 1 && days.single.compareTo(today) < 0;
  }

  /// The day the level check was first passed, or null.
  String? passedOn(String checkId) => (checks[checkId] ?? const <CheckMark>[])
      .where((c) => c.passed)
      .firstOrNull
      ?.day;
  bool checkPassed(String stepId) =>
      (checks[stepId] ?? const []).any((c) => c.passed);
  CheckMark? lastCheck(String stepId) => checks[stepId]?.lastOrNull;

  /// Rounds finished in the package on [day]: practice attempts (not
  /// imported) and level checks.
  int roundsOn(String day) =>
      practice.values.fold(
        0,
        (n, l) => n + l.where((m) => !m.imported && m.day == day).length,
      ) +
      checks.values.fold(0, (n, l) => n + l.where((m) => m.day == day).length);

  /// Whether anything was finished in the package on [day].
  bool activeOn(String day) =>
      practice.values.any((l) => l.any((m) => !m.imported && m.day == day)) ||
      checks.values.any((l) => l.any((m) => m.day == day));

  Map<String, Object?> toJson() => {
    'practice': {
      for (final e in practice.entries)
        e.key: [for (final m in e.value) m.toJson()],
    },
    'checks': {
      for (final e in checks.entries)
        e.key: [for (final m in e.value) m.toJson()],
    },
    'imported': imported,
    'seq': _seq,
  };

  static PackageLedger fromJson(Object? j) {
    final l = PackageLedger();
    if (j is! Map) return l;
    final p = j['practice'], c = j['checks'];
    if (p is Map) {
      p.forEach((k, v) {
        if (k is! String || v is! List) return;
        final marks = [for (final m in v) ?PracticeMark.fromJson(m)];
        if (marks.isNotEmpty) l.practice[k] = marks;
      });
    }
    if (c is Map) {
      c.forEach((k, v) {
        if (k is! String || v is! List) return;
        final marks = [for (final m in v) ?CheckMark.fromJson(m)];
        if (marks.isNotEmpty) l.checks[k] = marks;
      });
    }
    l.imported = j['imported'] == true;
    var seq = j['seq'] is int ? j['seq'] as int : 0;
    for (final m in l.practice.values.expand((x) => x)) {
      if (m.seq > seq) seq = m.seq;
    }
    for (final m in l.checks.values.expand((x) => x)) {
      if (m.seq > seq) seq = m.seq;
    }
    l._seq = seq;
    return l;
  }
}

// ---- The one "what next" decision ----

/// Mastered steps a level check waits for (user decision K9, 2026-12-04):
/// at least two required steps finished on a second day, so a level is
/// never passed on the day it was started. A level with fewer required
/// steps waits for all of them.
const checkNeedsMastered = 2;

/// Whether [level]'s check may be taken: already passed once (a passed
/// level may be checked again), or enough required steps are mastered.
bool levelCheckOpen(PackageLevel level, PackageLedger ledger) {
  if (ledger.checkPassed(level.check.id)) return true;
  final required = level.required;
  final needed = required.length < checkNeedsMastered
      ? required.length
      : checkNeedsMastered;
  return required.where((s) => ledger.mastered(s.id)).length >= needed;
}

/// Where the learner is in a package, computed from its ledger alone. Today
/// and Exercises both read this; neither works out "next" on its own.
class PackageCursor {
  PackageCursor._({
    required this.package,
    required this.level,
    required this.step,
    required this.review,
    required this.failedParts,
    required this.finished,
    required this.unlocked,
    this.dueReview = false,
    this.checkOpen = true,
    this.checkWaiting = false,
    this.spaced,
    this.programmeDone = false,
  });

  /// [base] with a spaced review in its place when one is to be offered
  /// today ([programmeCursor]); null otherwise.
  static PackageCursor? _spacedOn(
    PackageCursor base,
    PackageLedger Function(String) ledgerOf,
    String today,
    StepReviews reviews,
  ) {
    final done = base.finished;
    // Never before a failed check's review or a two-day review.
    if (!done && (base.review != null || base.dueReview)) return null;
    final limit = done ? spacedPerDayAfterProgramme : spacedPerDayInProgramme;
    if (reviews.doneOn(today) >= limit) return null;
    var kind = SpacedKind.due;
    var step = nextSpacedStep(ledgerOf, today, reviews);
    if (step == null && done) {
      step = weakestStep(ledgerOf, today);
      kind = SpacedKind.weakest;
    }
    if (step == null) return null;
    final package = learningPackages.firstWhere(
      (p) => p.stepById(step!.id) != null,
    );
    final ledger = ledgerOf(package.id);
    final unlocked = <String>{};
    for (final level in package.levels) {
      unlocked.add(level.id);
      if (!ledger.checkPassed(level.check.id)) break;
    }
    return PackageCursor._(
      package: package,
      level: package.levelOf(step.id),
      step: step,
      review: null,
      failedParts: const [],
      finished: false,
      unlocked: unlocked,
      spaced: kind,
      programmeDone: done,
    );
  }

  /// Pure: the package's state for [ledger].
  ///
  /// - Level 1 is open; level n+1 opens once level n's check has a passed
  ///   attempt. Nothing else opens a level.
  /// - The current level is the first open one whose check is not passed.
  /// - Next is the first required practice step not passed (no clean
  ///   attempt yet), then the check; an optional warm-up is never next.
  /// - The check opens only once [levelCheckOpen] holds (K9: two required
  ///   steps mastered on a second day). Until then, with every required
  ///   step learned, next is the first one not yet mastered and
  ///   [checkWaiting] is set: never null, which would mean finished.
  /// - After a failed check, the review step of a failed part comes first,
  ///   until it has an attempt newer than that check; then the check again.
  /// - With [today]: a passed level's consolidation re-check is due
  ///   [consolidationDays] after the check was passed and comes before
  ///   new work; then steps learned on an earlier day and not yet mastered
  ///   (two-day rule) come before the next new step.
  ///
  /// [skip]: the first [skip] levels count as passed (the programme ladder
  /// never goes back below the highest passed level, whichever package
  /// holds it).
  factory PackageCursor.of(
    LearningPackage package,
    PackageLedger ledger, {
    String? today,
    int skip = 0,
  }) {
    if (today != null) {
      final firm = _dueConsolidation(package, ledger, today);
      if (firm != null) return firm;
    }
    final unlocked = <String>{};
    PackageLevel? current;
    for (final (i, level) in package.levels.indexed) {
      unlocked.add(level.id);
      if (i >= skip && !ledger.checkPassed(level.check.id)) {
        current = level;
        break;
      }
    }
    if (current == null) {
      return PackageCursor._(
        package: package,
        level: package.levels.last,
        step: null,
        review: null,
        failedParts: const [],
        finished: true,
        unlocked: unlocked,
      );
    }
    final check = current.check;
    final last = ledger.lastCheck(check.id);
    final failed = <CheckPart>[
      if (last != null && !last.passed)
        for (var i = 0; i < check.parts.length; i++)
          if (i >= last.partsPassed.length || !last.partsPassed[i])
            check.parts[i],
    ];
    PackageStep? review;
    if (last != null && failed.isNotEmpty) {
      for (final part in failed) {
        final marks = ledger.practice[part.reviewStepId] ?? const [];
        if (!marks.any((m) => m.seq > last.seq)) {
          review = package.stepById(part.reviewStepId);
          break;
        }
      }
    }
    final due = review != null || today == null
        ? null
        : [
            for (final l in package.levels)
              if (unlocked.contains(l.id)) ...l.required,
          ].where((s) => ledger.reviewDue(s.id, today)).firstOrNull;
    final open = levelCheckOpen(current, ledger);
    final fresh = current.required
        .where((s) => !ledger.passed(s.id))
        .firstOrNull;
    final waitStep = open || fresh != null
        ? null
        : current.required.where((s) => !ledger.mastered(s.id)).firstOrNull;
    final step = review ?? due ?? fresh ?? waitStep ?? check;
    return PackageCursor._(
      package: package,
      level: due == null ? current : package.levelOf(due.id),
      step: step,
      review: review,
      failedParts: failed,
      finished: false,
      unlocked: unlocked,
      dueReview: due != null,
      checkOpen: open,
      checkWaiting: review == null && due == null && waitStep != null,
    );
  }

  /// The oldest passed level whose consolidation re-check is due, as a
  /// cursor on it; after a failed re-check, its failed part's review step
  /// first. Null when none is due.
  static PackageCursor? _dueConsolidation(
    LearningPackage package,
    PackageLedger ledger,
    String today,
  ) {
    final unlocked = <String>{};
    for (final level in package.levels) {
      unlocked.add(level.id);
      if (!ledger.checkPassed(level.check.id)) break;
    }
    for (final level in package.levels) {
      final passedOn = ledger.passedOn(level.check.id);
      if (passedOn == null) continue;
      final firm = consolidationOf(level);
      if (ledger.checkPassed(firm.id)) continue;
      if (daysBetween(passedOn, today) < consolidationDays) continue;
      final last = ledger.lastCheck(firm.id);
      final failed = <CheckPart>[
        if (last != null && !last.passed)
          for (var i = 0; i < firm.parts.length; i++)
            if (i >= last.partsPassed.length || !last.partsPassed[i])
              firm.parts[i],
      ];
      PackageStep? review;
      for (final part in failed) {
        final marks = ledger.practice[part.reviewStepId] ?? const [];
        if (!marks.any((m) => m.seq > last!.seq)) {
          review = package.stepById(part.reviewStepId);
          break;
        }
      }
      // A failed re-check waits for the next day once its review is done.
      if (review == null && last != null && last.day == today) continue;
      return PackageCursor._(
        package: package,
        level: level,
        step: review ?? firm,
        review: review,
        failedParts: failed,
        finished: false,
        unlocked: unlocked,
      );
    }
    return null;
  }

  final LearningPackage package;

  /// The level being worked on (the last one once [finished]).
  final PackageLevel level;

  /// The one step to do next; null once [finished].
  final PackageStep? step;

  /// Set when [step] is a review suggested by a failed check.
  final PackageStep? review;

  /// Parts of the last check attempt on [level] that were not passed.
  final List<CheckPart> failedParts;

  /// Every level check is passed.
  final bool finished;

  /// Level ids the learner may open (passed levels stay open for review).
  final Set<String> unlocked;

  /// [step] is a two-day review: learned on an earlier day, due today.
  final bool dueReview;

  /// The current level's check may be taken ([levelCheckOpen]).
  final bool checkOpen;

  /// Every required step of the level is learned but the check waits for a
  /// second day (K9); [step] is then a not-yet-mastered step to repeat.
  final bool checkWaiting;

  /// [step] is a passed level's consolidation re-check.
  bool get consolidation => step?.isConsolidation ?? false;

  /// Set when [step] is a spaced review of a finished step.
  final SpacedKind? spaced;

  /// Every level check is passed and [step] is one of today's review
  /// rounds ([finished] says the same once they are done).
  final bool programmeDone;

  bool isUnlocked(PackageLevel l) => unlocked.contains(l.id);

  /// The level after [level], if any.
  PackageLevel? get nextLevel {
    final i = package.levels.indexOf(level);
    return i + 1 < package.levels.length ? package.levels[i + 1] : null;
  }
}
