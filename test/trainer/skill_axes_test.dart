// ADR-047: four-axis summary keeps every source apart. Only Kulak has
// measured accuracy; Ses is an experimental indicator; Ritim and Hafıza
// show practice steps, never a score.
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:resonia/trainer/domain/skill_axes.dart';
import 'package:resonia/trainer/domain/trainers.dart';
import 'package:resonia/trainer/state/trainer_store.dart';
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

  test('dogfood 2026-12-07: lesson answers that do not feed the ear axis '
      'are acknowledged, never turned into an accuracy', () {
    final ear = _of(_axes(), SkillAxis.ear);
    expect(axisLine(ear), contains('Henüz cevap yok'));
    expect(axisStatusLabel(ear), 'VERİ YOK');
    final afterLesson = axisLine(ear, lessonAnswers: true);
    expect(afterLesson, contains('Ders soruların haftaya sayıldı'));
    expect(afterLesson, isNot(contains('Henüz cevap yok')));
    expect(afterLesson, isNot(contains('%')));
    expect(axisStatusLabel(ear, lessonAnswers: true), 'ÖLÇÜM YOK');
    expect(ear.accuracy, isNull);
    // Only the tap axis reads the flag.
    final memory = _of(_axes(), SkillAxis.memory);
    expect(
      axisStatusLabel(memory, lessonAnswers: true),
      axisStatusLabel(memory),
    );
  });

  test('"Bu hafta" counts only the last seven days', () async {
    final store = memoryStore({'onboardingDone': true, 'setupDone': true});
    await store.load();
    final now = store.now;
    DateTime ago(int d) => DateTime(now.year, now.month, now.day - d);
    store.days[dayKey(ago(0))] = DayActivity(questions: 4);
    store.days[dayKey(ago(6))] = DayActivity(questions: 2);
    store.days[dayKey(ago(7))] = DayActivity(questions: 10);
    store.days[dayKey(ago(30))] = DayActivity(questions: 5);
    expect(store.totalQuestions, 21);
    expect(store.questionsInLastDays(7), 6);
    expect(store.activeDaysInLast(7), 2);
    expect(store.activeDayCount, 4);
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

  test('month comparison and weekly trend need the floor per window', () {
    final days = [
      for (var i = 0; i < 60; i++)
        i == 5
            ? (correct: 5, answers: 10)
            : i == 55
            ? (correct: 8, answers: 10)
            : _zero,
    ];
    final ear = _of(
      _axes(total: (correct: 13, answers: 20), days: days),
      SkillAxis.ear,
    );
    expect(ear.lastMonth, 0.5);
    expect(ear.thisMonth, 0.8);
    expect(ear.monthDelta, 30);
    expect(ear.weeks, hasLength(earTrendWeeks));
    expect(ear.weeks.last, 0.8, reason: 'day 55 is in the newest week');
    expect(ear.weeks.first, 0.5, reason: 'day 5 is in the oldest week');
    expect(ear.weeks.where((w) => w != null), hasLength(2));
    expect(axisLine(ear), contains('ay +30 puan'));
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

  test('ADR-049: microphone rounds make Ritim/Hafıza an indicator', () {
    RoundDay day(int pct, int n) => (percentSum: pct, rounds: n);
    final quiet = List.filled(7, day(0, 0));
    final a = skillAxes(
      earTotal: _zero,
      earDays: const [],
      koroRange: null,
      clapLevel: 1,
      rhythmEchoLevel: 3,
      melodyEchoLevel: 0,
      clapDays: [
        ...quiet.take(6), day(120, 2), // last week: 2 rounds, 60 %
        ...quiet.take(4), day(160, 2), day(90, 1), day(0, 0), // 3 rounds
      ],
      melodyDays: [day(70, 1)],
    );
    final rhythm = _of(a, SkillAxis.rhythm);
    expect(rhythm.status, AxisStatus.indicator);
    expect(rhythm.source, AxisSource.microphone);
    expect(rhythm.rounds, 5);
    expect(rhythm.accuracy, closeTo(3.7 / 5, 1e-9));
    expect(rhythm.thisWeek, closeTo(2.5 / 3, 1e-9));
    expect(rhythm.lastWeek, isNull, reason: 'under the round floor');
    expect(rhythm.steps, hasLength(2), reason: 'ladder steps are kept');
    expect(axisLine(rhythm), contains('5 mikrofon turu'));
    expect(axisLine(rhythm), contains('cihazda doğrulanmadı'));
    expect(axisStatusLabel(rhythm), 'GÖSTERGE');

    final memory = _of(a, SkillAxis.memory);
    expect(memory.status, AxisStatus.indicator);
    expect(memory.accuracy, isNull, reason: 'one round is under the floor');
    expect(axisLine(memory), contains('Yeterli tur yok · 1/3'));
  });

  test('store keeps microphone rounds per day and reloads them', () async {
    final store = memoryStore({'onboardingDone': true, 'setupDone': true});
    await store.load();
    store.recordMicRound(SkillAxis.rhythm, 0.8);
    store.recordMicRound(SkillAxis.rhythm, 0.5);
    store.recordMicRound(SkillAxis.rhythm, 1.4); // clamped to 100 %
    store.recordMicRound(SkillAxis.memory, double.nan); // ignored
    store.recordMicRound(SkillAxis.ear, 0.9); // not a round axis
    final rhythm = _of(store.skillAxisSummary, SkillAxis.rhythm);
    expect(rhythm.rounds, 3);
    expect(rhythm.accuracy, closeTo(2.3 / 3, 1e-9));
    expect(_of(store.skillAxisSummary, SkillAxis.memory).rounds, 0);
    expect(_of(store.skillAxisSummary, SkillAxis.ear).answers, 0);
    expect(store.days.values.single.byRound, {
      'rhythm': [230, 3],
    });
  });

  test('saved rounds reload; a torn or inflated entry is dropped', () async {
    final saved = MemoryTrainerPersistence({
      'onboardingDone': true,
      'setupDone': true,
      'days': {
        dayKey(DateTime.now()): {
          'q': 0,
          'c': 0,
          's': 0,
          't': <String, Object?>{},
          'r': {
            'rhythm': [150, 2],
            'memory': [900, 2], // more than 100 % a round: dropped
          },
        },
      },
    });
    final store = TrainerStore(saved);
    await store.load();
    expect(_of(store.skillAxisSummary, SkillAxis.rhythm).rounds, 2);
    expect(_of(store.skillAxisSummary, SkillAxis.memory).rounds, 0);
    store.recordMicRound(SkillAxis.memory, 0.6);
    await Future<void>.delayed(const Duration(milliseconds: 50));
    final reopened = TrainerStore(MemoryTrainerPersistence(saved.document));
    await reopened.load();
    expect(_of(reopened.skillAxisSummary, SkillAxis.memory).rounds, 1);
    expect(_of(reopened.skillAxisSummary, SkillAxis.rhythm).rounds, 2);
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

  testWidgets('ear trend screen draws 8 weeks and both comparisons', (
    tester,
  ) async {
    final view = tester.view;
    view.physicalSize = const Size(1170, 2532);
    view.devicePixelRatio = 3;
    addTearDown(view.reset);
    final store = memoryStore({'onboardingDone': true, 'setupDone': true});
    await store.load();
    for (var i = 0; i < 10; i++) {
      store.recordAnswer(TrainerKind.pitch, '0', i < 8);
    }
    await tester.pumpWidget(app(store));
    await settle(tester);
    tester
        .state<NavigatorState>(find.byType(Navigator).first)
        .push(MaterialPageRoute<void>(builder: (_) => const EarTrendScreen()));
    await settle(tester, 1000);
    for (var i = 0; i < earTrendWeeks; i++) {
      expect(find.byKey(Key('ear_week_$i')), findsOneWidget);
    }
    expect(find.text('%80'), findsOneWidget);
    expect(find.textContaining('yeterli veri yok'), findsNWidgets(2));
  });

  test('weekly report: one line per axis with data, sources kept apart', () {
    RoundDay day(int pct, int n) => (percentSum: pct, rounds: n);
    final a = skillAxes(
      earTotal: (correct: 9, answers: 12),
      earDays: [(correct: 9, answers: 12)],
      koroRange: '48-60',
      clapLevel: 0,
      rhythmEchoLevel: 0,
      melodyEchoLevel: 0,
      clapDays: [day(240, 3)],
    );
    final lines = weeklyReport(a);
    expect(lines, hasLength(2));
    expect(lines[0], 'Ritim: eşleşme %80 · mikrofon, gösterge');
    expect(lines[1], 'Kulak: ilk denemede %75 · dokunmalı cevaplar');
    expect(weeklyReport(_axes()), isEmpty);
  });
}
