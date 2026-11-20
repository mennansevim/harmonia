import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:resonia/trainer/ui/clap_bird.dart';

Finder _frame(int i) => find.byKey(ValueKey('clap-frame-$i'));

Future<void> _mount(
  WidgetTester tester,
  Widget child, {
  bool reduced = false,
}) async {
  await tester.runAsync(ClapBird.warmUp);
  await tester.pumpWidget(
    MediaQuery(
      data: MediaQueryData(disableAnimations: reduced),
      child: MaterialApp(home: Center(child: child)),
    ),
  );
  // Let the shared frame decode finish in real time.
  await tester.runAsync(
    () => Future<void>.delayed(Duration(milliseconds: 300)),
  );
  await tester.pump();
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  test('the clap layers fit the rig canvas', () async {
    final sizes = <Size>[];
    for (final asset in [
      clapBodyAsset,
      clapWingLeftAsset,
      clapWingRightAsset,
    ]) {
      final data = await rootBundle.load(asset);
      final codec = await ui.instantiateImageCodec(data.buffer.asUint8List());
      final image = (await codec.getNextFrame()).image;
      sizes.add(Size(image.width.toDouble(), image.height.toDouble()));
      image.dispose();
      codec.dispose();
    }
    expect(sizes[0], const Size(clapRigCanvas, clapRigCanvas));
    for (final (wing, size) in [
      (clapWingLeft, sizes[1]),
      (clapWingRight, sizes[2]),
    ]) {
      final rect = wing.topLeft & size;
      expect(
        Offset.zero & const Size(clapRigCanvas, clapRigCanvas),
        predicate<Rect>(
          (c) =>
              c.contains(rect.topLeft) &&
              c.contains(rect.bottomRight - const Offset(1, 1)),
        ),
      );
      // The shoulder is on the wing's body side.
      expect(rect.inflate(2).contains(wing.pivot), isTrue);
    }
  });

  test('wings are apart at rest and meet in front of the belly', () async {
    Rect at(ClapWing w, Size size, double t) =>
        MatrixUtils.transformRect(w.matrixAt(t), w.topLeft & size);
    Future<Size> sizeOf(String asset) async {
      final data = await rootBundle.load(asset);
      final codec = await ui.instantiateImageCodec(data.buffer.asUint8List());
      final image = (await codec.getNextFrame()).image;
      final size = Size(image.width.toDouble(), image.height.toDouble());
      image.dispose();
      codec.dispose();
      return size;
    }

    final l = await sizeOf(clapWingLeftAsset);
    final r = await sizeOf(clapWingRightAsset);
    // Rest: the left wing is left of the right wing's shoulder and vice versa.
    expect(at(clapWingLeft, l, 0).right, lessThan(clapWingRight.pivot.dx));
    expect(at(clapWingRight, r, 0).left, greaterThan(clapWingLeft.pivot.dx));
    // Contact: each wing reaches across the middle, so the tips touch.
    const mid = clapRigCanvas / 2;
    expect(at(clapWingLeft, l, 1).right, greaterThan(mid));
    expect(at(clapWingRight, r, 1).left, lessThan(mid));
    expect(at(clapWingLeft, l, 1).overlaps(at(clapWingRight, r, 1)), isTrue);
    // Closure follows the timeline: open at rest, closed on the onset.
    expect(clapClosure(0), 0);
    expect(clapClosure(clapTiming.contact), 1);
    expect(clapClosure(clapTiming.frameCount - 1), 0);
  });

  testWidgets('follows the clock and meets on every onset', (tester) async {
    final clock = ValueNotifier(Duration.zero);
    await _mount(
      tester,
      ClapBird(onsetsMs: const [600, 1100, 1350], clock: clock),
    );
    expect(_frame(0), findsOneWidget);
    for (final ms in [600, 1100, 1350]) {
      clock.value = Duration(milliseconds: ms);
      await tester.pump();
      expect(_frame(clapTiming.contact), findsOneWidget, reason: '$ms ms');
    }
    clock.value = const Duration(milliseconds: 3000);
    await tester.pump();
    expect(_frame(0), findsOneWidget);
    await tester.pumpWidget(const SizedBox());
  });

  testWidgets('fromGaps claps on its own ticker and settles', (tester) async {
    await _mount(tester, ClapBird.fromGaps(const [500, 250]));
    final lead = clapTiming.windupMs.ceil();
    await tester.pump(Duration(milliseconds: lead));
    expect(_frame(clapTiming.contact), findsOneWidget);
    await tester.pump(const Duration(milliseconds: 500));
    expect(_frame(clapTiming.contact), findsOneWidget);
    await tester.pump(const Duration(milliseconds: 2000));
    expect(_frame(0), findsOneWidget);
    expect(tester.hasRunningAnimations, isFalse);
    await tester.pumpWidget(const SizedBox());
  });

  testWidgets('a dependency change does not restart the rhythm', (
    tester,
  ) async {
    // Moving a keyed widget to another parent calls didChangeDependencies,
    // as a store or settings change would.
    final key = GlobalKey();
    final bird = ClapBird.fromGaps(const [2000], key: key);
    Widget app(bool moved) => MaterialApp(
      home: Center(
        child: moved ? Padding(padding: EdgeInsets.zero, child: bird) : bird,
      ),
    );
    await tester.runAsync(ClapBird.warmUp);
    await tester.pumpWidget(app(false));
    await tester.runAsync(
      () => Future<void>.delayed(Duration(milliseconds: 300)),
    );
    await tester.pump();
    final lead = clapTiming.windupMs.ceil();
    await tester.pump(Duration(milliseconds: lead + 2000));
    expect(_frame(clapTiming.contact), findsOneWidget);
    await tester.pumpWidget(app(true));
    await tester.pump(const Duration(milliseconds: 1));
    // Still on the second clap, not back at the start of the windup.
    expect(_frame(clapTiming.contact), findsOneWidget);
    await tester.pumpWidget(const SizedBox());
  });

  testWidgets('reduced motion stands still in the rest pose', (tester) async {
    final clock = ValueNotifier(Duration.zero);
    await _mount(
      tester,
      ClapBird(onsetsMs: const [600], clock: clock),
      reduced: true,
    );
    clock.value = const Duration(milliseconds: 600);
    await tester.pump();
    expect(_frame(0), findsOneWidget);
    await tester.pumpWidget(const SizedBox());
  });
}
