import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:resonia/choir/app/festivals_screen.dart';
import 'package:resonia/choir/data/festival_seed.dart';
import 'package:resonia/choir/domain/festival.dart';
import 'package:resonia/trainer/ui/kit.dart';

Festival _f(
  String id, {
  FestivalRegion region = FestivalRegion.europe,
  DateTime? applyBy,
  DateTime? startsOn,
  DateTime? checkedOn,
}) => Festival(
  id: id,
  name: id,
  city: 'X',
  countryCode: 'AT',
  region: region,
  kind: FestivalKind.festival,
  officialUrl: 'https://example.org/$id',
  applyBy: applyBy,
  startsOn: startsOn,
  checkedOn: checkedOn ?? DateTime.utc(2026, 11, 14),
  check: FestivalCheck.webSearch,
);

void main() {
  final now = DateTime(2026, 11, 14, 10);

  test('open calls first by deadline, then by start, unknown last', () {
    final list = festivalGuide([
      _f('later', startsOn: DateTime.utc(2027, 6, 1)),
      _f('closed', applyBy: DateTime.utc(2026, 10, 1)),
      _f('soon', applyBy: DateTime.utc(2026, 12, 1)),
      _f('sooner', applyBy: DateTime.utc(2026, 11, 20)),
      _f('unknown'),
    ], now);
    expect(
      [for (final f in list) f.id],
      ['sooner', 'soon', 'later', 'closed', 'unknown'],
    );
  });

  test('the last day still counts; a past deadline is closed', () {
    final today = _f('t', applyBy: DateTime.utc(2026, 11, 14));
    expect(today.isOpen(now), isTrue);
    expect(today.daysToApply(now), 0);
    expect(_f('y', applyBy: DateTime.utc(2026, 11, 13)).isOpen(now), isFalse);
    expect(_f('n').daysToApply(now), isNull);
  });

  test('an entry not checked for 90 days is stale', () {
    expect(_f('a').isStale(now), isFalse);
    expect(_f('b', checkedOn: DateTime.utc(2026, 8, 1)).isStale(now), isTrue);
  });

  test('a bad link or reversed dates are refused; JSON round-trips', () {
    expect(
      () => Festival(
        id: 'x',
        name: 'x',
        city: 'x',
        countryCode: 'TR',
        region: FestivalRegion.turkey,
        kind: FestivalKind.festival,
        officialUrl: 'http://insecure.org',
        checkedOn: now,
        check: FestivalCheck.official,
      ),
      throwsArgumentError,
    );
    final f = bundledFestivals().first;
    final back = Festival.fromJson(f.toJson());
    expect(back.applyBy, f.applyBy);
    expect(back.check, f.check);
  });

  test('the server replaces bundled entries with the same id', () {
    final merged = mergeFestivals(
      [_f('a'), _f('b')],
      [_f('b', applyBy: DateTime.utc(2027, 1, 1))],
    );
    expect([for (final f in merged) f.id], ['b', 'a']);
    expect(merged.first.applyBy, isNotNull);
  });

  test('every bundled entry is marked as found by search, with a date', () {
    final all = bundledFestivals();
    expect(all.length, greaterThanOrEqualTo(10));
    expect({for (final f in all) f.id}.length, all.length);
    for (final f in all) {
      expect(f.check, FestivalCheck.webSearch, reason: f.id);
      expect(f.officialUrl, startsWith('https://'), reason: f.id);
      expect(f.checkedOn, DateTime.utc(2026, 11, 14), reason: f.id);
    }
  });

  testWidgets('the guide filters by region, opens the official page', (
    tester,
  ) async {
    final opened = <Uri>[];
    await tester.pumpWidget(
      MaterialApp(
        theme: trainerTheme(),
        locale: const Locale('tr'),
        supportedLocales: const [Locale('en'), Locale('tr')],
        localizationsDelegates: GlobalMaterialLocalizations.delegates,
        home: FestivalsScreen(
          now: now,
          openUrl: (u) async {
            opened.add(u);
            return true;
          },
        ),
      ),
    );
    await tester.pumpAndSettle();
    expect(find.textContaining('resmî sayfada doğrulanmadı'), findsWidgets);
    // The soonest open call (Hội An, 30 Nov) is first.
    expect(find.text('Başvuruya 16 gün'), findsOneWidget);
    await tester.tap(find.byKey(const Key('festival_region_turkey')));
    await tester.pumpAndSettle();
    expect(find.byKey(const Key('festival_tks')), findsOneWidget);
    expect(find.byKey(const Key('festival_hoian-2027')), findsNothing);
    expect(
      find.descendant(
        of: find.byKey(const Key('festival_akdeniz-antalya')),
        matching: find.text('Başvuru kapalı'),
      ),
      findsOneWidget,
    );
    final link = find.descendant(
      of: find.byKey(const Key('festival_tks')),
      matching: find.text('Resmî sayfayı aç'),
    );
    await tester.ensureVisible(link);
    await tester.pumpAndSettle();
    await tester.tap(link);
    expect(opened.single.host, 'turkiyekorolarsenligi.org');
  });
}
