import 'dart:async';

import 'package:flutter_test/flutter_test.dart';
import 'package:resonia/application/rhythm_imitation_controller.dart';
import 'package:resonia/domain/audio/rhythm_reference_clock.dart';
import 'package:resonia/domain/content/rhythm_patterns.dart';

import '../support/fake_clip_player.dart';

Future<void> _flush() => Future<void>.delayed(Duration.zero);

void main() {
  late FakeClipPlayer player;
  final passedLevels = <int>[];

  RhythmImitationController build({int bar = 80, int start = 0}) {
    passedLevels.clear();
    final c = RhythmImitationController(
      player: player = FakeClipPlayer(),
      renderReference: (ms) => List.filled(ms.length, 1),
      initialPattern: rhythmLadderPatterns[start],
      catalog: rhythmLadderPatterns,
      idleTimeout: const Duration(milliseconds: 20),
      ladderPassPercent: bar,
      onLevelPassed: passedLevels.add,
    );
    addTearDown(c.dispose);
    return c;
  }

  Future<void> listen(RhythmImitationController c) async {
    final run = c.listen();
    await _flush();
    player.end.complete();
    await run;
    player.end = Completer();
  }

  Future<void> play(RhythmImitationController c, {int skip = 0}) async {
    final onsets = RhythmReferenceClock.onsetsMs(c.pattern.exercise.protocol)!;
    // Leave out [skip] beats from the middle; first and last stay.
    final kept = [
      for (final (i, o) in onsets.indexed)
        if (i == 0 || i > skip) o,
    ];
    for (final o in kept) {
      c.registerTap(Duration(milliseconds: 1000 + o));
    }
    await c.finish();
  }

  test('one passing attempt opens the next level and starts it', () async {
    final c = build();
    await listen(c);
    await play(c);
    expect(c.passed, isTrue);
    expect(passedLevels, [0]);
    expect(c.nextStep, isNull, reason: 'no two-clean-attempts rule here');
    final next = c.advanceAndListen();
    await _flush();
    expect(c.pattern, rhythmLadderPatterns[1]);
    expect(c.phase, RhythmImitationPhase.listening);
    player.end.complete();
    await next;
  });

  test('below the bar the level stays; the last level has no next', () async {
    final c = build();
    await listen(c);
    await play(c, skip: 1); // 3 of 4 = 75 %
    expect(c.outcome!.caughtRatio, closeTo(0.75, 1e-9));
    expect(c.passed, isFalse);
    expect(passedLevels, isEmpty);

    final last = build(start: rhythmLadderPatterns.length - 1);
    await listen(last);
    await play(last);
    expect(last.passed, isTrue);
    expect(last.followingPattern, isNull);
    await last.advanceAndListen();
    expect(last.phase, RhythmImitationPhase.finished);
  });

  test('blind levels pass ten points lower, never under sixty', () async {
    final c = build(bar: 100, start: rhythmLadderPatterns.length - 1);
    expect(c.pattern.showsBeats, isFalse);
    expect(c.passPercent, 90);
    expect(build(bar: 60, start: 12).passPercent, 60);
    expect(build(bar: 100).passPercent, 100);
    final blind = build(bar: 100, start: rhythmLadderPatterns.length - 1);
    await listen(blind);
    await play(blind, skip: 1); // 15 of 16 = 94 %
    expect(blind.passed, isTrue);
  });

  test('without ladder mode nothing passes by percent', () async {
    final c = RhythmImitationController(
      player: player = FakeClipPlayer(),
      renderReference: (ms) => List.filled(ms.length, 1),
      initialPattern: draftRhythmPatterns.first,
      idleTimeout: const Duration(milliseconds: 20),
    );
    addTearDown(c.dispose);
    await listen(c);
    await play(c);
    expect(c.isLadder, isFalse);
    expect(c.passed, isFalse);
  });
}
