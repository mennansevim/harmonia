import 'dart:typed_data';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:resonia/trainer/domain/badges.dart';
import 'package:resonia/trainer/state/trainer_store.dart';
import 'package:resonia/trainer/stats/badge_shelf.dart';

import 'trainer_app_test.dart' show app, memoryStore, settle, tapKey;

void main() {
  group('rules', () {
    test('the best streak is the longest run of calendar days', () {
      expect(bestStreakOf(const []), 0);
      expect(
        bestStreakOf([
          DateTime(2026, 10, 1, 9),
          DateTime(2026, 10, 1, 22),
          DateTime(2026, 10, 2),
          DateTime(2026, 10, 3),
          DateTime(2026, 10, 5),
          DateTime(2026, 10, 6),
        ]),
        3,
      );
      // Across a month end.
      expect(bestStreakOf([DateTime(2026, 10, 31), DateTime(2026, 11, 1)]), 2);
    });

    test('a badge is earned at its goal; progress never passes it', () {
      final states = practiceBadges(
        const BadgeEvidence(
          bestStreak: 8,
          activeDays: 12,
          finishedLessons: 0,
          rangeMeasured: true,
          echoLevel: 1,
          clapLevel: 3,
        ),
      );
      final by = {for (final s in states) s.badge: s};
      expect(by[PracticeBadge.streak7]!.earned, isTrue);
      expect(by[PracticeBadge.streak30]!.progress, 8);
      expect(by[PracticeBadge.streak3]!.progress, 3);
      expect(by[PracticeBadge.lesson1]!.earned, isFalse);
      expect(by[PracticeBadge.partSolo]!.earned, isFalse);
      expect(by[PracticeBadge.days100]!.progress, 12);
      expect(by[PracticeBadge.days100]!.earned, isFalse);
      // Earned first.
      final firstLocked = states.indexWhere((s) => !s.earned);
      expect(states.skip(firstLocked).every((s) => !s.earned), isTrue);
    });

    test('a fresh learner has no badge', () {
      final store = memoryStore();
      expect(
        practiceBadges(badgeEvidenceOf(store)).where((b) => b.earned),
        isEmpty,
      );
      // Nothing played: no progress either (it once showed 1/3).
      expect(
        practiceBadges(badgeEvidenceOf(store)).every((b) => b.progress == 0),
        isTrue,
      );
    });
  });

  testWidgets('Progress shows the badges; an earned one is shared as a card', (
    tester,
  ) async {
    final store = memoryStore({'onboardingDone': true, 'setupDone': true});
    await store.load();
    for (var i = 0; i < 3; i++) {
      store.days[dayKey(DateTime(2026, 10, 27 + i))] = DayActivity(
        questions: 5,
        correct: 4,
        sessions: 1,
      );
    }
    final sent = <(String, Uint8List?)>[];
    debugCardSharer = (text, png) async => sent.add((text, png));
    addTearDown(() => debugCardSharer = null);
    await tester.pumpWidget(app(store));
    await settle(tester);
    await tapKey(tester, 'tab_2');
    await tester.scrollUntilVisible(
      find.byKey(const Key('badge_shelf')),
      200,
      scrollable: find.byType(Scrollable).last,
    );
    expect(find.text('3 gün üst üste'), findsOneWidget);
    // Figma 28: a badge is a row, its title above its progress.
    expect(find.text('7 gün üst üste'), findsOneWidget);
    expect(find.text('3 / 7'), findsOneWidget);
    await tester.ensureVisible(find.byKey(const Key('badge_streak3')));
    await settle(tester);
    await tester.tap(find.byKey(const Key('badge_streak3')));
    await settle(tester);
    expect(find.byKey(const Key('badge_card')), findsOneWidget);
    await tester.runAsync(() async {
      await tester.tap(find.byKey(const Key('badge_share')));
      await Future<void>.delayed(const Duration(milliseconds: 300));
    });
    await settle(tester);
    expect(sent, hasLength(1));
    expect(sent.single.$1, "Vocalart'ta yeni rozet: 3 gün üst üste.");
    // Locked badges do nothing on tap.
    await tester.tapAt(const Offset(1, 1));
    await settle(tester);
  });
}
