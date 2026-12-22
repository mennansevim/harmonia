// SERBEST-01: free practice is reachable with a programme and every page of it
// fits small phones and very large text, light and dark.
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:resonia/domain/lang.dart';
import 'package:resonia/trainer/domain/music.dart';

import '../support/tour_fonts.dart';
import 'trainer_app_test.dart' show app, packageStore, settle, tapKey;

void main() {
  setUpAll(loadTourFonts);
  tearDown(() => Lang.en = false);

  test('one black key, two spellings', () {
    const n = NoteNotation.solfege;
    expect(PitchClass.spelled(61, n, sharp: true), 'Do♯');
    expect(PitchClass.spelled(61, n, sharp: false), 'Re♭');
    expect(PitchClass.spelled(70, n, sharp: true), 'La♯');
    expect(PitchClass.spelled(70, n, sharp: false), 'Si♭');
    expect(PitchClass.spelled(64, n, sharp: true), 'Mi');
  });

  for (final (name, size, scale, dark, lang) in const [
    ('320 px', Size(320, 568), 1.0, false, 'tr'),
    ('320 px, 2x text, dark', Size(320, 640), 2.0, true, 'tr'),
    ('landscape, English', Size(844, 390), 1.0, false, 'en'),
  ]) {
    testWidgets('all free practice pages fit: $name', (tester) async {
      tester.view.physicalSize = size;
      tester.view.devicePixelRatio = 1;
      tester.platformDispatcher.textScaleFactorTestValue = scale;
      addTearDown(tester.view.reset);
      addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
      final store = packageStore({
        'onboardingDone': true,
        'setupDone': true,
        'language': lang,
        'darkMode': dark,
      });
      await store.load();
      await tester.pumpWidget(app(store));
      await settle(tester);
      await tapKey(tester, 'tab_1');
      expect(find.byKey(const Key('pkg_hero')), findsOneWidget);
      await tapKey(tester, 'side_free');
      for (final page in ['ear', 'rhythm', 'voice', 'exam']) {
        await tapKey(tester, 'cat_$page');
        expect(find.byKey(Key('area_$page')), findsOneWidget);
        expect(tester.takeException(), isNull, reason: page);
        Navigator.of(tester.element(find.byKey(Key('area_$page')))).pop();
        await settle(tester);
      }
      await tapKey(tester, 'lib_all');
      expect(find.byKey(const Key('lib_search')), findsOneWidget);
      expect(tester.takeException(), isNull);
      await tester.pumpWidget(const SizedBox());
      await tester.pump(const Duration(seconds: 2));
    });
  }
}
