// ADR-047: four-axis summary keeps every source apart. Only Kulak has
// measured accuracy; Ses is an experimental indicator; Ritim and Hafıza
// show practice steps, never a score.
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:resonia/trainer/domain/skill_axes.dart';
import 'package:resonia/trainer/domain/trainers.dart';
import 'package:resonia/trainer/stats/stats_tab.dart';

import 'trainer_app_test.dart' show app, memoryStore, settle;

const _zero = (correct: 0, answers: 0);
List<({int correct, int answers})> _days(
  List<({int correct, int answers})> lastWeek,
  List<({int correct, int answers})> thisWeek,
) => [...lastWeek, ...thisWeek];

List<AxisSummary> _axes({
  ({int correct, int answers}) total = _zero,
  List<({int correct, int answers})> days = const [],
  String? range,
  int clap = 0,
  int rhythm = 0,
  int melody = 0,
}) => skillAxes(
  earTotal: total,
  earDays: days,
  koroRange: range,
  clapLevel: clap,
  rhythmEchoLevel: rhythm,
  melodyEchoLevel: melody,
);

AxisSummary _of(List<AxisSummary> a, SkillAxis axis) =>
    a.firstWhere((s) => s.axis == axis);

void main() {
  test('empty store: every axis is unmeasured, nothing has a value', () {
    final a = _axes();
    expect(a.map((s) => s.axis), [
      SkillAxis.voice,
      SkillAxis.rhythm,
      SkillAxis.ear,
      SkillAxis.memory,
    ]);
    for (final s in a) {
      expect(s.status, AxisStatus.none);
      expect(s.accuracy, isNull);
      expect(s.rangeSemitones, isNull);
    }
  });

  test('ear needs the answer floor before it shows an accuracy', () {
    final few = _of(_axes(total: (correct: 9, answers: 9)), SkillAxis.ear);
    expect(few.status, AxisStatus.notEnoughData);
    expect(few.accuracy, isNull);

    final enough = _of(_axes(total: (correct: 8, answers: 10)), SkillAxis.ear);
    expect(enough.status, AxisStatus.measured);
    expect(enough.accuracy, 0.8);
    expect(enough.source, AxisSource.tap);
  });

  test('ear week comparison counts only weeks over the floor', () {
    final d = _days(
      [for (var i = 0; i < 7; i++) i == 0 ? (correct: 6, answers: 10) : _zero],
      [for (var i = 0; i < 7; i++) i == 6 ? (correct: 9, answers: 10) : _zero],
    );
    final ear = _of(
      _axes(total: (correct: 15, answers: 20), days: d),
      SkillAxis.ear,
    );
    expect(ear.lastWeek, 0.6);
    expect(ear.thisWeek, 0.9);
    expect(ear.weekDelta, 30);

    final thin = _days(
      [for (var i = 0; i < 7; i++) i == 0 ? (correct: 3, answers: 5) : _zero],
      [for (var i = 0; i < 7; i++) i == 6 ? (correct: 9, answers: 10) : _zero],
    );
    final e2 = _of(
      _axes(total: (correct: 12, answers: 15), days: thin),
      SkillAxis.ear,
    );
    expect(e2.lastWeek, isNull);
    expect(e2.weekDelta, isNull);
  });

  test('range test never feeds the ear axis and stays an indicator', () {
    final a = _axes(range: '48-62');
    final voice = _of(a, SkillAxis.voice);
    expect(voice.status, AxisStatus.indicator);
    expect(voice.source, AxisSource.microphone);
    expect(voice.rangeSemitones, 14);
    expect(voice.accuracy, isNull);
    expect(_of(a, SkillAxis.ear).status, AxisStatus.none);
    expect(_of(_axes(range: 'bozuk'), SkillAxis.voice).status, AxisStatus.none);
  });

  test('rhythm and memory carry practice steps, never a score', () {
    final a = _axes(clap: 3, melody: 1);
    final rhythm = _of(a, SkillAxis.rhythm);
    expect(rhythm.status, AxisStatus.practiceOnly);
    expect(rhythm.accuracy, isNull);
    expect(rhythm.steps.map((s) => s.level), [3, 0]);
    expect(axisLine(rhythm), contains('basamak 4'));
    expect(axisLine(rhythm), contains('puan değil'));
    expect(axisStatusLabel(rhythm), 'ÖLÇÜLMÜYOR');
    expect(_of(a, SkillAxis.memory).status, AxisStatus.practiceOnly);
    expect(axisStatusLabel(_of(_axes(), SkillAxis.memory)), 'ÖLÇÜLMÜYOR');
  });

  test('store summary reads only the five listening trainers', () async {
    final store = memoryStore({'onboardingDone': true, 'setupDone': true});
    await store.load();
    for (var i = 0; i < 12; i++) {
      store.recordAnswer(TrainerKind.interval, 'p5', i < 9);
    }
    store.koroRange = '50-60';
    store.clapLevel = 2;
    final a = store.skillAxisSummary;
    final ear = _of(a, SkillAxis.ear);
    expect(ear.status, AxisStatus.measured);
    expect(ear.answers, 12);
    expect(ear.accuracy, closeTo(0.75, 1e-9));
    expect(ear.thisWeek, closeTo(0.75, 1e-9));
    expect(ear.lastWeek, isNull);
    expect(_of(a, SkillAxis.voice).rangeSemitones, 10);
    expect(_of(a, SkillAxis.rhythm).status, AxisStatus.practiceOnly);
  });

  testWidgets('Progress tab shows the four axes with their status', (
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
    store.koroRange = '48-60';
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
    await tester.scrollUntilVisible(
      find.byKey(const Key('axis_memory')),
      200,
      scrollable: find.byType(Scrollable).first,
    );
    for (final a in SkillAxis.values) {
      expect(find.byKey(Key('axis_${a.name}')), findsOneWidget);
    }
    expect(find.text('ÖLÇÜLDÜ'), findsOneWidget);
    expect(find.text('GÖSTERGE'), findsOneWidget);
    expect(find.text('ÖLÇÜLMÜYOR'), findsNWidgets(2));
    expect(find.textContaining('12 yarım ses'), findsWidgets);
    expect(find.textContaining('10 cevap'), findsWidgets);
  });
}
