import 'package:flutter_test/flutter_test.dart';
import 'package:resonia/domain/lang.dart';
import 'package:resonia/trainer/domain/learning_package.dart';
import 'package:resonia/trainer/domain/step_review.dart';

/// Spaced review of finished steps and level stars (user decision
/// 2026-12-05): 14 → 30 → 60 → 120 days, one review a day while levels are
/// open, three rounds a day after the programme.
void main() {
  setUp(() => Lang.en = false);

  var n = 0;
  String id() => 'a${++n}';

  late Map<String, PackageLedger> ledgers;
  late StepReviews reviews;
  PackageLedger ledgerOf(String p) => ledgers.putIfAbsent(p, PackageLedger.new);
  PackageLedger of(PackageLevel l) => ledgerOf(packageOfLevel(l).id);

  setUp(() {
    ledgers = {};
    reviews = StepReviews();
  });

  void clean(PackageLevel l, String day) {
    for (final s in l.required) {
      of(l).addPractice(s.id, attemptId: id(), day: day, clean: true);
    }
  }

  void check(PackageLevel l, String checkId, String day, {bool ok = true}) {
    of(l).addCheck(
      checkId,
      attemptIds: [for (final _ in l.check.parts) id()],
      day: day,
      partsPassed: [for (final _ in l.check.parts) ok],
    );
  }

  /// Level [l] learned on [day], finished and passed the next day, and
  /// consolidated [consolidationDays] after that.
  String passAndFirm(PackageLevel l, String day) {
    final next = addDays(day, 1);
    clean(l, day);
    clean(l, next);
    check(l, l.check.id, next);
    final firm = addDays(next, consolidationDays);
    check(l, consolidationOf(l).id, firm);
    return firm;
  }

  final levels = programmeLevels;
  final s1 = levels[0];
  final s2 = levels[1];

  group('schedule', () {
    test('a step enters review when its level is consolidated', () {
      clean(s1, '2026-12-01');
      clean(s1, '2026-12-02');
      check(s1, s1.check.id, '2026-12-02');
      final step = s1.required.first;
      expect(spacedEntryDay(s1, of(s1), step), isNull);
      check(s1, consolidationOf(s1).id, '2026-12-09');
      expect(spacedEntryDay(s1, of(s1), step), '2026-12-09');
      expect(reviews.dueOf(step, '2026-12-09'), '2026-12-23');
    });

    test('clean moves on, a miss drops one interval and returns tomorrow, '
        'a clean retry keeps the interval', () {
      const entry = '2026-12-09';
      final s = s1.required.first.id;
      bool rec(String day, bool ok) => reviews.record(
        s,
        today: day,
        clean: ok,
        entryDay: entry,
        programmeDone: false,
      );
      expect(rec('2026-12-22', true), isFalse, reason: 'not due yet');
      expect(reviews.states[s], isNull);
      expect(rec('2026-12-23', true), isTrue);
      expect(reviews.states[s]!.box, 1);
      expect(reviews.states[s]!.due, '2027-01-22');
      expect(rec('2026-12-23', true), isFalse, reason: 'once a day');
      expect(rec('2027-01-22', true), isTrue);
      expect(reviews.states[s]!.box, 2);
      expect(reviews.states[s]!.due, '2027-03-23');
      expect(rec('2027-03-23', false), isTrue);
      expect(reviews.states[s]!.box, 1);
      expect(reviews.states[s]!.due, '2027-03-24');
      expect(reviews.states[s]!.lapses, 1);
      expect(rec('2027-03-24', true), isTrue);
      expect(reviews.states[s]!.box, 1, reason: 'a retry does not jump');
      expect(reviews.states[s]!.due, '2027-04-23');
      for (final day in ['2027-04-23', '2027-06-22', '2027-10-20']) {
        expect(rec(day, true), isTrue);
      }
      expect(reviews.states[s]!.box, spacedIntervals.length - 1);
      expect(reviews.states[s]!.due, '2028-02-17', reason: '120 days at most');
    });

    test('a miss on the first interval stays on it', () {
      final s = s1.required.first.id;
      reviews.record(
        s,
        today: '2026-12-23',
        clean: false,
        entryDay: '2026-12-09',
        programmeDone: false,
      );
      expect(reviews.states[s]!.box, 0);
      expect(reviews.states[s]!.due, '2026-12-24');
    });

    test('today\'s count: due reviews only while levels are open, any round '
        'after the programme', () {
      final s = s1.required.first.id;
      expect(
        reviews.record(
          s,
          today: '2026-12-10',
          clean: true,
          entryDay: null,
          programmeDone: false,
        ),
        isFalse,
      );
      expect(reviews.doneOn('2026-12-10'), 0);
      for (var i = 0; i < 2; i++) {
        expect(
          reviews.record(
            s,
            today: '2026-12-10',
            clean: true,
            entryDay: null,
            programmeDone: true,
          ),
          isTrue,
        );
      }
      expect(reviews.doneOn('2026-12-10'), 2);
      expect(reviews.doneOn('2026-12-11'), 0);
    });

    test('saved and read back; bad entries are dropped', () {
      final s = s1.required.first.id;
      reviews.record(
        s,
        today: '2026-12-23',
        clean: false,
        entryDay: '2026-12-09',
        programmeDone: false,
      );
      final back = StepReviews.fromJson({
        ...reviews.toJson(),
        'states': {
          ...(reviews.toJson()['states']! as Map),
          'bad': {'b': 'x'},
          'bad2': {'b': 1, 'd': 'not a day'},
        },
      });
      expect(back.states.keys, [s]);
      final st = back.states[s]!;
      expect(
        (st.box, st.due, st.relearn, st.lapses, st.lastReview),
        (0, '2026-12-24', true, 1, '2026-12-23'),
      );
      expect(back.doneOn('2026-12-23'), 1);
      expect(StepReviews.fromJson('junk').states, isEmpty);
    });
  });

  group('stars', () {
    test('passed, consolidated, still clean 30+ days later; never lost', () {
      expect(levelStars(s1, of(s1), reviews), 0);
      clean(s1, '2026-12-01');
      clean(s1, '2026-12-02');
      check(s1, s1.check.id, '2026-12-02');
      expect(levelStars(s1, of(s1), reviews), 1);
      check(s1, consolidationOf(s1).id, '2026-12-09');
      expect(levelStars(s1, of(s1), reviews), 2);
      // First reviews 21 days after the pass: clean, but not late enough.
      for (final s in s1.required) {
        reviews.record(
          s.id,
          today: '2026-12-23',
          clean: true,
          entryDay: '2026-12-09',
          programmeDone: false,
        );
      }
      expect(levelStars(s1, of(s1), reviews), 2);
      for (final s in s1.required) {
        reviews.record(
          s.id,
          today: '2027-01-22',
          clean: true,
          entryDay: '2026-12-09',
          programmeDone: false,
        );
      }
      expect(levelStars(s1, of(s1), reviews), 3);
      // A later miss keeps the star.
      reviews.record(
        s1.required.first.id,
        today: '2027-03-23',
        clean: false,
        entryDay: '2026-12-09',
        programmeDone: false,
      );
      expect(levelStars(s1, of(s1), reviews), 3);
      final all = programmeStars(ledgerOf, reviews);
      expect((all.earned, all.total), (3, levels.length * 3));
    });
  });

  group('cursor while levels are open', () {
    test('a due review comes before new work, once a day', () {
      final firm = passAndFirm(s1, '2026-12-01');
      final due = addDays(firm, spacedIntervals.first);
      expect(
        programmeCursor(ledgerOf, today: firm, reviews: reviews).spaced,
        isNull,
      );
      final c = programmeCursor(ledgerOf, today: due, reviews: reviews);
      expect(c.spaced, SpacedKind.due);
      expect(c.step, s1.required.first);
      expect(c.level, s1);
      expect(c.programmeDone, isFalse);
      reviews.record(
        c.step!.id,
        today: due,
        clean: true,
        entryDay: firm,
        programmeDone: false,
      );
      final after = programmeCursor(ledgerOf, today: due, reviews: reviews);
      expect(after.spaced, isNull, reason: 'one review a day');
      expect(after.level, s2);
      // The next day the next due step of S1.
      final tomorrow = programmeCursor(
        ledgerOf,
        today: addDays(due, 1),
        reviews: reviews,
      );
      expect(tomorrow.step, s1.required[1]);
    });

    test('a two-day review and a failed check\'s review come first', () {
      final firm = passAndFirm(s1, '2026-12-01');
      final due = addDays(firm, spacedIntervals.first);
      // An S2 step learned yesterday: its two-day review is due.
      of(s2).addPractice(
        s2.required.first.id,
        attemptId: id(),
        day: addDays(due, -1),
        clean: true,
      );
      var c = programmeCursor(ledgerOf, today: due, reviews: reviews);
      expect(c.dueReview, isTrue);
      expect(c.spaced, isNull);
      // Finished today; a failed S2 check asks for its review step.
      of(s2).addPractice(
        s2.required.first.id,
        attemptId: id(),
        day: due,
        clean: true,
      );
      for (final s in s2.required) {
        of(s2).addPractice(s.id, attemptId: id(), day: due, clean: true);
      }
      check(s2, s2.check.id, due, ok: false);
      c = programmeCursor(ledgerOf, today: due, reviews: reviews);
      expect(c.review, isNotNull);
      expect(c.spaced, isNull);
    });

    test('a due consolidation re-check comes before a review', () {
      final firm = passAndFirm(s1, '2026-12-01');
      final due = addDays(firm, spacedIntervals.first);
      clean(s2, addDays(due, -8));
      clean(s2, addDays(due, -7));
      check(s2, s2.check.id, addDays(due, -7));
      final c = programmeCursor(ledgerOf, today: due, reviews: reviews);
      expect(c.consolidation, isTrue);
      expect(c.level, s2);
    });

    test('without reviews the cursor is the one it always was', () {
      final firm = passAndFirm(s1, '2026-12-01');
      final day = addDays(firm, 20);
      final plain = programmeCursor(ledgerOf, today: day);
      expect(plain.spaced, isNull);
      expect(plain.level, s2);
    });
  });

  group('after the programme', () {
    late String lastFirm;
    setUp(() {
      var day = '2026-12-01';
      for (final l in levels) {
        lastFirm = passAndFirm(l, day);
        day = addDays(day, 2);
      }
    });

    test('three rounds a day, the weakest step when none is due, then '
        'finished', () {
      // All consolidated; nothing due yet the day after the last one.
      final today = addDays(lastFirm, 1);
      final base = programmeCursor(ledgerOf);
      expect(base.finished, isTrue);
      final seen = <String>{};
      for (var i = 0; i < spacedPerDayAfterProgramme; i++) {
        final c = programmeCursor(ledgerOf, today: today, reviews: reviews);
        expect(c.finished, isFalse);
        expect(c.programmeDone, isTrue);
        expect(c.spaced, isNotNull);
        final step = c.step!;
        expect(seen.add(step.id), isTrue, reason: 'no step twice a day');
        final level = c.package.levelOf(step.id);
        of(
          level,
        ).addPractice(step.id, attemptId: id(), day: today, clean: true);
        reviews.record(
          step.id,
          today: today,
          clean: true,
          entryDay: spacedEntryDay(level, of(level), step),
          programmeDone: true,
        );
      }
      expect(
        programmeCursor(ledgerOf, today: today, reviews: reviews).finished,
        isTrue,
      );
    });

    test('a due review before the weakest step', () {
      final today = addDays(lastFirm, 1);
      // S1 was consolidated long ago: its steps are due.
      final c = programmeCursor(ledgerOf, today: today, reviews: reviews);
      expect(c.spaced, SpacedKind.due);
      expect(c.level, s1);
    });
  });

  group('weakest step', () {
    test('the most misses first; not today; rested steps preferred', () {
      final firm = passAndFirm(s1, '2026-12-01');
      final today = addDays(firm, 3);
      final weak = s1.required[2];
      for (var i = 0; i < 3; i++) {
        of(s1).addPractice(weak.id, attemptId: id(), day: firm, clean: false);
      }
      expect(weakestStep(ledgerOf, today), weak);
      // Practised yesterday: another step gets its turn.
      of(s1).addPractice(
        weak.id,
        attemptId: id(),
        day: addDays(today, -1),
        clean: false,
      );
      expect(weakestStep(ledgerOf, today), isNot(weak));
      // Only steps practised today: nothing.
      for (final s in s1.required) {
        of(s1).addPractice(s.id, attemptId: id(), day: today, clean: true);
      }
      expect(weakestStep(ledgerOf, today), isNull);
    });
  });

  test('many later misses never undo a finished step (20-mark cap)', () {
    final ledger = PackageLedger();
    final s = s1.required.first.id;
    ledger.addPractice(s, attemptId: id(), day: '2026-12-01', clean: true);
    ledger.addPractice(s, attemptId: id(), day: '2026-12-02', clean: true);
    for (var i = 0; i < 30; i++) {
      ledger.addPractice(
        s,
        attemptId: id(),
        day: addDays('2026-12-03', i),
        clean: false,
      );
    }
    expect(ledger.practice[s]!.length, PackageLedger.maxMarksPerStep);
    expect(ledger.passed(s), isTrue);
    expect(ledger.mastered(s), isTrue);
    expect(ledger.reviewDue(s, '2027-02-01'), isFalse);
  });
}
