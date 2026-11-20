import 'dart:math';

import 'package:flutter_test/flutter_test.dart';
import 'package:resonia/application/research_log.dart';
import 'package:resonia/domain/analytics/product_event.dart';
import 'package:resonia/trainer/state/trainer_store.dart';

void main() {
  final clock = DateTime(2026, 11, 12, 9, 30, 42);
  ResearchLog log(MemoryResearchPersistence disk, {int capacity = 2000}) =>
      ResearchLog(
        disk,
        clock: () => clock,
        random: Random(1),
        capacity: capacity,
      );

  Future<TrainerStore> store() async {
    final s = TrainerStore(
      MemoryTrainerPersistence({'onboardingDone': true, 'setupDone': true}),
      clock: () => clock,
    );
    await s.load();
    return s;
  }

  test('nothing is kept or written until the person turns it on', () async {
    final disk = MemoryResearchPersistence();
    final l = log(disk);
    await l.load();
    expect(l.consent, isFalse);
    expect(l.researchId, isNull);
    l.record(ProductEventName.appOpened);
    l.record(ProductEventName.routeStepFinished, {'step': 'breath'});
    await pumpEventQueue();
    expect(l.events, isEmpty);
    expect(disk.document, isNull);
  });

  test(
    'with consent, events stay on the device beside a random code',
    () async {
      final disk = MemoryResearchPersistence();
      final l = log(disk);
      await l.load();
      await l.setConsent(true);
      expect(l.researchId, matches(RegExp(r'^[a-f0-9]{32}$')));
      l.record(ProductEventName.routeStepFinished, {'step': 'breath'});
      await pumpEventQueue();

      final event = l.events.single;
      expect(event['event'], 'routeStepFinished');
      expect(event['properties'], {'step': 'breath'});
      // Minute precision, and the code is not part of the event.
      expect(
        event['occurredAt'],
        DateTime(2026, 11, 12, 9, 30).toUtc().toIso8601String(),
      );
      expect(event.values, isNot(contains(l.researchId)));

      final again = log(disk);
      await again.load();
      expect(again.consent, isTrue);
      expect(again.researchId, l.researchId);
      expect(again.events, hasLength(1));
    },
  );

  test('a malformed event is dropped, never stored', () async {
    final l = log(MemoryResearchPersistence());
    await l.load();
    await l.setConsent(true);
    l.record(ProductEventName.routeStepFinished, {'step': 'Ayşe söyledi'});
    l.record(ProductEventName.routeStepFinished, {
      'step': 'breath',
      'name': 'x',
    });
    l.record(ProductEventName.appOpened, {
      'samples': [0.1, 0.2],
    });
    expect(l.events, isEmpty);
  });

  test('share funnel is opt-in and records intent, never delivery', () async {
    final l = log(MemoryResearchPersistence());
    await l.load();
    l.record(ProductEventName.rangeShareCardOpened);
    expect(l.events, isEmpty);

    await l.setConsent(true);
    l.record(ProductEventName.rangeShareCardOpened);
    l.record(ProductEventName.rangeShareRequested);
    expect(
      [for (final event in l.events) event['event']],
      ['rangeShareCardOpened', 'rangeShareRequested'],
    );
    expect(
      l.events.every((event) => (event['properties']! as Map).isEmpty),
      isTrue,
    );
  });

  test('turning it off deletes the log, the code and the file', () async {
    final disk = MemoryResearchPersistence();
    final l = log(disk);
    await l.load();
    await l.setConsent(true);
    l.record(ProductEventName.appOpened);
    await pumpEventQueue();
    expect(disk.document, isNotNull);

    await l.setConsent(false);
    expect(l.consent, isFalse);
    expect(l.researchId, isNull);
    expect(l.events, isEmpty);
    expect(disk.document, isNull);

    // A new consent makes a new code: the old one cannot be linked.
    final before = disk.document;
    await l.setConsent(true);
    expect(before, isNull);
    expect(l.researchId, isNotNull);
  });

  test('the oldest events are dropped beyond the capacity', () async {
    final l = log(MemoryResearchPersistence(), capacity: 3);
    await l.load();
    await l.setConsent(true);
    for (final step in ['breath', 'review', 'lesson', 'echo']) {
      l.record(ProductEventName.routeStepFinished, {'step': step});
    }
    expect(
      [for (final e in l.events) (e['properties']! as Map)['step']],
      ['review', 'lesson', 'echo'],
    );
  });

  test('an unreadable or foreign file is not consent', () async {
    final disk = MemoryResearchPersistence()
      ..document = {'schema': 99, 'consent': true, 'researchId': 'x'};
    final l = log(disk);
    await l.load();
    expect(l.consent, isFalse);
    expect(l.events, isEmpty);
  });

  test('a daily step is logged once, when it first shows as done', () async {
    final s = await store();
    final l = log(MemoryResearchPersistence());
    await l.load();
    await l.setConsent(true);
    s.markBreathDone();
    // Watching begins now: what was already done is not logged again.
    l.observe(s);
    expect(l.events, isEmpty);

    s.markVoiceDone();
    l.observe(s);
    l.observe(s);
    expect(l.events, hasLength(1));
    expect((l.events.single['properties']! as Map)['step'], 'voice');
  });

  test('onboarding records the chosen goal only as its id', () async {
    final s = await store();
    s.answers['goal'] = 'ear';
    final l = log(MemoryResearchPersistence());
    await l.load();
    await l.setConsent(true);
    l.onboardingFinished(s);
    expect(l.events.single['properties'], {'goal': 'ear'});
  });
}
