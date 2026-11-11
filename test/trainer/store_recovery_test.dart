// AUDIT-01: a saved document that cannot be read must never be replaced by
// a fresh one. Before this, a failed load looked like a first launch and the
// first save of the new onboarding overwrote the learner's progress.
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:resonia/trainer/domain/trainers.dart';
import 'package:resonia/trainer/state/trainer_store.dart';

import 'trainer_app_test.dart' show app, settle, tapKey;

/// A document that is on disk but cannot be read until [healed].
class _Unreadable extends MemoryTrainerPersistence {
  _Unreadable(super.document);

  bool healed = false;
  int writes = 0;
  int deletes = 0;

  @override
  Future<Map<String, Object?>?> read() async {
    if (!healed) throw const FormatException('Stored document is not valid');
    return super.read();
  }

  @override
  Future<void> write(Map<String, Object?> document) async {
    writes++;
    await super.write(document);
  }

  @override
  Future<void> delete() async {
    deletes++;
    await super.delete();
  }
}

Map<String, Object?> _savedProgress() => {
  'onboardingDone': true,
  'setupDone': true,
  'xp': 480,
};

void main() {
  final now = DateTime(2026, 11, 12, 9);
  TrainerStore make(TrainerPersistence p) => TrainerStore(p, clock: () => now);

  group('store', () {
    test(
      'saves after a failed load never replace the stored document',
      () async {
        final disk = _Unreadable(_savedProgress());
        final s = make(disk);
        await s.load();
        expect(s.loadFailed, isTrue);

        // What a learner who was shown the first-launch screens would do.
        s.onboardingDone = true;
        s.recordAnswer(TrainerKind.pitch, '0', true);
        s.save();
        await s.flush();

        expect(disk.writes, 0);
        expect(disk.document, _savedProgress());
      },
    );

    test('retrying the load brings the progress back', () async {
      final disk = _Unreadable(_savedProgress());
      final s = make(disk);
      await s.load();
      disk.healed = true;
      await s.load();
      expect(s.loadFailed, isFalse);
      expect(s.onboardingDone, isTrue);
      expect(s.xp, 480);
      s.recordAnswer(TrainerKind.pitch, '0', true);
      await s.flush();
      expect(disk.writes, 1);
    });

    test('starting over sets the unreadable document aside first', () async {
      final disk = _Unreadable(_savedProgress());
      final s = make(disk);
      await s.load();
      await s.startFresh();
      expect(s.loadFailed, isFalse);
      expect(disk.aside, _savedProgress());
      expect(disk.document, isNull);
      expect(disk.deletes, 0);

      s.onboardingDone = true;
      s.save();
      await s.flush();
      expect(disk.writes, 1);
      expect(disk.aside, _savedProgress());
    });

    test('deleting all data also removes the copy set aside', () async {
      final disk = _Unreadable(_savedProgress());
      final s = make(disk);
      await s.load();
      await s.startFresh();
      await s.resetAll();
      expect(disk.aside, isNull);
      expect(disk.document, isNull);
    });
  });

  group('app', () {
    setUp(() {
      final binding = TestWidgetsFlutterBinding.ensureInitialized();
      binding.platformDispatcher.views.first.physicalSize = const Size(
        1170,
        2532,
      );
      binding.platformDispatcher.views.first.devicePixelRatio = 3;
    });

    testWidgets('an unreadable document shows recovery, not onboarding', (
      tester,
    ) async {
      final disk = _Unreadable(_savedProgress());
      final store = make(disk);
      await tester.pumpWidget(app(store));
      await settle(tester);

      expect(find.byKey(const Key('store_recovery')), findsOneWidget);
      expect(find.byKey(const Key('ob_continue')), findsNothing);

      // Still unreadable: the screen stays and nothing was written.
      await tapKey(tester, 'store_recovery_retry');
      expect(find.byKey(const Key('store_recovery')), findsOneWidget);
      expect(disk.writes, 0);

      disk.healed = true;
      await tapKey(tester, 'store_recovery_retry');
      expect(find.byKey(const Key('store_recovery')), findsNothing);
      expect(find.byKey(const Key('tab_0')), findsWidgets);
      expect(store.xp, 480);
    });

    testWidgets('starting over asks first and keeps the old file aside', (
      tester,
    ) async {
      final disk = _Unreadable(_savedProgress());
      final store = make(disk);
      await tester.pumpWidget(app(store));
      await settle(tester);

      await tapKey(tester, 'store_recovery_fresh');
      // Declining changes nothing.
      await tester.tap(find.text('Vazgeç'));
      await settle(tester);
      expect(find.byKey(const Key('store_recovery')), findsOneWidget);
      expect(disk.aside, isNull);

      await tapKey(tester, 'store_recovery_fresh');
      await tester.tap(find.text('Sıfırdan başla').last);
      await settle(tester);
      expect(find.byKey(const Key('store_recovery')), findsNothing);
      expect(disk.aside, _savedProgress());
      expect(store.onboardingDone, isFalse);
    });
  });
}
