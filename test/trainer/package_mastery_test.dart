import 'package:flutter_test/flutter_test.dart';
import 'package:resonia/trainer/domain/learning_package.dart';

/// Two-day rule and consolidation re-check (user decision 2026-12-04).
void main() {
  var n = 0;
  String id() => 'a${++n}';

  final intro = musicIntro;
  final l1 = intro.levels[0];
  final l2 = intro.levels[1];

  void cleanAll(PackageLedger ledger, PackageLevel level, String day) {
    for (final s in level.required) {
      ledger.addPractice(s.id, attemptId: id(), day: day, clean: true);
    }
  }

  void passCheck(PackageLedger ledger, PackageLevel level, String day) {
    ledger.addCheck(
      level.check.id,
      attemptIds: [for (final _ in level.check.parts) id()],
      day: day,
      partsPassed: [for (final _ in level.check.parts) true],
    );
  }

  group('two-day rule', () {
    test('learned on one day, mastered only on a second day', () {
      final ledger = PackageLedger();
      final s = l1.required.first.id;
      ledger.addPractice(s, attemptId: id(), day: '2026-12-04', clean: true);
      ledger.addPractice(s, attemptId: id(), day: '2026-12-04', clean: true);
      expect(ledger.passed(s), isTrue);
      expect(ledger.mastered(s), isFalse);
      ledger.addPractice(s, attemptId: id(), day: '2026-12-05', clean: false);
      expect(ledger.mastered(s), isFalse, reason: 'a miss is not a clean day');
      ledger.addPractice(s, attemptId: id(), day: '2026-12-05', clean: true);
      expect(ledger.mastered(s), isTrue);
    });

    test('a review is due only after the learning day', () {
      final ledger = PackageLedger();
      final s = l1.required.first.id;
      ledger.addPractice(s, attemptId: id(), day: '2026-12-04', clean: true);
      expect(ledger.reviewDue(s, '2026-12-04'), isFalse);
      expect(ledger.reviewDue(s, '2026-12-05'), isTrue);
      ledger.addPractice(s, attemptId: id(), day: '2026-12-05', clean: true);
      expect(ledger.reviewDue(s, '2026-12-05'), isFalse);
    });

    test('same day: the cursor moves on to the next new step', () {
      final ledger = PackageLedger();
      final first = l1.required.first;
      ledger.addPractice(
        first.id,
        attemptId: id(),
        day: '2026-12-04',
        clean: true,
      );
      final c = PackageCursor.of(intro, ledger, today: '2026-12-04');
      expect(c.step, l1.required[1]);
      expect(c.dueReview, isFalse);
    });

    test('next day: yesterday\'s step comes back before new work', () {
      final ledger = PackageLedger();
      final first = l1.required.first;
      ledger.addPractice(
        first.id,
        attemptId: id(),
        day: '2026-12-04',
        clean: true,
      );
      final c = PackageCursor.of(intro, ledger, today: '2026-12-05');
      expect(c.step, first);
      expect(c.dueReview, isTrue);
      ledger.addPractice(
        first.id,
        attemptId: id(),
        day: '2026-12-05',
        clean: true,
      );
      final after = PackageCursor.of(intro, ledger, today: '2026-12-05');
      expect(after.step, l1.required[1]);
      expect(after.dueReview, isFalse);
    });

    test('without today the old order holds (no reviews)', () {
      final ledger = PackageLedger();
      cleanAll(ledger, l1, '2026-12-01');
      cleanAll(ledger, l1, '2026-12-02');
      final c = PackageCursor.of(intro, ledger);
      expect(c.step, l1.check);
      expect(c.dueReview, isFalse);
    });

    test('a level is still passed by its check alone', () {
      final ledger = PackageLedger();
      cleanAll(ledger, l1, '2026-12-04');
      passCheck(ledger, l1, '2026-12-04');
      expect(ledger.checkPassed(l1.check.id), isTrue);
      final c = PackageCursor.of(intro, ledger, today: '2026-12-04');
      expect(c.level, l2);
    });

    test('reviews of a passed level come back on a later day', () {
      final ledger = PackageLedger();
      cleanAll(ledger, l1, '2026-12-04');
      passCheck(ledger, l1, '2026-12-04');
      final c = PackageCursor.of(intro, ledger, today: '2026-12-05');
      expect(c.dueReview, isTrue);
      expect(c.level, l1);
      expect(c.step, l1.required.first);
    });
  });

  group('K9: the check waits for two mastered steps', () {
    test('everything learned on one day: the check stays closed', () {
      final ledger = PackageLedger();
      cleanAll(ledger, l1, '2026-12-04');
      final c = PackageCursor.of(intro, ledger, today: '2026-12-04');
      expect(levelCheckOpen(l1, ledger), isFalse);
      expect(c.checkOpen, isFalse);
      expect(c.checkWaiting, isTrue);
      expect(c.finished, isFalse);
      expect(c.step, isNotNull, reason: 'null would mean finished');
      expect(c.step!.isCheck, isFalse);
      expect(ledger.mastered(c.step!.id), isFalse);
    });

    test('one mastered step is not enough, two open the check', () {
      final ledger = PackageLedger();
      cleanAll(ledger, l1, '2026-12-04');
      final [a, b, ...] = l1.required;
      ledger.addPractice(a.id, attemptId: id(), day: '2026-12-05', clean: true);
      expect(levelCheckOpen(l1, ledger), isFalse);
      ledger.addPractice(b.id, attemptId: id(), day: '2026-12-05', clean: true);
      expect(levelCheckOpen(l1, ledger), isTrue);
      final c = PackageCursor.of(intro, ledger, today: '2026-12-05');
      // Three steps learned yesterday are still due today, before the check.
      expect(c.dueReview, isTrue);
      expect(c.checkOpen, isTrue);
      for (final s in l1.required.skip(2)) {
        ledger.addPractice(
          s.id,
          attemptId: id(),
          day: '2026-12-05',
          clean: true,
        );
      }
      final after = PackageCursor.of(intro, ledger, today: '2026-12-05');
      expect(after.step, l1.check);
      expect(after.checkWaiting, isFalse);
    });

    test('next day the waiting steps come back as reviews', () {
      final ledger = PackageLedger();
      cleanAll(ledger, l1, '2026-12-04');
      final c = PackageCursor.of(intro, ledger, today: '2026-12-05');
      expect(c.dueReview, isTrue);
      expect(c.checkWaiting, isFalse);
      expect(c.step, l1.required.first);
    });

    test('a passed check keeps its level open for a re-check', () {
      final ledger = PackageLedger();
      passCheck(ledger, l1, '2026-12-04');
      expect(levelCheckOpen(l1, ledger), isTrue);
    });

    test('a level with one required step waits for that one', () {
      final level = PackageLevel(
        id: 'x.l1',
        number: 1,
        title: 'x',
        goal: 'x',
        steps: [
          l1.required.first,
          PackageStep.check(
            id: 'x.l1.check',
            title: 'x',
            subtitle: 'x',
            parts: l1.check.parts,
          ),
        ],
      );
      final ledger = PackageLedger();
      cleanAll(ledger, level, '2026-12-04');
      expect(levelCheckOpen(level, ledger), isFalse);
      cleanAll(ledger, level, '2026-12-05');
      expect(levelCheckOpen(level, ledger), isTrue);
    });
  });

  group('consolidation re-check', () {
    PackageLedger masteredAndPassed(String passDay) {
      final ledger = PackageLedger();
      cleanAll(ledger, l1, '2026-11-01');
      cleanAll(ledger, l1, '2026-11-02');
      passCheck(ledger, l1, passDay);
      return ledger;
    }

    test('due seven days after the pass, not before', () {
      final ledger = masteredAndPassed('2026-12-01');
      final early = PackageCursor.of(intro, ledger, today: '2026-12-07');
      expect(early.consolidation, isFalse);
      final due = PackageCursor.of(intro, ledger, today: '2026-12-08');
      expect(due.consolidation, isTrue);
      expect(due.level, l1);
      expect(due.step!.id, '${l1.check.id}$consolidationSuffix');
      expect(due.step!.parts, l1.check.parts);
    });

    test('a passed re-check consolidates and never comes back', () {
      final ledger = masteredAndPassed('2026-12-01');
      final firm = consolidationOf(l1);
      ledger.addCheck(
        firm.id,
        attemptIds: [for (final _ in firm.parts) id()],
        day: '2026-12-08',
        partsPassed: [for (final _ in firm.parts) true],
      );
      final c = PackageCursor.of(intro, ledger, today: '2026-12-20');
      expect(c.consolidation, isFalse);
      expect(c.level, l2);
      expect(intro.levelOf(firm.id), l1);
    });

    test('a failed re-check: its review first, then the re-check next day', () {
      final ledger = masteredAndPassed('2026-12-01');
      final firm = consolidationOf(l1);
      ledger.addCheck(
        firm.id,
        attemptIds: [for (final _ in firm.parts) id()],
        day: '2026-12-08',
        partsPassed: [false, true],
      );
      final review = PackageCursor.of(intro, ledger, today: '2026-12-08');
      expect(review.step!.id, firm.parts[0].reviewStepId);
      expect(review.review, isNotNull);
      ledger.addPractice(
        firm.parts[0].reviewStepId,
        attemptId: id(),
        day: '2026-12-08',
        clean: true,
      );
      final sameDay = PackageCursor.of(intro, ledger, today: '2026-12-08');
      expect(sameDay.consolidation, isFalse, reason: 'waits for tomorrow');
      final nextDay = PackageCursor.of(intro, ledger, today: '2026-12-09');
      expect(nextDay.consolidation, isTrue);
    });

    test('a re-check never changes whether the level is passed', () {
      final ledger = masteredAndPassed('2026-12-01');
      final firm = consolidationOf(l1);
      ledger.addCheck(
        firm.id,
        attemptIds: [for (final _ in firm.parts) id()],
        day: '2026-12-08',
        partsPassed: [false, false],
      );
      expect(ledger.checkPassed(l1.check.id), isTrue);
    });

    test('the programme cursor finds a due re-check in an earlier package', () {
      final ledgers = <String, PackageLedger>{};
      PackageLedger of(String p) => ledgers.putIfAbsent(p, PackageLedger.new);
      for (final level in intro.levels) {
        cleanAll(of(intro.id), level, '2026-11-01');
        cleanAll(of(intro.id), level, '2026-11-02');
        passCheck(of(intro.id), level, '2026-11-20');
      }
      final c = programmeCursor(of, today: '2026-12-04');
      expect(c.package.id, intro.id);
      expect(c.consolidation, isTrue);
      expect(c.level, l1);
      final none = programmeCursor(of, today: '2026-11-21');
      expect(none.package.id, stepsLeapsId);
    });

    test('daysBetween counts calendar days', () {
      expect(daysBetween('2026-11-28', '2026-12-05'), 7);
      expect(daysBetween('2026-12-05', '2026-12-05'), 0);
      expect(daysBetween('bad', '2026-12-05'), 0);
    });
  });
}
