import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:resonia/application/result_history.dart';
import 'package:resonia/domain/content/rhythm_patterns.dart';
import 'package:resonia/domain/content/rhythm_concepts.dart';
import 'package:resonia/domain/audio/rhythm_reference_clock.dart';
import 'package:resonia/features/learning/micro_lesson_screen.dart';
import 'package:resonia/features/rhythm_imitation/rhythm_imitation_screen.dart';
import 'package:resonia/infrastructure/audio/click_track.dart';
import 'package:resonia/trainer/ui/kit.dart';

import '../support/fake_clip_player.dart';

void main() {
  testWidgets('aksak prefix plays in package practice, not in checks', (
    tester,
  ) async {
    final pattern = rhythmConceptPatterns.singleWhere(
      (p) => p.exercise.exercise.id == 'concept-aksak-7-8',
    );
    final protocol = pattern.exercise.protocol;
    final onsets = RhythmReferenceClock.onsetsMs(protocol)!;
    for (final inCheck in [false, true]) {
      final player = FakeClipPlayer();
      await tester.pumpWidget(
        MaterialApp(
          home: RhythmImitationScreen(
            key: ValueKey(inCheck),
            patterns: [pattern],
            player: player,
            packageStep: true,
            inCheck: inCheck,
          ),
        ),
      );
      final listen = find.byKey(const Key('rhythm_listen'));
      await tester.ensureVisible(listen);
      await tester.tap(listen);
      await tester.pump();
      final track = inCheck
          ? renderClickTrack(onsets)
          : renderGroupedRhythmPreview(
              onsets,
              groups: [2, 2, 3],
              eighthBpm: protocol.tempoBpm,
            );
      expect(player.lastBytes, track.encode().length);
      player.end.complete();
      await tester.pumpAndSettle();
    }
  });

  testWidgets('listen → tap with engine timestamps → explained timeline', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(320, 900);
    tester.view.devicePixelRatio = 1;
    tester.platformDispatcher.textScaleFactorTestValue = 1.8;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
    final player = FakeClipPlayer();
    await tester.pumpWidget(
      MaterialApp(home: RhythmImitationScreen(player: player)),
    );
    await tester.scrollUntilVisible(
      find.byKey(const Key('rhythm_draft_label')),
      100,
    );
    expect(find.textContaining('eğitimci onayı bekliyor'), findsOneWidget);
    await tester.scrollUntilVisible(
      find.byKey(const Key('rhythm_listen')),
      100,
    );
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('rhythm_listen')));
    await tester.pump();
    expect(find.text('Dinle… (dokunuşlar değerlendirilmez)'), findsOneWidget);
    expect(player.lastBytes, greaterThan(44));
    player.end.complete();
    await tester.pump();
    await tester.scrollUntilVisible(
      find.byKey(const Key('rhythm_tap_pad')),
      100,
    );
    await tester.pumpAndSettle();
    final pad = tester.getCenter(find.byKey(const Key('rhythm_tap_pad')));
    // One missing beat: taps at 0, 750, 2250 ms (reference 0/750/1500/2250).
    for (final ms in [0, 750, 2250]) {
      final g = await tester.createGesture();
      await g.down(pad, timeStamp: Duration(milliseconds: 10000 + ms));
      await g.up(timeStamp: Duration(milliseconds: 10050 + ms));
      await tester.pump();
    }
    expect(find.textContaining('3/4 vuruş.'), findsOneWidget);
    expect(find.byKey(const Key('rhythm_finish')), findsOneWidget);
    await tester.pump(const Duration(seconds: 3));
    await tester.pumpAndSettle();
    await tester.scrollUntilVisible(
      find.byKey(const Key('rhythm_result_summary')),
      100,
    );
    expect(
      find.text('4 vuruşun 3 tanesi eşleşti (ilki başlangıç), 1 eksik.'),
      findsOneWidget,
    );
    // The result replaces the tap pad; the beat track shows the answer and
    // the alignment graph and per-beat chips live in details.
    expect(find.byKey(const Key('rhythm_tap_pad')), findsNothing);
    expect(find.byKey(const Key('rhythm_listen')), findsNothing);
    expect(find.byKey(const Key('rhythm_track')), findsOneWidget);
    expect(find.text('Henüz tam değil'), findsOneWidget);
    expect(find.byKey(const Key('rhythm_alignment')), findsNothing);
    expect(find.text('Başlangıç'), findsNothing);
    expect(find.byKey(const Key('rhythm_retry')), findsOneWidget);
    await tester.scrollUntilVisible(
      find.byKey(const Key('rhythm_details')),
      100,
    );
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('rhythm_details')));
    await tester.pumpAndSettle();
    expect(find.byKey(const Key('rhythm_alignment')), findsOneWidget);
    expect(find.text('Başlangıç'), findsOneWidget);
    expect(find.text('Eksik'), findsOneWidget);
    expect(find.text('Doğru!'), findsNothing);
    final playsBeforeLesson = player.calls.length;
    await tester.scrollUntilVisible(
      find.byKey(const Key('rhythm_concept_review')),
      100,
    );
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('rhythm_concept_review')));
    await tester.pumpAndSettle();
    expect(find.byType(MicroLessonScreen), findsOneWidget);
    expect(find.text('Hedef boyutu: Üretim'), findsOneWidget);
    expect(player.calls.length, playsBeforeLesson);
    await tester.tap(find.byKey(const Key('lesson_close')));
    await tester.pumpAndSettle();
    await tester.scrollUntilVisible(
      find.byKey(const Key('rhythm_start_guided')),
      100,
    );
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('rhythm_start_guided')));
    await tester.pumpAndSettle();
    expect(find.byKey(const Key('rhythm_guided_label')), findsOneWidget);
    expect(find.text('Zor bölümü dinle, sonra tekrar et'), findsOneWidget);
    expect(find.byKey(const Key('rhythm_exit_guided')), findsNothing);
    expect(tester.takeException(), isNull);
    await tester.pumpWidget(const SizedBox());
    await tester.pumpAndSettle();
  });

  testWidgets('result shows one next step; preselected pattern from id', (
    tester,
  ) async {
    final player = FakeClipPlayer();
    final history = InMemoryResultHistory();
    await tester.pumpWidget(
      MaterialApp(
        home: RhythmImitationScreen(
          player: player,
          history: history,
          initialPatternId: draftRhythmPatterns[1].exercise.exercise.id,
        ),
      ),
    );
    expect(
      find.descendant(
        of: find.byKey(const Key('rhythm_level_picker')),
        matching: find.text(draftRhythmPatterns[1].title),
      ),
      findsOneWidget,
    );
    await tester.scrollUntilVisible(
      find.byKey(const Key('rhythm_listen')),
      100,
    );
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('rhythm_listen')));
    await tester.pump();
    player.end.complete();
    await tester.pump();
    await tester.scrollUntilVisible(
      find.byKey(const Key('rhythm_tap_pad')),
      100,
    );
    await tester.pumpAndSettle();
    final pad = tester.getCenter(find.byKey(const Key('rhythm_tap_pad')));
    for (final ms in [0, 750]) {
      final g = await tester.createGesture();
      await g.down(pad, timeStamp: Duration(milliseconds: 5000 + ms));
      await g.up(timeStamp: Duration(milliseconds: 5050 + ms));
      await tester.pump();
    }
    await tester.pump(const Duration(seconds: 3));
    await tester.pumpAndSettle();
    await tester.scrollUntilVisible(
      find.byKey(const Key('rhythm_next_step')),
      100,
    );
    expect(find.textContaining('Aynı deseni tekrar et'), findsOneWidget);
    expect(find.textContaining('vuruş eksikti'), findsOneWidget);
    expect((await history.load()), hasLength(1));
    await tester.scrollUntilVisible(
      find.byKey(const Key('rhythm_apply_next')),
      100,
    );
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('rhythm_apply_next')));
    await tester.pumpAndSettle();
    expect(find.byKey(const Key('rhythm_next_step')), findsNothing);
    await tester.pumpWidget(const SizedBox());
    await tester.pumpAndSettle();
  });

  testWidgets('targeted repeat ends with one primary action, no repeats', (
    tester,
  ) async {
    final player = FakeClipPlayer();
    await tester.pumpWidget(
      MaterialApp(home: RhythmImitationScreen(player: player)),
    );
    Future<void> answer(List<int> ms, int base) async {
      await tester.scrollUntilVisible(
        find.byKey(const Key('rhythm_listen')),
        100,
      );
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(const Key('rhythm_listen')));
      await tester.pump();
      player.end.complete();
      await tester.pump();
      await tester.scrollUntilVisible(
        find.byKey(const Key('rhythm_tap_pad')),
        100,
      );
      await tester.pumpAndSettle();
      final pad = tester.getCenter(find.byKey(const Key('rhythm_tap_pad')));
      for (final t in ms) {
        final g = await tester.createGesture();
        await g.down(pad, timeStamp: Duration(milliseconds: base + t));
        await g.up(timeStamp: Duration(milliseconds: base + t + 40));
        await tester.pump();
      }
      await tester.pump(const Duration(seconds: 3));
      await tester.pumpAndSettle();
    }

    await answer([0, 750, 2250], 10000);
    await tester.scrollUntilVisible(
      find.byKey(const Key('rhythm_start_guided')),
      100,
    );
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('rhythm_start_guided')));
    await tester.pumpAndSettle();
    player.end = Completer();
    // Excerpt 0/750/1500 ms, answered slightly late.
    await answer([0, 800, 1560], 20000);
    expect(find.text('Hedefli tekrar bitti — puanlanmadı.'), findsOneWidget);
    expect(find.textContaining('Hedefli tekrar —'), findsNothing);
    expect(find.byKey(const Key('rhythm_alignment_snap')), findsNothing);
    expect(find.byKey(const Key('rhythm_details')), findsNothing);
    expect(find.byKey(const Key('rhythm_beat_chips')), findsNothing);
    expect(find.byKey(const Key('rhythm_tap_pad')), findsNothing);
    await tester.scrollUntilVisible(
      find.byKey(const Key('rhythm_next_pattern')),
      100,
    );
    await tester.pumpAndSettle();
    expect(find.byKey(const Key('rhythm_exit_guided')), findsOneWidget);
    expect(find.byType(BigButton), findsOneWidget);
    await tester.tap(find.byKey(const Key('rhythm_next_pattern')));
    await tester.pumpAndSettle();
    expect(find.byKey(const Key('rhythm_guided_label')), findsNothing);
    expect(
      find.descendant(
        of: find.byKey(const Key('rhythm_level_picker')),
        matching: find.text(draftRhythmPatterns[1].title),
      ),
      findsOneWidget,
    );
    await tester.pumpWidget(const SizedBox());
    await tester.pumpAndSettle();
  });

  testWidgets('ladder: a pass offers the next level and starts it; blind '
      'levels hide the dots', (tester) async {
    tester.view.physicalSize = const Size(390, 1400);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    final player = FakeClipPlayer();
    final passed = <int>[];
    await tester.pumpWidget(
      MaterialApp(
        home: RhythmImitationScreen(
          player: player,
          passPercent: 80,
          onLevelPassed: passed.add,
        ),
      ),
    );
    expect(find.textContaining('Seviye 1/20'), findsOneWidget);
    expect(find.byKey(const Key('rhythm_track')), findsOneWidget);
    await tester.tap(find.byKey(const Key('rhythm_listen')));
    await tester.pump();
    player.end.complete();
    await tester.pump();
    final pad = tester.getCenter(find.byKey(const Key('rhythm_tap_pad')));
    for (final ms in [0, 750, 1500, 2250]) {
      final g = await tester.createGesture();
      await g.down(pad, timeStamp: Duration(milliseconds: 10000 + ms));
      await g.up(timeStamp: Duration(milliseconds: 10050 + ms));
      await tester.pump();
    }
    await tester.pump(const Duration(seconds: 3));
    await tester.pumpAndSettle();
    expect(passed, [0]);
    expect(find.text('Ritmi yakaladın'), findsOneWidget);
    expect(find.textContaining('%100 kadarını yakaladın'), findsOneWidget);
    expect(find.byKey(const Key('rhythm_retry')), findsNothing);
    player.end = Completer();
    await tester.tap(find.byKey(const Key('rhythm_next_level')));
    await tester.pump();
    expect(find.textContaining('Seviye 2/20'), findsOneWidget);
    expect(find.text('Dinle… (dokunuşlar değerlendirilmez)'), findsOneWidget);
    player.end.complete();
    await tester.pump();

    await tester.pumpWidget(
      MaterialApp(
        home: RhythmImitationScreen(
          key: UniqueKey(),
          player: FakeClipPlayer(),
          passPercent: 80,
          initialPatternId: rhythmLadderPatterns.last.exercise.exercise.id,
        ),
      ),
    );
    expect(find.textContaining('Seviye 20/20'), findsOneWidget);
    expect(find.byKey(const Key('rhythm_blind')), findsOneWidget);
    expect(find.byKey(const Key('rhythm_track')), findsNothing);
  });

  for (final inCheck in [true, false]) {
    testWidgets(
      'a finished package ${inCheck ? 'check part' : 'step'} offers "Devam et"',
      (tester) async {
        final player = FakeClipPlayer();
        final history = InMemoryResultHistory();
        Object? popped;
        await tester.pumpWidget(
          MaterialApp(
            home: Builder(
              builder: (context) => TextButton(
                onPressed: () async =>
                    popped = await Navigator.of(context).push<Object?>(
                      MaterialPageRoute(
                        builder: (_) => RhythmImitationScreen(
                          player: player,
                          history: history,
                          patterns: [draftRhythmPatterns.first],
                          packageStep: true,
                          inCheck: inCheck,
                        ),
                      ),
                    ),
                child: const Text('open'),
              ),
            ),
          ),
        );
        await tester.tap(find.text('open'));
        await tester.pumpAndSettle();
        await tester.tap(find.byKey(const Key('rhythm_listen')));
        await tester.pump();
        player.end.complete();
        await tester.pumpAndSettle();
        final pad = tester.getCenter(find.byKey(const Key('rhythm_tap_pad')));
        for (final ms in [0, 750, 1500, 2250]) {
          final g = await tester.createGesture();
          await g.down(pad, timeStamp: Duration(milliseconds: 10000 + ms));
          await g.up(timeStamp: Duration(milliseconds: 10050 + ms));
          await tester.pump();
        }
        await tester.pump(const Duration(seconds: 3));
        await tester.pumpAndSettle();

        expect(find.text('Ritmi yakaladın'), findsOneWidget);
        expect(find.byKey(const Key('rhythm_step_done')), findsOneWidget);
        // A check counts its first valid round; practice may repeat quietly.
        expect(
          find.byKey(const Key('rhythm_retry')),
          inCheck ? findsNothing : findsOneWidget,
        );
        expect(find.byKey(const Key('rhythm_next_step')), findsNothing);
        await tester.tap(find.byKey(const Key('rhythm_step_done')));
        await tester.pumpAndSettle();
        expect(popped, isTrue);
        expect(await history.load(), hasLength(1));
      },
    );
  }
}
