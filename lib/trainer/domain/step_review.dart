import 'learning_package.dart';

/// Spaced review of finished steps and the three stars of a level (user
/// decision 2026-12-05, after the learner simulation showed the day
/// shrinking to the 4-minute daily challenge once Seviye 17 is passed).
///
/// - A level's required steps enter review once its consolidation re-check
///   is passed. The first review is due [spacedIntervals].first days later.
/// - A clean review moves the step to the next interval; a missed one drops
///   it one interval and brings it back the next day; a clean retry then
///   keeps that interval (no jump back up).
/// - While the programme runs, at most [spacedPerDayInProgramme] review is
///   offered a day, before new work. It never takes new work's place: on a
///   review day Today's lesson is the review plus one new round (user
///   decision 2026-12-05, after the simulation showed a one-round-a-day
///   learner never finishing otherwise). Once every level is passed, today's
///   review is [spacedPerDayAfterProgramme] rounds; with none due, the
///   weakest finished step fills in.
/// - Reviews use each exercise's own clean criterion; they never un-pass a
///   level, a step or a check, and a star once earned stays.
const spacedIntervals = [14, 30, 60, 120];

/// Reviews the cursor offers a day while levels are still open.
const spacedPerDayInProgramme = 1;

/// Rounds of today's review once the programme is finished.
const spacedPerDayAfterProgramme = 3;

/// The third star: every required step clean in a review at least this
/// many days after the level check was passed.
const starLateDays = 30;

/// A weakest-step fill skips steps practised within this many days, so the
/// same step does not come back every day.
const fillRestDays = 3;

/// Marks read to tell a weak step from a firm one.
const weakWindow = 6;

/// [day] plus [n] days, as a day key (yyyy-mm-dd).
String addDays(String day, int n) {
  final d = DateTime.tryParse(day);
  if (d == null) return day;
  final r = DateTime.utc(d.year, d.month, d.day + n);
  String two(int v) => v.toString().padLeft(2, '0');
  return '${r.year.toString().padLeft(4, '0')}-${two(r.month)}-${two(r.day)}';
}

/// One step's place in the review schedule.
class StepReviewState {
  StepReviewState({
    required this.due,
    this.box = 0,
    this.relearn = false,
    this.lastReview,
    this.lastClean,
    this.lapses = 0,
  });

  /// Index into [spacedIntervals]: the interval the step is on.
  int box;

  /// The day the next review is due.
  String due;

  /// The last review was missed: the next clean one keeps [box].
  bool relearn;

  /// The day of the last counted review, clean or not.
  String? lastReview;

  /// The day of the last clean review.
  String? lastClean;

  /// Missed reviews.
  int lapses;

  Map<String, Object?> toJson() => {
    'b': box,
    'd': due,
    if (relearn) 'r': true,
    'v': ?lastReview,
    'c': ?lastClean,
    if (lapses > 0) 'l': lapses,
  };

  static StepReviewState? fromJson(Object? j) {
    if (j is! Map) return null;
    final b = j['b'], d = j['d'], v = j['v'], c = j['c'], l = j['l'];
    if (b is! int || d is! String || DateTime.tryParse(d) == null) {
      return null;
    }
    return StepReviewState(
      box: b.clamp(0, spacedIntervals.length - 1),
      due: d,
      relearn: j['r'] == true,
      lastReview: v is String ? v : null,
      lastClean: c is String ? c : null,
      lapses: l is int && l > 0 ? l : 0,
    );
  }
}

/// Why the cursor offers a review step.
enum SpacedKind {
  /// The step's review is due.
  due,

  /// Nothing is due: the weakest finished step (after the programme only).
  weakest,
}

/// The learner's review schedule and today's count. Stored with the
/// trainer state; steps without a state are on their first interval.
class StepReviews {
  final Map<String, StepReviewState> states = {};
  String? _day;
  int _count = 0;

  /// Review rounds counted on [today].
  int doneOn(String today) => _day == today ? _count : 0;

  /// The day [step] is next due, or null while it is not in review.
  String? dueOf(PackageStep step, String? entryDay) {
    if (entryDay == null) return null;
    return states[step.id]?.due ?? addDays(entryDay, spacedIntervals.first);
  }

  /// A finished practice round of [stepId]. A review counts when the step is
  /// in review ([entryDay] set) and due, once a day; after the programme
  /// ([programmeDone]) any round counts toward today's review rounds.
  /// Returns whether it counted.
  bool record(
    String stepId, {
    required String today,
    required bool clean,
    required String? entryDay,
    required bool programmeDone,
  }) {
    var counted = false;
    if (entryDay != null) {
      final s =
          states[stepId] ??
          StepReviewState(due: addDays(entryDay, spacedIntervals.first));
      if (s.due.compareTo(today) <= 0 && s.lastReview != today) {
        if (clean) {
          if (s.relearn) {
            s.relearn = false;
          } else if (s.box < spacedIntervals.length - 1) {
            s.box++;
          }
          s.due = addDays(today, spacedIntervals[s.box]);
          s.lastClean = today;
        } else {
          if (s.box > 0) s.box--;
          s.relearn = true;
          s.lapses++;
          s.due = addDays(today, 1);
        }
        s.lastReview = today;
        states[stepId] = s;
        counted = true;
      }
    }
    if (!counted && !programmeDone) return false;
    if (_day != today) {
      _day = today;
      _count = 0;
    }
    _count++;
    return true;
  }

  Map<String, Object?> toJson() => {
    'states': {for (final e in states.entries) e.key: e.value.toJson()},
    'day': ?_day,
    'count': _count,
  };

  static StepReviews fromJson(Object? j) {
    final r = StepReviews();
    if (j is! Map) return r;
    final s = j['states'];
    if (s is Map) {
      s.forEach((k, v) {
        final st = StepReviewState.fromJson(v);
        if (k is String && st != null) r.states[k] = st;
      });
    }
    final d = j['day'], n = j['count'];
    if (d is String && n is int && n >= 0) {
      r._day = d;
      r._count = n;
    }
    return r;
  }
}

/// The day [level]'s consolidation re-check was first passed: the day its
/// required steps entered review. Null before that, and for an optional
/// warm-up [step].
String? spacedEntryDay(
  PackageLevel level,
  PackageLedger ledger, [
  PackageStep? step,
]) {
  if (step != null && (step.isCheck || step.optional)) return null;
  return ledger.passedOn(consolidationOf(level).id);
}

/// The due review to offer on [today]: the longest overdue first, then
/// programme order; null when none is due.
PackageStep? nextSpacedStep(
  PackageLedger Function(String) ledgerOf,
  String today,
  StepReviews reviews,
) {
  PackageStep? best;
  String? bestDue;
  for (final level in programmeLevels) {
    final ledger = ledgerOf(packageOfLevel(level).id);
    final entry = spacedEntryDay(level, ledger);
    if (entry == null) continue;
    for (final s in level.required) {
      final due = reviews.dueOf(s, entry)!;
      if (due.compareTo(today) > 0) continue;
      if (reviews.states[s.id]?.lastReview == today) continue;
      if (bestDue == null || due.compareTo(bestDue) < 0) {
        best = s;
        bestDue = due;
      }
    }
  }
  return best;
}

/// The weakest required step of a passed level, for a day with no review
/// due: the most misses among its last [weakWindow] rounds, then the one
/// practised longest ago. Steps practised within [fillRestDays] days are
/// left for later when another one is free; one practised today never
/// comes back the same day.
PackageStep? weakestStep(
  PackageLedger Function(String) ledgerOf,
  String today,
) {
  final rested = <(PackageStep, double, String)>[];
  final notToday = <(PackageStep, double, String)>[];
  for (final level in programmeLevels) {
    final ledger = ledgerOf(packageOfLevel(level).id);
    if (!ledger.checkPassed(level.check.id)) continue;
    for (final s in level.required) {
      final marks = ledger.practice[s.id] ?? const <PracticeMark>[];
      final last = marks.isEmpty
          ? ''
          : marks
                .map((m) => m.day)
                .reduce((a, b) => a.compareTo(b) >= 0 ? a : b);
      if (last == today) continue;
      final window = marks.length > weakWindow
          ? marks.sublist(marks.length - weakWindow)
          : marks;
      final miss = window.isEmpty
          ? 0.0
          : window.where((m) => !m.clean).length / window.length;
      final entry = (s, miss, last);
      notToday.add(entry);
      if (last.isEmpty || daysBetween(last, today) >= fillRestDays) {
        rested.add(entry);
      }
    }
  }
  final pool = rested.isNotEmpty ? rested : notToday;
  if (pool.isEmpty) return null;
  // Stable: programme order breaks the last ties.
  final sorted = [...pool.indexed]
    ..sort((a, b) {
      final byMiss = b.$2.$2.compareTo(a.$2.$2);
      if (byMiss != 0) return byMiss;
      final byDay = a.$2.$3.compareTo(b.$2.$3);
      if (byDay != 0) return byDay;
      return a.$1.compareTo(b.$1);
    });
  return sorted.first.$2.$1;
}

/// Stars of [level]: 1 once its check is passed, 2 once its consolidation
/// re-check is passed, 3 once every required step was clean in a review at
/// least [starLateDays] days after the check was passed. Never goes down.
int levelStars(PackageLevel level, PackageLedger ledger, StepReviews reviews) {
  final passedOn = ledger.passedOn(level.check.id);
  if (passedOn == null) return 0;
  if (!ledger.checkPassed(consolidationOf(level).id)) return 1;
  final late = addDays(passedOn, starLateDays);
  final firm = level.required.every((s) {
    final clean = reviews.states[s.id]?.lastClean;
    return clean != null && clean.compareTo(late) >= 0;
  });
  return firm ? 3 : 2;
}

/// Stars earned over the whole ladder and the most there are.
({int earned, int total}) programmeStars(
  PackageLedger Function(String) ledgerOf,
  StepReviews reviews,
) {
  var earned = 0;
  final levels = programmeLevels;
  for (final l in levels) {
    earned += levelStars(l, ledgerOf(packageOfLevel(l).id), reviews);
  }
  return (earned: earned, total: levels.length * 3);
}
