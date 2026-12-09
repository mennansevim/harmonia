import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:resonia/choir/app/choir_routine_screen.dart';
import 'package:resonia/choir/app/guided_block_screen.dart';
import 'package:resonia/choir/domain/choir.dart';
import 'package:resonia/choir/domain/guided_blocks.dart';
import 'package:resonia/choir/domain/part_ladder.dart';

/// KORO-EX-01 Faz 2a: guided blocks and ready routines. No microphone, no
/// sound, no score; these tests only check the flow and its honesty.
void main() {
  const blocks = [bodyBlock, strawBlock, sirenBlock, coolDownBlock];

  test('every block has timed steps with unique ids', () {
    final all = [...blocks, for (final p in ChoirPart.values) partBlock(p)];
    final blockIds = {for (final b in all) b.id};
    expect(blockIds, hasLength(all.length));
    for (final b in all) {
      expect(b.steps, isNotEmpty, reason: b.id);
      expect({for (final s in b.steps) s.id}, hasLength(b.steps.length));
      for (final s in b.steps) {
        expect(s.seconds, inInclusiveRange(15, 90), reason: s.id);
        expect(s.howTr, isNotEmpty);
        expect(s.howEn, isNotEmpty);
      }
    }
    // Only the movement step carries the pain note; only the cool-down
    // ends with the self-check.
    expect(
      [
        for (final b in all)
          for (final s in b.steps)
            if (s.skipIfPain) s.id,
      ],
      ['loosen'],
    );
    expect(
      [
        for (final b in all)
          if (b.selfCheck) b.id,
      ],
      ['cooldown'],
    );
  });

  test('the routines fit their minutes and keep breath as it is', () {
    for (final r in choirRoutines) {
      final timed = r.items.fold<int>(
        0,
        (sum, i) => switch (i) {
          RoutineBlock(:final block) => sum + block.seconds,
          RoutineBreath(:final seconds) => sum + seconds,
          RoutineWarmUp() => sum,
        },
      );
      expect(timed, lessThanOrEqualTo(r.minutes * 60), reason: r.id);
      // The existing breath screen, opened with one of its own lengths.
      expect(r.items.whereType<RoutineBreath>(), hasLength(1));
    }
    expect([for (final r in choirRoutines) r.minutes], [5, 10]);
  });

  test('mouthing is a hint, not a new ladder step', () {
    // The reached step is stored by index; the ladder must keep its five.
    expect(PartStep.values.map((s) => s.name), [
      'listen',
      'lead',
      'together',
      'carry',
      'alone',
    ]);
  });

  Future<bool?> open(WidgetTester tester, Widget screen) async {
    bool? popped;
    await tester.pumpWidget(
      MaterialApp(
        home: Builder(
          builder: (context) => Center(
            child: TextButton(
              key: const Key('open'),
              onPressed: () async {
                popped = await Navigator.of(
                  context,
                ).push<bool>(MaterialPageRoute(builder: (_) => screen));
              },
              child: const Text('open'),
            ),
          ),
        ),
      ),
    );
    await tester.tap(find.byKey(const Key('open')));
    await tester.pumpAndSettle();
    return popped;
  }

  Future<void> tapKey(WidgetTester tester, String key) async {
    await tester.ensureVisible(find.byKey(Key(key)));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(Key(key)));
    await tester.pumpAndSettle();
  }

  testWidgets('the body block shows the pain note and counts skips', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(1200, 2400);
    addTearDown(tester.view.reset);
    await open(tester, const GuidedBlockScreen(block: bodyBlock));
    expect(find.byKey(const Key('guided_draft_label')), findsOneWidget);
    expect(find.text('Mikrofon kapalı'), findsOneWidget);
    await tapKey(tester, 'guided_start');
    expect(find.byKey(const Key('guided_step_posture')), findsOneWidget);
    expect(find.byKey(const Key('guided_pain_note')), findsNothing);
    expect(find.text('0:30'), findsOneWidget);

    // The timer is a suggestion: it counts down and stops at zero.
    await tester.tap(find.byKey(const Key('guided_timer')));
    await tester.pump(const Duration(seconds: 3));
    expect(find.text('0:27'), findsOneWidget);
    await tester.pump(const Duration(seconds: 30));
    expect(find.text('0:00'), findsOneWidget);
    expect(find.text('Süreyi başlat'), findsOneWidget);

    await tapKey(tester, 'guided_next');
    expect(find.byKey(const Key('guided_step_loosen')), findsOneWidget);
    expect(find.byKey(const Key('guided_pain_note')), findsOneWidget);
    await tapKey(tester, 'guided_skip');
    expect(find.byKey(const Key('guided_step_face')), findsOneWidget);
    await tapKey(tester, 'guided_next');
    expect(find.byKey(const Key('guided_finished')), findsOneWidget);
    // No claim that the voice is ready: nothing was measured.
    expect(find.text('1 adımı atladın. Ölçüm yapılmadı.'), findsOneWidget);
    expect(find.textContaining('ısındı'), findsNothing);
  });

  testWidgets('the cool-down self-check stays a self-assessment', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(1200, 2400);
    addTearDown(tester.view.reset);
    await open(tester, const GuidedBlockScreen(block: coolDownBlock));
    await tapKey(tester, 'guided_start');
    for (var i = 0; i < coolDownBlock.steps.length; i++) {
      await tapKey(tester, 'guided_next');
    }
    expect(find.byKey(const Key('guided_self_check')), findsOneWidget);
    String state(int i) =>
        tester.widget<Text>(find.byKey(Key('guided_check_state_$i'))).data!;
    expect(state(0), 'Değerlendirilmedi');
    await tapKey(tester, 'guided_check_0_true');
    expect(state(0), 'Öz değerlendirme');
    expect(state(1), 'Değerlendirilmedi');
    // Tapping the chosen answer again clears it.
    await tapKey(tester, 'guided_check_0_true');
    expect(state(0), 'Değerlendirilmedi');
    expect(find.textContaining('puan'), findsOneWidget);
    await tapKey(tester, 'guided_next');
    expect(
      find.text('Bütün adımlardan geçtin. Ölçüm yapılmadı.'),
      findsOneWidget,
    );
  });

  testWidgets('the 5-minute routine moves on when a block closes', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(1200, 2400);
    addTearDown(tester.view.reset);
    await open(tester, ChoirRoutineScreen(routine: choirRoutines.first));
    expect(find.byKey(const Key('routine_draft_label')), findsOneWidget);
    expect(find.text('1. Beden'), findsOneWidget);
    expect(find.text('2. Nefes'), findsOneWidget);
    expect(find.text('3. Pipet'), findsOneWidget);
    await tapKey(tester, 'routine_next');
    // The first item is the body block, labelled as a routine step.
    expect(find.text('RUTİN 1 / 3'), findsOneWidget);
    await tapKey(tester, 'guided_start');
    for (var i = 0; i < bodyBlock.steps.length; i++) {
      await tapKey(tester, 'guided_next');
    }
    expect(find.text('Rutine dön'), findsOneWidget);
    await tapKey(tester, 'guided_done');
    expect(find.text('Sıradaki: Nefes'), findsOneWidget);
    expect(find.byKey(const Key('routine_finished')), findsNothing);
  });
}
