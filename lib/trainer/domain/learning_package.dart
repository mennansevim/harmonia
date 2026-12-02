import '../../domain/content/rhythm_patterns.dart';
import '../../domain/lang.dart';
import '../../domain/learning/measured_exercise.dart';
import '../../domain/models/exercise_result.dart';
import '../../domain/perception/melodic_contour.dart';
import '../../domain/perception/pitch_comparison.dart';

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
enum PackageSkill { direction, beat }

extension PackageSkillInfo on PackageSkill {
  String get title => switch (this) {
    PackageSkill.direction => tr('Sesin yönü', 'Pitch direction'),
    PackageSkill.beat => tr('Vuruş', 'Beat'),
  };
}

enum PackageTaskKind { pitchPair, contour, rhythm }

/// One concrete exercise: the kind and the exercise id of the content.
class PackageTask {
  const PackageTask(this.kind, this.exerciseId);
  final PackageTaskKind kind;
  final String exerciseId;

  PackageSkill get skill => kind == PackageTaskKind.rhythm
      ? PackageSkill.beat
      : PackageSkill.direction;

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
  };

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
  }) : kind = PackageStepKind.practice,
       parts = const [];

  const PackageStep.check({
    required this.id,
    required this.title,
    required this.subtitle,
    required this.parts,
  }) : kind = PackageStepKind.check,
       task = null;

  /// Stable id ("music-intro.l1.s1"); stored in the ledger.
  final String id;
  final PackageStepKind kind;
  final String title;
  final String subtitle;

  /// The practice step's exercise; null on a check.
  final PackageTask? task;

  /// The check's parts, each run once per check attempt; empty on practice.
  final List<CheckPart> parts;

  bool get isCheck => kind == PackageStepKind.check;
}

class PackageLevel {
  const PackageLevel({
    required this.id,
    required this.number,
    required this.title,
    required this.goal,
    required this.steps,
  });
  final String id;

  /// 1-based.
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
}

class LearningPackage {
  const LearningPackage({
    required this.id,
    required this.title,
    required this.levels,
    this.premium = false,
  });
  final String id;
  final String title;
  final List<PackageLevel> levels;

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

  PackageLevel levelOf(String stepId) =>
      levels.firstWhere((l) => l.steps.any((s) => s.id == stepId));
}

const musicIntroId = 'music-intro';

/// Built once per wording language: titles are part of the data.
final _packages = <String, List<LearningPackage>>{};

/// Packages learners can see: empty ones are never listed.
List<LearningPackage> get learningPackages => (_packages[Lang.code] ??= [
  _musicIntro(),
]).where((p) => !p.isEmpty).toList();

LearningPackage? packageById(String? id) =>
    learningPackages.where((p) => p.id == id).firstOrNull;

LearningPackage get musicIntro => packageById(musicIntroId)!;

/// "Müziğe Başlangıç" (PKG-01, Model 1: one skill at a time, then the
/// check). Level 1: tell the direction of two tones and the basic beat in
/// a short example. Level 2: use both on a short motif.
LearningPackage _musicIntro() {
  const p = PackageTaskKind.pitchPair;
  const c = PackageTaskKind.contour;
  const r = PackageTaskKind.rhythm;
  return LearningPackage(
    id: musicIntroId,
    title: tr('Müziğe Başlangıç', 'Music Basics'),
    levels: [
      PackageLevel(
        id: 'music-intro.l1',
        number: 1,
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
            title: tr('Seviye 1 kontrolü', 'Level 1 check'),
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
        number: 2,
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
            title: tr('Seviye 2 kontrolü', 'Level 2 check'),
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

  /// The step is passed: one attempt met its exercise's own clean
  /// criterion (user decision 2026-12-02: a round below it, e.g. 4/8 at
  /// chance, does not move the learner on).
  bool passed(String stepId) =>
      (practice[stepId] ?? const []).any((m) => m.clean);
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
  });

  /// Pure: the package's state for [ledger].
  ///
  /// - Level 1 is open; level n+1 opens once level n's check has a passed
  ///   attempt. Nothing else opens a level.
  /// - The current level is the first open one whose check is not passed.
  /// - Next is the first practice step not passed (no clean attempt yet),
  ///   then the check.
  /// - After a failed check, the review step of a failed part comes first,
  ///   until it has an attempt newer than that check; then the check again.
  factory PackageCursor.of(LearningPackage package, PackageLedger ledger) {
    final unlocked = <String>{};
    PackageLevel? current;
    for (final level in package.levels) {
      unlocked.add(level.id);
      if (!ledger.checkPassed(level.check.id)) {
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
    final step =
        review ??
        current.practice.where((s) => !ledger.passed(s.id)).firstOrNull ??
        check;
    return PackageCursor._(
      package: package,
      level: current,
      step: step,
      review: review,
      failedParts: failed,
      finished: false,
      unlocked: unlocked,
    );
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

  bool isUnlocked(PackageLevel l) => unlocked.contains(l.id);

  /// The level after [level], if any.
  PackageLevel? get nextLevel {
    final i = package.levels.indexOf(level);
    return i + 1 < package.levels.length ? package.levels[i + 1] : null;
  }
}
