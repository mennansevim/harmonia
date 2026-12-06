// PROGRESS-RADAR: the top Progress card draws each axis at its own value,
// names the weakest one, and never invents a number for an axis without a
// 0–1 value (no composite score, no zero for "not measured").
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:resonia/trainer/domain/skill_axes.dart';
import 'package:resonia/trainer/domain/trainers.dart';
import 'package:resonia/trainer/stats/skill_radar.dart';
import 'package:resonia/trainer/stats/stats_tab.dart';

import 'trainer_app_test.dart' show app, memoryStore, settle;

List<AxisSummary> _mixed() => skillAxes(
  earTotal: (correct: 8, answers: 10),
  earDays: const [],
  koroRange: '48-60',
  clapLevel: 1,
  rhythmEchoLevel: 0,
  melodyEchoLevel: 0,
  // Ritim: microphone match 50 % over 4 rounds (an indicator).
  clapDays: const [(percentSum: 200, rounds: 4)],
);

void main() {
  test('value per axis: measured and indicator only, never voice', () {
    final a = {for (final s in _mixed()) s.axis: s};
    expect(radarValue(a[SkillAxis.ear]!), closeTo(0.8, 1e-9));
    expect(radarValue(a[SkillAxis.rhythm]!), closeTo(0.5, 1e-9));
    // Ses is a semitone span: no 0–1 value, so no point on the shape.
    expect(a[SkillAxis.voice]!.status, AxisStatus.indicator);
    expect(radarValue(a[SkillAxis.voice]!), isNull);
    // Hafıza has nothing: not zero, null.
    expect(radarValue(a[SkillAxis.memory]!), isNull);
  });

  test('focus is the lowest own value; null with nothing measured', () {
    final f = radarFocus(_mixed());
    expect(f?.axis, SkillAxis.rhythm);
    expect(f?.value, closeTo(0.5, 1e-9));

    final empty = skillAxes(
      earTotal: (correct: 0, answers: 0),
      earDays: const [],
      koroRange: null,
      clapLevel: 0,
      rhythmEchoLevel: 0,
      melodyEchoLevel: 0,
    );
    expect(radarFocus(empty), isNull);
  });

  Future<void> pumpCard(WidgetTester tester, List<AxisSummary> axes) =>
      tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: SizedBox(
              width: 390,
              child: SingleChildScrollView(
                child: SkillRadarCard(axes: axes, animate: false),
              ),
            ),
          ),
        ),
      );

  Future<void> next(WidgetTester tester) async {
    await tester.fling(
      find.byKey(const Key('radar_swipe')),
      const Offset(-300, 0),
      1000,
    );
    await tester.pumpAndSettle();
  }

  testWidgets('one ring per muscle, one reading last, no composite', (
    tester,
  ) async {
    await pumpCard(tester, _mixed());
    // Page 1: Kulak, its own value and figures.
    expect(find.byKey(const Key('radar_ear')), findsOneWidget);
    expect(find.text('%80'), findsOneWidget);
    expect(find.text('cevap'), findsOneWidget);
    // Page 2: Ritim, a microphone indicator.
    await next(tester);
    expect(find.byKey(const Key('radar_rhythm')), findsOneWidget);
    expect(find.text('%50'), findsOneWidget);
    // Page 3: Hafıza has nothing: it says so, never a zero.
    await next(tester);
    expect(find.byKey(const Key('radar_nodata_memory')), findsOneWidget);
    expect(find.text('Melodi tekrarıyla açılır'), findsOneWidget);
    expect(find.text('%0'), findsNothing);
    // Page 4: Ses, the span in octaves.
    await next(tester);
    expect(find.byKey(const Key('radar_voice')), findsOneWidget);
    expect(find.text('1,0'), findsOneWidget);
    expect(find.text('12'), findsOneWidget);
    // Last page: the one general reading.
    await next(tester);
    final reading = tester.widget<Text>(find.byKey(const Key('radar_focus')));
    expect(reading.data, contains('en çok gelişebilecek kasın Ritim'));
    expect(reading.data, contains('gösterge'));
    // No composite anywhere: the mean of %80 and %50 never appears.
    expect(find.textContaining('%65'), findsNothing);
  });

  testWidgets('a muscle below the answer floor says how many are left', (
    tester,
  ) async {
    final axes = skillAxes(
      earTotal: (correct: 3, answers: 4),
      earDays: const [],
      koroRange: null,
      clapLevel: 0,
      rhythmEchoLevel: 0,
      melodyEchoLevel: 0,
      clapDays: const [],
    );
    await pumpCard(tester, axes);
    expect(find.byKey(const Key('radar_nodata_ear')), findsOneWidget);
    expect(find.text('4/10 cevap · 6 cevap daha'), findsOneWidget);
    // Still no value for it: four answers are not a measurement.
    expect(find.text('%75'), findsNothing);
  });

  test('the general reading is a fixed rule, at most three sentences', () {
    final r = overallReading(_mixed());
    expect(r, overallReading(_mixed()));
    expect(r, contains('En güçlü kasın Kulak (%80)'));
    expect('.'.allMatches(r).length, lessThanOrEqualTo(3));
    final empty = skillAxes(
      earTotal: (correct: 0, answers: 0),
      earDays: const [],
      koroRange: null,
      clapLevel: 0,
      rhythmEchoLevel: 0,
      melodyEchoLevel: 0,
    );
    expect(overallReading(empty), contains('Henüz ölçülen kasın yok'));
    final rangeOnly = skillAxes(
      earTotal: (correct: 0, answers: 0),
      earDays: const [],
      koroRange: '48-64',
      clapLevel: 0,
      rhythmEchoLevel: 0,
      melodyEchoLevel: 0,
    );
    expect(overallReading(rangeOnly), contains('Ses aralığın 16 yarım ses'));
    expect(overallReading(rangeOnly), isNot(contains('ölçülen kasın yok')));
  });

  testWidgets('Progress tab puts the radar first and it settles', (
    tester,
  ) async {
    final view = tester.view;
    view.physicalSize = const Size(1170, 2532);
    view.devicePixelRatio = 3;
    addTearDown(view.reset);
    final store = memoryStore({'onboardingDone': true, 'setupDone': true});
    await store.load();
    for (var i = 0; i < 10; i++) {
      store.recordAnswer(TrainerKind.chord, 'maj', i < 7);
    }
    await tester.pumpWidget(app(store));
    await settle(tester);
    tester
        .state<NavigatorState>(find.byType(Navigator).first)
        .push(
          MaterialPageRoute<void>(
            builder: (_) => const Scaffold(body: StatsTab()),
          ),
        );
    await settle(tester, 1000);
    final radar = find.byKey(const Key('skill_radar'));
    expect(radar, findsOneWidget);
    final suggest = find.byKey(const Key('stats_suggest'));
    if (suggest.evaluate().isNotEmpty) {
      expect(
        tester.getTopLeft(radar).dy,
        lessThan(tester.getTopLeft(suggest).dy),
      );
    }
    expect(find.byKey(const Key('radar_ear')), findsOneWidget);
    // The float is finite: the tab settles.
    await tester.pumpAndSettle();
  });
}
