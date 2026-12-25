import 'dart:async';
import 'dart:convert';

import 'package:crypto/crypto.dart';
import 'package:flutter/foundation.dart';

export '../domain/review_memory.dart' show ReviewCard;
import 'package:path_provider/path_provider.dart';

import '../../infrastructure/storage/json_file_store.dart';
import '../audio/synth.dart';
import '../domain/badges.dart' show bestStreakOf;
import '../domain/curriculum.dart';
import '../domain/daily_goals.dart';
import '../domain/learning_package.dart';
import '../domain/step_review.dart';
import '../../application/result_history.dart';
import '../../domain/models/exercise_result.dart' show ExerciseResult;
import '../domain/music.dart';
import '../domain/pro_plan.dart';
import '../domain/review_memory.dart';
import '../domain/review_pilot_sink.dart';
import '../domain/skill_level.dart';
import '../domain/progress_insight.dart';
import '../domain/skill_axes.dart';
import '../domain/trainers.dart';
import '../home/daily_route.dart';
import '../koro/range_score.dart' show rangeScoreModelVersion;
import '../ui/round_streak.dart' show passPercentChoices;
import '../../domain/lang.dart' show Lang;

/// Where the local document lives. Tests use [MemoryTrainerPersistence].
abstract interface class TrainerPersistence {
  Future<Map<String, Object?>?> read();
  Future<void> write(Map<String, Object?> document);

  /// Removes the document and any copy set aside by [setAside].
  Future<void> delete();

  /// Moves an unreadable document out of the way without destroying it, so
  /// the learner can start over and the old file can still be recovered.
  Future<void> setAside();
}

class FileTrainerPersistence implements TrainerPersistence {
  final _store = JsonFileStore(getApplicationSupportDirectory, 'ear_trainer');
  @override
  Future<Map<String, Object?>?> read() => _store.read();
  @override
  Future<void> write(Map<String, Object?> document) => _store.write(document);
  @override
  Future<void> delete() => _store.delete();
  @override
  Future<void> setAside() => _store.setAside();
}

class MemoryTrainerPersistence implements TrainerPersistence {
  MemoryTrainerPersistence([this.document]);
  Map<String, Object?>? document;

  /// The document moved away by [setAside], if any.
  Map<String, Object?>? aside;
  @override
  Future<Map<String, Object?>?> read() async => document;
  @override
  Future<void> write(Map<String, Object?> document) async =>
      this.document = document;
  @override
  Future<void> delete() async {
    document = null;
    aside = null;
  }

  @override
  Future<void> setAside() async {
    aside = document;
    document = null;
  }
}

class NodeProgress {
  const NodeProgress({required this.stars, required this.review});
  final int stars;
  final bool review;
  Map<String, Object?> toJson() => {'stars': stars, 'review': review};
}

/// One finished attempt at a gate (checkpoint or final exam): questions
/// actually asked, how many were right, and the local day.
class GateAttempt {
  const GateAttempt({
    required this.correct,
    required this.total,
    required this.day,
  });
  final int correct;
  final int total;
  final String day;
  List<Object> toJson() => [correct, total, day];
}

/// Practice evidence for a gate across attempts. It is an indicator only:
/// it never locks, unlocks or routes anything.
class GateEvidence {
  const GateEvidence({
    required this.days,
    required this.questions,
    required this.correct,
  });
  final int days;
  final int questions;
  final int correct;
  double get accuracy => questions == 0 ? 0 : correct / questions;

  /// "Consolidated": confirmed on at least [minDays] separate days, at least
  /// [minQuestions] questions in all and at least [minAccuracy] combined.
  /// Draft hypothesis from LEARNING_MODEL.md (a skill shown on two separate
  /// days with enough valid questions), not an educator-validated mastery
  /// standard.
  bool get consolidated =>
      days >= minDays && questions >= minQuestions && accuracy >= minAccuracy;

  static const minDays = 2;
  static const minQuestions = 36;
  static const minAccuracy = 0.8;
}

class ItemStat {
  ItemStat([this.correct = 0, this.attempts = 0]);
  int correct;
  int attempts;
  double? get accuracy => attempts == 0 ? null : correct / attempts;
}

class DayActivity {
  DayActivity({this.questions = 0, this.correct = 0, this.sessions = 0});
  int questions;
  int correct;
  int sessions;

  /// Per-trainer accuracy samples for the trend charts: trainer -> [c, n].
  final Map<String, List<int>> byTrainer = {};

  /// ADR-049 microphone rounds: axis name (rhythm/memory) -> [sum of match
  /// rates in whole percent, rounds].
  final Map<String, List<int>> byRound = {};
}

String dayKey(DateTime d) =>
    '${d.year.toString().padLeft(4, '0')}-${d.month.toString().padLeft(2, '0')}-${d.day.toString().padLeft(2, '0')}';

/// A failed write of the trainer document, as crash reports see it: the
/// failure's type only, so no path or stored value leaves the device.
class TrainerSaveFailure implements Exception {
  TrainerSaveFailure(Object error) : kind = error.runtimeType.toString();
  final String kind;
  @override
  String toString() => 'TrainerSaveFailure($kind)';
}

/// The whole ear-trainer state: onboarding answers, preferences, lesson
/// progress and practice evidence. Stored only on this device.
class TrainerStore extends ChangeNotifier {
  TrainerStore(
    this._persistence, {
    DateTime Function()? clock,
    this._reviewPilot,
    this._reportSaveError,
  }) : _clock = clock ?? DateTime.now;

  /// The document format this build writes and reads. A later format adds
  /// its upgrade step in [load]; it never changes what version 1 means.
  static const documentVersion = 1;

  final TrainerPersistence _persistence;

  /// Told once when saving starts to fail (a full disk, a document over its
  /// budget). It gets only the failure's type, never the document or path.
  final void Function(Object error, StackTrace stack)? _reportSaveError;

  /// The last write failed; progress is kept in memory and every later
  /// save retries. Cleared by the next write that succeeds.
  bool saveFailed = false;
  final ReviewPilotSink? _reviewPilot;
  bool _pilotCaptureStopped = false;
  final DateTime Function() _clock;
  DateTime get now => _clock();

  bool loaded = false;

  /// The stored document exists but could not be read. While this is set
  /// nothing is written: a save would replace the learner's progress with
  /// an empty start. The app shows a recovery screen ([load] again, or
  /// [startFresh]) instead of onboarding.
  bool loadFailed = false;

  // Onboarding and setup.
  bool onboardingDone = false;
  bool setupDone = false;
  final Map<String, Object?> answers = {};

  /// How the learner uses Vocalart (onboarding, multi-select). Older saves
  /// kept a single string under the same key.
  Set<String> get roles => switch (answers['role']) {
    final String r => {r},
    final List l => l.whereType<String>().toSet(),
    _ => const {},
  };

  /// Said they sing in or lead a choir.
  bool get inChoir => roles.contains('singer') || roles.contains('conductor');
  int dailyMinutes = 10;

  /// The learner's own daily XP goal; null follows [dailyMinutes]
  /// (DESIGN-28).
  int? dailyXpGoalOverride;
  int get dailyXpGoal => dailyXpGoalOverride ?? xpGoalForMinutes(dailyMinutes);
  String? accountLabel;
  String username = '';
  bool trialAcknowledged = false;
  int trialReminderDays = 2;

  // Preferences.
  NoteNotation _notation = NoteNotation.solfege;

  /// Note naming; also sets [NoteNames.current] so every label agrees.
  NoteNotation get notation => _notation;
  set notation(NoteNotation value) {
    _notation = value;
    NoteNames.current = value;
  }

  int transposition = 0;
  Timbre timbre = Timbre.piano;
  bool keyboard = false;
  bool hints = true;
  bool hintsPromptShown = false;
  bool notifications = false;

  /// Short interface sounds (taps, choices, steps). Never reference pitches.
  bool uiSounds = true;

  /// The piano greeting at launch (KARSILAMA-02).
  bool welcomeSound = true;

  /// Day key of the last full greeting; later launches that day get the
  /// short one.
  String? welcomeDay;

  /// "Sonraki" in a listening round starts the new item's sound by itself.
  /// Off until the learner ticks it; saves without the key keep it off.
  bool listenAutoPlay = false;

  /// The one-time line saying where that switch is has been shown.
  bool listenAutoPlayTold = false;

  /// Shows the helper character (the bird) in lessons and feedback. Off
  /// removes it everywhere; saves without the key keep it on. Separate from
  /// the system's reduce-motion choice.
  bool showMascot = true;

  /// The helper character picked in Settings (`mascot_characters.dart`).
  /// Only the choice is saved; whether it may be drawn is decided from
  /// [ownedMascots] each time, so an unowned or unknown id shows the
  /// default bird and the choice comes back if ownership does.
  String mascotId = 'lovebird';

  ValueListenable<Set<String>>? _ownedMascots;

  /// Connects the server-verified set of owned character ids; null
  /// disconnects it. Like [attachPremium], never saved: a stored list would
  /// be a forgeable purchase. No source exists yet (MascotShop is off).
  void attachMascotOwnership(ValueListenable<Set<String>>? source) {
    if (identical(source, _ownedMascots)) return;
    _ownedMascots?.removeListener(notifyListeners);
    _ownedMascots = source;
    if (source == null) return;
    source.addListener(notifyListeners);
    notifyListeners();
  }

  /// Paid characters this learner owns, as the server verified them.
  Set<String> get ownedMascots => _ownedMascots?.value ?? const {};

  // Progress.
  final Map<String, NodeProgress> nodes = {};
  final Map<String, Map<String, ItemStat>> stats = {};

  /// Review-card memory per trainer and item ([memoryModelVersion]).
  final Map<String, Map<String, ItemMemory>> memory = {};

  /// Day key of the last finished review round.
  String? reviewDay;

  /// Minute of day of recent practice (newest last, at most 30): the
  /// reminder planner's habitual time.
  final List<int> practiceMinutes = [];

  /// Reminder plan as scheduled: kind name and local time. Entries already
  /// in the past were delivered and count for freshness.
  final List<(String, DateTime)> reminderPlan = [];
  final Map<String, DayActivity> days = {};
  int xp = 0;
  String? lastTrainer;

  /// STRAT-03: which half of the app the shell shows. 'choir' opens the
  /// choir mode with its own bottom bar; anything else is voice training.
  String appMode = 'voice';

  /// The choir the choir mode last showed (a choir id), if any.
  String? choirModeId;

  /// Choir part the learner picked (VoicePart.name), null = not chosen.
  String? voicePart;

  VoicePart? get part => VoicePart.values.asNameMap()[voicePart];

  /// One-time explanations already shown (e.g. `tip:range`); persisted as
  /// `seenSheets` and cleared on reset.
  final Set<String> seenTrainerSheets = {};

  /// Whether the one-time "Biliyor musunuz?" box [id] was already shown.
  bool tipSeen(String id) => seenTrainerSheets.contains(id);

  /// Records that the box [id] was shown; it does not come back.
  void markTipSeen(String id) {
    if (seenTrainerSheets.add(id)) save();
  }

  String? lastStreakCelebrated;
  String? koroRange;

  /// RANGE-04 range test scores (0–100), oldest first, last [maxRangeScores].
  final List<int> rangeScores = [];
  static const maxRangeScores = 50;

  /// Day key of the last finished range test; drives the weekly
  /// "Sesin değişti mi?" card (F4). Null before the first test.
  String? lastRangeDay;

  /// Whole days since the last range test; null without one.
  int? get daysSinceRangeTest {
    final k = lastRangeDay;
    final d = k == null ? null : DateTime.tryParse(k);
    if (d == null) return null;
    final today = DateTime(now.year, now.month, now.day);
    return today.difference(DateTime(d.year, d.month, d.day)).inDays;
  }

  /// A week after the last range test the home card asks to repeat it.
  static const rangeRetestDays = 7;
  bool get rangeRetestDue => (daysSinceRangeTest ?? -1) >= rangeRetestDays;

  /// Saves one progress-eligible range test. With its reached [lowMidi] and
  /// [highMidi] (the ladder's same-octave bounds) it also enters
  /// [rangeTests], the device leaderboard (RANGE-LEADER).
  void addRangeScore(int points, {int? lowMidi, int? highMidi}) {
    lastRangeDay = dayKey(now);
    rangeScores.add(points.clamp(0, 100));
    if (rangeScores.length > maxRangeScores) {
      rangeScores.removeRange(0, rangeScores.length - maxRangeScores);
    }
    if (lowMidi != null && highMidi != null && highMidi > lowMidi) {
      rangeTests.add(
        RangeTestRecord(
          lowMidi: lowMidi,
          highMidi: highMidi,
          points: points.clamp(0, 100),
          day: dayKey(now),
        ),
      );
      if (rangeTests.length > maxRangeScores) {
        rangeTests.removeRange(0, rangeTests.length - maxRangeScores);
      }
    }
  }

  /// The learner's own saved range tests with their notes, oldest first,
  /// last [maxRangeScores]. Tests saved before RANGE-LEADER have no notes and
  /// are not here (they stay in [rangeScores] only).
  final List<RangeTestRecord> rangeTests = [];

  /// Best podium place (1–3) ever held on a shared choir range board of at
  /// least three singers; null before. Earns [PracticeBadge.rangePodium].
  int? rangeBestPlace;

  /// Ever held a choir board's highest- or lowest-note medal.
  bool rangeNoteMedal = false;

  /// Keeps the best award; true when something changed (the caller saves).
  bool recordRangeAward({int? place, bool noteMedal = false}) {
    var changed = false;
    if (place != null &&
        place >= 1 &&
        place <= 3 &&
        (rangeBestPlace == null || place < rangeBestPlace!)) {
      rangeBestPlace = place;
      changed = true;
    }
    if (noteMedal && !rangeNoteMedal) {
      rangeNoteMedal = true;
      changed = true;
    }
    return changed;
  }

  /// Melody echo level reached (0-based). Practice progress only: it never
  /// feeds XP, streak, mastery or history.
  int melodyEchoLevel = 0;

  /// Rhythm echo ladder level reached (0-based). Practice progress only.
  int rhythmEchoLevel = 0;

  /// "Yanlış notayı bul" level reached (0-based). Practice progress only.
  int wrongNoteLevel = 0;

  /// Clap-back rhythm reached (0-based, easy to hard). Practice progress only.
  int clapLevel = 0;

  /// Look of the clapping hands the learner picked (a `ClapStyle` name),
  /// or null for the default. Cosmetic only. Replaces build 19's int
  /// `clapStyle`, which saved 0 even for learners who never picked.
  String? clapLook;

  /// Success bar for the koro exercises, in percent of the round's events
  /// (claps, melody notes) that must be right. Picked in Settings; 100 keeps
  /// the original rule (every event right, nothing extra). Practice only.
  int passPercent = 100;

  // ---- Learning packages (PKG-01) ----

  /// The learner's package choice: a package id, [noPackage] (declined),
  /// or null (never decided). See [activePackage].
  String? packageChoice;
  static const noPackage = 'none';

  /// Each package's own ledger, apart from [nodes]: a level check passed
  /// here never marks a practice step or a skill-path lesson done.
  final Map<String, PackageLedger> packageLedgers = {};

  PackageLedger ledgerOf(String packageId) =>
      packageLedgers.putIfAbsent(packageId, PackageLedger.new);

  /// Spaced review of finished steps and today's review rounds (user
  /// decision 2026-12-05); level stars read it too.
  StepReviews stepReviews = StepReviews();

  /// The package this learner follows; null = none. Every learner starts
  /// Müziğe Başlangıç, whatever the goal or level (user decision,
  /// 2026-12-04); only leaving the package ([noPackage]) turns it off.
  ///
  /// The packages are one ladder of levels: the active package is the one
  /// holding the learner's current level, so finishing a package moves on
  /// by itself (no "start the next package" step).
  LearningPackage? get activePackage {
    if (packageChoice == noPackage) return null;
    return programmeCursor(ledgerOf).package;
  }

  /// Pins an automatic start, so a later free-practice lesson (which fills
  /// [nodes]) cannot switch the package off again.
  void _pinAutoPackage() {
    if (packageChoice == null && activePackage != null) {
      packageChoice = activePackage!.id;
    }
  }

  /// [everyDay]: the learner picked the package on purpose (from the start
  /// card, after a confirmation), so it is today's lesson on every day,
  /// whatever the goal. Declining or leaving turns it off.
  void choosePackage(String? packageId, {bool everyDay = false}) {
    packageChoice = packageId ?? noPackage;
    if (packageId == null) {
      answers.remove('packageEveryDay');
    } else if (everyDay) {
      answers['packageEveryDay'] = true;
    }
    save();
  }

  /// The one "what next" for the active package; null without one.
  /// Two-day reviews and due consolidation re-checks come first (user
  /// decision 2026-12-04).
  PackageCursor? get packageCursor => packageChoice == noPackage
      ? null
      : programmeCursor(ledgerOf, today: dayKey(now), reviews: stepReviews);

  /// What the programme opens tomorrow if nothing else is done today: the
  /// two-day rule brings a step learned today back first, so this is often
  /// not [packageCursor]'s next step.
  PackageCursor? get tomorrowCursor => packageChoice == noPackage
      ? null
      : programmeCursor(
          ledgerOf,
          today: addDays(dayKey(now), 1),
          reviews: stepReviews,
        );

  /// Whether today's route lesson is the package step: for every learner
  /// with an active package, on every day whose route has a lesson.
  bool get packageInToday => activePackage != null && route.lesson;

  /// Whether today's package lesson is done (the route's lesson tick).
  /// While levels are open: one round of new work, and the day's spaced
  /// review first when one is offered, so a review never takes the place
  /// of new work (user decision 2026-12-05). Once every level is passed:
  /// today's review rounds ([spacedPerDayAfterProgramme]).
  ///
  /// Never goes back within a day: a level check finished today (the last
  /// level, or a re-check after the programme) is a day's lesson on its
  /// own, and a review hidden behind two-day reviews still counts as
  /// pending before the first round.
  bool get packageDoneToday {
    final cursor = packageCursor;
    if (cursor == null) return false;
    final today = dayKey(now);
    var rounds = 0;
    var checked = false;
    for (final p in learningPackages) {
      final ledger = ledgerOf(p.id);
      rounds += ledger.roundsOn(today);
      checked =
          checked ||
          ledger.checks.values.any((l) => l.any((m) => m.day == today));
    }
    if (programmeCursor(ledgerOf).finished) return cursor.finished || checked;
    final reviewed = stepReviews.doneOn(today);
    final pending =
        reviewed < spacedPerDayInProgramme &&
        nextSpacedStep(ledgerOf, today, stepReviews) != null;
    return !pending && rounds > reviewed;
  }

  /// A practice attempt from the package's own step page. Only a valid
  /// result of exactly this step's exercise counts; anything else is
  /// ignored. Returns whether the ledger changed.
  bool recordPackagePractice(
    LearningPackage package,
    PackageStep step,
    ResultHistoryEntry entry,
  ) {
    final task = step.task;
    if (task == null || !entry.result.isValid || !task.matches(entry.result)) {
      return false;
    }
    _pinAutoPackage();
    final changed = ledgerOf(package.id).addPractice(
      step.id,
      attemptId: entry.attemptId,
      day: dayKey(now),
      clean: task.isClean(entry.result),
    );
    if (changed) {
      _creditPackageRound(entry.result, clean: task.isClean(entry.result));
      stepReviews.record(
        step.id,
        today: dayKey(now),
        clean: task.isClean(entry.result),
        entryDay: spacedEntryDay(
          package.levelOf(step.id),
          ledgerOf(package.id),
          step,
        ),
        programmeDone: programmeCursor(ledgerOf).finished,
      );
      save();
    }
    return changed;
  }

  final Set<String> _creditedRounds = {};

  /// A daily challenge round: it counts for the day (streak, XP, quests)
  /// like a package round and touches nothing else. The same round again
  /// (a history that reports a duplicate) counts once.
  bool recordChallengeRound(ExerciseResult r) {
    if (!r.isValid || !_creditedRounds.add(r.sessionId)) return false;
    _creditPackageRound(r, clean: false);
    save();
    return true;
  }

  /// A new, valid package round counts for the day like answered quiz
  /// questions: its items feed the streak, today's XP, the daily goal and
  /// the quests (+10 right, +2 tried, `xpFor`). It never touches the
  /// per-trainer stats, review memory or mastery. A round without an item
  /// count (the rhythm echo) is one question, right when clean.
  void _creditPackageRound(
    ExerciseResult r, {
    required bool clean,
    bool newSession = true,
  }) {
    final (q, c) = switch ((
      r.measurements['total'],
      r.measurements['correct'],
    )) {
      (final int total, final int correct) when total > 0 && correct >= 0 => (
        total,
        correct > total ? total : correct,
      ),
      _ => (1, clean ? 1 : 0),
    };
    final day = days.putIfAbsent(dayKey(now), DayActivity.new);
    day.questions += q;
    day.correct += c;
    if (newSession) {
      day.sessions++;
      _notePracticeTime();
    }
    xp += xpFor(questions: q, correct: c);
  }

  /// A finished level check from the package's own check flow: one valid
  /// result per part, in the check's order. Anything missing or invalid
  /// records nothing (an unfinished check is neither a pass nor a fail).
  /// Returns the recorded mark, or null.
  CheckMark? recordPackageCheck(
    LearningPackage package,
    PackageStep check,
    List<ResultHistoryEntry> entries,
  ) {
    if (!check.isCheck || entries.length != check.parts.length) return null;
    for (var i = 0; i < entries.length; i++) {
      final r = entries[i].result;
      if (!r.isValid || !check.parts[i].task.matches(r)) return null;
    }
    final ledger = ledgerOf(package.id);
    final ok = ledger.addCheck(
      check.id,
      attemptIds: [for (final e in entries) e.attemptId],
      day: dayKey(now),
      partsPassed: [
        for (var i = 0; i < entries.length; i++)
          check.parts[i].task.isClean(entries[i].result),
      ],
    );
    if (!ok) return null;
    for (var i = 0; i < entries.length; i++) {
      _creditPackageRound(
        entries[i].result,
        clean: check.parts[i].task.isClean(entries[i].result),
        // One check is one session, however many parts it has.
        newSession: i == 0,
      );
    }
    save();
    return ledger.lastCheck(check.id);
  }

  /// One-time reuse of earlier results (saves from before PKG-01): a valid
  /// result of exactly a practice step's exercise, same cohort, counts as
  /// that step's attempt. Level checks are never imported: only the
  /// package's own check flow can pass one.
  void importPackageHistory(List<ResultHistoryEntry> entries) {
    if (loadFailed) return;
    var changed = false;
    if (packageChoice == null && activePackage != null) {
      _pinAutoPackage();
      changed = true;
    }
    for (final package in learningPackages) {
      final ledger = ledgerOf(package.id);
      if (ledger.imported) continue;
      final sorted = [...entries]
        ..sort((a, b) => a.result.createdAt.compareTo(b.result.createdAt));
      for (final level in package.levels) {
        for (final step in level.practice) {
          final task = step.task!;
          for (final e in sorted) {
            if (!e.result.isValid || !task.matches(e.result)) continue;
            ledger.addPractice(
              step.id,
              attemptId: e.attemptId,
              day: dayKey(e.result.createdAt.toLocal()),
              clean: task.isClean(e.result),
              imported: true,
            );
          }
        }
      }
      ledger.imported = true;
      changed = true;
    }
    if (changed) save();
  }

  /// App language picked in Settings: one of [Lang.supported], or null for
  /// the device's.
  String? language;

  /// Dark appearance picked in Settings (DESIGN-22). Off: the light sky
  /// palette, the default.
  bool darkMode = false;

  /// Day key of the last finished breathing guide. Self-paced and unmeasured:
  /// it ticks today's route step only, never streak, XP or mastery.
  String? breathDay;
  bool get breathedToday => breathDay == dayKey(now);
  void markBreathDone() {
    breathDay = dayKey(now);
    save();
  }

  /// Today's route for the stored goals and minutes, echo step included.
  /// With several goals, today belongs to one of them (GOAL-MULTI-01).
  DailyRoute get route => routeFor(
    answers,
    sessionMinutes,
    lastEcho: echoLast,
    echoDoneToday: echoedToday,
    today: now,
  );

  /// Today's session length (F3): the learner's pick for today, else the
  /// daily setting itself (so routes without a pick are unchanged). A pick
  /// lasts one day. [sessionChoice] is the chip shown as selected.
  String? sessionDay;
  int? sessionPick;
  bool get sessionPickedToday =>
      sessionDay == dayKey(now) && sessionPick != null;
  int get sessionMinutes => sessionPickedToday ? sessionPick! : dailyMinutes;
  int get sessionChoice =>
      sessionPickedToday ? sessionPick! : defaultSessionFor(dailyMinutes);
  void pickSession(int minutes) {
    if (!sessionChoices.contains(minutes)) return;
    sessionDay = dayKey(now);
    sessionPick = minutes;
    save();
  }

  /// The listening skill a deep session practises: the weakest measured one
  /// that is not [lessonTrainer] (today's lesson already covers it). Null
  /// without such evidence: the step is then left out, not guessed.
  TrainerKind? weakPracticeTrainer(TrainerKind lessonTrainer) => progressInsight
      .measured
      .map((e) => e.kind)
      .where((k) => k != lessonTrainer)
      .firstOrNull;

  /// First-try answers given today in [trainer].
  int answersToday(TrainerKind trainer) =>
      days[dayKey(now)]?.byTrainer[trainer.id]?[1] ?? 0;

  /// Last finished echo exercise (exam route, P4): its kind and day key.
  /// "Done", not "measured": it ticks the route step only, never XP, streak,
  /// mastery or history.
  EchoStep? echoLast;
  String? echoDay;
  bool get echoedToday => echoDay == dayKey(now);
  void markEchoDone(EchoStep kind) {
    echoLast = kind;
    echoDay = dayKey(now);
    save();
  }

  /// Day key of the last finished voice step (a full voice-count round or a
  /// measured range). "Done", not "measured": it ticks the route step only.
  String? voiceDay;
  bool get voicedToday => voiceDay == dayKey(now);
  void markVoiceDone() {
    voiceDay = dayKey(now);
    save();
  }

  /// Day key of the last draft warm-up played to its finish page. Ticks
  /// the optional route step only: no measure, score, XP or mastery.
  String? warmUpDay;
  bool get warmedUpToday => warmUpDay == dayKey(now);
  void markWarmUpDone() {
    warmUpDay = dayKey(now);
    save();
  }

  Future<void> load() async {
    try {
      final doc = await _persistence.read();
      if (doc != null) {
        // A document from a newer build (after a downgrade) is not read and
        // never written over: its newer fields would be lost.
        final version = doc['version'];
        if (version is int && version > documentVersion) {
          throw StateError('Newer trainer document');
        }
        _decode(doc);
      }
      loadFailed = false;
    } catch (_) {
      loadFailed = true;
    }
    loaded = true;
    notifyListeners();
  }

  Future<void>? _pending;
  bool _dirty = false;

  /// Serialised, coalesced writes so rapid answers never interleave.
  void save() {
    notifyListeners();
    // Never write over a document that could not be read.
    if (loadFailed) return;
    _dirty = true;
    _pending ??= _flush();
  }

  Future<void> _flush() async {
    try {
      while (_dirty) {
        _dirty = false;
        try {
          await _persistence.write(_encode());
          saveFailed = false;
        } catch (error, stack) {
          // Kept in memory; the next save retries. Reported once per run of
          // failures, by type only.
          if (!saveFailed) {
            _reportSaveError?.call(TrainerSaveFailure(error), stack);
          }
          saveFailed = true;
        }
      }
    } finally {
      _pending = null;
    }
  }

  Future<void> flush() async {
    while (_pending != null) {
      await _pending;
    }
  }

  /// Starts with an empty document after a failed [load]. The unreadable
  /// file is moved aside, not deleted; "delete my data" ([resetAll]) removes
  /// it. Throws when the file cannot be moved, leaving [loadFailed] set.
  Future<void> startFresh() async {
    if (!loadFailed) return;
    await _persistence.setAside();
    loadFailed = false;
    notifyListeners();
  }

  /// Tells listeners that the clock moved on (the app came back on another
  /// day): today's steps, the streak and due cards all read [now].
  void clockMoved() {
    if (loaded) notifyListeners();
  }

  Future<void> resetAll() async {
    // Stop queuing observations immediately, then let the local sink revoke
    // after any writes it already accepted. Surface deletion errors.
    final pilot = _reviewPilot;
    if (pilot != null) {
      _pilotCaptureStopped = true;
      await pilot.revoke();
    }
    await flush();
    await _persistence.delete();
    loadFailed = false;
    onboardingDone = false;
    setupDone = false;
    answers.clear();
    dailyMinutes = 10;
    dailyXpGoalOverride = null;
    accountLabel = null;
    username = '';
    trialAcknowledged = false;
    notation = NoteNotation.solfege;
    transposition = 0;
    timbre = Timbre.piano;
    keyboard = false;
    hints = true;
    hintsPromptShown = false;
    notifications = false;
    uiSounds = true;
    welcomeSound = true;
    welcomeDay = null;
    listenAutoPlay = false;
    listenAutoPlayTold = false;
    showMascot = true;
    mascotId = 'lovebird';
    nodes.clear();
    gateAttempts.clear();
    stats.clear();
    days.clear();
    xp = 0;
    lastTrainer = null;
    appMode = 'voice';
    choirModeId = null;
    voicePart = null;
    seenTrainerSheets.clear();
    lastStreakCelebrated = null;
    koroRange = null;
    rangeScores.clear();
    rangeTests.clear();
    rangeBestPlace = null;
    rangeNoteMedal = false;
    melodyEchoLevel = 0;
    rhythmEchoLevel = 0;
    wrongNoteLevel = 0;
    clapLevel = 0;
    clapLook = null;
    passPercent = 100;
    breathDay = null;
    sessionDay = null;
    sessionPick = null;
    lastRangeDay = null;
    echoLast = null;
    echoDay = null;
    voiceDay = null;
    warmUpDay = null;
    language = null;
    darkMode = false;
    memory.clear();
    reviewDay = null;
    quietDays.clear();
    practiceMinutes.clear();
    reminderPlan.clear();
    packageChoice = null;
    packageLedgers.clear();
    stepReviews = StepReviews();
    notifyListeners();
  }

  // ---- Lessons ----

  NodeProgress? progressOf(String nodeId) => nodes[nodeId];
  bool isComplete(String nodeId) => nodes.containsKey(nodeId);

  /// A node is open when it is first, or the previous node is complete.
  /// Gates can always be attempted to test out of a section.
  bool isUnlocked(LessonNode node) {
    final path = trainerPaths[node.trainer]!;
    final i = path.indexOf(node.id);
    if (i <= 0 || node.isGate) return true;
    return isComplete(path.nodes[i - 1].id);
  }

  /// Whether the Premium locks are shown. Follows [ProPlan.gateEnabled]
  /// (off); tests turn it on to exercise the locked screens. Not stored.
  @visibleForTesting
  bool proGate = ProPlan.gateEnabled;

  ValueListenable<bool>? _premium;

  /// Connects the server-verified Premium entitlement (PAY-03,
  /// `PremiumEntitlement`); null disconnects it. Changes rebuild listeners
  /// but are never saved.
  void attachPremium(ValueListenable<bool>? source) {
    if (identical(source, _premium)) return;
    _premium?.removeListener(notifyListeners);
    _premium = source;
    if (source == null) return; // Detaching while the app closes.
    source.addListener(notifyListeners);
    notifyListeners();
  }

  /// Premium as the server verified it (`my_entitlement()`), held in memory
  /// only; false without a server, signed out, or until the server answers.
  /// Deliberately not a stored flag: a local boolean would be a forgeable
  /// entitlement (PAY-02).
  bool get hasPro => _premium?.value ?? false;

  /// A lesson past the free stage that this learner cannot open. Lessons
  /// already completed stay open, and unlike [isUnlocked] this also covers
  /// checkpoints and the final rehearsal.
  bool isProLocked(LessonNode node) =>
      !isComplete(node.id) &&
      ProPlan.isLocked(
        ProFeature.lessonPath,
        level: ProPlan.lessonStage(node),
        hasPro: hasPro,
        gate: proGate,
      );

  /// Whether [feature] at [level] is closed to this learner now (gate on,
  /// no verified Premium). Every paywall trigger asks this one question.
  bool isFeatureLocked(ProFeature feature, {int level = 0}) =>
      ProPlan.isLocked(feature, level: level, hasPro: hasPro, gate: proGate);

  /// The highest melody echo level this learner may play (0-based).
  int get playableMelodyLevel {
    final top = ProPlan.melodyLevels - 1;
    return isFeatureLocked(
          ProFeature.melodyEcho,
          level: ProPlan.freeMelodyLevels,
        )
        ? (ProPlan.freeMelodyLevels - 1).clamp(0, top)
        : top;
  }

  /// The highest rhythm echo level this learner may play (0-based).
  int get playableRhythmLevel {
    final top = ProPlan.rhythmLevels - 1;
    return isFeatureLocked(
          ProFeature.rhythmLadder,
          level: ProPlan.freeRhythmLevels,
        )
        ? (ProPlan.freeRhythmLevels - 1).clamp(0, top)
        : top;
  }

  LessonNode? nextNode(TrainerKind trainer) {
    final path = trainerPaths[trainer]!;
    for (final n in path.nodes) {
      if (!isComplete(n.id)) return n;
    }
    return null;
  }

  LessonNode? nextNodeAfterIntro(TrainerKind trainer) => trainerPaths[trainer]!
      .nodes
      .where((n) => n.kind != NodeKind.intro && !isComplete(n.id))
      .firstOrNull;

  int completedCount(TrainerKind trainer) =>
      trainerPaths[trainer]!.nodes.where((n) => isComplete(n.id)).length;

  double mastery(TrainerKind trainer) =>
      completedCount(trainer) / trainerPaths[trainer]!.lessonCount;

  /// DESIGN-30 path level (0–[maxPathLevel]); never drops.
  int pathLevelOf(TrainerKind trainer) {
    final path = trainerPaths[trainer]!;
    final exam = path.nodes
        .where((n) => n.kind == NodeKind.finalExam)
        .firstOrNull;
    return pathLevel(
      done: completedCount(trainer),
      total: path.lessonCount,
      finalConfirmed:
          exam != null && (gateEvidence(exam.id)?.consolidated ?? false),
    );
  }

  /// F4 strengths and weaknesses from the listening trainers (first try).
  ProgressInsight get progressInsight => ProgressInsight.from([
    for (final k in TrainerKind.values)
      (
        kind: k,
        correct: itemStats(k).values.fold(0, (s, i) => s + i.correct),
        answers: itemStats(k).values.fold(0, (s, i) => s + i.attempts),
      ),
  ]);

  /// ADR-047 four axes from this device's evidence; each keeps its source.
  List<AxisSummary> get skillAxisSummary {
    var correct = 0, answers = 0;
    for (final k in TrainerKind.values) {
      for (final s in itemStats(k).values) {
        correct += s.correct;
        answers += s.attempts;
      }
    }
    final today = DateTime(now.year, now.month, now.day);
    return skillAxes(
      earTotal: (correct: correct, answers: answers),
      earDays: [
        for (var i = earSummaryDays - 1; i >= 0; i--)
          () {
            var c = 0, n = 0;
            final day = days[dayKey(today.subtract(Duration(days: i)))];
            for (final k in TrainerKind.values) {
              final t = day?.byTrainer[k.id];
              if (t == null) continue;
              c += t[0];
              n += t[1];
            }
            return (correct: c, answers: n);
          }(),
      ],
      koroRange: koroRange,
      clapLevel: clapLevel,
      rhythmEchoLevel: rhythmEchoLevel,
      melodyEchoLevel: melodyEchoLevel,
      clapDays: _roundDays(SkillAxis.rhythm, today),
      melodyDays: _roundDays(SkillAxis.memory, today),
    );
  }

  List<RoundDay> _roundDays(SkillAxis axis, DateTime today) => [
    for (var i = earSummaryDays - 1; i >= 0; i--)
      () {
        final r =
            days[dayKey(today.subtract(Duration(days: i)))]?.byRound[axis.name];
        return (percentSum: r?[0] ?? 0, rounds: r?[1] ?? 0);
      }(),
  ];

  /// Review cards of [trainer] due now: the skill is fading there.
  int dueCountOf(TrainerKind trainer) =>
      (memory[trainer.id] ?? const {}).values.where((m) => m.isDue(now)).length;

  /// Stars show how clean one round was; they are a practice indicator, not
  /// proof of mastery (that is [gateEvidence]). 3 stars at 90% means at most
  /// one miss in 10 or 12 questions and two in 20: a 95% cut made 3 stars
  /// depend mostly on luck (at a true 90% only about one round in three
  /// reached it, VOCAL_MODEL_BENCHMARK §4.3).
  static const threeStarAccuracy = 0.9;
  static const twoStarAccuracy = 0.8;

  static int starsFor(double accuracy) => accuracy >= threeStarAccuracy
      ? 3
      : accuracy >= twoStarAccuracy
      ? 2
      : 1;

  /// Records a finished node. A passed gate completes every earlier node.
  /// Returns whether the node counts as passed.
  ///
  /// [correct] and [total] (questions actually asked) feed the gate attempt
  /// log; [accuracy] alone decides pass and stars, as before. Lessons are not
  /// logged.
  bool completeNode(
    LessonNode node,
    double accuracy, {
    int? correct,
    int? total,
  }) {
    _pinAutoPackage();
    final path = trainerPaths[node.trainer]!;
    final passed = node.isGate ? accuracy >= 0.8 : true;
    if (node.isGate && correct != null && total != null && total > 0) {
      _logGateAttempt(node.id, correct.clamp(0, total), total);
    }
    if (!passed) {
      save();
      return false;
    }
    final stars = node.kind == NodeKind.intro ? 3 : starsFor(accuracy);
    final previous = nodes[node.id];
    nodes[node.id] = NodeProgress(
      stars: previous == null
          ? stars
          : (stars > previous.stars ? stars : previous.stars),
      review: node.kind == NodeKind.lesson && accuracy < 0.7,
    );
    if (node.isGate) {
      for (final n in path.nodes.take(path.indexOf(node.id))) {
        nodes.putIfAbsent(
          n.id,
          () => const NodeProgress(stars: 1, review: false),
        );
      }
    }
    lastTrainer = node.trainer.id;
    save();
    return true;
  }

  // ---- Gate attempt log (mastery indicator) ----

  /// Last attempts per gate, oldest first, at most [maxGateAttempts].
  final Map<String, List<GateAttempt>> gateAttempts = {};
  static const maxGateAttempts = 3;

  void _logGateAttempt(String nodeId, int correct, int total) {
    final at = now;
    final list = gateAttempts.putIfAbsent(nodeId, () => []);
    list.add(GateAttempt(correct: correct, total: total, day: dayKey(at)));
    if (list.length > maxGateAttempts) {
      list.removeRange(0, list.length - maxGateAttempts);
    }
    _recordPilot(
      (sink) => sink.recordGate(
        at: at,
        gateCode: _pilotCode(['gate', nodeId]),
        correct: correct,
        total: total,
        consolidated: gateEvidence(nodeId)!.consolidated,
      ),
    );
  }

  /// Evidence over the logged attempts of a gate; null without any.
  GateEvidence? gateEvidence(String nodeId) {
    final list = gateAttempts[nodeId];
    if (list == null || list.isEmpty) return null;
    return GateEvidence(
      days: {for (final a in list) a.day}.length,
      questions: list.fold(0, (n, a) => n + a.total),
      correct: list.fold(0, (n, a) => n + a.correct),
    );
  }

  // ---- Practice evidence ----

  /// Whether the trainer can hand an event to its sink. The disk adapter,
  /// not this capability check, enforces the participant's consent window.
  bool get canOfferReviewPilotObservation =>
      loaded && !loadFailed && _reviewPilot != null && !_pilotCaptureStopped;

  /// Call only for an actual, explicitly played new lesson item. An answer in
  /// the existing stats/memory rules out treating a later demo as introduction.
  void observeReviewPilotIntroduction(
    TrainerKind trainer,
    String itemId, {
    required DateTime requestedAt,
  }) {
    if (!canOfferReviewPilotObservation ||
        !trainer.allItems.contains(itemId) ||
        (stats[trainer.id]?.containsKey(itemId) ?? false) ||
        (memory[trainer.id]?.containsKey(itemId) ?? false)) {
      return;
    }
    _recordPilot(
      (sink) => sink.recordIntroduction(
        at: requestedAt,
        cardCode: _pilotCode(['card', trainer.id, itemId]),
      ),
    );
  }

  void recordAnswer(
    TrainerKind trainer,
    String itemId,
    bool correct, {
    bool fromReviewCard = false,
  }) {
    final at = now;
    final perTrainer = stats.putIfAbsent(trainer.id, () => {});
    final s = perTrainer.putIfAbsent(itemId, ItemStat.new);
    s.attempts++;
    if (correct) s.correct++;
    final mem = memory.putIfAbsent(trainer.id, () => {});
    final before = mem[itemId];
    final after =
        before?.answered(correct, at) ?? ItemMemory.first(correct, at);
    mem[itemId] = after;
    if (fromReviewCard && before != null) {
      _recordPilot(
        (sink) => sink.recordReview(
          at: at,
          cardCode: _pilotCode(['card', trainer.id, itemId]),
          firstAttemptCorrect: correct,
          halfLifeDaysBefore: before.halfLifeDays,
          halfLifeDaysAfter: after.halfLifeDays,
        ),
      );
    }
    final day = days.putIfAbsent(dayKey(at), DayActivity.new);
    day.questions++;
    if (correct) day.correct++;
    final t = day.byTrainer.putIfAbsent(trainer.id, () => [0, 0]);
    t[1]++;
    if (correct) t[0]++;
    xp += correct ? 10 : 2;
    lastTrainer = trainer.id;
    save();
  }

  static String _pilotCode(List<String> parts) => sha256
      .convert(utf8.encode(jsonEncode(parts)))
      .toString()
      .substring(0, 32);

  void _recordPilot(Future<void> Function(ReviewPilotSink) record) {
    final sink = _reviewPilot;
    if (sink == null || _pilotCaptureStopped) return;
    // Optional research capture never changes grading or blocks practice.
    unawaited(Future<void>.sync(() => record(sink)).catchError((Object _) {}));
  }

  /// ADR-049: one finished round of the clap rhythm ([SkillAxis.rhythm]) or
  /// melody echo ([SkillAxis.memory]) with its match rate 0–1. Callers pass
  /// only the learner's own eligible microphone rounds; a retry, silence or
  /// unmeasured round is never recorded. Other axes are ignored.
  void recordMicRound(SkillAxis axis, double ratio) {
    if (axis != SkillAxis.rhythm && axis != SkillAxis.memory) return;
    if (!ratio.isFinite) return;
    final day = days.putIfAbsent(dayKey(now), DayActivity.new);
    final r = day.byRound.putIfAbsent(axis.name, () => [0, 0]);
    r[0] += (ratio.clamp(0.0, 1.0) * 100).round();
    r[1]++;
    save();
  }

  void recordSession() {
    days.putIfAbsent(dayKey(now), DayActivity.new).sessions++;
    _notePracticeTime();
    save();
  }

  void _notePracticeTime() {
    practiceMinutes.add(now.hour * 60 + now.minute);
    if (practiceMinutes.length > 30) practiceMinutes.removeAt(0);
  }

  /// Last day with any answered question.
  DateTime? get lastPracticeDay {
    final active = days.entries.where((e) => e.value.questions > 0);
    if (active.isEmpty) return null;
    final k = active
        .map((e) => e.key)
        .reduce((a, b) => a.compareTo(b) > 0 ? a : b);
    return DateTime.tryParse(k);
  }

  int get activeDayCount => days.values.where((d) => d.questions > 0).length;

  /// Days among the last [n] (today included) with an answered question.
  int activeDaysInLast(int n) => [
    for (final d in _lastDays(n)) days[dayKey(d)],
  ].where((d) => d != null && d.questions > 0).length;

  /// Questions answered in the last [n] days, today included.
  int questionsInLastDays(int n) =>
      _lastDays(n).fold(0, (sum, d) => sum + (days[dayKey(d)]?.questions ?? 0));

  Iterable<DateTime> _lastDays(int n) {
    final today = DateTime(now.year, now.month, now.day);
    return [for (var i = 0; i < n; i++) today.subtract(Duration(days: i))];
  }

  /// Cards due now, interleaved across trainers.
  List<ReviewCard> get dueReview => dueCards(memory, now);

  bool get reviewedToday => reviewDay == dayKey(now);

  void markReviewDone() {
    reviewDay = dayKey(now);
    _notePracticeTime();
    save();
  }

  bool get practicedToday => (days[dayKey(now)]?.questions ?? 0) > 0;
  bool get sessionToday => (days[dayKey(now)]?.sessions ?? 0) > 0;

  /// Active days in the run ending today (or yesterday if not yet today).
  /// A quiet day (DESIGN-29) bridges the run but adds nothing to it.
  int get streak {
    var cursor = DateTime(now.year, now.month, now.day);
    // Today may hold a session without questions (a voice-count round):
    // that must not hide a run that reached yesterday.
    if (!activeOn(cursor) && !quietOn(cursor)) {
      cursor = DateTime(cursor.year, cursor.month, cursor.day - 1);
    }
    var count = 0;
    while (activeOn(cursor) || quietOn(cursor)) {
      if (activeOn(cursor)) count++;
      cursor = DateTime(cursor.year, cursor.month, cursor.day - 1);
    }
    return count;
  }

  // ---- Quiet days (DESIGN-29, user decision 2026-11-22) ----

  /// Days the learner rested on purpose (a tired or ill voice): they keep a
  /// streak going but are not practice days. At most one per calendar week
  /// (Monday–Sunday), chosen by the learner for today only, never bought.
  final Set<String> quietDays = {};

  bool quietOn(DateTime d) => quietDays.contains(dayKey(d));
  bool get quietToday => quietOn(now);

  /// This week's quiet day, if one was taken.
  DateTime? get quietDayThisWeek {
    final monday = DateTime(now.year, now.month, now.day - (now.weekday - 1));
    for (var i = 0; i < 7; i++) {
      final d = DateTime(monday.year, monday.month, monday.day + i);
      if (quietOn(d)) return d;
    }
    return null;
  }

  /// Today can be made quiet: nothing practised yet, a run to keep, and
  /// this week's quiet day still free.
  bool get canTakeQuietDay =>
      !practicedToday && streak > 0 && quietDayThisWeek == null;

  void takeQuietDay() {
    if (!canTakeQuietDay) return;
    quietDays.add(dayKey(now));
    save();
  }

  /// Gives today's quiet day back (only while it is still unused).
  void undoQuietDay() {
    if (!quietToday || practicedToday) return;
    quietDays.remove(dayKey(now));
    save();
  }

  bool activeOn(DateTime d) => (days[dayKey(d)]?.questions ?? 0) > 0;

  int get totalQuestions => days.values.fold(0, (sum, d) => sum + d.questions);

  int weeklyXp() {
    final today = DateTime(now.year, now.month, now.day);
    final monday = today.subtract(Duration(days: today.weekday - 1));
    var sum = 0;
    for (var i = 0; i < 7; i++) {
      sum += xpOn(monday.add(Duration(days: i)));
    }
    return sum;
  }

  /// XP the recorded answers of day [d] earned (DESIGN-28).
  int xpOn(DateTime d) {
    final a = days[dayKey(d)];
    return a == null ? 0 : xpFor(questions: a.questions, correct: a.correct);
  }

  int get todayXp => xpOn(now);

  /// Today's three quests (DESIGN-28); they grant nothing themselves.
  List<DailyQuest> get todayQuests {
    final today = days[dayKey(now)];
    return dailyQuests(
      todayXp: todayXp,
      xpGoal: dailyXpGoal,
      sessions: today?.sessions ?? 0,
      correct: today?.correct ?? 0,
    );
  }

  /// The longest run of active days ever, the badges' measure.
  int get bestStreak => bestStreakOf(
    [
      for (final e in days.entries)
        if (e.value.questions > 0) ?DateTime.tryParse(e.key),
    ],
    bridges: [for (final k in quietDays) ?DateTime.tryParse(k)],
  );

  Map<String, ItemStat> itemStats(TrainerKind trainer) =>
      stats[trainer.id] ?? const {};

  int trainerReps(TrainerKind trainer) =>
      itemStats(trainer).values.fold(0, (s, i) => s + i.attempts);

  /// Per-day accuracy for one trainer over the last [span] days (null = idle).
  List<double?> trend(TrainerKind trainer, {int span = 14}) {
    final today = DateTime(now.year, now.month, now.day);
    return [
      for (var i = span - 1; i >= 0; i--)
        () {
          final t = days[dayKey(today.subtract(Duration(days: i)))]
              ?.byTrainer[trainer.id];
          return t == null || t[1] == 0 ? null : t[0] / t[1];
        }(),
    ];
  }

  // ---- Encoding ----

  Map<String, Object?> _encode() => {
    'version': documentVersion,
    'onboardingDone': onboardingDone,
    'setupDone': setupDone,
    'answers': answers,
    'dailyMinutes': dailyMinutes,
    'dailyXpGoal': dailyXpGoalOverride,
    'accountLabel': accountLabel,
    'username': username,
    'trialAcknowledged': trialAcknowledged,
    'trialReminderDays': trialReminderDays,
    'prefs': {
      'notation': notation.name,
      'transposition': transposition,
      'timbre': timbre.name,
      'keyboard': keyboard,
      'hints': hints,
      'hintsPromptShown': hintsPromptShown,
      'notifications': notifications,
      'uiSounds': uiSounds,
      'welcomeSound': welcomeSound,
      'listenAutoPlay': listenAutoPlay,
      'listenAutoPlayTold': listenAutoPlayTold,
      'showMascot': showMascot,
      'mascotId': mascotId,
    },
    'nodes': {for (final e in nodes.entries) e.key: e.value.toJson()},
    'gateAttempts': {
      for (final e in gateAttempts.entries)
        e.key: [for (final a in e.value) a.toJson()],
    },
    'stats': {
      for (final t in stats.entries)
        t.key: {
          for (final i in t.value.entries)
            i.key: [i.value.correct, i.value.attempts],
        },
    },
    'days': {
      for (final d in days.entries)
        d.key: {
          'q': d.value.questions,
          'c': d.value.correct,
          's': d.value.sessions,
          't': d.value.byTrainer,
          if (d.value.byRound.isNotEmpty) 'r': d.value.byRound,
        },
    },
    'xp': xp,
    'lastTrainer': lastTrainer,
    'appMode': appMode,
    'choirModeId': choirModeId,
    'voicePart': voicePart,
    'seenSheets': seenTrainerSheets.toList(),
    'lastStreakCelebrated': lastStreakCelebrated,
    'koroRange': koroRange,
    'rangeScores': rangeScores,
    'rangeTests': [for (final t in rangeTests) t.toJson()],
    'rangeBestPlace': rangeBestPlace,
    'rangeNoteMedal': rangeNoteMedal,
    'rangeScoreModel': rangeScoreModelVersion,
    'melodyEchoLevel': melodyEchoLevel,
    'rhythmEchoLevel': rhythmEchoLevel,
    'wrongNoteLevel': wrongNoteLevel,
    'clapLevel': clapLevel,
    'clapLook': clapLook,
    'passPercent': passPercent,
    'package': packageChoice,
    'packages': {
      for (final e in packageLedgers.entries) e.key: e.value.toJson(),
    },
    'stepReviews': stepReviews.toJson(),
    'breathDay': breathDay,
    'welcomeDay': welcomeDay,
    'sessionDay': sessionDay,
    'lastRangeDay': lastRangeDay,
    'sessionPick': sessionPick,
    'echoLast': echoLast?.id,
    'echoDay': echoDay,
    'voiceDay': voiceDay,
    'warmUpDay': warmUpDay,
    'language': language,
    'darkMode': darkMode,
    'memoryModel': memoryModelVersion,
    'memory': {
      for (final t in memory.entries)
        t.key: {for (final i in t.value.entries) i.key: i.value.toJson()},
    },
    'reviewDay': reviewDay,
    'quietDays': quietDays.toList()..sort(),
    'practiceMinutes': practiceMinutes,
    'reminderPlan': [
      for (final (k, t) in reminderPlan) [k, t.toUtc().millisecondsSinceEpoch],
    ],
  };

  void _decode(Map<String, Object?> doc) {
    T? get<T>(Map<String, Object?> m, String k) {
      final v = m[k];
      return v is T ? v : null;
    }

    onboardingDone = get<bool>(doc, 'onboardingDone') ?? false;
    setupDone = get<bool>(doc, 'setupDone') ?? false;
    answers
      ..clear()
      ..addAll(get<Map<String, Object?>>(doc, 'answers') ?? const {});
    dailyMinutes = get<int>(doc, 'dailyMinutes') ?? 10;
    dailyXpGoalOverride = get<int>(doc, 'dailyXpGoal');
    accountLabel = get<String>(doc, 'accountLabel');
    username = get<String>(doc, 'username') ?? '';
    trialAcknowledged = get<bool>(doc, 'trialAcknowledged') ?? false;
    trialReminderDays = get<int>(doc, 'trialReminderDays') ?? 2;
    final prefs = get<Map<String, Object?>>(doc, 'prefs') ?? const {};
    notation =
        NoteNotation.values.asNameMap()[get<String>(prefs, 'notation')] ??
        NoteNotation.solfege;
    transposition = (get<int>(prefs, 'transposition') ?? 0) % 12;
    timbre =
        Timbre.values.asNameMap()[get<String>(prefs, 'timbre')] ?? Timbre.piano;
    keyboard = get<bool>(prefs, 'keyboard') ?? false;
    hints = get<bool>(prefs, 'hints') ?? true;
    hintsPromptShown = get<bool>(prefs, 'hintsPromptShown') ?? false;
    notifications = get<bool>(prefs, 'notifications') ?? false;
    uiSounds = get<bool>(prefs, 'uiSounds') ?? true;
    welcomeSound = get<bool>(prefs, 'welcomeSound') ?? true;
    listenAutoPlay = get<bool>(prefs, 'listenAutoPlay') ?? false;
    listenAutoPlayTold = get<bool>(prefs, 'listenAutoPlayTold') ?? false;
    showMascot = get<bool>(prefs, 'showMascot') ?? true;
    mascotId = get<String>(prefs, 'mascotId') ?? 'lovebird';
    nodes.clear();
    (get<Map<String, Object?>>(doc, 'nodes') ?? const {}).forEach((k, v) {
      if (v is Map<String, Object?>) {
        nodes[k] = NodeProgress(
          stars: (get<int>(v, 'stars') ?? 1).clamp(1, 3),
          review: get<bool>(v, 'review') ?? false,
        );
      }
    });
    gateAttempts.clear();
    (get<Map<String, Object?>>(doc, 'gateAttempts') ?? const {}).forEach((
      id,
      v,
    ) {
      if (v is! List) return;
      final list = <GateAttempt>[
        for (final a in v)
          if (a is List &&
              a.length == 3 &&
              a[0] is int &&
              a[1] is int &&
              a[2] is String &&
              (a[1] as int) > 0 &&
              (a[0] as int) >= 0 &&
              (a[0] as int) <= (a[1] as int))
            GateAttempt(
              correct: a[0] as int,
              total: a[1] as int,
              day: a[2] as String,
            ),
      ];
      if (list.isNotEmpty) {
        gateAttempts[id] = list.length > maxGateAttempts
            ? list.sublist(list.length - maxGateAttempts)
            : list;
      }
    });
    stats.clear();
    (get<Map<String, Object?>>(doc, 'stats') ?? const {}).forEach((t, items) {
      if (items is! Map<String, Object?>) return;
      final m = stats.putIfAbsent(t, () => {});
      items.forEach((id, v) {
        if (v is List && v.length == 2 && v[0] is int && v[1] is int) {
          m[id] = ItemStat(v[0] as int, v[1] as int);
        }
      });
    });
    days.clear();
    (get<Map<String, Object?>>(doc, 'days') ?? const {}).forEach((k, v) {
      if (v is! Map<String, Object?>) return;
      final d = DayActivity(
        questions: get<int>(v, 'q') ?? 0,
        correct: get<int>(v, 'c') ?? 0,
        sessions: get<int>(v, 's') ?? 0,
      );
      (get<Map<String, Object?>>(v, 't') ?? const {}).forEach((t, cn) {
        if (cn is List && cn.length == 2 && cn[0] is int && cn[1] is int) {
          d.byTrainer[t] = [cn[0] as int, cn[1] as int];
        }
      });
      (get<Map<String, Object?>>(v, 'r') ?? const {}).forEach((a, pr) {
        if (pr is List &&
            pr.length == 2 &&
            pr[0] is int &&
            pr[1] is int &&
            (pr[1] as int) > 0 &&
            (pr[0] as int) >= 0 &&
            (pr[0] as int) <= 100 * (pr[1] as int)) {
          d.byRound[a] = [pr[0] as int, pr[1] as int];
        }
      });
      days[k] = d;
    });
    xp = get<int>(doc, 'xp') ?? 0;
    lastTrainer = get<String>(doc, 'lastTrainer');
    appMode = get<String>(doc, 'appMode') == 'choir' ? 'choir' : 'voice';
    choirModeId = get<String>(doc, 'choirModeId');
    voicePart =
        VoicePart.values.asNameMap().containsKey(get<String>(doc, 'voicePart'))
        ? get<String>(doc, 'voicePart')
        : null;
    seenTrainerSheets
      ..clear()
      ..addAll(
        (get<List<Object?>>(doc, 'seenSheets') ?? const []).whereType<String>(),
      );
    lastStreakCelebrated = get<String>(doc, 'lastStreakCelebrated');
    koroRange = get<String>(doc, 'koroRange');
    // Scores of another formula (the pre-match-1 scale included width) are
    // not comparable: drop them rather than mix scales.
    rangeScores
      ..clear()
      ..addAll(
        (get<String>(doc, 'rangeScoreModel') != rangeScoreModelVersion
                ? const <Object?>[]
                : get<List<Object?>>(doc, 'rangeScores') ?? const [])
            .whereType<int>()
            .where((p) => p >= 0 && p <= 100)
            .take(maxRangeScores),
      );
    // Same rule as the scores: another formula's tests are dropped.
    rangeTests
      ..clear()
      ..addAll(
        [
          for (final t
              in get<String>(doc, 'rangeScoreModel') != rangeScoreModelVersion
                  ? const <Object?>[]
                  : get<List<Object?>>(doc, 'rangeTests') ?? const [])
            if (t is Map<String, Object?>) RangeTestRecord.tryParse(t),
        ].whereType<RangeTestRecord>().take(maxRangeScores),
      );
    final place = get<int>(doc, 'rangeBestPlace');
    rangeBestPlace = place != null && place >= 1 && place <= 3 ? place : null;
    rangeNoteMedal = get<bool>(doc, 'rangeNoteMedal') ?? false;
    melodyEchoLevel = (get<int>(doc, 'melodyEchoLevel') ?? 0).clamp(0, 99);
    rhythmEchoLevel = (get<int>(doc, 'rhythmEchoLevel') ?? 0).clamp(0, 99);
    wrongNoteLevel = (get<int>(doc, 'wrongNoteLevel') ?? 0).clamp(0, 99);
    clapLevel = (get<int>(doc, 'clapLevel') ?? 0).clamp(0, 99);
    clapLook = get<String>(doc, 'clapLook');
    passPercent = passPercentChoices.contains(get<int>(doc, 'passPercent'))
        ? get<int>(doc, 'passPercent')!
        : 100;
    packageChoice = get<String>(doc, 'package');
    packageLedgers.clear();
    (get<Map<String, Object?>>(doc, 'packages') ?? const {}).forEach((k, v) {
      packageLedgers[k] = PackageLedger.fromJson(v);
    });
    stepReviews = StepReviews.fromJson(doc['stepReviews']);
    breathDay = get<String>(doc, 'breathDay');
    welcomeDay = get<String>(doc, 'welcomeDay');
    sessionDay = get<String>(doc, 'sessionDay');
    lastRangeDay = get<String>(doc, 'lastRangeDay');
    sessionPick = get<int>(doc, 'sessionPick');
    echoLast = EchoStepInfo.fromId(get<String>(doc, 'echoLast'));
    echoDay = get<String>(doc, 'echoDay');
    voiceDay = get<String>(doc, 'voiceDay');
    warmUpDay = get<String>(doc, 'warmUpDay');
    memory.clear();
    // Another model version's half-lives mean something else: start over
    // rather than reinterpret them.
    if (get<String>(doc, 'memoryModel') == memoryModelVersion) {
      (get<Map<String, Object?>>(doc, 'memory') ?? const {}).forEach((
        t,
        items,
      ) {
        if (items is! Map<String, Object?>) return;
        final m = <String, ItemMemory>{};
        items.forEach((id, v) {
          final parsed = ItemMemory.fromJson(v);
          if (parsed != null) m[id] = parsed;
        });
        if (m.isNotEmpty) memory[t] = m;
      });
    }
    reviewDay = get<String>(doc, 'reviewDay');
    quietDays
      ..clear()
      ..addAll((get<List>(doc, 'quietDays') ?? const []).whereType<String>());
    practiceMinutes
      ..clear()
      ..addAll(
        (get<List<Object?>>(doc, 'practiceMinutes') ?? const [])
            .whereType<int>()
            .where((m) => m >= 0 && m < 24 * 60),
      );
    reminderPlan.clear();
    for (final e in get<List<Object?>>(doc, 'reminderPlan') ?? const []) {
      if (e is List && e.length == 2 && e[0] is String && e[1] is int) {
        reminderPlan.add((
          e[0] as String,
          DateTime.fromMillisecondsSinceEpoch(
            e[1] as int,
            isUtc: true,
          ).toLocal(),
        ));
      }
    }
    final lang = get<String>(doc, 'language');
    language = lang != null && Lang.supported.contains(lang) ? lang : null;
    darkMode = get<bool>(doc, 'darkMode') ?? false;
  }
}

/// One saved range test on this device (RANGE-LEADER): the reached notes
/// (same-octave matches only) and the RANGE-04 match score.
class RangeTestRecord {
  const RangeTestRecord({
    required this.lowMidi,
    required this.highMidi,
    required this.points,
    required this.day,
  });
  final int lowMidi;
  final int highMidi;
  final int points;

  /// Local day key (yyyy-mm-dd).
  final String day;

  Map<String, Object?> toJson() => {
    'low': lowMidi,
    'high': highMidi,
    'points': points,
    'day': day,
  };

  /// Null for anything malformed: a bad row is dropped, never guessed.
  static RangeTestRecord? tryParse(Map<String, Object?> json) {
    final low = json['low'], high = json['high'], points = json['points'];
    final day = json['day'];
    if (low is! int || high is! int || points is! int || day is! String) {
      return null;
    }
    if (low < 24 || high > 96 || high <= low || points < 0 || points > 100) {
      return null;
    }
    return RangeTestRecord(
      lowMidi: low,
      highMidi: high,
      points: points,
      day: day,
    );
  }
}
