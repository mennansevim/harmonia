import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:resonia/application/result_history.dart';
import 'package:resonia/infrastructure/audio/tone_clip.dart';
import 'package:resonia/trainer/domain/learning_package.dart';
import 'package:resonia/trainer/learn/dictation_pages.dart';
import 'package:resonia/trainer/learn/listen_choice_screen.dart';
import 'package:resonia/trainer/learn/package_flow.dart';

import '../support/fake_clip_player.dart';

/// Page tests run on the plain sine (no recordings to load), so the piano's
/// way into each page is checked here.
void main() {
  tearDown(() {
    packagePlayerOverride = null;
    packageTonesOverride = null;
  });

  Widget page(PackageTaskKind kind, String id) => packageExercise(
    PackageTask(kind, id),
    title: 'x',
    history: InMemoryResultHistory(),
  );

  for (final (kind, id, hasExamples) in [
    (PackageTaskKind.pitchPair, 'draft-perc-highlow-200', true),
    (PackageTaskKind.contour, 'draft-contour-3', true),
    (PackageTaskKind.stepSize, 'draft-step-size-12', true),
    (PackageTaskKind.scaleDegree, 'draft-degree-135', true),
    (PackageTaskKind.scaleChoice, 'draft-scale-major-minor', true),
    (PackageTaskKind.mixed, 'draft-mixed', false),
    (PackageTaskKind.melodicDictation, 'draft-dictation-3', false),
  ]) {
    testWidgets('$id: its sounds come from the given instrument', (
      tester,
    ) async {
      tester.view.physicalSize = const Size(1200, 2400);
      addTearDown(tester.view.reset);
      final player = FakeClipPlayer()..end.complete();
      final asked = <ToneClip>[];
      packagePlayerOverride = () => player;
      packageTonesOverride = (clip) async {
        asked.add(clip);
        return List.filled(1044, 0);
      };
      await tester.pumpWidget(MaterialApp(home: page(kind, id)));
      await tester.pump(const Duration(milliseconds: 500));
      Future<void> tapKey(String key) async {
        await tester.ensureVisible(find.byKey(Key(key)));
        await tester.pump();
        await tester.tap(find.byKey(Key(key)));
        await tester.pump();
        await tester.pump(const Duration(milliseconds: 100));
      }

      if (hasExamples) {
        await tapKey('listen_example_0');
        expect(asked, hasLength(1), reason: 'the example');
        expect(player.calls, ['play']);
        expect(player.lastBytes, 1044);
      }
      await tapKey(
        kind == PackageTaskKind.melodicDictation
            ? 'dictation_listen'
            : 'listen_play',
      );
      expect(asked, hasLength(hasExamples ? 2 : 1), reason: 'the question');
      expect(player.lastBytes, 1044);
      expect(tester.takeException(), isNull);
      await tester.pumpWidget(const SizedBox.shrink());
      await tester.pump(const Duration(seconds: 5));
    });

    test('$id: the app itself hands it the piano', () {
      // A player is made with the page, so only that is faked.
      final widget = page(kind, id);
      expect(switch (widget) {
        ListenChoiceScreen(:final tones) => tones,
        MelodicDictationPage(:final tones) => tones,
        _ => null,
      }, isNotNull);
    });
  }
}
