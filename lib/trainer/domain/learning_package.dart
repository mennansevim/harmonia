import '../../domain/content/rhythm_patterns.dart';
import '../../domain/lang.dart';
import '../../domain/learning/measured_exercise.dart';
import '../../domain/models/exercise_result.dart';
import '../../domain/perception/melodic_contour.dart';
import '../../domain/perception/pitch_comparison.dart';
import '../../domain/perception/step_size.dart';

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
enum PackageSkill { direction, beat, interval }

extension PackageSkillInfo on PackageSkill {
  String get title => switch (this) {
    PackageSkill.direction => tr('Sesin yönü', 'Pitch direction'),
    PackageSkill.beat => tr('Vuruş', 'Beat'),
    PackageSkill.interval => tr('Aralık', 'Interval'),
  };
}

/// [stepSize]: PKG-02 interval choice ([stepSizeLevels]): whole or half
/// step, then the thirds, the fifth and the fourth.
enum PackageTaskKind { pitchPair, contour, rhythm, stepSize }

/// One concrete exercise: the kind and the exercise id of the content.
class PackageTask {
  const PackageTask(this.kind, this.exerciseId);
  final PackageTaskKind kind;
  final String exerciseId;

  PackageSkill get skill => switch (kind) {
    PackageTaskKind.rhythm => PackageSkill.beat,
    PackageTaskKind.stepSize => PackageSkill.interval,
    PackageTaskKind.pitchPair ||
    PackageTaskKind.contour => PackageSkill.direction,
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
  };

  StepSizeLevel get stepSizeLevel =>
      stepSizeLevels.firstWhere((l) => l.exerciseId == exerciseId);

  RhythmPattern get rhythmPattern => [
    ...draftRhythmPatterns,
    ...rhythmLadderPatterns,
  ].firstWhere((p) => p.exercise.exercise.id == exerciseId);

  /// A result of this exact exercise under the same conditions.
  bool matches(ExerciseResult r) => measured.cohort.matches(r);
  bool isClean(ExerciseResult r) => matches(r) && measured.isClean(r);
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

  List<PackageStep> get practice => [
    for (final s in steps)
      if (!s.isCheck) s,
  ];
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
  return [intro, stepsLeaps];
}

String _checkTitle(int n) => tr('Seviye $n kontrolü', 'Level $n check');

/// Every built level in programme order: Seviye 1, 2, 3 …
List<PackageLevel> get programmeLevels => [
  for (final p in learningPackages) ...p.levels,
];

/// The number of the first level not built yet ("Seviye 4 hazırlanıyor").
int get comingLevelNumber => programmeLevels.length + 1;

/// The package a programme level belongs to (packages are chapters).
LearningPackage packageOfLevel(PackageLevel level) =>
    learningPackages.firstWhere((p) => p.levels.any((l) => l.id == level.id));

/// Where the learner stands on the whole ladder. Never goes back: the
/// current level is the one after the highest passed level check, in
/// whichever package it lies. Ledgers stay per package (ids unchanged).
PackageCursor programmeCursor(
  PackageLedger Function(String) ledgerOf, {
  String? today,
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
  return PackageCursor.of(
    package,
    ledgerOf(package.id),
    today: today,
    skip: next < levels.length
        ? package.levels.indexWhere((l) => l.id == levels[next].id)
        : package.levels.length,
  );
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
              'İkinci ses inceldi mi, kalınlaştı mı? Aralarında bir tam ses var.',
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
              'Ezgi inceliyor mu, kalınlaşıyor mu?',
              'Does the tune go up or down?',
            ),
            task: const PackageTask(c, 'draft-contour-3'),
          ),
          PackageStep.practice(
            id: 'music-intro.l2.s2',
            title: tr('Yedi vuruşluk ritim', 'A seven-beat rhythm'),
            subtitle: tr(
              'Sekizliklerle başlayan bir motif.',
              'A motif that opens with eighths.',
            ),
            task: const PackageTask(r, 'ladder-rhythm-7'),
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
            title: tr('Sekiz vuruşluk ritim', 'An eight-beat rhythm'),
            subtitle: tr('İki ölçülük bir motif.', 'A motif two bars long.'),
            task: const PackageTask(r, 'ladder-rhythm-8'),
          ),
          PackageStep.practice(
            id: 'music-intro.l2.s5',
            title: tr('Dokuz vuruşluk ritim', 'A nine-beat rhythm'),
            subtitle: tr(
              'Biraz daha uzun bir motif.',
              'A slightly longer motif.',
            ),
            task: const PackageTask(r, 'ladder-rhythm-9'),
          ),
          PackageStep.check(
            id: 'music-intro.l2.check',
            title: _checkTitle(first + 1),
            subtitle: tr(
              'İki bölüm: dört notalık ezginin şekli, ardından sekiz vuruşluk ritim.',
              'Two parts: the shape of a four-note tune, then the eight-beat rhythm.',
            ),
            parts: [
              CheckPart(
                PackageTask(c, 'draft-contour-4'),
                reviewStepId: 'music-intro.l2.s3',
              ),
              CheckPart(
                PackageTask(r, 'ladder-rhythm-8'),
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
              'Isınma: inceldi mi, kalınlaştı mı?',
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
            title: tr('On vuruşluk ritim', 'A ten-beat rhythm'),
            subtitle: tr(
              'Noktalı yardımla son uzun motif.',
              'The last long motif with the dot guide.',
            ),
            task: const PackageTask(r, 'ladder-rhythm-10'),
          ),
          PackageStep.check(
            id: 'steps-leaps.l1.check',
            title: _checkTitle(first),
            subtitle: tr(
              'İki bölüm: tam ses mi yarım ses mi, ardından on vuruşluk ritim.',
              'Two parts: whole or half step, then the ten-beat rhythm.',
            ),
            parts: [
              CheckPart(
                PackageTask(st, 'draft-step-size-12'),
                reviewStepId: 'steps-leaps.l1.s2',
              ),
              CheckPart(
                PackageTask(r, 'ladder-rhythm-10'),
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
            title: tr('On bir vuruşluk ritim', 'An eleven-beat rhythm'),
            subtitle: tr(
              'Noktalı yardım olmadan uzun bir motif; kontrolde yok.',
              'A long motif without the dot guide; not in the check.',
            ),
            task: const PackageTask(r, 'ladder-rhythm-11'),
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
            title: tr('On iki vuruşluk ritim', 'A twelve-beat rhythm'),
            subtitle: tr(
              'Merdivenin bir sonraki uzunluğu.',
              'The next length on the ladder.',
            ),
            task: const PackageTask(r, 'ladder-rhythm-12'),
          ),
          PackageStep.check(
            id: 'steps-leaps.l3.check',
            title: _checkTitle(first + 2),
            subtitle: tr(
              'İki bölüm: altı aralıktan seçim, ardından on iki vuruşluk '
                  'ritim.',
              'Two parts: choose from six intervals, then the twelve-beat '
                  'rhythm.',
            ),
            parts: [
              CheckPart(
                PackageTask(st, 'draft-interval-fourth'),
                reviewStepId: 'steps-leaps.l3.s2',
              ),
              CheckPart(
                PackageTask(r, 'ladder-rhythm-12'),
                reviewStepId: 'steps-leaps.l3.s3',
              ),
            ],
          ),
        ],
      ),
    ],
  );
}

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
    if (list.length > maxMarksPerStep) list.removeAt(0);
    return true;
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
  });

  /// Pure: the package's state for [ledger].
  ///
  /// - Level 1 is open; level n+1 opens once level n's check has a passed
  ///   attempt. Nothing else opens a level.
  /// - The current level is the first open one whose check is not passed.
  /// - Next is the first required practice step not passed (no clean
  ///   attempt yet), then the check; an optional warm-up is never next.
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
    final step =
        review ??
        due ??
        current.required.where((s) => !ledger.passed(s.id)).firstOrNull ??
        check;
    return PackageCursor._(
      package: package,
      level: due == null ? current : package.levelOf(due.id),
      step: step,
      review: review,
      failedParts: failed,
      finished: false,
      unlocked: unlocked,
      dueReview: due != null,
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

  /// [step] is a passed level's consolidation re-check.
  bool get consolidation => step?.isConsolidation ?? false;

  bool isUnlocked(PackageLevel l) => unlocked.contains(l.id);

  /// The level after [level], if any.
  PackageLevel? get nextLevel {
    final i = package.levels.indexOf(level);
    return i + 1 < package.levels.length ? package.levels[i + 1] : null;
  }
}
