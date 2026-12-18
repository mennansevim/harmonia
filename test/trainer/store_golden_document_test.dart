// R1 (ASTRA-01): the learner's saved progress survives an update. A full,
// realistic version-1 document is read and written back unchanged; every
// key the store writes is in it with a value other than the default, so a
// key that is renamed, dropped or read wrongly fails here.
import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:resonia/trainer/state/trainer_store.dart';

Map<String, Object?> _fixture() =>
    jsonDecode(
          File(
            'test/trainer/fixtures/trainer_store_v1.json',
          ).readAsStringSync(),
        )
        as Map<String, Object?>;

/// What the store writes, as it lands on disk (through JSON).
Future<Map<String, Object?>> _written(
  TrainerStore store,
  MemoryTrainerPersistence p,
) async {
  store.save();
  await store.flush();
  return jsonDecode(jsonEncode(p.document)) as Map<String, Object?>;
}

const _constants = {'version', 'rangeScoreModel', 'memoryModel'};

void main() {
  final now = DateTime(2026, 12, 18, 12);
  TrainerStore make(
    MemoryTrainerPersistence p, {
    void Function(Object, StackTrace)? report,
  }) => TrainerStore(p, clock: () => now, reportSaveError: report);

  test(
    'a full version-1 document is read and written back unchanged',
    () async {
      final fixture = _fixture();
      final p = MemoryTrainerPersistence(_fixture());
      final store = make(p);
      await store.load();
      expect(store.loadFailed, isFalse);
      expect(await _written(store, p), fixture);
    },
  );

  test(
    'the document holds every key the store writes, none at its default',
    () async {
      final fixture = _fixture();
      final p = MemoryTrainerPersistence();
      final empty = make(p);
      await empty.load();
      final defaults = await _written(empty, p);

      expect(
        fixture.keys.toSet(),
        defaults.keys.toSet(),
        reason: 'a new or renamed key must be added to the fixture',
      );
      for (final key in defaults.keys) {
        // The format and model versions are this build's constants.
        if (_constants.contains(key)) continue;
        expect(
          fixture[key],
          isNot(defaults[key]),
          reason: '"$key" must carry real data, not the default',
        );
      }
      final prefs = fixture['prefs']! as Map<String, Object?>;
      final defaultPrefs = defaults['prefs']! as Map<String, Object?>;
      expect(prefs.keys.toSet(), defaultPrefs.keys.toSet());
      for (final key in defaultPrefs.keys) {
        // One mascot exists today, so its id can only be the default.
        if (key == 'mascotId') continue;
        expect(prefs[key], isNot(defaultPrefs[key]), reason: 'prefs.$key');
      }
    },
  );

  test('what the learner sees comes back from the document', () async {
    final store = make(MemoryTrainerPersistence(_fixture()));
    await store.load();
    expect(store.onboardingDone, isTrue);
    expect(store.username, 'Deniz');
    expect(store.xp, 1840);
    expect(store.roles, {'selfTaught', 'singer'});
    expect(store.dailyMinutes, 20);
    expect(store.packageChoice, 'music-intro');
    final ledger = store.packageLedgers['music-intro']!;
    expect(ledger.practice['music-intro.l1.s1'], hasLength(2));
    expect(ledger.checks['music-intro.l1.check'], hasLength(1));
    expect(store.stepReviews.states.keys, {
      'music-intro.l1.s1',
      'music-intro.l1.s2',
    });
    expect(store.days.keys, {'2026-12-16', '2026-12-17'});
    expect(store.quietDays, {'2026-12-13', '2026-12-14'});
    expect(store.rangeTests.map((t) => t.points), [62, 71]);
    expect(store.memory['interval']!.keys, {'M3', 'm2'});
    expect(store.passPercent, 80);
    expect(store.darkMode, isTrue);
  });

  test(
    'a document from a newer build is not read and never written over',
    () async {
      final newer = _fixture()..['version'] = TrainerStore.documentVersion + 1;
      final p = MemoryTrainerPersistence(newer);
      final store = make(p);
      await store.load();
      expect(store.loadFailed, isTrue);
      store.save();
      await store.flush();
      expect(p.document, same(newer));
    },
  );

  test('a document without a version is read as version 1', () async {
    final old = _fixture()..remove('version');
    final store = make(MemoryTrainerPersistence(old));
    await store.load();
    expect(store.loadFailed, isFalse);
    expect(store.username, 'Deniz');
  });

  test('a failing write is reported once, by type only, and retried', () async {
    final p = _FailingWrites();
    final reports = <Object>[];
    final store = make(p, report: (e, _) => reports.add(e));
    await store.load();
    store.username = 'Deniz';
    store.save();
    await store.flush();
    store.save();
    await store.flush();
    expect(store.saveFailed, isTrue);
    expect(reports, hasLength(1));
    expect(reports.single, isA<TrainerSaveFailure>());
    expect('${reports.single}', isNot(contains('Deniz')));
    expect('${reports.single}', isNot(contains('/private')));

    p.failing = false;
    store.save();
    await store.flush();
    expect(store.saveFailed, isFalse);
    expect(p.document!['username'], 'Deniz');
  });
}

class _FailingWrites extends MemoryTrainerPersistence {
  bool failing = true;
  @override
  Future<void> write(Map<String, Object?> document) async {
    if (failing) {
      throw const FileSystemException(
        'No space left',
        '/private/var/mobile/ear_trainer.json',
      );
    }
    await super.write(document);
  }
}
