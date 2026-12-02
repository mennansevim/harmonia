// DESIGN-45: the Today plan row breaks into dots once when its step gets
// done, never on first build and never under Reduce Motion.
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:resonia/trainer/ui/audio_reactive_orb.dart';
import 'package:resonia/trainer/ui/dissolve_on_done.dart';

Widget _host(bool done, {bool reduced = false}) => MaterialApp(
  home: MediaQuery(
    data: MediaQueryData(disableAnimations: reduced),
    child: Scaffold(
      body: SizedBox(
        width: 320,
        height: 56,
        child: DissolveOnDone(done: done, child: const Text('Nefes')),
      ),
    ),
  ),
);

DissolveOnDoneState _state(WidgetTester tester) =>
    tester.state(find.byType(DissolveOnDone, skipOffstage: false));

void main() {
  testWidgets('plays once when done flips on, then rests', (tester) async {
    await tester.pumpWidget(_host(true));
    expect(_state(tester).playing, isFalse, reason: 'no play on first build');

    await tester.pumpWidget(_host(false));
    await tester.pumpWidget(_host(true));
    expect(_state(tester).playing, isTrue);
    await tester.pump(const Duration(milliseconds: 450));
    expect(_state(tester).playing, isTrue);
    await tester.pump(const Duration(milliseconds: 600));
    expect(_state(tester).playing, isFalse);
    expect(find.text('Nefes'), findsOneWidget);

    await tester.pumpWidget(_host(true));
    expect(_state(tester).playing, isFalse, reason: 'no replay while done');
  });

  testWidgets('Reduce Motion shows the done look at once', (tester) async {
    await tester.pumpWidget(_host(false, reduced: true));
    await tester.pumpWidget(_host(true, reduced: true));
    expect(_state(tester).playing, isFalse);
  });

  testWidgets('waits for its route to come back on top', (tester) async {
    final key = GlobalKey<NavigatorState>();
    var done = false;
    late StateSetter set;
    await tester.pumpWidget(
      MaterialApp(
        navigatorKey: key,
        home: StatefulBuilder(
          builder: (context, s) {
            set = s;
            return Scaffold(
              body: DissolveOnDone(done: done, child: const Text('Nefes')),
            );
          },
        ),
      ),
    );
    key.currentState!.push(
      MaterialPageRoute<void>(builder: (_) => const Scaffold()),
    );
    await tester.pumpAndSettle();
    set(() => done = true);
    await tester.pump();
    expect(_state(tester).playing, isFalse);
    key.currentState!.pop();
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 50));
    expect(_state(tester).playing, isTrue);
    await tester.pumpAndSettle();
  });

  testWidgets('the dot halo orb draws in every phase', (tester) async {
    for (final phase in OrbPhase.values) {
      await tester.pumpWidget(
        MaterialApp(
          home: Center(
            child: AudioReactiveOrb(
              phase: phase,
              levelDb: -20,
              size: 132,
              rings: 4,
              style: OrbStyle.dots,
            ),
          ),
        ),
      );
      for (var i = 0; i < 10; i++) {
        await tester.pump(const Duration(milliseconds: 16));
      }
      expect(tester.takeException(), isNull);
    }
  });
}
