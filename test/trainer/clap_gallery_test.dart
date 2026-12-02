import 'dart:io';
import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:resonia/clap_gallery.dart';
import 'package:resonia/trainer/koro/clap_stage.dart';
import 'package:resonia/trainer/ui/kit.dart';

import '../support/tour_fonts.dart';

void main() {
  setUpAll(loadTourFonts);
  testWidgets('gallery synchronizes styles, stops and exports preview', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(1200, 1100);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    final boundary = GlobalKey();
    await tester.pumpWidget(
      MaterialApp(
        theme: trainerTheme(),
        home: RepaintBoundary(key: boundary, child: const ClapGallery()),
      ),
    );
    expect(find.byType(ClapStage), findsNWidgets(11));
    await tester.tap(find.text('Ritmi oynat'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 600));
    final stages = tester.widgetList<ClapStage>(find.byType(ClapStage));
    expect(stages.map((s) => s.cue).toSet(), hasLength(1));
    expect(stages.first.cue.strikes, 2);
    await tester.tap(find.text('Durdur'));
    await tester.pumpAndSettle();
    expect(tester.hasRunningAnimations, isFalse);
    await tester.tap(find.text('Notalar'));
    await tester.pumpAndSettle();
    expect(
      tester.widget<ClapStage>(find.byType(ClapStage).first).style,
      ClapStyle.notes,
    );
    await tester.tap(find.text('Bir kez alkışla'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 70));
    const output = String.fromEnvironment('CLAP_PREVIEW');
    if (output.isNotEmpty) {
      final render =
          boundary.currentContext!.findRenderObject()! as RenderRepaintBoundary;
      await tester.runAsync(() async {
        final image = await render.toImage();
        final bytes = await image.toByteData(format: ui.ImageByteFormat.png);
        await File(output).parent.create(recursive: true);
        await File(output).writeAsBytes(bytes!.buffer.asUint8List());
        image.dispose();
      });
    }
    await tester.pumpWidget(const SizedBox());
  });

  testWidgets('narrow large-text reduced-motion preview remains usable', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(320, 800);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    await tester.pumpWidget(
      MaterialApp(
        theme: trainerTheme(),
        builder: (context, child) => MediaQuery(
          data: MediaQuery.of(context).copyWith(
            disableAnimations: true,
            textScaler: const TextScaler.linear(2),
          ),
          child: child!,
        ),
        home: const ClapGallery(),
      ),
    );
    await tester.ensureVisible(find.text('Bir kez alkışla'));
    await tester.tap(find.text('Bir kez alkışla'));
    await tester.pumpAndSettle();
    expect(tester.takeException(), isNull);
    expect(tester.hasRunningAnimations, isFalse);
    await tester.pumpWidget(const SizedBox());
  });
}
