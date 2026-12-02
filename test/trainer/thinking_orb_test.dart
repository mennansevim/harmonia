import 'dart:convert';
import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:resonia/trainer/ui/thinking_orb.dart';

// The Dart port is checked against the original library's golden vectors
// (ThinkingOrbs orbs-golden.json, MIT): every dot of breathing, listening
// and working at four frozen instants, in the 64-pt design.
void main() {
  final golden =
      jsonDecode(
            File('test/trainer/thinking_orb_golden.json').readAsStringSync(),
          )
          as Map<String, Object?>;
  final tolerance = (golden['tolerance'] as num).toDouble();

  for (final c in (golden['cases'] as List).cast<Map<String, Object?>>()) {
    final design = OrbDesign.values.byName(c['state'] as String);
    final t = (c['t'] as num).toDouble();
    test('${design.name} at t=$t matches the original engine', () {
      final want = (c['dots'] as List).cast<num>();
      final got = orbFrame(design, t);
      expect(got.length, c['dotCount']);
      final wantDots = [
        for (var i = 0; i < want.length; i += 6)
          [for (var k = 0; k < 6; k++) want[i + k].toDouble()],
      ];
      final gotDots = [
        for (final d in got) [d.x, d.y, d.z, d.r, d.white, d.a],
      ];
      bool close(List<double> a, List<double> b) {
        for (var k = 0; k < 6; k++) {
          if ((a[k] - b[k]).abs() > tolerance) return false;
        }
        return true;
      }

      // Same draw order, except that dots whose depths tie may swap (the
      // face-on ring puts a whole lane at z ≈ 0): a dot may match any
      // unmatched golden dot nearby in the list.
      final used = List.filled(wantDots.length, false);
      for (var i = 0; i < gotDots.length; i++) {
        var hit = -1;
        for (var k = 0; k < wantDots.length && hit < 0; k++) {
          final j = i + (k.isEven ? k ~/ 2 : -(k + 1) ~/ 2);
          if (j < 0 || j >= wantDots.length || used[j]) continue;
          if ((j - i).abs() > 120) break;
          if (close(gotDots[i], wantDots[j])) hit = j;
        }
        if (hit < 0) fail('dot $i ${gotDots[i]} has no golden match');
        used[hit] = true;
      }
    });
  }

  test('breath opens the ring: full is wider than empty', () {
    double width(List<OrbDot> f) {
      final xs = [for (final d in f) d.x];
      return xs.reduce((a, b) => a > b ? a : b) -
          xs.reduce((a, b) => a < b ? a : b);
    }

    final empty = orbFrame(OrbDesign.breathing, 1, breath: 0);
    final full = orbFrame(OrbDesign.breathing, 1, breath: 1);
    expect(width(full), greaterThan(width(empty) * 1.15));
  });

  testWidgets('reduce motion draws one still frame', (tester) async {
    await tester.pumpWidget(
      const MediaQuery(
        data: MediaQueryData(disableAnimations: true),
        child: Directionality(
          textDirection: TextDirection.ltr,
          child: Center(
            child: ThinkingOrb(
              design: OrbDesign.listening,
              semanticLabel: 'Dinliyor',
            ),
          ),
        ),
      ),
    );
    expect(tester.binding.hasScheduledFrame, isFalse);
    expect(find.bySemanticsLabel('Dinliyor'), findsOneWidget);
  });
}
