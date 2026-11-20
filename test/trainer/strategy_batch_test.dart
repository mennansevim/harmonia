import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:resonia/application/research_log.dart';
import 'package:resonia/trainer/app/trainer_app.dart';

import 'trainer_app_test.dart' show app, memoryStore, settle, tapKey;

void main() {
  testWidgets('unfinished exercises sit under Laboratuvar, none is lost', (
    tester,
  ) async {
    final store = memoryStore({'onboardingDone': true, 'setupDone': true});
    await store.load();
    await tester.pumpWidget(app(store));
    await settle(tester);
    await tapKey(tester, 'tab_1');

    final list = find
        .byWidgetPredicate(
          (w) => w is Scrollable && w.axisDirection == AxisDirection.down,
        )
        .last;
    await tester.scrollUntilVisible(
      find.byKey(const Key('lib_lab')),
      200,
      scrollable: list,
    );
    // Vocal warm-up (draft content) joined the lab on 2026-11-20.
    expect(find.text('6 egzersiz'), findsOneWidget);
    // Ready work is above the heading (scrolling back up finds it),
    // unfinished work below it.
    // STRAT-04 design 2: ear first, then voice, then exam; every ready
    // block sits above the lab heading.
    for (final area in ['area_voice']) {
      await tester.scrollUntilVisible(
        find.byKey(Key(area)),
        -200,
        scrollable: list,
      );
    }
    await tester.scrollUntilVisible(
      find.byKey(const Key('koro_voices')),
      -200,
      scrollable: list,
    );
    for (final area in ['area_ear']) {
      await tester.scrollUntilVisible(
        find.byKey(Key(area)),
        -200,
        scrollable: list,
      );
    }
    await tester.scrollUntilVisible(
      find.byKey(const Key('area_exam')),
      200,
      scrollable: list,
    );
    await tester.scrollUntilVisible(
      find.text('YAKINDA'),
      200,
      scrollable: list,
    );
    for (final title in [
      'Dinle ve söyle',
      'Ezgi tekrarı',
      'Ritim tekrarı',
      'Alkışla ritim',
      '2 / 3 / 4 sesli tekrar',
      'Ses ısınması',
    ]) {
      expect(find.text(title), findsOneWidget, reason: title);
    }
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
