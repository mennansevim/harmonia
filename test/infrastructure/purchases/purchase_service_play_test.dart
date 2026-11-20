// PurchaseService Google Play path, ported from Rotori (PAY-03) and adapted
// to Vocalart's one subscription `premium` with the base plans `monthly` and
// `yearly` (ADR-043): purchase-token verification, one offer per base plan,
// the yearly trial offer, acknowledging, owned subscriptions.
import 'dart:async';

import 'package:flutter_test/flutter_test.dart';
import 'package:in_app_purchase/in_app_purchase.dart';
import 'package:in_app_purchase_android/billing_client_wrappers.dart';
import 'package:in_app_purchase_android/in_app_purchase_android.dart';
import 'package:resonia/infrastructure/purchases/purchase_service.dart';

const _userId = '11111111-2222-3333-4444-555555555555';

PricingPhaseWrapper _phase(int micros, String period) => PricingPhaseWrapper(
  billingCycleCount: micros == 0 ? 1 : 0,
  billingPeriod: period,
  formattedPrice: micros == 0 ? 'Ücretsiz' : '₺${micros ~/ 1000000}',
  priceAmountMicros: micros,
  priceCurrencyCode: 'TRY',
  recurrenceMode: micros == 0
      ? RecurrenceMode.finiteRecurring
      : RecurrenceMode.infiniteRecurring,
);

SubscriptionOfferDetailsWrapper _offer(
  String basePlanId,
  String token, {
  String? offerId,
  required List<PricingPhaseWrapper> phases,
}) => SubscriptionOfferDetailsWrapper(
  basePlanId: basePlanId,
  offerId: offerId,
  offerTags: const [],
  offerIdToken: token,
  pricingPhases: phases,
);

/// Play's shape: one [GooglePlayProductDetails] per base plan and offer, all
/// with the id `premium`. The trial offer deliberately comes first: taking
/// the first entry would pick the "free" price.
List<GooglePlayProductDetails> _playProducts({
  bool withTrial = true,
  bool withMonthly = true,
  String trialPeriod = 'P1W',
}) => GooglePlayProductDetails.fromProductDetails(
  ProductDetailsWrapper(
    description: '',
    name: 'Premium',
    productId: kPlayProductId,
    productType: ProductType.subs,
    title: 'Premium',
    subscriptionOfferDetails: [
      if (withTrial)
        _offer(
          kPlayYearlyBasePlanId,
          'token-trial',
          offerId: 'deneme-7-gun',
          phases: [_phase(0, trialPeriod), _phase(599000000, 'P1Y')],
        ),
      _offer(
        kPlayYearlyBasePlanId,
        'token-yearly',
        phases: [_phase(599000000, 'P1Y')],
      ),
      if (withMonthly)
        _offer(
          kPlayMonthlyBasePlanId,
          'token-monthly',
          phases: [_phase(99000000, 'P1M')],
        ),
    ],
  ),
);

GooglePlayPurchaseDetails _purchase(
  String token, {
  bool acknowledged = true,
  PurchaseStateWrapper state = PurchaseStateWrapper.purchased,
  int purchaseTime = 1762000000000,
}) => GooglePlayPurchaseDetails.fromPurchase(
  PurchaseWrapper(
    orderId: 'GPA.$token',
    packageName: 'com.mennansevim.vocalart',
    purchaseTime: purchaseTime,
    purchaseToken: token,
    signature: '',
    products: const [kPlayProductId],
    isAutoRenewing: true,
    originalJson: '{}',
    isAcknowledged: acknowledged,
    purchaseState: state,
  ),
).first;

class _FakeIap implements InAppPurchase {
  _FakeIap([this.products = const []]);
  final List<ProductDetails> products;
  final controller = StreamController<List<PurchaseDetails>>.broadcast();
  final params = <PurchaseParam>[];
  final completed = <String>[];
  Set<String>? queried;
  Future<bool> Function(PurchaseParam param)? onBuy;

  @override
  Stream<List<PurchaseDetails>> get purchaseStream => controller.stream;

  @override
  Future<bool> isAvailable() async => true;

  @override
  Future<ProductDetailsResponse> queryProductDetails(
    Set<String> identifiers,
  ) async {
    queried = identifiers;
    return ProductDetailsResponse(
      productDetails: products,
      notFoundIDs: const [],
    );
  }

  @override
  Future<bool> buyNonConsumable({required PurchaseParam purchaseParam}) {
    params.add(purchaseParam);
    return onBuy?.call(purchaseParam) ?? Future.value(true);
  }

  @override
  Future<void> completePurchase(PurchaseDetails purchase) async {
    completed.add(purchase.verificationData.serverVerificationData);
  }

  @override
  Future<void> restorePurchases({String? applicationUserName}) async {}

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

/// Verification is driven by the test: purchase token → failure code
/// (unlisted tokens are Premium). Each call is recorded as (token, product).
class _PlayService extends PurchaseService {
  _PlayService(
    _FakeIap iap, {
    List<PurchaseDetails> owned = const [],
    this.verifyResults = const {},
  }) : super(
         iap: iap,
         playStore: true,
         playPurchases: () async => owned,
         clock: () => DateTime.utc(2026, 11, 16, 12),
         purchaseResultTimeout: const Duration(seconds: 2),
         currentUserId: () => _userId,
       );

  final Map<String, String?> verifyResults;
  final verifyCalls = <(String, String?)>[];

  @override
  Future<String?> verifySubscription(
    String transactionId, {
    String? productId,
  }) async {
    verifyCalls.add((transactionId, productId));
    return verifyResults[transactionId];
  }
}

void main() {
  group('offer selection', () {
    test('one entry per base plan; price from the base plan, trial apart', () {
      final selection = selectPlayOffers(_playProducts());

      final yearly = selection.yearly! as GooglePlayProductDetails;
      final monthly = selection.monthly! as GooglePlayProductDetails;
      expect(yearly.offerToken, 'token-yearly');
      expect(yearly.rawPrice, 599);
      expect(monthly.offerToken, 'token-monthly');
      expect(planOf(yearly), PremiumPlan.yearly);
      expect(planOf(monthly), PremiumPlan.monthly);
      expect(selection.yearlyTrialOfferToken, 'token-trial');
      expect(selection.yearlyTrialDays, 7);
    });

    test('trial length is read from the free phase', () {
      expect(
        selectPlayOffers(_playProducts(trialPeriod: 'P3D')).yearlyTrialDays,
        3,
      );
      expect(isoPeriodDays('P1W'), 7);
      expect(isoPeriodDays('P1M'), 30);
      expect(isoPeriodDays('nonsense'), 0);
    });

    test('no trial offer (not eligible): no token, no days', () {
      final selection = selectPlayOffers(_playProducts(withTrial: false));

      expect(selection.yearly, isNotNull);
      expect(selection.monthly, isNotNull);
      expect(selection.yearlyTrialOfferToken, isNull);
      expect(selection.yearlyTrialDays, isNull);
    });

    test('a missing base plan stays missing', () {
      final selection = selectPlayOffers(_playProducts(withMonthly: false));

      expect(selection.monthly, isNull);
      expect(selection.yearly, isNotNull);
    });

    test('the catalog gives the trial token only for yearly', () {
      final yearly = selectPlayOffers(_playProducts()).yearly;
      final catalog = ProductCatalog(
        ProductCatalogStatus.ready,
        yearly: yearly,
        yearlyTrialDays: 7,
        yearlyTrialOfferToken: 'token-trial',
      );

      expect(catalog.offerTokenFor(PremiumPlan.yearly), 'token-trial');
      expect(catalog.offerTokenFor(PremiumPlan.monthly), isNull);
    });

    test('loadCatalog queries the one Play product and splits plans', () async {
      final iap = _FakeIap(_playProducts());
      final catalog = await _PlayService(iap).loadCatalog();

      expect(iap.queried, {kPlayProductId});
      expect(catalog.status, ProductCatalogStatus.ready);
      expect(catalog.yearly?.price, '₺599');
      expect(catalog.monthly?.price, '₺99');
      expect(catalog.hasTrial(PremiumPlan.yearly), isTrue);
      expect(catalog.yearlyTrialDays, 7);
    });

    test('no products from Play: not configured', () async {
      final catalog = await _PlayService(_FakeIap()).loadCatalog();

      expect(catalog.status, ProductCatalogStatus.notConfigured);
      expect(catalog.isReady, isFalse);
    });
  });

  group('purchase', () {
    test('the Play param carries the trial token and the account id', () async {
      final iap = _FakeIap();
      final service = _PlayService(iap)..listen(onPurchased: () {});
      final yearly = selectPlayOffers(_playProducts()).yearly!;
      iap.onBuy = (_) async {
        iap.controller.add([_purchase('tok-1', acknowledged: false)]);
        return true;
      };

      final result = await service.buy(yearly, offerToken: 'token-trial');

      expect(result.outcome, PurchaseOutcome.success);
      final param = iap.params.single as GooglePlayPurchaseParam;
      expect(param.offerToken, 'token-trial');
      expect(param.applicationUserName, _userId);
      expect(param.changeSubscriptionParam, isNull);
    });

    test('monthly without a token buys its own base-plan offer', () async {
      final iap = _FakeIap();
      final service = _PlayService(iap)..listen(onPurchased: () {});
      final monthly = selectPlayOffers(_playProducts()).monthly!;
      iap.onBuy = (_) async {
        iap.controller.add([_purchase('tok-m', acknowledged: false)]);
        return true;
      };

      await service.buy(monthly);

      final param = iap.params.single as GooglePlayPurchaseParam;
      expect(param.offerToken, isNull);
      // The plugin falls back to the product's own offer token.
      expect(
        (param.productDetails as GooglePlayProductDetails).offerToken,
        'token-monthly',
      );
    });

    test('verified by purchase token and product, not orderId', () async {
      final iap = _FakeIap();
      final service = _PlayService(iap)..listen(onPurchased: () {});
      final monthly = selectPlayOffers(_playProducts()).monthly!;
      iap.onBuy = (_) async {
        iap.controller.add([_purchase('tok-2', acknowledged: false)]);
        return true;
      };

      await service.buy(monthly);

      expect(service.verifyCalls, [('tok-2', kPlayProductId)]);
    });

    test('acknowledged even when verification fails (3-day refund)', () async {
      final iap = _FakeIap();
      final service = _PlayService(
        iap,
        verifyResults: {'tok-3': 'verification_failed'},
      )..listen(onPurchased: () {});
      final yearly = selectPlayOffers(_playProducts()).yearly!;
      iap.onBuy = (_) async {
        iap.controller.add([_purchase('tok-3', acknowledged: false)]);
        return true;
      };

      final result = await service.buy(yearly);

      expect(result.outcome, PurchaseOutcome.error);
      expect(result.code, 'verification_failed');
      expect(iap.completed, ['tok-3']);
    });

    test('a pending payment returns pending', () async {
      final iap = _FakeIap();
      final service = _PlayService(iap)..listen(onPurchased: () {});
      final yearly = selectPlayOffers(_playProducts()).yearly!;
      iap.onBuy = (_) async {
        iap.controller.add([
          _purchase('tok-4', state: PurchaseStateWrapper.pending),
        ]);
        return true;
      };

      final result = await service.buy(yearly);

      expect(result.outcome, PurchaseOutcome.pending);
      expect(service.verifyCalls, isEmpty);
    });
  });

  group('owned subscription', () {
    test('unacknowledged paid purchase is verified and acknowledged; no '
        'sheet', () async {
      final iap = _FakeIap();
      final service = _PlayService(
        iap,
        owned: [_purchase('tok-old', acknowledged: false)],
      )..listen(onPurchased: () {});
      final yearly = selectPlayOffers(_playProducts()).yearly!;

      final result = await service.buy(yearly);

      expect(result.outcome, PurchaseOutcome.success);
      expect(iap.params, isEmpty);
      expect(iap.completed, ['tok-old']);
      expect(service.verifyCalls.first, ('tok-old', kPlayProductId));
    });

    test('active subscription of this account: "already subscribed"', () async {
      final iap = _FakeIap();
      final service = _PlayService(iap, owned: [_purchase('tok-active')])
        ..listen(onPurchased: () {});
      final yearly = selectPlayOffers(_playProducts()).yearly!;

      final result = await service.buy(yearly);

      expect(result.code, kAlreadySubscribedCode);
      expect(iap.params, isEmpty);
    });

    test('restore verifies the most recent active subscription', () async {
      final iap = _FakeIap();
      final service = _PlayService(
        iap,
        owned: [
          _purchase('tok-a', purchaseTime: 1760000000000),
          _purchase('tok-b', purchaseTime: 1762000000000),
          _purchase('tok-pending', state: PurchaseStateWrapper.pending),
        ],
      );

      final result = await service.restorePurchases();

      expect(result.outcome, PurchaseOutcome.success);
      expect(service.verifyCalls, [('tok-b', kPlayProductId)]);
    });

    test('no subscription at all: nothing_to_restore', () async {
      final service = _PlayService(_FakeIap());

      final result = await service.restorePurchases();

      expect(result.code, kNothingToRestoreCode);
    });
  });

  test('a Play transaction is active without an end date', () {
    final t = StoreTransaction.fromPlay(_purchase('tok', acknowledged: false));

    expect(t.isActiveAt(DateTime.utc(2030)), isTrue);
    expect(t.acknowledged, isFalse);
    expect(t.id, 'tok');
  });
}
