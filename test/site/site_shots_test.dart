// Renders the real Today and Exercises screens for vocalart.app's hero
// phone, in Turkish and English. Writes PNGs only when SITE_SHOTS names a
// folder:
//   flutter test --no-pub test/site/site_shots_test.dart \
//     --dart-define=SITE_SHOTS=/absolute/output/dir
// The site uses WebP; the conversion is in tool/site/README.md.
import 'dart:io';
import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:resonia/domain/lang.dart';
import 'package:resonia/trainer/domain/music.dart';
import 'package:resonia/trainer/koro/range_result_share.dart';
import '../support/tour_fonts.dart';
import '../trainer/trainer_app_test.dart' show app, memoryStore, settle, tapKey;

const _output = String.fromEnvironment('SITE_SHOTS');

void main() {
  for (final lang in ['tr', 'en']) {
    testWidgets('site shots $lang', (tester) async {
      tester.view.physicalSize = const Size(390, 844);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.reset);
      await tester.runAsync(loadTourFonts);
      final store = memoryStore({
        'onboardingDone': true,
        'setupDone': true,
        'username': 'Deniz',
        'language': lang,
      });
      await store.load();
      final boundary = GlobalKey();
      await tester.pumpWidget(
        RepaintBoundary(key: boundary, child: app(store)),
      );
      await settle(tester);

      Future<void> shot(String label) async {
        if (_output.isEmpty) return;
        for (final e in find.byType(Image).evaluate()) {
          await tester.runAsync(
            () => precacheImage((e.widget as Image).image, e),
          );
        }
        await tester.pump();
        await tester.runAsync(() async {
          final render =
              boundary.currentContext!.findRenderObject()!
                  as RenderRepaintBoundary;
          final image = await render.toImage(pixelRatio: 3);
          final bytes = await image.toByteData(format: ui.ImageByteFormat.png);
          Directory(_output).createSync(recursive: true);
          File(
            '$_output/${label}_$lang.png',
          ).writeAsBytesSync(bytes!.buffer.asUint8List());
          image.dispose();
        });
      }

      expect(find.byKey(const Key('today_begin')), findsOneWidget);
      await shot('today');
      await tapKey(tester, 'tab_1');
      await shot('exercises');
      expect(tester.takeException(), isNull);
      await tester.pumpWidget(const SizedBox());
      await tester.pump();
    });
  }

  // The public 9:16 range card, with the site's sample range (A2–E4).
  for (final lang in ['tr', 'en']) {
    testWidgets('site range card $lang', (tester) async {
      await tester.runAsync(loadTourFonts);
      Lang.use(lang);
      addTearDown(() => Lang.use('tr'));
      final notation = lang == 'tr'
          ? NoteNotation.solfege
          : NoteNotation.letter;
      await tester.pumpWidget(
        MaterialApp(
          debugShowCheckedModeBanner: false,
          theme: ThemeData(fontFamily: 'Manrope'),
          home: Scaffold(
            body: Center(
              child: RangeResultShareSheet(
                result: RangeShareSnapshot(
                  lowMidi: 45,
                  highMidi: 64,
                  matchScore: 82,
                ),
                notation: notation,
              ),
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();
      final card = find.byKey(const Key('range_public_card'));
      expect(card, findsOneWidget);
      if (_output.isEmpty) return;
      final boundary = tester.renderObject<RenderRepaintBoundary>(
        find.ancestor(of: card, matching: find.byType(RepaintBoundary)).first,
      );
      await tester.runAsync(() async {
        final image = await boundary.toImage(pixelRatio: 5);
        final bytes = await image.toByteData(format: ui.ImageByteFormat.png);
        Directory(_output).createSync(recursive: true);
        File(
          '$_output/range_card_$lang.png',
        ).writeAsBytesSync(bytes!.buffer.asUint8List());
        image.dispose();
      });
    });
  }
}
