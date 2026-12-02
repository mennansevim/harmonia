import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:resonia/trainer/ui/particle_intro.dart';

// INTRO-02: the welcome's particle intro loops the words until it is told to
// fly into the logo, then ends on the real icon and wordmark. It never holds
// the screen with reduced motion or when the offscreen drawing is not ready.
void main() {
  const words = ['Dinle', 'Hisset', 'Keşfet', 'Mırıldan'];

  Widget host({
    required ValueNotifier<bool> toLogo,
    required void Function(bool) onRevealed,
    bool reduced = false,
  }) => MaterialApp(
    home: MediaQuery(
      data: MediaQueryData(
        size: const Size(390, 844),
        disableAnimations: reduced,
      ),
      child: Scaffold(
        body: ValueListenableBuilder<bool>(
          valueListenable: toLogo,
          builder: (context, logo, _) =>
              ParticleIntro(words: words, toLogo: logo, onRevealed: onRevealed),
        ),
      ),
    ),
  );

  testWidgets('reduced motion cross-fades the words, then shows the mark', (
    tester,
  ) async {
    final toLogo = ValueNotifier(false);
    addTearDown(toLogo.dispose);
    var revealed = 0;
    await tester.pumpWidget(
      host(
        toLogo: toLogo,
        reduced: true,
        onRevealed: (played) => revealed += played ? 10 : 1,
      ),
    );
    await tester.pump();
    expect(find.text('Dinle'), findsOneWidget);
    await tester.pump(const Duration(milliseconds: 2500));
    await tester.pump(const Duration(milliseconds: 500));
    expect(find.text('Hisset'), findsOneWidget);
    expect(find.byKey(const Key('intro_wordmark')), findsNothing);

    toLogo.value = true;
    await tester.pump();
    await tester.pump();
    expect(find.byKey(const Key('intro_icon')), findsOneWidget);
    expect(find.byKey(const Key('intro_wordmark')), findsOneWidget);
    expect(revealed, 1);
    // No word timer is left running.
    await tester.pump(const Duration(seconds: 5));
    expect(find.byKey(const Key('intro_word')), findsNothing);
  });

  testWidgets('before the drawing is ready the logo still shows at once', (
    tester,
  ) async {
    final toLogo = ValueNotifier(false);
    addTearDown(toLogo.dispose);
    var revealed = 0;
    await tester.pumpWidget(
      host(toLogo: toLogo, onRevealed: (played) => revealed += played ? 10 : 1),
    );
    await tester.pump(const Duration(seconds: 3));
    expect(find.byKey(const Key('intro_wordmark')), findsNothing);
    expect(revealed, 0, reason: 'the words wait for the button');

    toLogo.value = true;
    await tester.pump();
    await tester.pump();
    expect(find.byKey(const Key('intro_wordmark')), findsOneWidget);
    expect(revealed, 1);
  });

  testWidgets('loops the words, then the dots fly into the mark', (
    tester,
  ) async {
    final toLogo = ValueNotifier(false);
    addTearDown(toLogo.dispose);
    var revealed = 0;
    await tester.pumpWidget(
      host(toLogo: toLogo, onRevealed: (played) => revealed += played ? 10 : 1),
    );
    await tester.pump();
    // Let the real offscreen drawing finish: each await resumes on a pump.
    for (var i = 0; i < 60; i++) {
      await tester.runAsync(
        () => Future<void>.delayed(const Duration(milliseconds: 10)),
      );
      await tester.pump();
    }
    // Well past one word: still looping, no mark yet.
    for (var i = 0; i < 12; i++) {
      await tester.pump(const Duration(milliseconds: 500));
    }
    expect(revealed, 0, reason: 'the words loop until the button');
    expect(find.byKey(const Key('intro_wordmark')), findsNothing);
    expect(find.byType(CustomPaint), findsWidgets);

    toLogo.value = true;
    for (var i = 0; i < 12; i++) {
      await tester.pump(const Duration(milliseconds: 100));
    }
    expect(revealed, 0, reason: 'the dots are still flying');
    for (var i = 0; i < 20; i++) {
      await tester.pump(const Duration(milliseconds: 100));
    }
    expect(find.byKey(const Key('intro_wordmark')), findsOneWidget);
    expect(revealed, 10, reason: 'revealed once, after the dots flew');
  });
}
