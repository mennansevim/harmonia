// Archived evidence script (ASTRA-01); prints its report by design.
// ignore_for_file: avoid_print

// Read-only simulation of the Vocalart programme ladder (no repo writes).
// Run: dart --packages=<worktree>/.dart_tool/package_config.json sim.dart
import 'dart:math';

import 'package:resonia/trainer/domain/learning_package.dart';
import 'package:resonia/trainer/domain/step_review.dart';

String dayOf(DateTime d) =>
    '${d.year.toString().padLeft(4, '0')}-${d.month.toString().padLeft(2, '0')}-${d.day.toString().padLeft(2, '0')}';

class Sim {
  Sim(this.pClean, this.seed) : rng = Random(seed);
  final double pClean;
  final int seed;
  final Random rng;
  final ledgers = <String, PackageLedger>{};
  final reviews = StepReviews();
  var attempt = 0;
  PackageLedger ledgerOf(String id) => ledgers.putIfAbsent(id, PackageLedger.new);

  bool clean() => rng.nextDouble() < pClean;

  bool doneToday(String today) {
    final cursor = programmeCursor(ledgerOf, today: today, reviews: reviews);
    var rounds = 0;
    var checked = false;
    for (final p in learningPackages) {
      final l = ledgerOf(p.id);
      rounds += l.roundsOn(today);
      checked = checked || l.checks.values.any((x) => x.any((m) => m.day == today));
    }
    if (programmeCursor(ledgerOf).finished) return cursor.finished || checked;
    final reviewed = reviews.doneOn(today);
    final pending = reviewed < spacedPerDayInProgramme &&
        nextSpacedStep(ledgerOf, today, reviews) != null;
    return !pending && rounds > reviewed;
  }

  /// Minutes of one round of [step] (draftMinutes of the task or parts).
  int minutesOf(PackageStep s) => s.isCheck
      ? s.parts.fold(0, (n, p) => n + p.task.measured.draftMinutes)
      : s.task!.measured.draftMinutes;

  /// Does one round of the cursor step; returns its minutes.
  int doStep(PackageCursor c, String today) {
    final step = c.step!;
    final pkg = c.package;
    final ledger = ledgerOf(pkg.id);
    if (step.isCheck) {
      final parts = [for (final _ in step.parts) clean()];
      ledger.addCheck(step.id,
          attemptIds: [for (final _ in step.parts) 'a${attempt++}'],
          day: today,
          partsPassed: parts);
    } else {
      final ok = clean();
      ledger.addPractice(step.id, attemptId: 'a${attempt++}', day: today, clean: ok);
      reviews.record(step.id,
          today: today,
          clean: ok,
          entryDay: spacedEntryDay(pkg.levelOf(step.id), ledger, step),
          programmeDone: programmeCursor(ledgerOf).finished);
    }
    return minutesOf(step);
  }

  int levelReached() {
    final c = programmeCursor(ledgerOf);
    return c.finished ? 18 : c.level.number;
  }
}

/// mode 'today': one package lesson a day (Today card).
/// mode 'budget': keep pressing "Devam et" until [budget] minutes are used
/// or the cursor cannot move today (check waiting for another day).
Map<String, Object> run({
  required String mode,
  required double p,
  int budget = 10,
  int seed = 1,
  int activeDaysPerWeek = 7,
}) {
  final s = Sim(p, seed);
  var day = DateTime.utc(2027, 1, 4); // a Monday
  final levelDay = <int, int>{};
  var activeDays = 0;
  var rounds = 0;
  var minutes = 0;
  for (var d = 0; d < 1500; d++) {
    final today = dayOf(day.add(Duration(days: d)));
    final weekday = d % 7;
    if (weekday >= activeDaysPerWeek) continue;
    activeDays++;
    if (mode == 'today') {
      var guard = 0;
      while (!s.doneToday(today) && guard++ < 5) {
        final c = programmeCursor(s.ledgerOf, today: today, reviews: s.reviews);
        if (c.step == null) break;
        minutes += s.doStep(c, today);
        rounds++;
      }
    } else {
      var used = 0;
      var guard = 0;
      String? lastStepId;
      var sameCount = 0;
      while (used < budget && guard++ < 40) {
        final c = programmeCursor(s.ledgerOf, today: today, reviews: s.reviews);
        if (c.step == null) break;
        // A step that waits for another day: repeating today adds nothing.
        if (c.checkWaiting) break;
        final ledger = s.ledgerOf(c.package.id);
        if (c.dueReview && ledger.cleanDays(c.step!.id).contains(today)) break;
        if (c.step!.id == lastStepId) {
          sameCount++;
          if (sameCount >= 3) break; // learner gives up on that step today
        } else {
          sameCount = 0;
        }
        lastStepId = c.step!.id;
        final m = s.doStep(c, today);
        used += m;
        minutes += m;
        rounds++;
      }
    }
    final lv = s.levelReached();
    for (var l = 1; l < lv; l++) {
      levelDay.putIfAbsent(l, () => d + 1);
    }
    if (lv >= 18) break;
  }
  return {
    'mode': mode,
    'p': p,
    'budget': budget,
    'activeDaysPerWeek': activeDaysPerWeek,
    'levelPassedOnCalendarDay': levelDay,
    'rounds': rounds,
    'minutes': minutes,
    'activeDays': activeDays,
  };
}

void main() {
  // Content inventory.
  var req = 0, opt = 0, sing = 0, checks = 0;
  for (final l in programmeLevels) {
    final r = l.required.length;
    final o = l.practice.where((s) => s.optional).length;
    final sg = l.singStep == null ? 0 : 1;
    req += r;
    opt += o;
    sing += sg;
    checks++;
    final kinds = [for (final s in l.required) s.task!.kind.name].join(',');
    final optKinds =
        [for (final s in l.practice.where((s) => s.optional)) s.task!.kind.name]
            .join(',');
    final checkParts =
        [for (final p in l.check.parts) '${p.task.kind.name}:${p.task.exerciseId}'].join(' + ');
    final mins = l.required.fold(0, (n, s) => n + s.task!.measured.draftMinutes);
    print('L${l.number}\t${l.id}\treq=$r\topt=$o\tsing=$sg\treqMin=$mins\t[$kinds]\topt[$optKinds]\tcheck: $checkParts');
  }
  print('TOTAL required=$req optional=$opt sing=$sing checks=$checks');

  for (final p in [1.0, 0.8, 0.6]) {
    for (final mode in ['today', 'budget']) {
      for (final budget in mode == 'today' ? [0] : [10, 20]) {
        for (final days in [7, 5]) {
          final res = run(mode: mode, p: p, budget: budget, activeDaysPerWeek: days, seed: 7);
          final ld = res['levelPassedOnCalendarDay'] as Map<int, int>;
          final l5 = ld[5], l8 = ld[8], l11 = ld[11], l14 = ld[14], l17 = ld[17];
          print('mode=$mode p=$p budget=$budget days/wk=$days -> L5:$l5 L8:$l8 L11:$l11 L14:$l14 L17:$l17 '
              'rounds=${res['rounds']} min=${res['minutes']} activeDays=${res['activeDays']}');
        }
      }
    }
  }
  // Per-level calendar day detail for the main scenarios.
  for (final cfg in [
    ('today', 1.0, 0, 7),
    ('budget', 1.0, 10, 7),
    ('today', 0.8, 0, 5),
  ]) {
    final res = run(mode: cfg.$1, p: cfg.$2, budget: cfg.$3, activeDaysPerWeek: cfg.$4, seed: 7);
    print('DETAIL ${cfg.$1} p=${cfg.$2} budget=${cfg.$3} days/wk=${cfg.$4}: ${res['levelPassedOnCalendarDay']}');
  }
}
