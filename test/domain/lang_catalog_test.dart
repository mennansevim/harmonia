import 'package:flutter_test/flutter_test.dart';
import 'package:resonia/choir/app/choir_text.dart';
import 'package:resonia/domain/lang.dart';
import 'package:resonia/l10n/catalogs.dart';

void main() {
  tearDown(() {
    Lang.catalogs = translationCatalogs;
    Lang.use('tr');
  });

  test('no catalog ships yet: only English and Turkish are offered', () {
    expect(translationCatalogs, isEmpty);
    expect(Lang.supported, ['en', 'tr']);
  });

  test('a language without a catalog falls back to English', () {
    Lang.use('de');
    expect(Lang.en, isTrue);
    expect(Lang.code, 'en');
    expect(tr('Bugün', 'Today'), 'Today');
  });

  test('a catalog translates English source texts; gaps stay English', () {
    Lang.catalogs = {
      'de': {'Today': 'Heute', 'Rehearsals and concerts': 'Proben'},
    };
    expect(Lang.supported, ['en', 'tr', 'de']);
    Lang.use('de');
    expect(Lang.code, 'de');
    expect(tr('Bugün', 'Today'), 'Heute');
    expect(tr('Gelişim', 'Progress'), 'Progress');
    // Interpolated texts are not catalog keys: they stay English.
    const n = 3;
    expect(tr('$n gün', '$n days'), '3 days');
    // The choir module reads the same catalog.
    expect(const CT(true, 'de').events, 'Proben');
    expect(const CT(true).events, 'Rehearsals and concerts');
    expect(const CT(false, 'de').events, 'Provalar ve konserler');
    Lang.use('tr');
    expect(tr('Bugün', 'Today'), 'Bugün');
    expect(Lang.code, 'tr');
  });

  test('tests that set the flag directly still get a coherent code', () {
    Lang.en = true;
    expect(Lang.code, 'en');
    Lang.en = false;
    expect(Lang.code, 'tr');
  });

  test('every offered language has a readable name', () {
    for (final c in ['tr', 'en', 'de', 'es', 'fr', 'ja']) {
      expect(languageName(c), isNot(c));
    }
  });
}
