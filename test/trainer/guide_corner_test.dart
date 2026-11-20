// The guide bird (a sky-blue canary) is not on screen until it has something
// to say; then it comes up in the corner of the home shell, whistling.
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:resonia/trainer/app/scope.dart';
import 'package:resonia/trainer/audio/ui_sounds.dart';
import 'package:resonia/trainer/home/home_shell.dart';
import 'package:resonia/trainer/ui/guide_corner.dart';
import 'package:resonia/trainer/ui/mascot_catalog.dart';

import 'trainer_app_test.dart' show app, memoryStore, settle;

const _streakLine = '1 günlük serin sürüyor. Bugün kısa bir çalışma onu korur.';

List<String> _cues(WidgetTester tester) =>
    TrainerScope.read(tester.element(find.byType(HomeShell))).audio.ui.log;

Map<String, Object?> _home({bool practisedYesterday = false}) => {
  'onboardingDone': true,
  'setupDone': true,
  if (practisedYesterday)
    'days': {
      // memoryStore's clock is 2026-10-29.
      '2026-10-28': {'q': 8, 'c': 6, 's': 1},
    },
};

Finder get _guideBird => find.descendant(
  of: find.byType(GuideCorner),
  matching: find.byType(MascotView),
);

void main() {
  setUp(() {
    final binding = TestWidgetsFlutterBinding.ensureInitialized();
    binding.platformDispatcher.views.first.physicalSize = const Size(
      1170,
      2532,
    );
    binding.platformDispatcher.views.first.devicePixelRatio = 3;
  });

  test('the whistle slides in pitch and is a single pure voice', () {
    for (final cue in [UiCue.hello, UiCue.whistle, UiCue.peep]) {
      expect(cue.timbre, UiTimbre.whistle, reason: cue.id);
      expect(cue.blips.every((b) => b.toMidi != null), isTrue, reason: cue.id);
    }
    expect(UiCue.tap.timbre, UiTimbre.mallet);
    // The slide really moves the pitch: more zero crossings in the second
    // half of a rising peep than in the first.
    final wav = const UiCueRenderer().render(UiCue.peep);
    final body = wav.samples.sublist(0, (0.12 * wav.sampleRateHz).round());
    int crossings(List<double> s) {
      var n = 0;
      for (var i = 1; i < s.length; i++) {
        if ((s[i - 1] < 0) != (s[i] < 0)) n++;
      }
      return n;
    }

    final half = body.length ~/ 2;
    expect(
      crossings(body.sublist(half)),
      greaterThan(crossings(body.sublist(0, half))),
    );
  });

  testWidgets('with nothing to say the bird is not on screen', (tester) async {
    final store = memoryStore(_home());
    await store.load();
    await tester.pumpWidget(app(store));
    await settle(tester);

    expect(find.byType(GuideCorner), findsOneWidget);
    expect(_guideBird, findsNothing);
    expect(find.byKey(const Key('guide_corner')), findsNothing);
    expect(find.byKey(const Key('guide_corner_bubble')), findsNothing);
    expect(_cues(tester), isEmpty);
  });

  testWidgets('a streak to keep: the bird comes up once, silently, then '
      'leaves the screen', (tester) async {
    final store = memoryStore(_home(practisedYesterday: true));
    await store.load();
    expect(store.streak, 1);
    await tester.pumpWidget(app(store));
    await settle(tester);

    expect(find.text(_streakLine), findsOneWidget);
    expect(_guideBird, findsOneWidget);
    expect(_cues(tester), isNot(contains('whistle')));

    await settle(tester, GuideCorner.stay.inMilliseconds + 600);
    expect(find.text(_streakLine), findsNothing);
    expect(_guideBird, findsNothing);

    // The same fact is not announced again when the shell rebuilds.
    store.notifyListeners();
    await settle(tester);
    expect(_guideBird, findsNothing);
    expect(_cues(tester), isNot(contains('whistle')));
  });

  testWidgets('a tap on the bird or its bubble sends it away at once', (
    tester,
  ) async {
    for (final key in ['guide_corner', 'guide_corner_bubble']) {
      final store = memoryStore(_home(practisedYesterday: true));
      await store.load();
      await tester.pumpWidget(app(store));
      await settle(tester);
      expect(_guideBird, findsOneWidget, reason: key);
      await tester.tap(find.byKey(Key(key)));
      await settle(tester);
      expect(_guideBird, findsNothing, reason: key);
      await tester.pumpWidget(const SizedBox());
    }
  });

  testWidgets(
    'mascot off: the line still shows, with no bird or its tap area',
    (tester) async {
      final store = memoryStore(_home(practisedYesterday: true));
      await store.load();
      store.showMascot = false;
      await tester.pumpWidget(app(store));
      await settle(tester);
      expect(find.text(_streakLine), findsOneWidget);
      expect(_guideBird, findsNothing);
      expect(find.byKey(const Key('guide_corner')), findsNothing);
      await tester.tap(find.byKey(const Key('guide_corner_bubble')));
      await settle(tester);
      expect(find.text(_streakLine), findsNothing);
    },
  );

  testWidgets('interface sounds off: the bird speaks without a whistle', (
    tester,
  ) async {
    final store = memoryStore(_home(practisedYesterday: true));
    await store.load();
    store.uiSounds = false;
    await tester.pumpWidget(app(store));
    await settle(tester);
    expect(find.text(_streakLine), findsOneWidget);
    expect(_cues(tester), isEmpty);
  });
}
