// DESIGN-EX10: the ten Exercises-page design studies build without layout
// errors in light, dark and narrow large-text views, keep the honest
// placeholders, and open the same screens as the production tab. With
// --dart-define=EXERCISE_DESIGNS=<dir> each study is exported as a PNG.
import 'dart:io';
import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:resonia/exercise_gallery.dart';
import 'package:resonia/trainer/app/scope.dart';
import 'package:resonia/trainer/audio/trainer_audio.dart';
import 'package:resonia/trainer/domain/trainers.dart';
import 'package:resonia/trainer/koro/exercise_designs/exercise_designs.dart';
import 'package:resonia/trainer/state/trainer_store.dart';
import 'package:resonia/trainer/ui/kit.dart';

import '../support/tour_fonts.dart';

Future<TrainerStore> _store() async {
  var now = DateTime(2026, 11, 26, 9);
  final store = await sampleExerciseStore(clock: () => now);
  store.recordAnswer(TrainerKind.interval, 'M3', true);
  now = now.add(const Duration(days: 2));
  return store;
}

Future<void> _settle(WidgetTester tester) async {
  for (var i = 0; i < 8; i++) {
    await tester.pump(const Duration(milliseconds: 100));
    final e = tester.takeException();
    if (e != null) fail('Unexpected exception: $e');
  }
}

Future<void> _reveal(WidgetTester tester, Finder f) async {
  if (f.evaluate().isEmpty) {
    await tester.scrollUntilVisible(
      f,
      300,
      scrollable: find
          .byWidgetPredicate(
            (w) => w is Scrollable && w.axisDirection == AxisDirection.down,
          )
          .last,
    );
  }
  await tester.ensureVisible(f);
  await _settle(tester);
}

void main() {
  setUpAll(loadTourFonts);

  const views = [
    ('açık', Size(390, 844), 1.0, false),
    ('koyu', Size(390, 844), 1.0, true),
    ('dar-2x', Size(320, 800), 2.0, false),
  ];

  for (final design in ExerciseDesign.values) {
    for (final (name, size, scale, dark) in views) {
      testWidgets('${design.number} ${design.name} builds: $name', (
        tester,
      ) async {
        TC.use(dark ? TrainerBrightness.dark : TrainerBrightness.light);
        addTearDown(() => TC.use(TrainerBrightness.light));
        tester.view.devicePixelRatio = 1;
        tester.view.physicalSize = size;
        tester.platformDispatcher.textScaleFactorTestValue = scale;
        addTearDown(tester.view.reset);
        addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
        final store = await _store();
        await tester.pumpWidget(
          ExerciseGalleryApp(store: store, initial: design),
        );
        await _settle(tester);
        // The first path and the closed chords placeholder are in every
        // study; the placeholder is never a button.
        await _reveal(tester, find.byKey(const Key('skill_pitch')));
        await _reveal(tester, find.byKey(const Key('lib_soon_chords')));
        expect(
          find.descendant(
            of: find.byKey(const Key('lib_soon_chords')),
            matching: find.byType(InkWell),
          ),
          findsNothing,
        );
        await tester.pumpWidget(const SizedBox());
      });
    }

    testWidgets('${design.number} ${design.name} opens the real path', (
      tester,
    ) async {
      tester.view.devicePixelRatio = 1;
      tester.view.physicalSize = const Size(390, 844);
      addTearDown(tester.view.reset);
      final store = await _store();
      await tester.pumpWidget(
        ExerciseGalleryApp(store: store, initial: design),
      );
      await _settle(tester);
      final path = find.byKey(const Key('skill_pitch'));
      await _reveal(tester, path);
      await tester.tap(path);
      await _settle(tester);
      // The study is covered by the pushed skill screen.
      expect(find.byKey(const Key('skill_pitch')), findsNothing);
      await tester.pumpWidget(const SizedBox());
    });
  }

  testWidgets('every study shows the range test and mock exam', (tester) async {
    tester.view.devicePixelRatio = 1;
    tester.view.physicalSize = const Size(390, 844);
    addTearDown(tester.view.reset);
    for (final design in ExerciseDesign.values) {
      final store = await _store();
      await tester.pumpWidget(
        ExerciseGalleryApp(store: store, initial: design),
      );
      await _settle(tester);
      if (design == ExerciseDesign.subjects) {
        expect(find.byKey(const Key('koro_range')), findsOneWidget);
        await tester.tap(find.byKey(const Key('cat_exam')));
        await _settle(tester);
      } else {
        await _reveal(tester, find.byKey(const Key('koro_range')));
      }
      await _reveal(tester, find.byKey(const Key('lib_mock_exam')));
      await tester.pumpWidget(const SizedBox());
    }
  });

  testWidgets('the picker switches between the ten studies', (tester) async {
    tester.view.devicePixelRatio = 1;
    tester.view.physicalSize = const Size(390, 844);
    addTearDown(tester.view.reset);
    await tester.pumpWidget(ExerciseGalleryApp(store: await _store()));
    await _settle(tester);
    expect(find.byType(ExerciseDesignGallery), findsOneWidget);
    await tester.tap(find.byKey(const Key('design_2')));
    await _settle(tester);
    expect(find.byKey(const Key('d2_segment')), findsOneWidget);
    await tester.pumpWidget(const SizedBox());
  });

  const output = String.fromEnvironment('EXERCISE_DESIGNS');
  testWidgets('exports each study', skip: output.isEmpty, (tester) async {
    tester.view.devicePixelRatio = 2;
    tester.view.physicalSize = const Size(780, 3400);
    addTearDown(tester.view.reset);
    for (final dark in [false, true]) {
      TC.use(dark ? TrainerBrightness.dark : TrainerBrightness.light);
      for (final design in ExerciseDesign.values) {
        final boundary = GlobalKey();
        final store = await _store();
        await tester.pumpWidget(
          TrainerScope(
            store: store,
            audio: TrainerAudio.silent(),
            liveAudio: false,
            child: MaterialApp(
              debugShowCheckedModeBanner: false,
              theme: trainerTheme(),
              home: Scaffold(
                body: RepaintBoundary(key: boundary, child: design.build()),
              ),
            ),
          ),
        );
        await _settle(tester);
        await tester.runAsync(() async {
          final render =
              boundary.currentContext!.findRenderObject()!
                  as RenderRepaintBoundary;
          final image = await render.toImage(pixelRatio: 2);
          final bytes = await image.toByteData(format: ui.ImageByteFormat.png);
          final n = design.number.toString().padLeft(2, '0');
          final file = File(
            '$output/$n-${design.name}${dark ? '-koyu' : ''}.png',
          );
          await file.parent.create(recursive: true);
          await file.writeAsBytes(bytes!.buffer.asUint8List());
          image.dispose();
        });
        await tester.pumpWidget(const SizedBox());
      }
    }
    TC.use(TrainerBrightness.light);
  });
}
