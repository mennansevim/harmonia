import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:resonia/trainer/app/launch_splash.dart';
import 'package:resonia/trainer/content/did_you_know.dart';

void main() {
  test('there are plenty of distinct facts and no immediate repeat', () {
    expect(didYouKnowFacts.length, greaterThanOrEqualTo(24));
    expect({
      for (final f in didYouKnowFacts) f.text,
    }, hasLength(didYouKnowFacts.length));
    final random = math.Random(3);
    var last = pickDidYouKnow(random);
    for (var i = 0; i < 100; i++) {
      final next = pickDidYouKnow(random, after: last);
      expect(identical(next, last), isFalse);
      last = next;
    }
  });

  testWidgets('shows one fact, then ends by itself; a tap skips it', (
    tester,
  ) async {
    var done = 0;
    await tester.pumpWidget(
      MaterialApp(home: LaunchSplash(onDone: () => done++)),
    );
    expect(find.text('Biliyor muydunuz?'), findsOneWidget);
    final shown = tester
        .widget<Text>(find.byKey(const Key('launch_fact')))
        .data;
    expect(didYouKnowFacts.map((f) => f.text), contains(shown));
    await tester.pump(const Duration(seconds: 1));
    expect(done, 0);
    // The clock starts after the first frame, so the end comes one frame
    // later than [LaunchSplash.duration].
    await tester.pump(const Duration(seconds: 2));
    expect(done, 0);
    await tester.pump(const Duration(seconds: 1));
    expect(done, 1);

    await tester.pumpWidget(
      MaterialApp(
        home: LaunchSplash(key: UniqueKey(), onDone: () => done++),
      ),
    );
    await tester.tap(find.byKey(const Key('launch_splash')));
    await tester.pump(const Duration(seconds: 4));
    expect(done, 2, reason: 'a skipped splash reports once');
  });

  testWidgets('reduced motion shows the bird, wordmark and fact at rest', (
    tester,
  ) async {
    await tester.pumpWidget(
      MaterialApp(
        home: MediaQuery(
          data: const MediaQueryData(disableAnimations: true),
          child: LaunchSplash(onDone: () {}),
        ),
      ),
    );
    await tester.pump();
    expect(find.text('vocalart.', findRichText: true), findsOneWidget);
    final fact = find.byKey(const Key('launch_fact'));
    expect(fact, findsOneWidget);
    final opacity = tester.widget<Opacity>(
      find.ancestor(of: fact, matching: find.byType(Opacity)).first,
    );
    expect(opacity.opacity, 1);
    await tester.pump(const Duration(seconds: 3));
  });
}
