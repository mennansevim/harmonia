import 'dart:io';
import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:resonia/trainer/home/daily_route.dart';
import '../support/tour_fonts.dart';
import 'trainer_app_test.dart' show app, memoryStore, settle, tapKey;

const _output = String.fromEnvironment('HIERARCHY_SHOTS');

void main() {
  testWidgets(
    'completed preparation keeps catalogue and plan reachable without a score',
    (tester) async {
      tester.view.physicalSize = const Size(390, 844);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.reset);
      final store = memoryStore({'onboardingDone': true, 'setupDone': true});
      await store.load();
      writeGoals(store.answers, [PracticeGoal.stage], day: '2026-10-29');
      store.pickSession(3);
      store.markBreathDone();
      await tester.pumpWidget(app(store));
      await settle(tester);
      expect(find.text('Bugünlük tamam'), findsOneWidget);
      // No greyed "done" button once the day is done; the plan stays.
      expect(find.byKey(const Key('today_begin')), findsNothing);
      expect(find.byKey(const Key('today_plan')), findsOneWidget);
      await tapKey(tester, 'today_details');
      expect(find.byKey(const Key('plan_tabs')), findsOneWidget);
      await tester.tap(find.byTooltip('Geri').first);
      await settle(tester);
      // RANK-01: something new every day sits on Today too.
      await tester.scrollUntilVisible(
        find.byKey(const Key('daily_challenge_card')),
        200,
        scrollable: find.byType(Scrollable).last,
      );
      expect(find.byKey(const Key('daily_challenge_card')), findsOneWidget);
      await tapKey(tester, 'tab_1');
      expect(find.byKey(const Key('lib_categories')), findsOneWidget);
      expect(find.byKey(const Key('lib_review')), findsNothing);
      expect(store.xp, 0);
      expect(store.sessionToday, isFalse);
    },
  );

  for (final size in [const Size(390, 844), const Size(320, 640)]) {
    for (final scale in [1.0, 2.0]) {
      testWidgets('mobile hierarchy ${size.width} text $scale', (tester) async {
        tester.view.physicalSize = size;
        tester.view.devicePixelRatio = 1;
        tester.platformDispatcher.textScaleFactorTestValue = scale;
        addTearDown(tester.view.reset);
        addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
        await tester.runAsync(loadTourFonts);
        final store = memoryStore({
          'onboardingDone': true,
          'setupDone': true,
          'username': 'Deniz',
        });
        await store.load();
        final boundary = GlobalKey();
        await tester.pumpWidget(
          RepaintBoundary(key: boundary, child: app(store)),
        );
        await settle(tester);
        Future<void> shot(String label) async {
          if (_output.isEmpty) return;
          // Asset images (the bird) decode on real time; give them a moment.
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
            final image = await render.toImage(pixelRatio: 1.5);
            final bytes = await image.toByteData(
              format: ui.ImageByteFormat.png,
            );
            File(
              '$_output/${label}_${size.width.toInt()}_$scale.png',
            ).writeAsBytesSync(bytes!.buffer.asUint8List());
            image.dispose();
          });
        }

        Future<void> scanPage() async {
          final finder = find.byType(Scrollable).hitTestable().first;
          final state = tester.state<ScrollableState>(finder);
          final position = state.position;
          while (position.pixels < position.maxScrollExtent) {
            position.jumpTo(
              (position.pixels + 240).clamp(0, position.maxScrollExtent),
            );
            await settle(tester, 100);
          }
          position.jumpTo(0);
          await settle(tester, 100);
        }

        await shot('today');
        await scanPage();
        await tapKey(tester, 'today_details');
        await shot('details');
        await scanPage();
        await tester.tap(find.byTooltip('Geri').first);
        await settle(tester);

        expect(find.byKey(const Key('today_begin')), findsOneWidget);
        await tapKey(tester, 'tab_1');
        await shot('exercises');
        await scanPage();
        expect(find.byKey(const Key('lib_categories')), findsOneWidget);
        expect(tester.takeException(), isNull);
        await tester.pumpWidget(const SizedBox());
        await tester.pump();
      });
    }
  }
}
