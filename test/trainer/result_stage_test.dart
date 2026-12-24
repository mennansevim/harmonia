import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:resonia/app/ui/jelly.dart';
import 'package:resonia/app/ui/stage_tone.dart' show StageTheme;
import 'package:resonia/choir/app/guided_block_screen.dart';
import 'package:resonia/choir/app/pulse_screen.dart';
import 'package:resonia/choir/app/rehearsal_warm_up_screen.dart';
import 'package:resonia/choir/domain/guided_blocks.dart';
import 'package:resonia/choir/domain/pulse_measure.dart';
import 'package:resonia/domain/content/draft_micro_lessons.dart';
import 'package:resonia/domain/lang.dart';
import 'package:resonia/features/learning/micro_lesson_screen.dart';
import 'package:resonia/trainer/app/scope.dart';
import 'package:resonia/trainer/audio/trainer_audio.dart';
import 'package:resonia/trainer/domain/learning_package.dart';
import 'package:resonia/trainer/exam/mock_exam_screen.dart';
import 'package:resonia/trainer/learn/package_flow.dart';
import 'package:resonia/trainer/learn/session_end.dart';
import 'package:resonia/trainer/quiz/quiz.dart';
import 'package:resonia/trainer/ui/kit.dart';
import 'package:resonia/trainer/ui/result_stage.dart';

import '../support/tour_fonts.dart';
import 'trainer_app_test.dart' show memoryStore;

double _contrast(Color a, Color b) {
  final x = a.computeLuminance(), y = b.computeLuminance();
  return ((x > y ? x : y) + 0.05) / ((x > y ? y : x) + 0.05);
}

/// TEMA-01 T6: the shared result stage, and the pages that moved onto the
/// exercise stage with it.
void main() {
  tearDown(() {
    Lang.en = false;
    TC.use(TrainerBrightness.light);
  });

  Future<void> show(
    WidgetTester tester,
    Widget home, {
    double scale = 1,
    Map<String, Object?> data = const {},
  }) async {
    await loadTourFonts();
    tester.view
      ..physicalSize = const Size(320, 640)
      ..devicePixelRatio = 1;
    tester.platformDispatcher.textScaleFactorTestValue = scale;
    addTearDown(tester.view.reset);
    addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
    final store = memoryStore({
      'onboardingDone': true,
      'setupDone': true,
      ...data,
    });
    await store.load();
    await tester.pumpWidget(
      TrainerScope(
        store: store,
        audio: TrainerAudio.silent(),
        liveAudio: false,
        child: MaterialApp(theme: trainerTheme(), home: home),
      ),
    );
    await tester.pump(const Duration(milliseconds: 600));
  }

  Widget stage(Widget child) => Builder(
    builder: (context) => StageTheme(
      colors: StageTone.distance.of(dark: TC.isDark),
      child: Scaffold(body: ResultBody(stage: child)),
    ),
  );

  testWidgets('marks are read as words, a score as a sentence', (tester) async {
    final semantics = tester.ensureSemantics();
    await show(
      tester,
      stage(
        const ResultStage(
          title: '1/2',
          titleLabel: '2 sorudan 1 doğru',
          band: StageMarks([
            StageMark.right,
            StageMark.missed,
          ], label: '1. soru doğru, 2. soru yanlış'),
        ),
      ),
    );
    expect(find.bySemanticsLabel('2 sorudan 1 doğru'), findsOneWidget);
    expect(
      find.bySemanticsLabel('1. soru doğru, 2. soru yanlış'),
      findsOneWidget,
    );
    semantics.dispose();
  });

  testWidgets('the stage keeps its scene with the mascot switched off', (
    tester,
  ) async {
    await show(
      tester,
      stage(const ResultStage(title: 'Bitti', measured: false)),
      data: {'showMascot': false},
    );
    expect(find.text('Bitti'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  test('every mark differs by its icon and is readable on every stage', () {
    final icons = [for (final m in StageMark.values) m.icon];
    expect(icons.toSet().length, icons.length);
    for (final dark in [false, true]) {
      for (final tone in StageTone.values) {
        final deep = tone.of(dark: dark).deep;
        for (final m in StageMark.values) {
          if (m.icon == null) continue;
          final disc =
              m.fill ??
              Color.alphaBlend(Colors.white.withValues(alpha: 0.16), deep);
          final ink = m.fill == null ? Colors.white : JellyColors.face;
          expect(
            _contrast(ink, disc),
            greaterThanOrEqualTo(4.5),
            reason: '$tone $m dark=$dark',
          );
        }
      }
    }
  });

  test('list icons are never red', () {
    for (final b in [TrainerBrightness.light, TrainerBrightness.dark]) {
      TC.use(b);
      for (final c in [
        ...TC.tints,
        for (final t in StageTone.values) familyTint(t).$2,
      ]) {
        final hsl = HSLColor.fromColor(c);
        final red = hsl.hue < 12 || hsl.hue > 342;
        expect(red && hsl.saturation > 0.4, isFalse, reason: '$b $c');
      }
    }
  });

  final check = learningPackages.first.levels.first.steps.firstWhere(
    (s) => s.isCheck,
  );
  final pages = <String, Widget Function()>{
    'level check': () =>
        PackageCheckFlow(package: learningPackages.first, check: check),
    'programme done': () => const PackageCompleteScreen(),
    'session without answers': () =>
        SessionEnd(summary: QuizSummary(const []), title: 'x', onDone: () {}),
    'mock exam': () => const MockExamScreen(),
    'prepared piece': () => const PieceStationScreen(),
    'pulse': () => const ChoirPulseScreen(drill: PulseDrill.count),
    'guided block': () => const GuidedBlockScreen(block: bodyBlock),
    'rehearsal': () => const RehearsalWarmUpScreen(),
    'micro lesson': () =>
        MicroLessonScreen(lesson: draftMicroLessons.lessons.first),
  };
  for (final MapEntry(key: name, value: page) in pages.entries) {
    testWidgets('$name fits 320 px at 1x and 2x, both languages', (
      tester,
    ) async {
      for (final en in [false, true]) {
        for (final scale in [1.0, 2.0]) {
          Lang.en = en;
          TC.use(en ? TrainerBrightness.dark : TrainerBrightness.light);
          await show(
            tester,
            KeyedSubtree(key: UniqueKey(), child: page()),
            scale: scale,
          );
          expect(tester.takeException(), isNull, reason: 'en=$en $scale×');
        }
      }
      await tester.pumpWidget(const SizedBox());
    });
  }

  testWidgets('the piece checklist fits at 2x and gives no score', (
    tester,
  ) async {
    await show(tester, const PieceStationScreen(), scale: 2);
    final action = find.byKey(const Key('piece_action'));
    await tester.tap(action);
    await tester.pump(const Duration(milliseconds: 300));
    await tester.tap(action);
    await tester.pump(const Duration(milliseconds: 300));
    expect(tester.takeException(), isNull);
    expect(find.byKey(const Key('piece_check_0')), findsOneWidget);
    expect(find.textContaining('puan değildir'), findsOneWidget);
    await tester.pumpWidget(const SizedBox());
  });
}
