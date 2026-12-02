import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:resonia/app/theme/resonia_theme.dart';
import 'package:resonia/app/ui/pressable.dart';

void main() {
  late List<String> haptics;

  setUp(() {
    haptics = [];
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMethodCallHandler(SystemChannels.platform, (call) async {
          if (call.method == 'HapticFeedback.vibrate') {
            haptics.add(call.arguments as String);
          }
          return null;
        });
  });

  tearDown(() {
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMethodCallHandler(SystemChannels.platform, null);
  });

  Widget host(Widget child, {bool haptic = true, bool reduceMotion = false}) =>
      ResoniaHapticsScope(
        enabled: ValueNotifier(haptic),
        child: MaterialApp(
          home: MediaQuery(
            data: MediaQueryData(disableAnimations: reduceMotion),
            child: Scaffold(body: Center(child: child)),
          ),
        ),
      );

  Widget pad(PressFeel feel, VoidCallback? onTap) => Pressable(
    onTap: onTap,
    feel: feel,
    sinkDepth: 4,
    builder: (context, pressed) => SizedBox(
      key: const Key('face'),
      width: 100,
      height: 40,
      child: Text(pressed ? 'down' : 'up'),
    ),
  );

  testWidgets('a tap runs the action with one selection haptic', (
    tester,
  ) async {
    var taps = 0;
    await tester.pumpWidget(host(pad(PressFeel.squeeze, () => taps++)));
    await tester.tap(find.byKey(const Key('face')));
    await tester.pumpAndSettle();
    expect(taps, 1);
    expect(haptics, ['HapticFeedbackType.selectionClick']);
  });

  testWidgets('the haptics setting silences the press', (tester) async {
    var taps = 0;
    await tester.pumpWidget(
      host(pad(PressFeel.squeeze, () => taps++), haptic: false),
    );
    await tester.tap(find.byKey(const Key('face')));
    expect(taps, 1);
    expect(haptics, isEmpty);
  });

  testWidgets('squeeze shrinks while held and keeps its layout size', (
    tester,
  ) async {
    await tester.pumpWidget(host(pad(PressFeel.squeeze, () {})));
    final size = tester.getSize(find.byType(Pressable));
    final gesture = await tester.startGesture(
      tester.getCenter(find.byKey(const Key('face'))),
    );
    await tester.pumpAndSettle();
    expect(find.text('down'), findsOneWidget);
    expect(
      tester.widget<AnimatedScale>(find.byType(AnimatedScale)).scale,
      ResoniaMotion.pressScale,
    );
    expect(tester.getSize(find.byType(Pressable)), size);
    await gesture.up();
    await tester.pumpAndSettle();
    expect(find.text('up'), findsOneWidget);
  });

  testWidgets('sink moves the face down without moving the layout', (
    tester,
  ) async {
    await tester.pumpWidget(host(pad(PressFeel.sink, () {})));
    final box = tester.getTopLeft(find.byType(Pressable));
    final face = tester.getTopLeft(find.byKey(const Key('face')));
    final gesture = await tester.startGesture(
      tester.getCenter(find.byKey(const Key('face'))),
    );
    await tester.pumpAndSettle();
    expect(tester.getTopLeft(find.byKey(const Key('face'))).dy, face.dy + 4);
    expect(tester.getTopLeft(find.byType(Pressable)), box);
    await gesture.up();
    await tester.pumpAndSettle();
    expect(tester.getTopLeft(find.byKey(const Key('face'))), face);
  });

  testWidgets('with reduced motion the sink lands in one frame', (
    tester,
  ) async {
    await tester.pumpWidget(
      host(pad(PressFeel.sink, () {}), reduceMotion: true),
    );
    final face = tester.getTopLeft(find.byKey(const Key('face')));
    final gesture = await tester.startGesture(
      tester.getCenter(find.byKey(const Key('face'))),
    );
    await tester.pump();
    expect(tester.getTopLeft(find.byKey(const Key('face'))).dy, face.dy + 4);
    await gesture.up();
  });

  testWidgets('a disabled control gives no feedback and no haptic', (
    tester,
  ) async {
    await tester.pumpWidget(host(pad(PressFeel.sink, null)));
    final face = tester.getTopLeft(find.byKey(const Key('face')));
    final gesture = await tester.startGesture(
      tester.getCenter(find.byKey(const Key('face'))),
    );
    await tester.pumpAndSettle();
    expect(find.text('up'), findsOneWidget);
    expect(tester.getTopLeft(find.byKey(const Key('face'))), face);
    await gesture.up();
    expect(haptics, isEmpty);
  });
}
