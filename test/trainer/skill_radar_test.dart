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

  testWidgets('card shows four nodes, the focus and no composite', (
    tester,
  ) async {
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: SizedBox(
            width: 390,
            child: SingleChildScrollView(
              child: SkillRadarCard(axes: _mixed(), animate: false),
            ),
          ),
        ),
      ),
    );
    for (final a in SkillAxis.values) {
      expect(find.byKey(Key('radar_${a.name}')), findsOneWidget);
    }
    expect(
      find.textContaining('En çok gelişebilecek kasın Ritim'),
      findsOneWidget,
    );
    expect(find.text('12 yarım ses'), findsOneWidget);
    expect(find.text('%80'), findsOneWidget);
    expect(find.text('%50'), findsOneWidget);
    // No composite anywhere: the mean of %80 and %50 never appears.
    expect(find.textContaining('%65'), findsNothing);
    // Hafıza has no value: its own words, not a zero.
    expect(find.text('ölçülmedi'), findsOneWidget);
    expect(find.text('%0'), findsNothing);
    // Ritim is an indicator: the card says so.
    expect(find.textContaining('mikrofon göstergesi'), findsOneWidget);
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
    // One measured axis: no "most room" comparison.
    expect(find.textContaining('Şimdilik yalnız Kulak'), findsOneWidget);
    expect(find.textContaining('mikrofon göstergesi'), findsNothing);
    // The float is finite: the tab settles.
    await tester.pumpAndSettle();
  });
}
