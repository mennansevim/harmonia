import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:resonia/trainer/ui/mascot_clip.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  for (final clip in MascotClip.values) {
    test('${clip.name} is a transparent animated clip', () async {
      final data = await rootBundle.load(clip.asset);
      final codec = await ui.instantiateImageCodec(data.buffer.asUint8List());
      expect(codec.frameCount, greaterThan(20));
      final frame = await codec.getNextFrame();
      final bytes = await frame.image.toByteData();
      // The top-left corner is keyed out: fully transparent.
      expect(bytes!.getUint8(3), 0);
      frame.image.dispose();
      codec.dispose();
    });
  }

  testWidgets('the clip view mounts and disposes without leaks', (
    tester,
  ) async {
    // Decode in real time: a decode started under fake time never finishes
    // and the cache would keep that stuck load for the next test.
    await tester.runAsync(MascotClipView.warmUp);
    await tester.pumpWidget(
      const MaterialApp(
        home: Center(child: MascotClipView(clip: MascotClip.yourTurn)),
      ),
    );
    await tester.runAsync(
      () => Future<void>.delayed(Duration(milliseconds: 300)),
    );
    await tester.pump(const Duration(milliseconds: 200));
    expect(find.byType(MascotClipView), findsOneWidget);
    expect(tester.takeException(), isNull);
    await tester.pumpWidget(const SizedBox());
  });

  testWidgets('after warm-up a new clip shows its first frame at once', (
    tester,
  ) async {
    await tester.runAsync(MascotClipView.warmUp);
    await tester.pumpWidget(
      const MaterialApp(
        home: Center(child: MascotClipView(clip: MascotClip.offPitch)),
      ),
    );
    // The very first build, before any decoding: no empty box.
    final raw = tester.widget<RawImage>(find.byType(RawImage));
    expect(raw.image, isNotNull);
    await tester.pumpWidget(const SizedBox());
  });
}
