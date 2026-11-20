import 'package:flutter_test/flutter_test.dart';
import 'package:resonia/trainer/domain/pro_plan.dart';

void main() {
  test('free tier ends where the dots and the short melodies end', () {
    expect(ProPlan.freeRhythmLevels, 7);
    expect(ProPlan.isPro(ProFeature.rhythmLadder, level: 6), isFalse);
    expect(ProPlan.isPro(ProFeature.rhythmLadder, level: 7), isTrue);
    expect(ProPlan.isPro(ProFeature.melodyEcho, level: 5), isFalse);
    expect(ProPlan.isPro(ProFeature.melodyEcho, level: 6), isTrue);
    expect(ProPlan.freeRhythmLevels, lessThan(ProPlan.rhythmLevels));
    expect(ProPlan.freeMelodyLevels, lessThan(ProPlan.melodyLevels));
    for (final f in [
      ProFeature.mockExam,
      ProFeature.chordEcho,
      ProFeature.detailedStats,
    ]) {
      expect(ProPlan.isPro(f), isTrue);
    }
  });

  test('nothing is locked while the gate is off', () {
    expect(ProPlan.gateEnabled, isFalse);
    for (final f in ProFeature.values) {
      expect(ProPlan.isLocked(f, level: 99), isFalse);
      expect(ProPlan.isLocked(f, level: 99, hasPro: true), isFalse);
    }
  });
}
