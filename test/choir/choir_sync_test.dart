// KORO-REF-01 F0: when the device's copy of an online choir is read again.
import 'dart:async';

import 'package:flutter_test/flutter_test.dart';
import 'package:resonia/choir/domain/choir.dart';
import 'package:resonia/choir/online/choir_backend.dart';

import 'support/choir_lab.dart';

void main() {
  late ChoirLab lab;
  setUp(() async => lab = await ChoirLab.open());
  tearDown(() => lab.close());

  test('a quiet refresh reads at most once a minute', () async {
    final ece = await lab.phone('ece');
    final remote = lab.remotes['ece']!;
    final sef = await lab.phone('sef');
    final before = remote.pulls;
    await sef.publish(lab.assignment());

    lab.pass(const Duration(seconds: 59));
    await ece.sync.refresh(lab.choirId);
    expect(remote.pulls, before);
    expect(ece.assignments, isEmpty);

    lab.pass(const Duration(seconds: 1));
    await ece.sync.refresh(lab.choirId);
    expect(remote.pulls, before + 1);
    expect(ece.assignments.single.id, 'a1');
    expect(ece.sync.lastAt(lab.choirId), lab.server.now);

    // The person asked: no waiting.
    await ece.sync.refresh(lab.choirId, force: true);
    expect(remote.pulls, before + 2);
  });

  test('refreshes asked for together share one read', () async {
    final ece = await lab.phone('ece');
    final remote = lab.remotes['ece']!;
    final before = remote.pulls;
    lab.pass(const Duration(minutes: 2));
    await Future.wait([
      ece.sync.refresh(lab.choirId),
      ece.sync.refresh(lab.choirId),
    ]);
    expect(remote.pulls, before + 1);
  });

  test('nothing is read while held; the last release reads once', () async {
    final ece = await lab.phone('ece');
    final remote = lab.remotes['ece']!;
    final before = remote.pulls;
    lab.pass(const Duration(minutes: 5));
    final practice = ece.sync.hold();
    final take = ece.sync.hold();
    await ece.sync.refresh(lab.choirId);
    await ece.sync.refresh(lab.choirId);
    practice();
    practice();
    await pumpEventQueue();
    expect(remote.pulls, before);
    take();
    await pumpEventQueue();
    expect(remote.pulls, before + 1);
  });

  test('an answer arriving under a hold is not applied until later', () async {
    final sef = await lab.phone('sef');
    final ece = await lab.phone('ece');
    await sef.publish(lab.assignment());
    lab.pass(const Duration(minutes: 5));
    final remote = lab.remotes['ece']!;
    late void Function() release;
    remote.afterPull = () async {
      remote.afterPull = null;
      release = ece.sync.hold();
    };
    await ece.sync.refresh(lab.choirId);
    expect(ece.assignments, isEmpty);
    release();
    await pumpEventQueue();
    expect(ece.assignments, hasLength(1));
  });

  test('an answer older than my own change does not undo it', () async {
    final sef = await lab.phone('sef');
    final remote = lab.remotes['sef']!;
    lab.pass(const Duration(minutes: 5));
    final answered = Completer<void>(), go = Completer<void>();
    remote.afterPull = () async {
      remote.afterPull = null;
      answered.complete();
      await go.future;
    };
    final refreshing = sef.sync.refresh(lab.choirId);
    await answered.future;
    await sef.publish(lab.assignment());
    go.complete();
    await refreshing;
    expect(sef.assignments.single.id, 'a1');
  });

  test('a quiet refresh gives up when changes never stop', () async {
    final sef = await lab.phone('sef');
    final remote = lab.remotes['sef']!;
    final last = sef.sync.lastAt(lab.choirId);
    lab.pass(const Duration(minutes: 5));
    final before = remote.pulls;
    remote.afterPull = () => sef.save();
    await sef.sync.refresh(lab.choirId);
    expect(remote.pulls, before + 3);
    expect(sef.sync.lastAt(lab.choirId), last);
  });

  test('a failed read is said, keeps the old copy and is retried', () async {
    final ece = await lab.phone('ece');
    final remote = lab.remotes['ece']!;
    final last = ece.sync.lastAt(lab.choirId);
    remote.beforePull = () async =>
        throw const ChoirBackendException(BackendProblem.offline);
    lab.pass(const Duration(minutes: 5));
    await ece.sync.refresh(lab.choirId);
    expect(ece.sync.failed(lab.choirId), isTrue);
    expect(ece.sync.lastAt(lab.choirId), last);
    expect(ece.choir(lab.choirId), isNotNull);
    // An explicit read still reports the refusal.
    await expectLater(
      ece.syncOnline(lab.choirId),
      throwsA(isA<ChoirBackendException>()),
    );
    remote.beforePull = null;
    await ece.sync.refresh(lab.choirId);
    expect(ece.sync.failed(lab.choirId), isFalse);
  });

  test('the last read time survives a restart; old data has none', () async {
    final ece = await lab.phone('ece');
    final at = ece.sync.lastAt(lab.choirId);
    final again = await lab.phone('ece', synced: false);
    expect(again.sync.lastAt(lab.choirId), at);

    lab.roots['ece']!.document!.remove('syncedAt');
    final old = await lab.phone('ece', synced: false);
    expect(old.loadError, isNull);
    expect(old.isOnline(lab.choirId), isTrue);
    expect(old.sync.lastAt(lab.choirId), isNull);
  });

  test('a refresh keeps the order of my choirs', () async {
    final ece = await lab.phone('ece');
    ece.choirs.add(
      Choir(
        id: 'c2',
        name: 'Cihaz korosu',
        conductorId: ece.myId,
        createdAt: lab.server.now,
      ),
    );
    await ece.syncOnline(lab.choirId);
    expect(ece.choirs.map((c) => c.id), [lab.choirId, 'c2']);
  });

  test('a choir left during a read does not come back', () async {
    final ece = await lab.phone('ece');
    lab.pass(const Duration(minutes: 5));
    lab.remotes['ece']!.afterPull = () => ece.forgetOnline(lab.choirId);
    await ece.sync.refresh(lab.choirId);
    expect(ece.choir(lab.choirId), isNull);
    expect(ece.sync.lastAt(lab.choirId), isNull);
  });
}
