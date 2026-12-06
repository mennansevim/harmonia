import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:resonia/infrastructure/storage/file_kept_takes.dart';
import 'package:resonia/trainer/app/scope.dart';
import 'package:resonia/trainer/audio/trainer_audio.dart';
import 'package:resonia/trainer/domain/kept_takes.dart';
import 'package:resonia/trainer/koro/kept_takes_view.dart';

import 'trainer_app_test.dart' show memoryStore;

KeptTake _take(
  String id, {
  String melody = 'm1',
  List<int> notes = const [60, 62, 64],
  DateTime? at,
  String version = 'echo-1',
}) => KeptTake(
  id: id,
  melodyId: melody,
  melodyName: 'Basamak',
  contentVersion: version,
  notes: notes,
  level: 0,
  recordedAt: at ?? DateTime(2026, 12, 5, 10),
  sampleRateHz: 16000,
);

void main() {
  group('planKeep', () {
    test('the first take is always allowed', () {
      expect(
        planKeep(
          const [],
          melodyId: 'm1',
          contentVersion: 'echo-1',
          notes: [60],
        ),
        isA<KeepAllowed>().having((p) => p.replaces, 'replaces', isNull),
      );
    });

    test('a second take of the same placed melody joins the first', () {
      final plan = planKeep(
        [_take('a')],
        melodyId: 'm1',
        contentVersion: 'echo-1',
        notes: [60, 62, 64],
      );
      expect(plan, isA<KeepAllowed>());
      expect((plan as KeepAllowed).replaces, isNull);
    });

    test('a third take replaces the latest; the first stays', () {
      final plan = planKeep(
        [
          _take('late', at: DateTime(2026, 12, 12)),
          _take('first', at: DateTime(2026, 12, 1)),
        ],
        melodyId: 'm1',
        contentVersion: 'echo-1',
        notes: [60, 62, 64],
      );
      expect((plan as KeepAllowed).replaces, 'late');
    });

    test('another melody, key or version is not mixed in', () {
      for (final (melody, notes, version) in [
        ('m2', [60, 62, 64], 'echo-1'),
        ('m1', [62, 64, 66], 'echo-1'),
        ('m1', [60, 62, 64], 'echo-2'),
      ]) {
        final plan = planKeep(
          [_take('a')],
          melodyId: melody,
          contentVersion: version,
          notes: notes,
        );
        expect(plan, isA<KeepOtherMelody>());
      }
    });
  });

  test('a take survives JSON; a damaged entry is dropped', () {
    final t = _take('a', at: DateTime(2026, 12, 5, 9, 30));
    final back = KeptTake.fromJson(t.toJson())!;
    expect(back.id, 'a');
    expect(back.notes, [60, 62, 64]);
    expect(back.recordedAt, t.recordedAt);
    expect(back.sameConditions(t), isTrue);
    expect(KeptTake.fromJson({...t.toJson(), 'notes': []}), isNull);
    expect(KeptTake.fromJson({...t.toJson(), 'schema': 99}), isNull);
    expect(KeptTake.fromJson('x'), isNull);
  });

  group('FileKeptTakeStore', () {
    late Directory dir;
    setUp(() => dir = Directory.systemTemp.createTempSync('kept_takes'));
    tearDown(() => dir.deleteSync(recursive: true));

    test('keeps, lists oldest first, reads back, deletes', () async {
      final store = FileKeptTakeStore(directory: () async => dir);
      var changes = 0;
      store.addListener(() => changes++);
      await store.keep(_take('b', at: DateTime(2026, 12, 12)), [0.5, -0.5]);
      await store.keep(_take('a', at: DateTime(2026, 12, 1)), [0.25]);
      expect([for (final t in await store.list()) t.id], ['a', 'b']);
      final samples = await store.samples('b');
      expect(samples, hasLength(2));
      expect(samples.first, closeTo(0.5, 1e-3));
      // Only the app support folder holds it, never the temp folder.
      expect(File('${dir.path}/kept_takes/b.wav').existsSync(), isTrue);

      await store.delete('b');
      expect([for (final t in await store.list()) t.id], ['a']);
      expect(File('${dir.path}/kept_takes/b.wav').existsSync(), isFalse);
      await expectLater(store.samples('b'), throwsA(isA<KeptTakeException>()));

      await store.deleteAll();
      expect(await store.list(), isEmpty);
      final left = Directory('${dir.path}/kept_takes');
      expect(
        left.existsSync() ? left.listSync().whereType<File>().toList() : [],
        isEmpty,
        reason: 'no audio or index is left behind',
      );
      expect(changes, 4);
    });

    test('a restart sees only what was kept', () async {
      await FileKeptTakeStore(
        directory: () async => dir,
      ).keep(_take('a'), [0.1, 0.2]);
      final again = FileKeptTakeStore(directory: () async => dir);
      expect([for (final t in await again.list()) t.id], ['a']);
    });

    test('a damaged index hides takes and deletes nothing', () async {
      final store = FileKeptTakeStore(directory: () async => dir);
      await store.keep(_take('a'), [0.1]);
      File('${dir.path}/kept_takes/index.json').writeAsStringSync('{oops');
      expect(await FileKeptTakeStore(directory: () async => dir).list(), []);
      expect(File('${dir.path}/kept_takes/a.wav').existsSync(), isTrue);
    });

    test('a take whose audio is gone is not listed', () async {
      final store = FileKeptTakeStore(directory: () async => dir);
      await store.keep(_take('a'), [0.1]);
      File('${dir.path}/kept_takes/a.wav').deleteSync();
      expect(await store.list(), isEmpty);
    });

    test('a failed keep leaves no half-kept take', () async {
      final store = FileKeptTakeStore(directory: () async => dir);
      // An invalid sample rate fails while writing, like a full device.
      final bad = KeptTake(
        id: 'bad',
        melodyId: 'm1',
        melodyName: 'x',
        contentVersion: 'echo-1',
        notes: const [60],
        level: 0,
        recordedAt: DateTime(2026),
        sampleRateHz: 10,
      );
      await expectLater(
        store.keep(bad, [0.1]),
        throwsA(
          isA<KeptTakeException>().having(
            (e) => e.failure,
            'failure',
            KeptTakeFailure.storage,
          ),
        ),
      );
      expect(await store.list(), isEmpty);
      expect(File('${dir.path}/kept_takes/bad.wav').existsSync(), isFalse);
    });

    test('no private folder: nothing to delete, keeping fails', () async {
      final store = FileKeptTakeStore(
        directory: () async => throw StateError('no private folder'),
      );
      await store.deleteAll();
      await expectLater(store.keep(_take('a'), [0.1]), throwsA(anything));
    });

    test('ids cannot reach outside the folder', () async {
      final store = FileKeptTakeStore(directory: () async => dir);
      await expectLater(
        store.samples('../secret'),
        throwsA(isA<KeptTakeException>()),
      );
    });
  });

  group('two takes card', () {
    Future<(InMemoryKeptTakeStore, TrainerAudio)> pumpCard(
      WidgetTester tester,
      List<KeptTake> takes, {
      double textScale = 1,
    }) async {
      final kept = InMemoryKeptTakeStore();
      for (final t in takes) {
        await kept.keep(t, List.filled(1600, 0.1));
      }
      final store = memoryStore({'onboardingDone': true, 'setupDone': true});
      await store.load();
      final audio = TrainerAudio.silent();
      await tester.pumpWidget(
        TrainerScope(
          store: store,
          audio: audio,
          keptTakes: kept,
          liveAudio: false,
          child: MaterialApp(
            home: MediaQuery(
              data: MediaQueryData(
                size: const Size(390, 844),
                textScaler: TextScaler.linear(textScale),
              ),
              child: const Scaffold(
                body: SingleChildScrollView(child: TwoTakesCard()),
              ),
            ),
          ),
        ),
      );
      await tester.pump();
      await tester.pump();
      return (kept, audio);
    }

    testWidgets('nothing kept: no card', (tester) async {
      await pumpCard(tester, const []);
      expect(find.byKey(const Key('two_takes_card')), findsNothing);
    });

    testWidgets('one take: listen, sing again, delete', (tester) async {
      final (_, audio) = await pumpCard(tester, [_take('a')]);
      expect(find.byKey(const Key('two_takes_card')), findsOneWidget);
      expect(find.byKey(const Key('two_takes_last')), findsNothing);
      expect(find.byKey(const Key('two_takes_both')), findsNothing);
      expect(find.textContaining('5 Ara 2026'), findsOneWidget);
      await tester.tap(find.byKey(const Key('two_takes_first')));
      await tester.pump();
      await tester.pump();
      expect(audio.playing.value, isTrue);
      expect(audio.playLength, const Duration(milliseconds: 100));
      await tester.pump(const Duration(seconds: 1));
    });

    testWidgets('two takes play back to back, with no figure', (tester) async {
      final (_, audio) = await pumpCard(tester, [
        _take('a', at: DateTime(2026, 12, 5)),
        _take('b', at: DateTime(2026, 12, 12)),
      ]);
      expect(find.byKey(const Key('two_takes_last')), findsOneWidget);
      final text = tester
          .widget<Text>(find.byKey(const Key('two_takes_text')))
          .data!;
      expect(text, isNot(contains('%')));
      expect(text, isNot(contains('Koşullar farklı')));
      await tester.tap(find.byKey(const Key('two_takes_both')));
      await tester.pump();
      await tester.pump();
      expect(audio.playing.value, isTrue);
      // 100 ms + 800 ms pause + 100 ms.
      expect(audio.playLength, const Duration(milliseconds: 1000));
      await tester.pump(const Duration(seconds: 2));
    });

    testWidgets('different conditions are said out loud', (tester) async {
      await pumpCard(tester, [
        _take('a', at: DateTime(2026, 12, 5)),
        _take('b', at: DateTime(2026, 12, 12), version: 'echo-2'),
      ]);
      expect(
        tester.widget<Text>(find.byKey(const Key('two_takes_text'))).data,
        contains('Koşullar farklı'),
      );
    });

    testWidgets('delete asks first, then the card goes', (tester) async {
      final (kept, _) = await pumpCard(tester, [_take('a')]);
      await tester.tap(find.byKey(const Key('two_takes_delete')));
      await tester.pumpAndSettle();
      expect(find.text('Kayıtlar silinsin mi?'), findsOneWidget);
      await tester.tap(find.text('Sil'));
      await tester.pumpAndSettle();
      expect(await kept.list(), isEmpty);
      expect(find.byKey(const Key('two_takes_card')), findsNothing);
    });

    testWidgets('large text keeps the actions reachable', (tester) async {
      await pumpCard(tester, [
        _take('a', at: DateTime(2026, 12, 5)),
        _take('b', at: DateTime(2026, 12, 12)),
      ], textScale: 2);
      await tester.scrollUntilVisible(
        find.byKey(const Key('two_takes_delete')),
        200,
        scrollable: find.byType(Scrollable).first,
      );
      expect(
        find.byKey(const Key('two_takes_delete')).hitTestable(),
        findsOneWidget,
      );
      expect(tester.takeException(), isNull);
    });
  });
}
