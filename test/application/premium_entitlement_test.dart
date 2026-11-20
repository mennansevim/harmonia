// Premium comes only from the server (`my_entitlement()`), lives in memory,
// and reaches TrainerStore.hasPro (PAY-03).
import 'dart:async';

import 'package:flutter_test/flutter_test.dart';
import 'package:resonia/application/premium_entitlement.dart';
import 'package:resonia/infrastructure/purchases/purchase_service.dart';
import 'package:resonia/trainer/domain/pro_plan.dart';
import 'package:resonia/trainer/state/trainer_store.dart';

class _Purchases extends PurchaseService {
  _Purchases() : super(playStore: false);
  int listens = 0;
  int stops = 0;
  int syncs = 0;
  void Function()? onPurchased;
  void Function()? onConsentRequired;

  @override
  void listen({
    required void Function() onPurchased,
    void Function(String message)? onError,
    void Function()? onConsentRequired,
  }) {
    listens++;
    this.onPurchased = onPurchased;
    this.onConsentRequired = onConsentRequired;
  }

  @override
  Future<bool> syncOwned() async {
    syncs++;
    return true;
  }

  @override
  void stop() => stops++;
}

void main() {
  late String? user;
  late StreamController<String?> changes;
  late List<Completer<bool?>> answers;
  late _Purchases purchases;

  PremiumEntitlement make() {
    final e = PremiumEntitlement(
      userId: () => user,
      userChanges: changes.stream,
      fetch: () {
        final c = Completer<bool?>();
        answers.add(c);
        return c.future;
      },
      purchases: purchases,
    );
    addTearDown(e.dispose);
    return e;
  }

  setUp(() {
    user = null;
    changes = StreamController<String?>.broadcast();
    answers = [];
    purchases = _Purchases();
  });

  test('the gate stays off', () {
    expect(ProPlan.gateEnabled, isFalse);
  });

  test('signed out: false, never asks the server, no purchase stream', () {
    final e = make()..start();

    expect(e.isPremium, isFalse);
    expect(answers, isEmpty);
    expect(purchases.listens, 0);
  });

  test('signed in: the server answer is the entitlement', () async {
    user = 'u1';
    final e = make()..start();
    expect(e.isPremium, isFalse);
    expect(purchases.listens, 1);

    answers.single.complete(true);
    await pumpEventQueue();
    expect(e.isPremium, isTrue);
  });

  test('an unknown answer (offline) keeps the value', () async {
    user = 'u1';
    final e = make()..start();
    answers.single.complete(true);
    await pumpEventQueue();

    final refreshing = e.refresh();
    answers.last.complete(null);
    await refreshing;
    expect(e.isPremium, isTrue);
  });

  test('sign-out drops Premium at once and stops the stream', () async {
    user = 'u1';
    final e = make()..start();
    answers.single.complete(true);
    await pumpEventQueue();

    user = null;
    changes.add(null);
    await pumpEventQueue();

    expect(e.isPremium, isFalse);
    expect(purchases.stops, 1);
  });

  test('an answer for the previous user is dropped', () async {
    user = 'u1';
    final e = make()..start();

    user = 'u2';
    changes.add('u2');
    await pumpEventQueue();
    answers.first.complete(true);
    await pumpEventQueue();
    expect(e.isPremium, isFalse);

    answers.last.complete(false);
    await pumpEventQueue();
    expect(e.isPremium, isFalse);
  });

  test('a verified purchase asks the server again', () async {
    user = 'u1';
    make().start();
    answers.single.complete(false);
    await pumpEventQueue();

    purchases.onPurchased!();
    expect(answers, hasLength(2));
  });

  group('TrainerStore.hasPro', () {
    test('false without an entitlement source', () {
      expect(TrainerStore(MemoryTrainerPersistence()).hasPro, isFalse);
    });

    test('follows the server entitlement and notifies, never saves', () async {
      final persistence = MemoryTrainerPersistence();
      final store = TrainerStore(persistence);
      user = 'u1';
      final e = make();
      store.attachPremium(e);
      var notified = 0;
      store.addListener(() => notified++);

      e.start();
      answers.single.complete(true);
      await pumpEventQueue();

      expect(store.hasPro, isTrue);
      expect(notified, greaterThan(0));
      expect(persistence.document, isNull);

      user = null;
      changes.add(null);
      await pumpEventQueue();
      expect(store.hasPro, isFalse);
    });
  });

  test('consent: a refused purchase asks the app to refresh consent, and an '
      'opened gate binds what the store owns, then asks the server', () async {
    user = 'u1';
    final e = make()..start();
    answers.single.complete(false);
    await pumpEventQueue();

    var consentRefreshes = 0;
    e.onConsentRequired = () => consentRefreshes++;
    purchases.onConsentRequired!();
    expect(consentRefreshes, 1);

    final opening = e.consentAllowed();
    await pumpEventQueue();
    expect(purchases.syncs, 1);
    answers.last.complete(true);
    await opening;
    expect(e.isPremium, isTrue);
  });

  test('consent: signed out, the opened gate touches no store', () async {
    final e = make()..start();
    await e.consentAllowed();
    expect(purchases.syncs, 0);
  });
}
