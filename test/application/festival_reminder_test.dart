import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:resonia/application/reminder_planner.dart';
import 'package:resonia/choir/app/choir_scope.dart';
import 'package:resonia/choir/app/festivals_screen.dart';
import 'package:resonia/choir/data/choir_bundle.dart';
import 'package:resonia/choir/data/choir_store.dart';
import 'package:resonia/choir/data/festival_seed.dart';
import 'package:resonia/trainer/ui/kit.dart';

final now = DateTime(2026, 11, 14, 10);

ReminderContext ctx(List<(String, DateTime)> deadlines) => ReminderContext(
  now: now,
  chosenMinute: 19 * 60,
  festivalDeadlines: deadlines,
);

class _Files implements ChoirFiles {
  @override
  Future<PickedFile?> pick() async => null;
  @override
  Future<bool> share(String path, {Rect? origin}) async => true;
  @override
  Future<bool> open(String path) async => true;
}

void main() {
  test('30, 7 and 1 days before, at the reminder minute', () {
    final plan = festivalReminders(
      ctx([('Linz', DateTime(2027, 1, 20))]),
      1140,
    );
    expect(
      [for (final r in plan) r.at],
      [
        DateTime(2026, 12, 21, 19),
        DateTime(2027, 1, 13, 19),
        DateTime(2027, 1, 19, 19),
      ],
    );
    expect(plan.last.title, 'Linz: başvuru yarın bitiyor');
    expect(plan.first.title, 'Linz: başvuruya 30 gün');
    expect(plan.every((r) => r.kind == ReminderKind.festival), isTrue);
  });

  test('passed lead days are skipped; the plan keeps one message a day', () {
    // Deadline in 7 days: today's 7-day lead is at 19:00, still ahead.
    final c = ctx([('Burgas', DateTime(2026, 11, 21))]);
    final plan = planReminders(c);
    final festival = plan.where((r) => r.kind == ReminderKind.festival);
    expect(
      [for (final r in festival) r.at],
      [DateTime(2026, 11, 14, 19), DateTime(2026, 11, 20, 19)],
    );
    final days = [
      for (final r in plan) DateTime(r.at.year, r.at.month, r.at.day),
    ];
    expect(days.toSet().length, days.length, reason: 'one per day');
    for (var i = 1; i < plan.length; i++) {
      expect(plan[i].at.isAfter(plan[i - 1].at), isTrue);
    }
  });

  test('many festivals are capped so the platform limit holds', () {
    final plan = planReminders(
      ctx([for (var i = 0; i < 10; i++) ('F$i', DateTime(2027, 1, 1 + i * 3))]),
    );
    expect(
      plan.where((r) => r.kind == ReminderKind.festival).length,
      maxFestivalReminders,
    );
    expect(plan.length, lessThanOrEqualTo(16));
  });

  testWidgets('an open call can be watched; a closed one cannot', (
    tester,
  ) async {
    final tmp = Directory.systemTemp;
    final store = ChoirStore(
      persistence: MemoryChoirPersistence(),
      mediaRoot: () async => tmp,
      clock: () => now,
    );
    await tester.runAsync(store.load);
    await tester.pumpWidget(
      ChoirScope(
        store: store,
        bundles: ChoirBundles(store, () async => tmp),
        files: _Files(),
        newPlayer: () => throw UnimplementedError(),
        newCapture: () => throw UnimplementedError(),
        workDirectory: () async => tmp,
        child: MaterialApp(
          theme: trainerTheme(),
          locale: const Locale('tr'),
          supportedLocales: const [Locale('en'), Locale('tr')],
          localizationsDelegates: GlobalMaterialLocalizations.delegates,
          home: FestivalsScreen(now: now),
        ),
      ),
    );
    await tester.pumpAndSettle();
    final watch = find.byKey(const Key('festival_watch_hoian-2027'));
    expect(watch, findsOneWidget);
    await tester.runAsync(() async {
      await tester.tap(watch);
      await Future<void>.delayed(const Duration(milliseconds: 100));
    });
    await tester.pumpAndSettle();
    expect(store.watchedFestivals.keys, ['hoian-2027']);
    expect(store.festivalDeadlines().single.$2, DateTime(2026, 11, 30));
    expect(find.text('Hatırlatma açık · 30, 7 ve 1 gün önce'), findsOneWidget);
    // Closed calls have no switch.
    expect(
      find.byKey(const Key('festival_watch_marktoberdorf-2027')),
      findsNothing,
    );
    final closed = bundledFestivals().firstWhere((f) => f.id == 'tallinn-2027');
    await tester.runAsync(() => store.watchFestival(closed, on: true));
    expect(store.watchedFestivals.containsKey('tallinn-2027'), isFalse);
  });
}
