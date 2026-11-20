import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:resonia/trainer/ui/mascot_motion.dart';

void main() {
  for (final m in MascotReaction.values) {
    testWidgets('${m.name} plays and disposes cleanly', (tester) async {
      await tester.pumpWidget(
        MaterialApp(
          home: Center(child: AnimatedMascot(motion: m)),
        ),
      );
      for (var i = 0; i < 12; i++) {
        await tester.pump(const Duration(milliseconds: 400));
      }
      expect(tester.takeException(), isNull);
      await tester.pumpWidget(const SizedBox());
    });
  }
}
