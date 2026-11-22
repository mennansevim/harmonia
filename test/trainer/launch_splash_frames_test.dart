// Visual check of the launch intro, not a regression gate. Writes PNG frames:
//   flutter test test/trainer/launch_splash_frames_test.dart \
//     --dart-define=TOUR_DIR=/absolute/output/dir
import 'dart:io';
import 'dart:math' as math;
import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:resonia/trainer/app/launch_splash.dart';
import 'package:resonia/trainer/ui/kit.dart';

import '../support/tour_fonts.dart';

const _dir = String.fromEnvironment('TOUR_DIR');

void main() {
  for (final b in TrainerBrightness.values) {
    testWidgets('launch frames ${b.name}', skip: _dir.isEmpty, (tester) async {
      await tester.runAsync(loadTourFonts);
      TC.use(b);
      addTearDown(() => TC.use(TrainerBrightness.light));
      tester.view.physicalSize = const Size(1206, 2622);
      tester.view.devicePixelRatio = 3;
      addTearDown(tester.view.reset);
      final key = GlobalKey();
      await tester.pumpWidget(
        RepaintBoundary(
          key: key,
          child: MaterialApp(
            theme: trainerTheme(),
            home: LaunchSplash(onDone: () {}, random: math.Random(4)),
          ),
        ),
      );
      var at = 0;
      for (final ms in [0, 350, 700, 1100, 1600, 2600]) {
        await tester.pump(Duration(milliseconds: ms - at));
        at = ms;
        await tester.runAsync(
          () => Future<void>.delayed(const Duration(milliseconds: 60)),
        );
        await tester.pump();
        final render =
            key.currentContext!.findRenderObject()! as RenderRepaintBoundary;
        await tester.runAsync(() async {
          final image = await render.toImage(pixelRatio: 1);
          final png = await image.toByteData(format: ui.ImageByteFormat.png);
          File(
            '$_dir/${b.name}_${ms.toString().padLeft(4, '0')}.png',
          ).writeAsBytesSync(png!.buffer.asUint8List());
        });
      }
      await tester.pump(const Duration(seconds: 2));
    });
  }
}
