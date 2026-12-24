import 'dart:typed_data';
import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:resonia/app/ui/stage_tone.dart';
import 'package:resonia/trainer/sing/dot_sphere.dart';

/// The single-note stage's dots: they show that the microphone is open and
/// how loud the input is, and nothing else.
final _turn = ValueNotifier(DotTurn.rest);
final _level = ValueNotifier<double>(-60);
final _picture = GlobalKey();

Widget _host({bool reduced = false}) => MaterialApp(
  home: MediaQuery(
    data: MediaQueryData(disableAnimations: reduced),
    child: StageTheme(
      colors: StageTone.voice.light,
      child: Center(
        child: RepaintBoundary(
          key: _picture,
          child: SizedBox(
            width: 358,
            height: 300,
            child: ValueListenableBuilder(
              valueListenable: _turn,
              builder: (context, turn, _) => DotSphere(
                turn: turn,
                level: _level,
                gather: const Duration(seconds: 1),
                center: const Text('Do'),
              ),
            ),
          ),
        ),
      ),
    ),
  ),
);

Future<Uint8List> _pixels(WidgetTester tester) async {
  final box =
      _picture.currentContext!.findRenderObject()! as RenderRepaintBoundary;
  return (await tester.runAsync(() async {
    final image = await box.toImage();
    final data = await image.toByteData(format: ui.ImageByteFormat.rawRgba);
    image.dispose();
    return data!.buffer.asUint8List();
  }))!;
}

double _contrast(Color a, Color b) {
  final x = a.computeLuminance(), y = b.computeLuminance();
  return x > y ? (x + 0.05) / (y + 0.05) : (y + 0.05) / (x + 0.05);
}

void main() {
  setUp(() {
    _turn.value = DotTurn.rest;
    _level.value = -60;
  });

  Future<void> run(WidgetTester tester, int ms) async {
    for (var i = 0; i < ms ~/ 50; i++) {
      await tester.pump(const Duration(milliseconds: 50));
    }
  }

  testWidgets('a round runs from the still grid back to the same grid', (
    tester,
  ) async {
    await tester.pumpWidget(_host());
    await tester.pump();
    expect(tester.binding.hasScheduledFrame, isFalse);
    final grid = await _pixels(tester);

    _turn.value = DotTurn.listen;
    await run(tester, 600);
    expect(tester.hasRunningAnimations, isTrue);
    expect(await _pixels(tester), isNot(grid));
    _turn.value = DotTurn.ready;
    await run(tester, 500);
    _turn.value = DotTurn.sing;
    _level.value = -12;
    await run(tester, 1000);

    // The dots are home within a second, and then no frame is asked for.
    _turn.value = DotTurn.rest;
    await run(tester, 1000);
    await tester.pump();
    expect(tester.binding.hasScheduledFrame, isFalse);
    expect(await _pixels(tester), grid);
  });

  testWidgets('the level is read only in the singer\'s turn', (tester) async {
    await tester.pumpWidget(_host());
    await tester.pump();
    final grid = await _pixels(tester);
    // The room is measured with the microphone open: still no sphere.
    _level.value = -10;
    await tester.pump();
    expect(tester.binding.hasScheduledFrame, isFalse);
    expect(await _pixels(tester), grid);
  });

  testWidgets('reduced motion: no frame runs, the level still shows', (
    tester,
  ) async {
    await tester.pumpWidget(_host(reduced: true));
    for (final turn in DotTurn.values) {
      _turn.value = turn;
      await tester.pump();
      await tester.pump();
      expect(tester.binding.hasScheduledFrame, isFalse, reason: turn.name);
    }
    final quiet = await _pixels(tester);
    _level.value = -12;
    await tester.pump();
    final loud = await _pixels(tester);
    expect(loud, isNot(quiet));
    expect(tester.binding.hasScheduledFrame, isFalse);
    // The same level draws the same picture: time adds nothing.
    await tester.pump(const Duration(seconds: 2));
    expect(await _pixels(tester), loud);
  });

  test('white reads on the darkened stage in the strongest light', () {
    for (final dark in [false, true]) {
      final light = SingerLight.of(dark: dark);
      final night = StageTone.voice
          .of(dark: dark)
          .towards(SingerLight.night, 0.74);
      final arc = Color.alphaBlend(
        night.lift.withValues(alpha: 0.16),
        night.field,
      );
      final glow = Color.alphaBlend(light.glow.withValues(alpha: 0.5), arc);
      for (final under in [night.field, night.deep, arc, glow]) {
        expect(_contrast(Colors.white, under), greaterThanOrEqualTo(4.5));
      }
    }
  });
}
