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

    // SERBEST-01: four things to do, each on its own page; unfinished work
    // sits under "Deneme aşamasında" with its tag.
    for (final (area, items) in [
      ('ear', ['koro_wrong_note', 'koro_voices', 'koro_melodic_dictation']),
      ('voice', ['lib_breath', 'koro_melody_echo', 'lib_warmup']),
      ('exam', ['lib_mock_exam', 'lib_soon_chords']),
      ('rhythm', ['koro_rhythm_echo', 'koro_clap', 'koro_rhythm_dictation']),
    ]) {
      await tapKey(tester, 'cat_$area');
      expect(find.byKey(Key('area_$area')), findsOneWidget);
      for (final item in items) {
        expect(find.byKey(Key(item)), findsOneWidget, reason: item);
      }
      if (area == 'exam') {
        // The chord placeholder is named, never opened (AGENTS.md).
        expect(find.text('YAKINDA'), findsOneWidget);
        await tester.ensureVisible(find.byKey(const Key('lib_soon_chords')));
        await tester.tap(find.byKey(const Key('lib_soon_chords')));
        await settle(tester);
        expect(find.byKey(const Key('area_exam')), findsOneWidget);
      }
      if (area != 'rhythm') {
        await tester.tap(find.byTooltip('Geri').last);
        await settle(tester);
      }
    }
    // The rhythm page shows the rhythm work only, with an honest note.
    expect(find.byKey(const Key('koro_melody_echo')), findsNothing);
    expect(find.text('Deneme aşamasında'), findsOneWidget);
    expect(find.byKey(const Key('lib_draft_note')), findsOneWidget);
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
