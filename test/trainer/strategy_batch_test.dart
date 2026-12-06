import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:resonia/application/research_log.dart';
import 'package:resonia/trainer/app/trainer_app.dart';

import 'trainer_app_test.dart' show app, memoryStore, settle, tapKey;

void main() {
  testWidgets('unfinished exercises sit in their area with their tag', (
    tester,
  ) async {
    final store = memoryStore({'onboardingDone': true, 'setupDone': true});
    await store.load();
    await tester.pumpWidget(app(store));
    await settle(tester);
    await tapKey(tester, 'tab_1');
    // No folded lab any more: every exercise is in its own area.
    expect(find.byKey(const Key('lib_lab_toggle')), findsNothing);

    // ENVATO-ADAPT-01: one area at a time, each holding its own work;
    // unfinished work sits under the area's "Laboratuvar" heading.
    for (final (cat, area, item) in [
      ('cat_ear', 'area_ear', 'koro_melody_echo'),
      ('cat_rhythm', 'area_rhythm', 'koro_rhythm_echo'),
      ('cat_rhythm', 'area_rhythm', 'koro_clap'),
      ('cat_rhythm', 'area_rhythm', 'koro_rhythm_dictation'),
      ('cat_voice', 'area_voice', 'lib_warmup'),
      ('cat_exam', 'area_exam', 'lib_soon_chords'),
    ]) {
      await tapKey(tester, cat);
      final list = find
          .byWidgetPredicate(
            (w) => w is Scrollable && w.axisDirection == AxisDirection.down,
          )
          .last;
      await tester.scrollUntilVisible(
        find.byKey(Key(item)),
        200,
        scrollable: list,
      );
      expect(find.byKey(Key(item)), findsOneWidget, reason: item);
      expect(find.byKey(Key(area)), findsWidgets, reason: area);
    }
    // The chord placeholder is named, never opened (AGENTS.md).
    expect(find.text('YAKINDA'), findsOneWidget);
    await tester.tap(find.byKey(const Key('lib_soon_chords')));
    await tester.pumpAndSettle();
    expect(find.byKey(const Key('area_exam')), findsOneWidget);

    // The rhythm area shows the rhythm work only, all of it in the lab,
    // with an honest note.
    final list = find
        .byWidgetPredicate(
          (w) => w is Scrollable && w.axisDirection == AxisDirection.down,
        )
        .last;
    await tester.scrollUntilVisible(
      find.byKey(const Key('cat_rhythm')),
      -400,
      scrollable: list,
    );
    await tapKey(tester, 'cat_rhythm');
    expect(find.byKey(const Key('koro_rhythm_echo')), findsOneWidget);
    expect(find.byKey(const Key('koro_clap')), findsOneWidget);
    expect(find.byKey(const Key('koro_melody_echo')), findsNothing);
    expect(find.text('Laboratuvar'), findsOneWidget);
    expect(find.text('3 egzersiz'), findsOneWidget);
    await tester.scrollUntilVisible(
      find.byKey(const Key('lib_draft_note')),
      200,
      scrollable: list,
    );
    expect(find.textContaining('puan ya da sınav notu değildir'), findsOne);
  });

  testWidgets('the research log is off until turned on in Settings', (
    tester,
  ) async {
    final store = memoryStore({'onboardingDone': true, 'setupDone': true});
    await store.load();
    final research = ResearchLog(MemoryResearchPersistence());
    await research.load();
    await tester.pumpWidget(
      TrainerApp(
        store: store,
        liveAudio: false,
        startupCleanup: () async {},
        research: research,
      ),
    );
    await settle(tester);
    expect(research.consent, isFalse);
    expect(research.events, isEmpty);

    await tapKey(tester, 'open_settings');
    await tapKey(tester, 'settings_about');
    await tapKey(tester, 'research_log');
    expect(find.text('Kapalı'), findsWidgets);
    expect(find.textContaining('Hiçbir şey gönderilmez'), findsOneWidget);
    await tapKey(tester, 'research_toggle');
    expect(research.consent, isTrue);
    expect(research.researchId, isNotNull);

    await tapKey(tester, 'research_toggle');
    expect(research.consent, isFalse);
    expect(research.researchId, isNull);
  });
}
