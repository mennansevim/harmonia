import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:resonia/trainer/app/scope.dart';
import 'package:resonia/trainer/audio/trainer_audio.dart';
import 'package:resonia/trainer/domain/music.dart';
import 'package:resonia/trainer/prepare/warm_up_screen.dart';

import 'trainer_app_test.dart' show memoryStore;

void main() {
  group('warm-up placement', () {
    final ranges = <(int, int)>[
      for (final p in VoicePart.values) (p.low, p.high),
      (53, 69),
      (55, 64),
      (50, 62),
    ];
    for (final pattern in warmUpPatterns) {
      for (final range in ranges) {
        test('${pattern.id} stays inside $range', () {
          final (low, high) = range;
          final repeats = warmUpRepeats(pattern, range);
          final start = warmUpStart(pattern, range);
          final spec = warmUpSpec(pattern, start, repeats: repeats);
          final notes = [for (final e in spec.events) e.midiNotes.single];
          expect(notes.length, pattern.steps.length * repeats);
          expect(repeats, inInclusiveRange(1, pattern.repeats));
          if (high - low - 4 >= pattern.span + pattern.repeats - 1) {
            expect(repeats, pattern.repeats);
            expect(notes.reduce((a, b) => a < b ? a : b), low + 2);
            expect(notes.reduce((a, b) => a > b ? a : b), lessThan(high - 1));
          } else {
            expect(notes.reduce((a, b) => a < b ? a : b), greaterThan(low - 1));
            expect(notes.reduce((a, b) => a > b ? a : b), lessThan(high + 1));
          }
        });
      }
    }

    test('each repeat starts a semitone higher', () {
      final p = warmUpPatterns.first;
      final spec = warmUpSpec(p, 60, repeats: 3);
      final firsts = [
        for (var r = 0; r < 3; r++) spec.events[r * p.steps.length],
      ];
      expect(
        [for (final e in firsts) e.midiNotes.single],
        [60 + p.steps.first, 61 + p.steps.first, 62 + p.steps.first],
      );
      expect(firsts[1].startSeconds, greaterThan(firsts[0].startSeconds));
    });
  });

  testWidgets('plays in the learner range, stops on leave, says draft', (
    tester,
  ) async {
    final store = memoryStore({'koroRange': '48-67'});
    await store.load();
    final audio = TrainerAudio.silent();
    await tester.pumpWidget(
      TrainerScope(
        store: store,
        audio: audio,
        liveAudio: false,
        child: MaterialApp(
          home: Builder(
            builder: (context) => TextButton(
              onPressed: () => Navigator.of(context).push(
                MaterialPageRoute<void>(builder: (_) => const WarmUpScreen()),
              ),
              child: const Text('go'),
            ),
          ),
        ),
      ),
    );
    await tester.tap(find.text('go'));
    await tester.pumpAndSettle();
    expect(find.byKey(const Key('exercise_header_title')), findsOneWidget);
    expect(find.byKey(const Key('warmup_draft_label')), findsOneWidget);
    expect(find.text('Mikrofon kapalı'), findsOneWidget);
    expect(find.byKey(const Key('warmup_disclaimer')), findsOneWidget);
    await tester.tap(find.byKey(const Key('warmup_start')));
    await tester.pumpAndSettle();
    expect(find.byKey(const Key('warmup_syllable')), findsOneWidget);
    final id = warmUpPatterns.first.id;
    await tester.tap(find.byKey(Key('warmup_play_$id')));
    await tester.pump();
    expect(audio.playing.value, isTrue);
    expect(find.byKey(Key('warmup_stop_$id')), findsOneWidget);

    await tester.tap(find.byKey(const Key('exercise_info')));
    await tester.pumpAndSettle();
    expect(audio.playing.value, isFalse);
    expect(find.byKey(const Key('exercise_info_sheet')), findsOneWidget);
    expect(find.textContaining('kayıt, ölçüm, puan'), findsOneWidget);
    Navigator.of(
      tester.element(find.byKey(const Key('exercise_info_sheet'))),
    ).pop();
    await tester.pumpAndSettle();

    await tester.tap(find.byKey(Key('warmup_play_$id')));
    await tester.pump();
    expect(audio.playing.value, isTrue);
    Navigator.of(tester.element(find.byType(WarmUpScreen))).pop();
    await tester.pumpAndSettle();
    expect(audio.playing.value, isFalse);
    await tester.pump(const Duration(seconds: 30));
  });

  testWidgets('walks overview → each step → finish', (tester) async {
    final store = memoryStore({'koroRange': '48-67'});
    await store.load();
    final audio = TrainerAudio.silent();
    await tester.pumpWidget(
      TrainerScope(
        store: store,
        audio: audio,
        liveAudio: false,
        child: const MaterialApp(home: WarmUpScreen()),
      ),
    );
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('warmup_start')));
    await tester.pumpAndSettle();
    final first = warmUpPatterns.first;
    await tester.tap(find.byKey(Key('warmup_play_${first.id}')));
    await tester.pump();
    expect(audio.playing.value, isTrue);
    // Let the whole guide play: next becomes the main action.
    await tester.pump(const Duration(seconds: 30));
    await tester.pumpAndSettle();
    expect(find.byKey(const Key('warmup_next')), findsOneWidget);
    await tester.tap(find.byKey(const Key('warmup_next')));
    await tester.pumpAndSettle();
    expect(find.text(warmUpPatterns[1].title), findsOneWidget);
    for (var i = 1; i < warmUpPatterns.length; i++) {
      await tester.tap(find.byKey(const Key('warmup_skip')));
      await tester.pumpAndSettle();
    }
    expect(find.byKey(const Key('warmup_finished')), findsOneWidget);
    await tester.tap(find.byKey(const Key('warmup_again')));
    await tester.pumpAndSettle();
    expect(find.text(warmUpPatterns.first.title), findsOneWidget);
  });

  test('note index follows the guide timing', () {
    final p = warmUpPatterns.first;
    final spec = warmUpSpec(p, 60, repeats: 2);
    expect(warmUpNoteAt(spec, -0.1), isNull);
    expect(warmUpNoteAt(spec, 0), 0);
    expect(warmUpNoteAt(spec, spec.events[3].startSeconds + 0.01), 3);
    expect(
      warmUpNoteAt(spec, spec.events[p.steps.length].startSeconds),
      p.steps.length,
    );
    expect(warmUpNoteAt(spec, spec.durationSeconds + 1), isNull);
  });
}
