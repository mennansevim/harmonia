// PurchaseService App Store path, ported from Rotori (PAY-03). The scenarios
// come from Rotori's real-device failures (2026-10-22, build 93):
// - `storekit_duplicate_product_object` istisnası bekleme kancasını açık
//   bırakıyor, düğme yalnız uygulama kapatılınca duruyordu.
// - Aynı Apple kimliğinde etkin abonelik varken Apple yalnız "You are
//   currently subscribed to this" diyordu.
import 'dart:async';

import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:in_app_purchase/in_app_purchase.dart';
import 'package:resonia/domain/account_consent.dart'
    show kParentalConsentRequired;
import 'package:resonia/infrastructure/purchases/purchase_service.dart';

const _userId = '11111111-2222-3333-4444-555555555555';

final _yearly = ProductDetails(
  id: kAppStoreYearlyProductId,
  title: 'Premium Yearly',
  description: '',
  price: '₺599,99',
  rawPrice: 599.99,
  currencyCode: 'TRY',
);

/// StoreKit'in yerine geçen sahte. Satın alma davranışı her testte
/// [onBuy] ile belirlenir; stream'e [emit] ile olay düşülür.
class _FakeIap implements InAppPurchase {
  final controller = StreamController<List<PurchaseDetails>>.broadcast();
  Future<bool> Function(PurchaseParam param)? onBuy;
  int buyCalls = 0;
  final completed = <String?>[];

  void emit(PurchaseDetails details) => controller.add([details]);

  @override
  Stream<List<PurchaseDetails>> get purchaseStream => controller.stream;

  @override
  Future<bool> isAvailable() async => true;

  @override
  Future<bool> buyNonConsumable({required PurchaseParam purchaseParam}) {
    buyCalls++;
    final handler = onBuy;
    if (handler == null) return Future.value(true);
    return handler(purchaseParam);
  }

  @override
  Future<void> completePurchase(PurchaseDetails purchase) async {
    completed.add(purchase.purchaseID);
  }

  @override
  Future<void> restorePurchases({String? applicationUserName}) async {}

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

class _Details extends PurchaseDetails {
  _Details(String id, PurchaseStatus status, {String? product})
    : super(
        purchaseID: id,
        productID: product ?? kAppStoreYearlyProductId,
        verificationData: PurchaseVerificationData(
          localVerificationData: '',
          serverVerificationData: '',
          source: 'test',
        ),
        transactionDate: null,
        status: status,
      ) {
    pendingCompletePurchase = status == PurchaseStatus.purchased;
  }
}

/// Sunucu doğrulaması testten yönetilir: işlem kimliği → hata kodu
/// (null = Pro). Yazılmamış kimlik Pro sayılır. Bitmemiş işlem listesi
/// gerçek StoreKit gibi davranır: bitirilen işlem listeden düşer.
PurchaseService _service(
  _FakeIap iap, {
  List<StoreTransaction> all = const [],
  List<StoreTransaction> unfinished = const [],
  Map<String, String?> verifyResults = const {},
  Duration resultTimeout = const Duration(seconds: 2),
  StoreTransactionsLoader? allLoader,
  String? userId = _userId,
  List<String>? verifyCalls,
  List<String>? finished,
  Completer<void>? verifyGate,
}) {
  final pending = List.of(unfinished);
  return _VerifyingService(
    iap: iap,
    allTransactions: allLoader ?? () async => all,
    unfinishedTransactions: () async => List.of(pending),
    finishTransaction: (id) async {
      pending.removeWhere((t) => t.id == id);
      finished?.add(id);
    },
    verifyResults: verifyResults,
    verifyCalls: verifyCalls ?? [],
    verifyGate: verifyGate,
    resultTimeout: resultTimeout,
    userId: userId,
  );
}

class _VerifyingService extends PurchaseService {
  _VerifyingService({
    required InAppPurchase iap,
    required StoreTransactionsLoader allTransactions,
    required StoreTransactionsLoader unfinishedTransactions,
    required StoreTransactionFinisher finishTransaction,
    required this.verifyResults,
    required this.verifyCalls,
    required Duration resultTimeout,
    required String? userId,
    this.verifyGate,
  }) : super(
         iap: iap,
         allTransactions: allTransactions,
         unfinishedTransactions: unfinishedTransactions,
         finishTransaction: finishTransaction,
         clock: () => DateTime.utc(2026, 10, 22, 12),
         purchaseResultTimeout: resultTimeout,
         currentUserId: () => userId,
         // Flutter testlerinde varsayılan platform Android; bu dosya
         // App Store yolunu sınar.
         playStore: false,
       );

  final Map<String, String?> verifyResults;
  final List<String> verifyCalls;
  final Completer<void>? verifyGate;

  @override
  Future<String?> verifySubscription(
    String transactionId, {
    String? productId,
  }) async {
    verifyCalls.add(transactionId);
    await verifyGate?.future;
    return verifyResults[transactionId];
  }
}

StoreTransaction _tx(String id, {DateTime? expires, String? product}) =>
    StoreTransaction(
      id: id,
      productId: product ?? kAppStoreYearlyProductId,
      expiresAt: expires,
    );

final _future = DateTime.utc(2026, 10, 23);
final _past = DateTime.utc(2026, 10, 21);

void main() {
  late _FakeIap iap;
  late int purchasedCallbacks;

  setUp(() {
    iap = _FakeIap();
    purchasedCallbacks = 0;
  });

  void listen(PurchaseService service) =>
      service.listen(onPurchased: () => purchasedCallbacks++);

  group('normal satın alma', () {
    test(
      'Apple onayı + sunucu doğrulaması → başarı, işlem bitirilir',
      () async {
        final service = _service(iap);
        listen(service);
        iap.onBuy = (_) async {
          iap.emit(_Details('100', PurchaseStatus.purchased));
          return true;
        };

        final result = await service.buy(_yearly);

        expect(result.outcome, PurchaseOutcome.success);
        expect(purchasedCallbacks, 1);
        await pumpEventQueue();
        expect(iap.completed, ['100']);
      },
    );

    test(
      'satın alma kullanıcı kimliğini appAccountToken olarak taşır',
      () async {
        final service = _service(iap);
        listen(service);
        PurchaseParam? sent;
        iap.onBuy = (param) async {
          sent = param;
          iap.emit(_Details('100', PurchaseStatus.purchased));
          return true;
        };
        await service.buy(_yearly);
        expect(sent?.applicationUserName, _userId);
      },
    );

    test('kullanıcı Apple sayfasında vazgeçerse sonuç canceled', () async {
      final service = _service(iap);
      listen(service);
      iap.onBuy = (_) async {
        iap.controller.add([_Details('0', PurchaseStatus.canceled)]);
        return true;
      };
      final result = await service.buy(_yearly);
      expect(result.outcome, PurchaseOutcome.canceled);
      expect(purchasedCallbacks, 0);
    });

    test(
      'sunucu doğrulaması başarısızsa hata kodu döner, işlem yine bitirilir',
      () async {
        final service = _service(iap, verifyResults: {'100': 'network'});
        listen(service);
        iap.onBuy = (_) async {
          iap.emit(_Details('100', PurchaseStatus.purchased));
          return true;
        };
        final result = await service.buy(_yearly);
        expect(result.outcome, PurchaseOutcome.error);
        expect(result.code, 'network');
        await pumpEventQueue();
        expect(iap.completed, ['100']);
      },
    );

    test('oturum yoksa Apple sayfası açılmaz', () async {
      final service = _service(iap, userId: null);
      listen(service);
      final result = await service.buy(_yearly);
      expect(result.outcome, PurchaseOutcome.error);
      expect(iap.buyCalls, 0);
    });
  });

  group('build 93: storekit_duplicate_product_object', () {
    PlatformException duplicate() => PlatformException(
      code: kDuplicateTransactionCode,
      message: 'There is a pending transaction for the same product',
    );

    test('istisna düğmeyi kilitlemez; sonraki deneme normal ilerler', () async {
      final service = _service(iap);
      listen(service);
      var attempt = 0;
      iap.onBuy = (_) async {
        attempt++;
        if (attempt == 1) throw duplicate();
        iap.emit(_Details('200', PurchaseStatus.purchased));
        return true;
      };

      final first = await service.buy(_yearly);
      expect(first.outcome, PurchaseOutcome.error);
      expect(first.code, kDuplicateTransactionCode);

      // Eskiden burada asılı kalan ilk Future dönüyordu.
      final second = await service
          .buy(_yearly)
          .timeout(const Duration(seconds: 1));
      expect(second.outcome, PurchaseOutcome.success);
      expect(iap.buyCalls, 2);
    });

    test(
      'bitmemiş ödenmiş işlem önce doğrulanır: Apple sayfası hiç açılmaz',
      () async {
        final finished = <String>[];
        final service = _service(
          iap,
          unfinished: [_tx('300', expires: _future)],
          finished: finished,
        );
        listen(service);

        final result = await service.buy(_yearly);

        expect(result.outcome, PurchaseOutcome.success);
        expect(iap.buyCalls, 0);
        expect(finished, ['300']);
        expect(purchasedCallbacks, 1);
      },
    );

    test(
      'istisna anında beliren bitmemiş işlem toparlanıp Pro açılır',
      () async {
        final finished = <String>[];
        final unfinished = <StoreTransaction>[];
        final service = _VerifyingService(
          iap: iap,
          allTransactions: () async => const [],
          unfinishedTransactions: () async => List.of(unfinished),
          finishTransaction: (id) async {
            unfinished.removeWhere((t) => t.id == id);
            finished.add(id);
          },
          verifyResults: const {},
          verifyCalls: [],
          resultTimeout: const Duration(seconds: 2),
          userId: _userId,
        );
        listen(service);
        iap.onBuy = (_) async {
          // Ön toparlamadan sonra arka planda düşen işlem.
          unfinished.add(_tx('301', expires: _future));
          throw duplicate();
        };

        final result = await service.buy(_yearly);

        expect(result.outcome, PurchaseOutcome.success);
        expect(finished, ['301']);
        expect(purchasedCallbacks, 1);
      },
    );

    test(
      'bitmemiş işlem doğrulanamazsa da bitirilir ve satın alma sürer',
      () async {
        final finished = <String>[];
        final service = _service(
          iap,
          unfinished: [_tx('302', expires: _past)],
          verifyResults: {'302': 'not_premium_expired'},
          finished: finished,
        );
        listen(service);
        iap.onBuy = (_) async {
          iap.emit(_Details('303', PurchaseStatus.purchased));
          return true;
        };

        final result = await service.buy(_yearly);

        expect(finished, ['302']);
        expect(iap.buyCalls, 1);
        expect(result.outcome, PurchaseOutcome.success);
      },
    );
  });

  group('"You are currently subscribed to this"', () {
    test('bu hesaba ait etkin abonelik: sayfa açılmadan Pro açılır', () async {
      final service = _service(iap, all: [_tx('400', expires: _future)]);
      listen(service);

      final result = await service.buy(_yearly);

      expect(result.outcome, PurchaseOutcome.success);
      expect(result.code, kAlreadySubscribedCode);
      expect(iap.buyCalls, 0);
      expect(purchasedCallbacks, 1);
    });

    test(
      'başka Vocalart hesabına bağlı abonelik: açık hata kodu, sayfa yok',
      () async {
        final service = _service(
          iap,
          all: [_tx('401', expires: _future)],
          verifyResults: {'401': kOtherAccountCode},
        );
        listen(service);

        final result = await service.buy(_yearly);

        expect(result.outcome, PurchaseOutcome.error);
        expect(result.code, kOtherAccountCode);
        expect(iap.buyCalls, 0);
        expect(purchasedCallbacks, 0);
      },
    );

    test('en son biten dönem doğrulanır', () async {
      final calls = <String>[];
      final service = _service(
        iap,
        all: [
          _tx('500', expires: DateTime.utc(2026, 10, 22, 13)),
          _tx('501', expires: DateTime.utc(2026, 10, 23)),
          _tx('502', expires: _past),
          _tx('503', expires: DateTime.utc(2027), product: 'baska_urun'),
        ],
        verifyCalls: calls,
      );
      listen(service);
      await service.buy(_yearly);
      expect(calls, ['501']);
    });

    test('süresi dolmuş işlemler satın almayı engellemez', () async {
      final service = _service(iap, all: [_tx('600', expires: _past)]);
      listen(service);
      iap.onBuy = (_) async {
        iap.emit(_Details('601', PurchaseStatus.purchased));
        return true;
      };
      final result = await service.buy(_yearly);
      expect(iap.buyCalls, 1);
      expect(result.outcome, PurchaseOutcome.success);
    });

    test(
      'Apple artık etkin görmüyorsa (iade) satın almaya izin verilir',
      () async {
        final service = _service(
          iap,
          all: [_tx('700', expires: _future)],
          verifyResults: {'700': 'not_premium_revoked'},
        );
        listen(service);
        iap.onBuy = (_) async {
          iap.emit(_Details('701', PurchaseStatus.purchased));
          return true;
        };
        final result = await service.buy(_yearly);
        expect(iap.buyCalls, 1);
        expect(result.outcome, PurchaseOutcome.success);
      },
    );

    test(
      'ağ hatasında Apple sayfası açılmaz (yalnız "abonesin" derdi)',
      () async {
        final service = _service(
          iap,
          all: [_tx('800', expires: _future)],
          verifyResults: {'800': 'timeout'},
        );
        listen(service);
        final result = await service.buy(_yearly);
        expect(result.code, 'timeout');
        expect(iap.buyCalls, 0);
      },
    );

    test('mağaza işlemleri okunamazsa normal satın alma sürer', () async {
      final service = _service(
        iap,
        allLoader: () async => throw PlatformException(code: 'x'),
      );
      listen(service);
      iap.onBuy = (_) async {
        iap.emit(_Details('900', PurchaseStatus.purchased));
        return true;
      };
      final result = await service.buy(_yearly);
      expect(iap.buyCalls, 1);
      expect(result.outcome, PurchaseOutcome.success);
    });
  });

  group('asılı kalmama', () {
    test(
      'sonuç hiç gelmezse result_timeout, sonraki deneme bağımsız',
      () async {
        final service = _service(
          iap,
          resultTimeout: const Duration(milliseconds: 50),
        );
        listen(service);

        final first = await service.buy(_yearly);
        expect(first.code, 'result_timeout');

        iap.onBuy = (_) async {
          iap.emit(_Details('1000', PurchaseStatus.purchased));
          return true;
        };
        final second = await service.buy(_yearly);
        expect(second.outcome, PurchaseOutcome.success);
      },
    );

    test('bilinmeyen platform hatası hata döner, kilitlemez', () async {
      final service = _service(iap);
      listen(service);
      iap.onBuy = (_) async =>
          throw PlatformException(code: 'storekit2_failed_to_fetch_product');
      final first = await service.buy(_yearly);
      expect(first.outcome, PurchaseOutcome.error);
      expect(first.code, 'storekit2_failed_to_fetch_product');

      iap.onBuy = (_) async {
        iap.emit(_Details('1100', PurchaseStatus.purchased));
        return true;
      };
      expect((await service.buy(_yearly)).outcome, PurchaseOutcome.success);
    });

    test('beklenmeyen istisna da yakalanır', () async {
      final service = _service(iap);
      listen(service);
      iap.onBuy = (_) async => throw StateError('beklenmedik');
      final result = await service.buy(_yearly);
      expect(result.outcome, PurchaseOutcome.error);
    });

    test('çift dokunuş tek satın alma başlatır', () async {
      final service = _service(iap);
      listen(service);
      final release = Completer<void>();
      iap.onBuy = (_) async {
        await release.future;
        iap.emit(_Details('1200', PurchaseStatus.purchased));
        return true;
      };

      final a = service.buy(_yearly);
      final b = service.buy(_yearly);
      release.complete();

      expect((await a).outcome, PurchaseOutcome.success);
      expect((await b).outcome, PurchaseOutcome.success);
      expect(iap.buyCalls, 1);
    });
  });

  group('stream olayları', () {
    test(
      'satın alma sırasında gelen geri yükleme sonucu onu kapatmaz',
      () async {
        final service = _service(
          iap,
          verifyResults: {'1300': kOtherAccountCode},
        );
        listen(service);
        final release = Completer<void>();
        iap.onBuy = (_) async {
          // Kullanıcı hâlâ Apple sayfasında; açılıştaki geri yükleme başka
          // hesaba ait eski işlemi reddediyor.
          iap.emit(_Details('1300', PurchaseStatus.restored));
          await release.future;
          iap.emit(_Details('1301', PurchaseStatus.purchased));
          return true;
        };

        final buying = service.buy(_yearly);
        await pumpEventQueue();
        release.complete();
        final result = await buying;

        expect(result.outcome, PurchaseOutcome.success);
      },
    );

    test('aynı işlem için eşzamanlı doğrulama tek çağrıya iner', () async {
      final calls = <String>[];
      final gate = Completer<void>();
      final service = _service(iap, verifyCalls: calls, verifyGate: gate);
      listen(service);

      iap.emit(_Details('1400', PurchaseStatus.restored));
      iap.emit(_Details('1400', PurchaseStatus.restored));
      await pumpEventQueue();
      gate.complete();
      await pumpEventQueue();

      expect(calls, ['1400']);
      expect(purchasedCallbacks, 2);
    });

    test('Pro dışı ürün olayları yok sayılır', () async {
      final calls = <String>[];
      final service = _service(iap, verifyCalls: calls);
      listen(service);
      iap.emit(_Details('1500', PurchaseStatus.purchased, product: 'baska'));
      await pumpEventQueue();
      expect(calls, isEmpty);
      expect(iap.completed, isEmpty);
    });
  });

  group('veli onayı (CONSENT-01)', () {
    test('onay bekleyen satın alma uygulamaya bildirilir', () async {
      final service = _service(
        iap,
        verifyResults: {'1600': kParentalConsentRequired},
      );
      var consentCalls = 0;
      service.listen(
        onPurchased: () => purchasedCallbacks++,
        onConsentRequired: () => consentCalls++,
      );

      iap.emit(_Details('1600', PurchaseStatus.purchased));
      await pumpEventQueue();

      expect(consentCalls, 1);
      expect(purchasedCallbacks, 0);
      // Mağazaya görüldüğü yine bildirilir (sonsuz tekrar yok).
      expect(iap.completed, ['1600']);
    });

    test('kapı açılınca sahip olunan abonelik sessizce bağlanır', () async {
      final calls = <String>[];
      final service = _service(
        iap,
        all: [
          _tx('1700', expires: _future),
          _tx('1699', expires: _past),
        ],
        verifyCalls: calls,
      );
      listen(service);

      expect(await service.syncOwned(), isTrue);
      expect(calls, ['1700']);
      expect(purchasedCallbacks, 1);
    });

    test('etkin işlem yoksa veya giriş yoksa sunucuya gidilmez', () async {
      final calls = <String>[];
      expect(
        await _service(
          iap,
          all: [_tx('1800', expires: _past)],
          verifyCalls: calls,
        ).syncOwned(),
        isFalse,
      );
      expect(
        await _service(
          iap,
          all: [_tx('1801', expires: _future)],
          verifyCalls: calls,
          userId: null,
        ).syncOwned(),
        isFalse,
      );
      expect(calls, isEmpty);
    });

    test('sunucu hâlâ reddederse Premium açılmaz', () async {
      final service = _service(
        iap,
        all: [_tx('1900', expires: _future)],
        verifyResults: {'1900': kParentalConsentRequired},
      );
      listen(service);
      expect(await service.syncOwned(), isFalse);
      expect(purchasedCallbacks, 0);
    });
  });

  vocalartCatalogTests();

  test('StoreTransaction.isActiveAt', () {
    final now = DateTime.utc(2026, 10, 22, 12);
    expect(_tx('1', expires: _future).isActiveAt(now), isTrue);
    expect(_tx('1', expires: _past).isActiveAt(now), isFalse);
    expect(_tx('1').isActiveAt(now), isFalse);
  });
}

class _CatalogIap extends _FakeIap {
  _CatalogIap(this.products);
  final List<ProductDetails> products;

  @override
  Future<ProductDetailsResponse> queryProductDetails(
    Set<String> identifiers,
  ) async => ProductDetailsResponse(
    productDetails: [
      for (final p in products)
        if (identifiers.contains(p.id)) p,
    ],
    notFoundIDs: const [],
  );
}

final _monthly = ProductDetails(
  id: kAppStoreMonthlyProductId,
  title: 'Premium Monthly',
  description: '',
  price: '₺99,00',
  rawPrice: 99,
  currencyCode: 'TRY',
);

void vocalartCatalogTests() {
  group('Vocalart catalog (App Store ids)', () {
    test('monthly and yearly come back by plan with store prices', () async {
      final service = PurchaseService(
        iap: _CatalogIap([_yearly, _monthly]),
        playStore: false,
      );

      final catalog = await service.loadCatalog();

      expect(catalog.status, ProductCatalogStatus.ready);
      expect(catalog.product(PremiumPlan.monthly)?.price, '₺99,00');
      expect(catalog.product(PremiumPlan.yearly)?.price, '₺599,99');
      // Flutter tests run as Android: StoreKit eligibility is unknown, so
      // no trial is promised.
      expect(catalog.hasTrial(PremiumPlan.yearly), isFalse);
      expect(catalog.offerTokenFor(PremiumPlan.yearly), isNull);
    });

    test('no products: not configured, nothing to sell', () async {
      final service = PurchaseService(iap: _CatalogIap([]), playStore: false);

      final catalog = await service.loadCatalog();

      expect(catalog.status, ProductCatalogStatus.notConfigured);
      expect(catalog.isReady, isFalse);
    });

    test('Play product ids are ignored on the App Store path', () async {
      final service = PurchaseService(
        iap: _CatalogIap([
          ProductDetails(
            id: kPlayProductId,
            title: '',
            description: '',
            price: '₺1',
            rawPrice: 1,
            currencyCode: 'TRY',
          ),
        ]),
        playStore: false,
      );

      expect(
        (await service.loadCatalog()).status,
        ProductCatalogStatus.notConfigured,
      );
    });

    test('restore without a signed-in user never reaches the store', () async {
      final iap = _FakeIap();
      final service = _service(iap, userId: null);

      final result = await service.restorePurchases();

      expect(result.code, kSignInRequiredCode);
    });

    test('the empty catalog sells nothing', () {
      expect(ProductCatalog.empty.isReady, isFalse);
      expect(ProductCatalog.empty.product(PremiumPlan.yearly), isNull);
    });
  });
}
