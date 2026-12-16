import '../../domain/lang.dart';
import '../domain/trainers.dart';

/// Why the learner opened Vocalart (WIDE-01). The learner may choose several
/// (GOAL-MULTI-01); each day one of them picks the route, see [goalOfDay].
/// A goal never derives a voice type, a tolerance or an "easy mode", and it
/// is independent of age and of choir membership.
enum PracticeGoal { beginner, ear, voice, choir, stage, exam }

/// The order goals are offered in (STRAT-04 D1): the conservatory exam,
/// the product's main promise, sits second so it is never below the fold.
/// Enum order is kept for storage and the day cycle.
const practiceGoalChoices = [
  PracticeGoal.beginner,
  PracticeGoal.exam,
  PracticeGoal.ear,
  PracticeGoal.voice,
  PracticeGoal.choir,
  PracticeGoal.stage,
];

extension PracticeGoalInfo on PracticeGoal {
  String get id => name;

  static PracticeGoal? fromId(Object? id) =>
      id is String ? PracticeGoal.values.asNameMap()[id] : null;

  String get title => switch (this) {
    PracticeGoal.beginner => tr('Müziğe yeni başlıyorum', 'I am new to music'),
    PracticeGoal.ear => tr('Kulağımı geliştirmek', 'Train my ear'),
    PracticeGoal.voice => tr('Sesimi hazırlamak', 'Prepare my voice'),
    PracticeGoal.choir => tr(
      'Koro provasına hazırlanmak',
      'Get ready for choir rehearsal',
    ),
    PracticeGoal.stage => tr(
      'Konuşma ve sahne hazırlığı',
      'Speech and stage preparation',
    ),
    PracticeGoal.exam => tr(
      'Konservatuvar sınavına çalışmak',
      'Study for a conservatory exam',
    ),
  };

  String get subtitle => switch (this) {
    PracticeGoal.beginner => tr(
      'Sesin yönü ve temel vuruşla başla; ön bilgi gerekmez',
      'Start with pitch direction and the beat; no prior knowledge needed',
    ),
    PracticeGoal.ear => tr(
      'Aralık, akor ve dizileri kulaktan tanı',
      'Recognise intervals, chords and scales by ear',
    ),
    PracticeGoal.voice => tr(
      'Nefes, isteğe bağlı ısınma, nota dersi ve ses adımı',
      'Breath, an optional warm-up, a note lesson and a voice step',
    ),
    PracticeGoal.choir => tr(
      'Nefes, aralık dersi ve isteğe bağlı ses adımı',
      'Breath, an interval lesson and an optional voice step',
    ),
    PracticeGoal.stage => tr(
      'Şimdilik nefes rehberi; metin içerikleri hazırlanıyor',
      'Breath guide for now; text content is in preparation',
    ),
    PracticeGoal.exam => tr(
      'Aralık dersiyle başla; porte ve dikte hazırlanıyor',
      'Start with intervals; staff and dictation are in preparation',
    ),
  };

  /// The goal's ear-lesson track, in order (PLACE-01). Today's lesson is
  /// the first unfinished path on it; any path can still be opened by hand.
  /// Empty = no ready lesson for this goal yet (never another goal's).
  /// Draft order: not educator-approved. Echo/rhythm/part-singing modules
  /// are lab exercises outside the track until their device gates close.
  List<TrainerKind> get track => switch (this) {
    PracticeGoal.beginner => const [
      TrainerKind.pitch,
      TrainerKind.interval,
      TrainerKind.chord,
    ],
    PracticeGoal.ear => const [
      TrainerKind.interval,
      TrainerKind.chord,
      TrainerKind.scale,
      TrainerKind.progression,
    ],
    PracticeGoal.exam => const [
      TrainerKind.interval,
      TrainerKind.pitch,
      TrainerKind.chord,
      TrainerKind.scale,
      TrainerKind.progression,
    ],
    PracticeGoal.choir => const [
      TrainerKind.interval,
      TrainerKind.pitch,
      TrainerKind.chord,
    ],
    PracticeGoal.voice => const [TrainerKind.pitch, TrainerKind.interval],
    PracticeGoal.stage => const [],
  };

  /// The path that opens the track; null = no ready lesson for this goal.
  TrainerKind? get lesson => track.firstOrNull;

  /// Content this goal needs that is not ready (educator approval or
  /// recordings missing). Shown as such, never offered as a route step.
  String? get pendingContent => switch (this) {
    PracticeGoal.stage => tr(
      'Artikülasyon, vurgu/durak ve metin provası içerikleri eğitimci onayı '
          'bekliyor. Hazır olana kadar rotada yalnız nefes rehberi var.',
      'Articulation, stress/pause and text rehearsal content is awaiting '
          'educator approval. Until it is ready the route has the breath '
          'guide only.',
    ),
    PracticeGoal.exam => tr(
      'Porte okuma, deşifre ve dikte içerikleri henüz hazır değil. '
          'Makam melodileri, solfej ve dikte henüz hazır değil; 2/3/4 sesli '
          'tekrar kayıt bekliyor.',
      'Staff reading, sight-reading and dictation content is not ready yet. '
          'Makam melodies, solfège and dictation are not ready; 2/3/4-voice '
          'repetition is waiting for recordings.',
    ),
    PracticeGoal.voice => tr(
      'Rotadaki ses ısınması taslak: eğitimci onayı bekliyor. İsteğe '
          'bağlı; plan onsuz da tamamlanır.',
      'The route\'s vocal warm-up is a draft awaiting educator approval. '
          'It is optional; the plan is complete without it.',
    ),
    _ => null,
  };
}

/// The chosen goals in the learner's own order; the first is the main one.
/// Saves from before GOAL-MULTI-01 hold a single `goal`: that is the list.
List<PracticeGoal> goalsFrom(Map<String, Object?> answers) {
  final stored = answers['goals'];
  final goals = <PracticeGoal>[
    if (stored is List)
      for (final id in stored) ?PracticeGoalInfo.fromId(id),
  ];
  if (goals.isEmpty) {
    final single = PracticeGoalInfo.fromId(answers['goal']);
    if (single != null) goals.add(single);
  }
  return goals.toSet().toList();
}

/// Stores [goals] in order. `goal` keeps the main one, so everything that
/// reads a single goal (placement, research log) still sees it. [day] is
/// the day key the order starts counting from: that day is the main goal's.
void writeGoals(
  Map<String, Object?> answers,
  List<PracticeGoal> goals, {
  required String day,
}) {
  if (goals.isEmpty) {
    answers
      ..remove('goals')
      ..remove('goal')
      ..remove('goalsDay');
    return;
  }
  answers['goals'] = [for (final g in goals) g.id];
  answers['goal'] = goals.first.id;
  answers['goalsDay'] = day;
}

/// How the chosen goals share the days (GOAL-MULTI-01). The first of n
/// goals weighs n, the next n-1, down to 1; the cycle spreads each goal's
/// days evenly (smooth weighted round-robin). Two goals: A B A. Three:
/// A B A C B A. Draft weighting: a product rule, not educator-approved.
List<PracticeGoal> goalCycle(List<PracticeGoal> goals) {
  final n = goals.length;
  if (n <= 1) return goals;
  final total = n * (n + 1) ~/ 2;
  final credit = List<int>.filled(n, 0);
  final cycle = <PracticeGoal>[];
  for (var step = 0; step < total; step++) {
    var pick = 0;
    for (var i = 0; i < n; i++) {
      credit[i] += n - i;
      if (credit[i] > credit[pick]) pick = i;
    }
    credit[pick] -= total;
    cycle.add(goals[pick]);
  }
  return cycle;
}

/// The goal whose day it is, [daysIn] days after the goals were chosen
/// (day 0 is always the main goal). Null without a goal.
PracticeGoal? goalOfDay(List<PracticeGoal> goals, int daysIn) {
  if (goals.isEmpty) return null;
  final cycle = goalCycle(goals);
  return cycle[(daysIn < 0 ? 0 : daysIn) % cycle.length];
}

/// Whole days from the day key [from] to [to]; 0 when [from] is missing or
/// unreadable, so such a save simply starts on its main goal.
int _daysBetween(Object? from, DateTime to) {
  if (from is! String) return 0;
  final parts = from.split('-').map(int.tryParse).toList();
  if (parts.length != 3 || parts.contains(null)) return 0;
  final start = DateTime.utc(parts[0]!, parts[1]!, parts[2]!);
  return DateTime.utc(to.year, to.month, to.day).difference(start).inDays;
}

/// A lab "echo" exercise an exam route adds (P4): the way conservatory
/// ear tests are answered is repetition (sing back, clap back), not choosing.
/// Practice only: it never feeds XP, streak, mastery or history.
enum EchoStep { melody, clap }

extension EchoStepInfo on EchoStep {
  String get id => name;

  static EchoStep? fromId(Object? id) =>
      id is String ? EchoStep.values.asNameMap()[id] : null;

  /// The other kind: echo steps alternate day by day.
  EchoStep get other =>
      this == EchoStep.melody ? EchoStep.clap : EchoStep.melody;
}

/// Longest daily time (minutes) with no echo step; longer adds one.
const echoStepMinMinutes = 5;

/// Today's route. Deterministic and content-free: it only decides which
/// route steps appear, and only from content that already ships.
///
/// Without a goal (saves from before WIDE-01) the route is sized by minutes
/// alone, exactly as before:
/// - up to 3 minutes: the ear lesson alone;
/// - up to 5 minutes: a 1-minute breathing guide, then the lesson;
/// - longer: a 2-minute breathing guide, the lesson, then one voice step.
class DailyRoute {
  const DailyRoute({
    required this.breathSeconds,
    required this.voiceStep,
    this.lesson = true,
    this.goal,
    this.goals = const [],
    this.echoStep,
    this.weakStep = false,
    this.warmUpStep = false,
    this.optionalSingStep = false,
  });

  factory DailyRoute.forMinutes(int minutes) => minutes <= 3
      ? const DailyRoute(breathSeconds: 0, voiceStep: false)
      : minutes <= 5
      ? const DailyRoute(breathSeconds: 60, voiceStep: false)
      : DailyRoute(
          breathSeconds: 120,
          voiceStep: true,
          weakStep: minutes >= deepSessionMinutes,
        );

  /// The route for a goal; null keeps the legacy minutes-only route.
  ///
  /// [lastEcho] is the echo kind practised last ([echoDoneToday]: it was
  /// today). An exam route longer than [echoStepMinMinutes] adds one echo
  /// step: today's kind if already done today, else the opposite of the last
  /// one (melody when none yet). No other goal gets an echo step.
  factory DailyRoute.plan({
    PracticeGoal? goal,
    required int minutes,
    EchoStep? lastEcho,
    bool echoDoneToday = false,
  }) {
    if (goal == null) return DailyRoute.forMinutes(minutes);
    final short = minutes <= 5;
    final echo = goal == PracticeGoal.exam && minutes > echoStepMinMinutes
        ? (lastEcho == null
              ? EchoStep.melody
              : (echoDoneToday ? lastEcho : lastEcho.other))
        : null;
    final weak = minutes >= deepSessionMinutes;
    return switch (goal) {
      // No required microphone step on listening goals.
      PracticeGoal.beginner ||
      PracticeGoal.ear ||
      PracticeGoal.exam => DailyRoute(
        breathSeconds: minutes <= 3 ? 0 : (short ? 60 : 120),
        voiceStep: false,
        goal: goal,
        echoStep: echo,
        weakStep: weak,
        optionalSingStep: goal == PracticeGoal.exam || minutes >= 8,
      ),
      // Voice goals always start with breath; the optional voice step joins
      // from 5 minutes. "Sesimi hazırlamak" also offers the draft warm-up
      // (user decision 2026-12-07, dogfood): optional and labelled as
      // awaiting educator approval (EDU-01).
      PracticeGoal.voice || PracticeGoal.choir => DailyRoute(
        breathSeconds: short ? 60 : 120,
        voiceStep: minutes > 3,
        goal: goal,
        weakStep: weak,
        warmUpStep: goal == PracticeGoal.voice && minutes > 3,
      ),
      PracticeGoal.stage => DailyRoute(
        breathSeconds: short ? 60 : 120,
        voiceStep: false,
        lesson: false,
        goal: goal,
      ),
    };
  }

  /// Length of the unmeasured "Hazırla" breathing guide; 0 = no such step.
  final int breathSeconds;

  /// Whether a voice step (range test, then the level's singing step) closes the
  /// route.
  final bool voiceStep;

  /// Whether an ear lesson is part of the route.
  final bool lesson;

  /// The goal the route was planned for; null = legacy minutes-only route.
  /// With several chosen goals it is the one whose day it is.
  final PracticeGoal? goal;

  /// Every chosen goal, main one first; empty on a legacy route.
  final List<PracticeGoal> goals;

  /// The same route, remembering all the goals the learner chose.
  DailyRoute withGoals(List<PracticeGoal> all) => DailyRoute(
    breathSeconds: breathSeconds,
    voiceStep: voiceStep,
    lesson: lesson,
    goal: goal,
    goals: all,
    echoStep: echoStep,
    weakStep: weakStep,
    warmUpStep: warmUpStep,
    optionalSingStep: optionalSingStep,
  );

  /// The echo exercise of an exam route longer than 5 minutes; else null.
  final EchoStep? echoStep;

  /// A deep session (from [deepSessionMinutes]) adds practice on the
  /// learner's weakest measured listening skill, when there is one.
  final bool weakStep;

  /// The draft vocal warm-up (EDU-01 pending) as an optional step after the
  /// breath: never needed for the day's plan to be done.
  final bool warmUpStep;

  /// Optional programme singing, available only with a known range and
  /// live audio. Never a requirement for the daily plan.
  final bool optionalSingStep;

  bool get breath => breathSeconds > 0;

  /// Planned steps before device- and learner-dependent additions.
  int get stepCount =>
      (lesson ? 1 : 0) +
      (breath ? 1 : 0) +
      (warmUpStep ? 1 : 0) +
      (voiceStep ? 1 : 0) +
      (echoStep != null ? 1 : 0);
}

/// Daily minutes offered in onboarding and Settings.
const dailyMinuteChoices = [3, 5, 10, 15, 20];

/// Today's session lengths on the home card (F3): short, normal, deep.
/// Picking one changes only today's route, never the daily setting or the
/// XP goal.
const sessionChoices = [3, 8, 15];

/// From this many minutes a session adds the weak-skill step.
const deepSessionMinutes = 15;

/// The chip shown as selected when none was picked today: the daily
/// setting rounded to a choice (5 and 10 → 8, 20 → 15).
int defaultSessionFor(int dailyMinutes) => dailyMinutes <= 3
    ? 3
    : dailyMinutes < deepSessionMinutes
    ? 8
    : 15;

/// Today's route for the stored goals and minutes. [today] decides whose
/// day it is when several goals are chosen; without it the main goal plans.
DailyRoute routeFor(
  Map<String, Object?> answers,
  int minutes, {
  EchoStep? lastEcho,
  bool echoDoneToday = false,
  DateTime? today,
}) {
  final goals = goalsFrom(answers);
  final daysIn = today == null ? 0 : _daysBetween(answers['goalsDay'], today);
  return DailyRoute.plan(
    goal: goalOfDay(goals, daysIn),
    minutes: minutes,
    lastEcho: lastEcho,
    echoDoneToday: echoDoneToday,
  ).withGoals(goals);
}

/// One day of the 7-day plan (F2).
typedef PlanDay = ({
  DateTime date,
  PracticeGoal? goal,
  DailyRoute route,
  TrainerKind? lesson,
});

/// The next 7 days from [today], as the route would plan them now: whose
/// goal it is, which steps, and the first unfinished path on that goal's
/// track ([hasLesson] says whether a path still has a lesson). A draft
/// projection, not a promise: progress and session picks change it.
List<PlanDay> weekPlan(
  Map<String, Object?> answers,
  int minutes, {
  required DateTime today,
  required bool Function(TrainerKind) hasLesson,
}) {
  final goals = goalsFrom(answers);
  final start = DateTime(today.year, today.month, today.day);
  final daysIn = _daysBetween(answers['goalsDay'], start);
  return [
    for (var i = 0; i < 7; i++)
      () {
        final goal = goalOfDay(goals, daysIn + i);
        final route = DailyRoute.plan(goal: goal, minutes: minutes);
        final track = goal?.track ?? const <TrainerKind>[];
        return (
          date: start.add(Duration(days: i)),
          goal: goal,
          route: route,
          lesson: route.lesson ? track.where(hasLesson).firstOrNull : null,
        );
      }(),
  ];
}
