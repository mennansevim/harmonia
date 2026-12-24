import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:resonia/app/ui/stage_tone.dart';
import 'package:resonia/trainer/domain/music.dart';
import 'package:resonia/trainer/koro/particle_flow.dart';
import 'package:resonia/trainer/koro/pulse_chain.dart';
import 'package:resonia/trainer/prepare/voice_scene.dart';
import 'package:resonia/trainer/ui/jelly_stage.dart';
import 'package:resonia/trainer/ui/range_dial.dart';

/// TEMA-01 T5: the parts the microphone pages share on the plum stage.
Widget _host(
  Widget child, {
  bool reduced = false,
  double scale = 1,
  bool dark = false,
}) => MaterialApp(
  home: MediaQuery(
    data: MediaQueryData(
      size: const Size(390, 844),
      disableAnimations: reduced,
      textScaler: TextScaler.linear(scale),
    ),
    child: StageTheme(
      colors: StageTone.voice.of(dark: dark),
      child: Scaffold(body: SizedBox(width: 390, height: 600, child: child)),
    ),
  ),
);

void main() {
  testWidgets('the listening jelly rests, moves only in its turn, and stops', (
    tester,
  ) async {
    for (final mood in VoiceMood.values) {
      final moves = switch (mood) {
        VoiceMood.ready || VoiceMood.sing || VoiceMood.think => true,
        VoiceMood.rest || VoiceMood.hush || VoiceMood.unmeasured => false,
      };
      await tester.pumpWidget(_host(VoiceScene(mood: mood, levelDb: -15)));
      await tester.pump(const Duration(milliseconds: 300));
      expect(tester.hasRunningAnimations, moves, reason: mood.name);
    }
    await tester.pumpWidget(_host(const VoiceScene(mood: VoiceMood.sing)));
    await tester.pump(const Duration(milliseconds: 300));
    await tester.pumpWidget(_host(const VoiceScene(mood: VoiceMood.rest)));
    await tester.pump();
    expect(tester.binding.hasScheduledFrame, isFalse);
  });

  testWidgets('reduced motion: the level still shows, nothing loops', (
    tester,
  ) async {
    for (final mood in VoiceMood.values) {
      for (final db in [-60.0, -12.0]) {
        await tester.pumpWidget(
          _host(VoiceScene(mood: mood, levelDb: db), reduced: true),
        );
        await tester.pump();
        expect(tester.binding.hasScheduledFrame, isFalse, reason: mood.name);
      }
    }
    expect(tester.takeException(), isNull);
  });

  testWidgets('the level is an indicator and says so', (tester) async {
    await tester.pumpWidget(
      _host(const StageLevel(db: null, note: 'Yalnız gösterge.')),
    );
    expect(find.text('Giriş seviyesi'), findsOneWidget);
    expect(find.text('Yalnız gösterge.'), findsOneWidget);
  });

  testWidgets('held words keep their room until the text is very large', (
    tester,
  ) async {
    late List<String> held;
    Widget probe() => Builder(
      builder: (context) {
        held = heldWords(context, ['a', 'b']);
        return const SizedBox();
      },
    );
    await tester.pumpWidget(_host(probe()));
    expect(held, ['a', 'b']);
    await tester.pumpWidget(_host(probe(), scale: 2));
    expect(held, isEmpty);
  });

  testWidgets('lane, chain and dial draw on the stage in both themes', (
    tester,
  ) async {
    for (final dark in [false, true]) {
      for (final mark in ChainMark.values) {
        await tester.pumpWidget(
          _host(
            dark: dark,
            Column(
              children: [
                const Expanded(
                  child: ParticleFlow(
                    target: 57,
                    notation: NoteNotation.letter,
                    pitchMidi: 58.2,
                    pitchSerial: 1,
                    levelDb: -15,
                    listening: true,
                    flash: 1,
                    height: double.infinity,
                  ),
                ),
                PulseChain(
                  low: 50,
                  high: 64,
                  start: 57,
                  marks: {57: ChainMark.matched, 58: mark},
                  attempts: 2,
                  notation: NoteNotation.letter,
                  target: 58,
                  phase: ChainPhase.feedback,
                  result: mark,
                ),
                const RangeDial(
                  low: 53,
                  high: 69,
                  notation: NoteNotation.letter,
                  size: 180,
                  staged: true,
                ),
              ],
            ),
          ),
        );
        await tester.pump(const Duration(milliseconds: 100));
        await tester.pump(const Duration(milliseconds: 100));
        expect(tester.takeException(), isNull);
        // The lane fills the room it is given.
        expect(
          tester.getSize(find.byKey(const Key('particle_flow'))).height,
          greaterThan(250),
        );
      }
    }
  });
}
