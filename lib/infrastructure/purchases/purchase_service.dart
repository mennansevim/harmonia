// Vocalart Premium: StoreKit 2 (iOS) / Play Billing (Android) purchases.
//
// Ported from Rotori (`rotori-mobile/lib/data/purchase_service.dart`, main)
// for PAY-03. Every store contact lives here; screens only call [buy],
// [restorePurchases] and [loadCatalog] and read a [PurchaseResult].
//
// Trust model (Rotori docs/IAP_SETUP.md): `purchased`/`restored` is only what
// the device says. The entitlement comes from the server: after a purchase or
// restore the opaque transaction id (App Store) or purchase token (Play) goes
// to the `verify-subscription` Edge Function, which asks Apple/Google itself
// and writes `public.subscriptions`. Ownership rests on the Supabase user id
// passed as `applicationUserName` (StoreKit 2 `appAccountToken`, Play
// `obfuscatedAccountId`). Without a signed-in user nothing is bought.
//
// Products (ADR-043): iOS has two auto-renewable subscriptions in one group,
// `premium_monthly` and `premium_yearly`. Android has ONE subscription
// `premium` with the base plans `monthly` and `yearly`. Prices only ever come
// from the store; nothing here holds an amount.

import 'dart:async';

import 'package:flutter/foundation.dart'
    show
        TargetPlatform,
        debugPrint,
        defaultTargetPlatform,
        immutable,
        kIsWeb,
        visibleForTesting;
import 'package:flutter/services.dart' show PlatformException;
import 'package:in_app_purchase/in_app_purchase.dart';
import 'package:in_app_purchase_android/billing_client_wrappers.dart'
    show PricingPhaseWrapper, SubscriptionOfferDetailsWrapper;
import 'package:in_app_purchase_android/in_app_purchase_android.dart';
import 'package:in_app_purchase_platform_interface/in_app_purchase_platform_interface.dart'
    show InAppPurchasePlatform;
import 'package:in_app_purchase_storekit/in_app_purchase_storekit.dart';
import 'package:in_app_purchase_storekit/store_kit_2_wrappers.dart'
    show SK2Transaction;
import 'package:supabase_flutter/supabase_flutter.dart';

import '../../domain/account_consent.dart' show kParentalConsentRequired;
import 'revenuecat_observer.dart';

/// App Store Connect subscription products (group "Vocalart Premium").
const String kAppStoreMonthlyProductId = 'premium_monthly';
const String kAppStoreYearlyProductId = 'premium_yearly';
const Set<String> kAppStoreProductIds = {
  kAppStoreMonthlyProductId,
  kAppStoreYearlyProductId,
};

/// Play Console: one subscription with two base plans.
const String kPlayProductId = 'premium';
const String kPlayMonthlyBasePlanId = 'monthly';
const String kPlayYearlyBasePlanId = 'yearly';
const Set<String> kPlayProductIds = {kPlayProductId};

/// Free days of the yearly introductory offer on the App Store. StoreKit 2
/// in `in_app_purchase_storekit` 0.4.12 reports only the eligibility, not
/// the offer's length, so this must match App Store Connect (and
/// ios/Runner/Configuration.storekit). Shown only when StoreKit says the
/// account is eligible. On Play the length is read from the offer itself.
const int kAppStoreYearlyTrialDays = 7;

enum PremiumPlan { monthly, yearly }

enum PurchaseOutcome { success, pending, canceled, error, unavailable }

class PurchaseResult {
  const PurchaseResult(this.outcome, [this.message, this.code]);
  final PurchaseOutcome outcome;

  /// Diagnostic text (not shown as is). Exception: [kStoreErrorCode], the
  /// store's own message in the device language.
  final String? message;

  /// Fixed label from the server or this service (for example
  /// [kOtherAccountCode]); the screen maps known labels to its own text.
  final String? code;

  bool get isSuccess => outcome == PurchaseOutcome.success;
}

/// Longest wait for a store query; the screen then offers a retry.
const Duration kStoreQueryTimeout = Duration(seconds: 15);

enum ProductCatalogStatus {
  /// At least one Premium plan came back with its price.
  ready,

  /// The store is unreachable here (web, restricted account, offline).
  storeUnavailable,

  /// The store answered but none of the Premium products is set up.
  notConfigured,

  /// The query failed or threw; retrying makes sense.
  failed,
}

@immutable
class ProductCatalog {
  const ProductCatalog(
    this.status, {
    this.monthly,
    this.yearly,
    this.yearlyTrialDays,
    this.yearlyTrialOfferToken,
    this.diagnostic,
  });

  /// Nothing to sell: no products and no store contact.
  static const empty = ProductCatalog(ProductCatalogStatus.storeUnavailable);

  final ProductCatalogStatus status;
  final ProductDetails? monthly;
  final ProductDetails? yearly;

  /// Free days of the yearly trial when this account may take it; null
  /// whenever that is not certain, so no trial is ever promised wrongly.
  final int? yearlyTrialDays;

  /// Google Play: the token of the yearly free-trial offer. Play returns
  /// only offers the user is eligible for, so its presence is eligibility.
  final String? yearlyTrialOfferToken;

  /// Short technical reason when not [ProductCatalogStatus.ready].
  final String? diagnostic;

  bool get isReady =>
      status == ProductCatalogStatus.ready &&
      (monthly != null || yearly != null);

  ProductDetails? product(PremiumPlan plan) =>
      plan == PremiumPlan.monthly ? monthly : yearly;

  /// Whether buying [plan] now starts a free trial.
  bool hasTrial(PremiumPlan plan) =>
      plan == PremiumPlan.yearly && yearly != null && yearlyTrialDays != null;

  /// The offer token to buy [plan] with; null buys the base plan.
  String? offerTokenFor(PremiumPlan plan) =>
      hasTrial(plan) ? yearlyTrialOfferToken : null;
}

/// Longest wait for the server verification (`functions.invoke` has none).
const Duration kVerifyTimeout = Duration(seconds: 30);

/// StoreKit 2: time for the result to reach the stream after the sheet
/// closes (verification included).
const Duration kPurchaseResultGrace = Duration(seconds: 45);

/// StoreKit 2 "an unfinished transaction exists for this product".
const String kDuplicateTransactionCode = 'storekit_duplicate_product_object';

/// An active Premium subscription on this store account was verified for
/// this user without opening the purchase sheet.
const String kAlreadySubscribedCode = 'already_subscribed';

/// Server: the subscription belongs to another (not deleted) account.
const String kOtherAccountCode = 'transaction_belongs_to_another_account';

/// Server: Google Play refunded/charged back this purchase permanently.
const String kPurchaseVoidedCode = 'purchase_voided';

/// Server: a Sandbox purchase reached a Production deployment (or inverse).
const String kPurchaseEnvironmentDisabledCode = 'environment_not_enabled';

/// Restore found no active Premium subscription on this store account.
const String kNothingToRestoreCode = 'nothing_to_restore';

/// No signed-in user to tie the purchase to.
const String kSignInRequiredCode = 'sign_in_required';

/// The store result did not arrive in time.
const String kResultTimeoutCode = 'result_timeout';

/// The store reported the error; [PurchaseResult.message] is its own text.
const String kStoreErrorCode = 'store_error';

/// Reports a failure for diagnosis. The default prints in debug builds.
typedef PurchaseErrorReporter =
    void Function(Object error, StackTrace stack, String operation);

void _debugReport(Object error, StackTrace stack, String operation) =>
    debugPrint('[PurchaseService] $operation: $error');

/// A store transaction, as far as the purchase flow needs one.
@immutable
class StoreTransaction {
  const StoreTransaction({
    required this.id,
    required this.productId,
    this.expiresAt,
    this.purchasedAt,
    this.owned = false,
    this.acknowledged = true,
  });

  /// App Store transaction id, or Google Play purchase token.
  final String id;
  final String productId;

  /// End of the subscription period; null when unknown.
  final DateTime? expiresAt;

  /// When it was bought; only for ordering.
  final DateTime? purchasedAt;

  /// Google Play listed it among the account's owned purchases. Play does
  /// not give the client an end date; being listed means active.
  final bool owned;

  /// Play: acknowledged. Unacknowledged purchases are refunded in 3 days.
  final bool acknowledged;

  bool isActiveAt(DateTime now) {
    if (owned) return true;
    final expires = expiresAt;
    return expires != null && expires.isAfter(now);
  }

  DateTime? get _rank => expiresAt ?? purchasedAt;

  /// The Premium transaction in [all] (one of [productIds]) active at [now]
  /// that ends last (on Play: bought last); null if none.
  static StoreTransaction? latestActive(
    Iterable<StoreTransaction> all,
    DateTime now,
    Set<String> productIds,
  ) {
    StoreTransaction? latest;
    for (final t in all) {
      if (!productIds.contains(t.productId)) continue;
      if (!t.isActiveAt(now)) continue;
      final current = latest;
      if (current == null) {
        latest = t;
        continue;
      }
      final rank = t._rank;
      final currentRank = current._rank;
      if (rank != null && (currentRank == null || rank.isAfter(currentRank))) {
        latest = t;
      }
    }
    return latest;
  }

  static StoreTransaction fromPlay(PurchaseDetails p) {
    final millis = int.tryParse(p.transactionDate ?? '');
    return StoreTransaction(
      id: p.verificationData.serverVerificationData,
      productId: p.productID,
      purchasedAt: millis == null
          ? null
          : DateTime.fromMillisecondsSinceEpoch(millis, isUtc: true),
      owned: true,
      // The plugin fills pendingCompletePurchase as !isAcknowledged.
      acknowledged: !p.pendingCompletePurchase,
    );
  }

  static StoreTransaction fromSk2(SK2Transaction t) {
    final millis = int.tryParse(t.expirationDate ?? '');
    return StoreTransaction(
      id: t.id,
      productId: t.productId,
      expiresAt: millis == null
          ? null
          : DateTime.fromMillisecondsSinceEpoch(millis, isUtc: true),
    );
  }
}

typedef StoreTransactionsLoader = Future<List<StoreTransaction>> Function();
typedef StoreTransactionFinisher = Future<void> Function(String id);
typedef PlayPurchasesLoader = Future<List<PurchaseDetails>> Function();

bool get _playBillingActive =>
    !kIsWeb && defaultTargetPlatform == TargetPlatform.android;

/// Whether this platform has a store this service can sell through.
bool get storePlatformSupported =>
    !kIsWeb &&
    (defaultTargetPlatform == TargetPlatform.iOS ||
        defaultTargetPlatform == TargetPlatform.android);

/// The Premium plan [product] sells, or null if it is not a Premium plan.
/// Play products carry the base plan of their selected offer.
PremiumPlan? planOf(ProductDetails product) {
  if (product is GooglePlayProductDetails) {
    if (product.id != kPlayProductId) return null;
    return switch (_offerOf(product)?.basePlanId) {
      kPlayMonthlyBasePlanId => PremiumPlan.monthly,
      kPlayYearlyBasePlanId => PremiumPlan.yearly,
      _ => null,
    };
  }
  return switch (product.id) {
    kAppStoreMonthlyProductId => PremiumPlan.monthly,
    kAppStoreYearlyProductId => PremiumPlan.yearly,
    _ => null,
  };
}

typedef PlayOfferSelection = ({
  ProductDetails? monthly,
  ProductDetails? yearly,
  String? yearlyTrialOfferToken,
  int? yearlyTrialDays,
});

/// `in_app_purchase_android` returns one [GooglePlayProductDetails] per base
/// plan and offer, all with the id `premium`. Here each base plan gets ONE
/// entry: its plain base-plan offer (no offer id, no free phase), so the
/// price shown is the recurring one. For `yearly`, the offer with a free
/// phase gives the trial token and length; the phase, not the offer id, is
/// checked, so renaming the offer in Play Console does not break it.
@visibleForTesting
PlayOfferSelection selectPlayOffers(List<ProductDetails> products) {
  final byBasePlan = <String, List<GooglePlayProductDetails>>{};
  for (final p in products) {
    if (p is! GooglePlayProductDetails || p.id != kPlayProductId) continue;
    final offer = _offerOf(p);
    if (offer == null) continue;
    byBasePlan.putIfAbsent(offer.basePlanId, () => []).add(p);
  }

  ProductDetails? baseOf(String basePlanId) {
    final offers = byBasePlan[basePlanId];
    if (offers == null || offers.isEmpty) return null;
    GooglePlayProductDetails? base;
    for (final p in offers) {
      final offer = _offerOf(p)!;
      if (_freePhase(offer) != null) continue;
      if (offer.offerId == null) return p;
      base ??= p;
    }
    return base;
  }

  String? trialToken;
  int? trialDays;
  for (final p in byBasePlan[kPlayYearlyBasePlanId] ?? const []) {
    final offer = _offerOf(p)!;
    final free = _freePhase(offer);
    if (free == null) continue;
    trialToken = offer.offerIdToken;
    trialDays =
        isoPeriodDays(free.billingPeriod) *
        (free.billingCycleCount < 1 ? 1 : free.billingCycleCount);
    if (trialDays <= 0) trialDays = null;
    break;
  }
  final yearly = baseOf(kPlayYearlyBasePlanId);
  return (
    monthly: baseOf(kPlayMonthlyBasePlanId),
    yearly: yearly,
    yearlyTrialOfferToken: yearly == null || trialDays == null
        ? null
        : trialToken,
    yearlyTrialDays: yearly == null || trialToken == null ? null : trialDays,
  );
}

/// Days in an ISO 8601 period such as `P1W`, `P7D`, `P1M` (months count 30
/// days, years 365); 0 when it cannot be read.
@visibleForTesting
int isoPeriodDays(String period) {
  final match = RegExp(
    r'^P(?:(\d+)Y)?(?:(\d+)M)?(?:(\d+)W)?(?:(\d+)D)?$',
  ).firstMatch(period);
  if (match == null) return 0;
  int part(int i) => int.tryParse(match.group(i) ?? '') ?? 0;
  return part(1) * 365 + part(2) * 30 + part(3) * 7 + part(4);
}

SubscriptionOfferDetailsWrapper? _offerOf(GooglePlayProductDetails p) {
  final index = p.subscriptionIndex;
  final offers = p.productDetails.subscriptionOfferDetails;
  if (index == null || offers == null || index >= offers.length) return null;
  return offers[index];
}

PricingPhaseWrapper? _freePhase(SubscriptionOfferDetailsWrapper offer) {
  for (final phase in offer.pricingPhases) {
    if (phase.priceAmountMicros == 0) return phase;
  }
  return null;
}

Future<List<PurchaseDetails>> _queryPlayPurchases() async {
  final addition = InAppPurchase.instance
      .getPlatformAddition<InAppPurchaseAndroidPlatformAddition>();
  final response = await addition.queryPastPurchases();
  final error = response.error;
  if (error != null) {
    throw StateError('queryPastPurchases: ${error.code} ${error.message}');
  }
  return response.pastPurchases;
}

bool get _storeKit2Active =>
    !kIsWeb &&
    defaultTargetPlatform == TargetPlatform.iOS &&
    InAppPurchaseStoreKitPlatform.isStoreKit2Enabled;

Future<List<StoreTransaction>> _sk2AllTransactions() async {
  if (!_storeKit2Active) return const [];
  final all = await SK2Transaction.transactions();
  return all.map(StoreTransaction.fromSk2).toList(growable: false);
}

Future<List<StoreTransaction>> _sk2UnfinishedTransactions() async {
  if (!_storeKit2Active) return const [];
  final unfinished = await SK2Transaction.unfinishedTransactions();
  return unfinished.map(StoreTransaction.fromSk2).toList(growable: false);
}

Future<void> _sk2Finish(String id) async {
  final numeric = int.tryParse(id);
  if (!_storeKit2Active || numeric == null) return;
  await SK2Transaction.finish(numeric);
}

class PurchaseService {
  PurchaseService({
    InAppPurchase? iap,
    SupabaseClient? supabase,
    StoreTransactionsLoader? allTransactions,
    StoreTransactionsLoader? unfinishedTransactions,
    StoreTransactionFinisher? finishTransaction,
    DateTime Function()? clock,
    this._purchaseResultTimeout,
    this._currentUserId,
    bool? playStore,
    PlayPurchasesLoader? playPurchases,
    PurchaseErrorReporter? report,
  }) : _explicitIap = iap,
       _explicitSupabase = supabase,
       _allOverride = allTransactions,
       _unfinishedOverride = unfinishedTransactions,
       _finishOverride = finishTransaction,
       _clock = clock ?? DateTime.now,
       _playStore = playStore ?? _playBillingActive,
       _playPurchasesLoader = playPurchases ?? _queryPlayPurchases,
       _report = report ?? _debugReport;

  final InAppPurchase? _explicitIap;
  final SupabaseClient? _explicitSupabase;
  final StoreTransactionsLoader? _allOverride;
  final StoreTransactionsLoader? _unfinishedOverride;
  final StoreTransactionFinisher? _finishOverride;
  final DateTime Function() _clock;
  final PurchaseErrorReporter _report;

  /// Google Play path (Android). Given explicitly in tests.
  final bool _playStore;
  final PlayPurchasesLoader _playPurchasesLoader;

  /// The product ids of this store.
  Set<String> get productIds =>
      _playStore ? kPlayProductIds : kAppStoreProductIds;

  /// Last read Play purchases, purchase token → details (acknowledging
  /// needs the plugin's own object).
  final Map<String, PurchaseDetails> _playPurchases = {};

  Future<List<StoreTransaction>> _allTransactions() {
    final override = _allOverride;
    if (override != null) return override();
    return _playStore ? _playOwned() : _sk2AllTransactions();
  }

  Future<List<StoreTransaction>> _unfinishedTransactions() {
    final override = _unfinishedOverride;
    if (override != null) return override();
    return _playStore ? _playUnacknowledged() : _sk2UnfinishedTransactions();
  }

  Future<void> _finishTransaction(String id) {
    final override = _finishOverride;
    if (override != null) return override(id);
    return _playStore ? _playAcknowledge(id) : _sk2Finish(id);
  }

  Future<List<StoreTransaction>> _playOwned() async {
    final purchases = await _playPurchasesLoader();
    _playPurchases.clear();
    final owned = <StoreTransaction>[];
    for (final p in purchases) {
      // A pending (cash) payment is not a subscription yet.
      if (p.status != PurchaseStatus.purchased &&
          p.status != PurchaseStatus.restored) {
        continue;
      }
      final token = p.verificationData.serverVerificationData;
      if (token.isEmpty) continue;
      _playPurchases[token] = p;
      owned.add(StoreTransaction.fromPlay(p));
    }
    return owned;
  }

  Future<List<StoreTransaction>> _playUnacknowledged() async =>
      (await _playOwned()).where((t) => !t.acknowledged).toList();

  Future<void> _playAcknowledge(String token) async {
    final p = _playPurchases[token];
    if (p != null && p.pendingCompletePurchase) {
      await _iap.completePurchase(p);
    }
  }

  /// What the server verifies: the Play purchase token (not `orderId`), or
  /// the App Store transaction id.
  String? _proofOf(PurchaseDetails p) {
    final id = _playStore
        ? p.verificationData.serverVerificationData
        : p.purchaseID;
    return id == null || id.isEmpty ? null : id;
  }

  final Duration? _purchaseResultTimeout;
  final String? Function()? _currentUserId;

  /// The entitlement refresh hook given to [listen].
  void Function()? _onPurchased;

  /// Called when the server refused a stream-delivered purchase because a
  /// parent has not confirmed yet (CONSENT-01), so the consent gate can
  /// catch up; [syncOwned] binds it once the gate opens.
  void Function()? _onConsentRequired;

  InAppPurchase get _iap => _explicitIap ?? InAppPurchase.instance;

  /// Read on first real need, never in the constructor: a build without a
  /// server (or a widget test) must be able to create the service.
  SupabaseClient get _supabase => _explicitSupabase ?? Supabase.instance.client;

  String? get _userId {
    final override = _currentUserId;
    if (override != null) return override();
    try {
      return _supabase.auth.currentUser?.id;
    } catch (_) {
      return null;
    }
  }

  StreamSubscription<List<PurchaseDetails>>? _sub;
  Completer<PurchaseResult>? _pendingBuy;
  Future<PurchaseResult>? _activeBuy;

  /// Verifications in flight per transaction id, so a launch restore and a
  /// purchase result do not verify the same transaction twice at once.
  final Map<String, Future<String?>> _verifying = {};

  /// Whether the store is reachable on this device. Always false on web.
  Future<bool> isAvailable() async {
    if (kIsWeb) return false;
    try {
      return await _iap.isAvailable();
    } catch (e, st) {
      _report(e, st, 'iap.isAvailable');
      return false;
    }
  }

  /// Loads the monthly and yearly plans with their store prices. Never
  /// throws.
  Future<ProductCatalog> loadCatalog() async {
    var availabilityTimedOut = false;
    final available = await isAvailable().timeout(
      kStoreQueryTimeout,
      onTimeout: () {
        availabilityTimedOut = true;
        return false;
      },
    );
    if (!available) {
      return ProductCatalog(
        ProductCatalogStatus.storeUnavailable,
        diagnostic: availabilityTimedOut
            ? 'available-timeout'
            : 'cannot-make-payments',
      );
    }
    try {
      final response = await _iap
          .queryProductDetails(productIds)
          .timeout(kStoreQueryTimeout);
      final error = response.error;
      if (error != null) {
        _report(error, StackTrace.current, 'iap.queryProducts');
        return ProductCatalog(
          ProductCatalogStatus.failed,
          diagnostic: 'query:${error.code} ${error.message}'.trim(),
        );
      }
      final storeProducts = response.productDetails
          .where((p) => productIds.contains(p.id))
          .toList(growable: false);
      if (_playStore) {
        final selection = selectPlayOffers(storeProducts);
        if (selection.monthly == null && selection.yearly == null) {
          return ProductCatalog(
            ProductCatalogStatus.notConfigured,
            diagnostic: 'not-found:${response.notFoundIDs.join(',')}',
          );
        }
        return ProductCatalog(
          ProductCatalogStatus.ready,
          monthly: selection.monthly,
          yearly: selection.yearly,
          yearlyTrialDays: selection.yearlyTrialDays,
          yearlyTrialOfferToken: selection.yearlyTrialOfferToken,
        );
      }
      ProductDetails? byPlan(PremiumPlan plan) {
        for (final p in storeProducts) {
          if (planOf(p) == plan) return p;
        }
        return null;
      }

      final monthly = byPlan(PremiumPlan.monthly);
      final yearly = byPlan(PremiumPlan.yearly);
      if (monthly == null && yearly == null) {
        return ProductCatalog(
          ProductCatalogStatus.notConfigured,
          diagnostic: 'not-found:${response.notFoundIDs.join(',')}',
        );
      }
      final trial =
          yearly != null && await isTrialEligible(kAppStoreYearlyProductId);
      return ProductCatalog(
        ProductCatalogStatus.ready,
        monthly: monthly,
        yearly: yearly,
        yearlyTrialDays: trial ? kAppStoreYearlyTrialDays : null,
      );
    } on TimeoutException {
      return const ProductCatalog(
        ProductCatalogStatus.failed,
        diagnostic: 'query-timeout',
      );
    } catch (e, st) {
      _report(e, st, 'iap.queryProducts');
      return ProductCatalog(
        ProductCatalogStatus.failed,
        diagnostic: 'exception:${e.runtimeType}',
      );
    }
  }

  /// Whether this Apple account may take the introductory offer of
  /// [productId]'s group, as StoreKit 2 decides. False whenever unsure (not
  /// iOS, StoreKit 1, platform error): a trial is never promised wrongly.
  Future<bool> isTrialEligible(String productId) async {
    if (kIsWeb || defaultTargetPlatform != TargetPlatform.iOS) return false;
    if (!InAppPurchaseStoreKitPlatform.isStoreKit2Enabled) return false;
    final platform = InAppPurchasePlatform.instance;
    if (platform is! InAppPurchaseStoreKitPlatform) return false;
    try {
      return await platform.isIntroductoryOfferEligible(productId);
    } catch (e, st) {
      _report(e, st, 'iap.trialEligibility');
      return false;
    }
  }

  /// Starts listening to purchase and restore events (idempotent). Called
  /// while a user is signed in. [onPurchased] runs only after the SERVER
  /// verified the subscription.
  void listen({
    required void Function() onPurchased,
    void Function(String message)? onError,
    void Function()? onConsentRequired,
  }) {
    if (kIsWeb) return;
    _onPurchased = onPurchased;
    _onConsentRequired = onConsentRequired;
    _sub?.cancel();
    _sub = _iap.purchaseStream.listen((purchases) async {
      for (final p in purchases) {
        if (!productIds.contains(p.productID)) continue;
        // A restore result does not answer a purchase in progress.
        final answersBuy = p.status != PurchaseStatus.restored;
        switch (p.status) {
          case PurchaseStatus.purchased:
          case PurchaseStatus.restored:
            final proof = _proofOf(p);
            final failure = proof == null
                ? _reportVerifyFailure('transaction_id_missing')
                : await _verifyOnce(proof, productId: p.productID);
            if (failure == null) {
              onPurchased();
              // Analytics only; never affects entitlement.
              if (answersBuy) RevenueCatObserver.recordPurchase(p.productID);
            }
            if (failure == kParentalConsentRequired) {
              _onConsentRequired?.call();
            }
            if (answersBuy) _completePending(_verifiedResult(failure));
          case PurchaseStatus.pending:
            _completePending(const PurchaseResult(PurchaseOutcome.pending));
          case PurchaseStatus.error:
            final msg = p.error?.message ?? 'Purchase failed.';
            onError?.call(msg);
            _completePending(
              PurchaseResult(PurchaseOutcome.error, msg, kStoreErrorCode),
            );
          case PurchaseStatus.canceled:
            _completePending(const PurchaseResult(PurchaseOutcome.canceled));
        }
        // Telling the store we saw it is REQUIRED even when verification
        // failed; otherwise it is redelivered forever and blocks the next
        // purchase. The entitlement depends only on the server.
        if (p.pendingCompletePurchase) {
          await _completeQuietly(p);
        }
      }
    }, onError: (Object e) => onError?.call('$e'));
  }

  /// Stops listening (signed out, or the app closes).
  void stop() {
    _sub?.cancel();
    _sub = null;
    _onPurchased = null;
    _onConsentRequired = null;
  }

  void dispose() => stop();

  /// Calls the `verify-subscription` Edge Function. Returns null when the
  /// server says Premium, otherwise a short code: the server's `error`, or
  /// `http_<status>` / `not_premium_<status>` / `timeout` / `network`.
  ///
  /// On Google Play [transactionId] is the purchase token and the body is
  /// `{platform: 'android', purchaseToken, productId}`.
  Future<String?> verifySubscription(
    String transactionId, {
    String? productId,
  }) async {
    try {
      final response = await _supabase.functions
          .invoke(
            'verify-subscription',
            body: _playStore
                ? {
                    'platform': 'android',
                    'purchaseToken': transactionId,
                    'productId': productId,
                  }
                : {'transactionId': transactionId},
          )
          .timeout(kVerifyTimeout);
      final data = response.data;
      if (response.status < 400 && data is Map && data['isPremium'] == true) {
        return null;
      }
      if (response.status >= 400) {
        return _reportVerifyFailure(
          _serverErrorCode(data) ?? 'http_${response.status}',
        );
      }
      final status = data is Map ? data['status'] : null;
      return _reportVerifyFailure('not_premium_${status ?? 'unknown'}');
    } on FunctionException catch (e) {
      return _reportVerifyFailure(
        _serverErrorCode(e.details) ?? 'http_${e.status}',
      );
    } on TimeoutException {
      return _reportVerifyFailure('timeout');
    } catch (e, st) {
      _report(e, st, 'iap.verifySubscription');
      return 'network';
    }
  }

  static String? _serverErrorCode(Object? body) {
    final code = body is Map ? body['error'] : null;
    return code is String && code.isNotEmpty ? code : null;
  }

  String _reportVerifyFailure(String code) {
    _report(
      StateError('verify-subscription: $code'),
      StackTrace.current,
      'iap.verifySubscription',
    );
    return code;
  }

  void _completePending(PurchaseResult result) {
    final pending = _pendingBuy;
    if (pending != null && !pending.isCompleted) pending.complete(result);
  }

  Future<String?> _verifyOnce(String transactionId, {String? productId}) {
    final running = _verifying[transactionId];
    if (running != null) return running;
    // Block body: an arrow body would make whenComplete await itself.
    final future = verifySubscription(transactionId, productId: productId)
        .whenComplete(() {
          _verifying.remove(transactionId);
        });
    _verifying[transactionId] = future;
    return future;
  }

  static PurchaseResult _verifiedResult(String? failure) => failure == null
      ? const PurchaseResult(PurchaseOutcome.success)
      : PurchaseResult(
          PurchaseOutcome.error,
          'Server verification failed ($failure).',
          failure,
        );

  Future<void> _completeQuietly(PurchaseDetails p) async {
    try {
      await _iap.completePurchase(p).timeout(kStoreQueryTimeout);
    } catch (e, st) {
      _report(e, st, 'iap.completePurchase');
    }
  }

  Future<void> _finishQuietly(String transactionId) async {
    try {
      await _finishTransaction(transactionId).timeout(kStoreQueryTimeout);
    } catch (e, st) {
      _report(e, st, 'iap.finish');
    }
  }

  /// Buys [product] and waits for the store result from the stream. Never
  /// throws and always clears the pending hook; a double tap joins the same
  /// flow. [offerToken] matters only on Google Play (the yearly trial, see
  /// [ProductCatalog.offerTokenFor]); without it the product's own offer
  /// (the base plan chosen by [selectPlayOffers]) is bought.
  Future<PurchaseResult> buy(ProductDetails product, {String? offerToken}) {
    final active = _activeBuy;
    if (active != null) return active;
    final run = _buy(product, offerToken).whenComplete(() {
      _activeBuy = null;
    });
    _activeBuy = run;
    return run;
  }

  Future<PurchaseResult> _buy(
    ProductDetails product,
    String? offerToken,
  ) async {
    try {
      return await _buyGuarded(product, offerToken);
    } catch (e, st) {
      _report(e, st, 'iap.buy');
      return const PurchaseResult(
        PurchaseOutcome.error,
        'Purchase could not finish.',
        'exception',
      );
    } finally {
      _pendingBuy = null;
    }
  }

  Future<PurchaseResult> _buyGuarded(
    ProductDetails product,
    String? offerToken,
  ) async {
    // Without a signed-in user there is no account to tie the purchase to;
    // checked first so a signed-out tap never reaches the store.
    final userId = _userId;
    if (userId == null) {
      return const PurchaseResult(
        PurchaseOutcome.error,
        'Sign in before buying.',
        kSignInRequiredCode,
      );
    }
    if (!await isAvailable()) {
      return const PurchaseResult(
        PurchaseOutcome.unavailable,
        'The store is unreachable.',
      );
    }

    final existing = await _settleExistingSubscription();
    if (existing != null) return existing;

    // `applicationUserName` becomes the StoreKit 2 `appAccountToken` and
    // the Play `obfuscatedAccountId`; the server checks it against the
    // caller. The Supabase user id is a UUID, as Apple expects.
    final PurchaseParam param = _playStore
        ? GooglePlayPurchaseParam(
            productDetails: product,
            applicationUserName: userId,
            offerToken: offerToken,
          )
        : PurchaseParam(productDetails: product, applicationUserName: userId);
    final pending = _pendingBuy = Completer<PurchaseResult>();
    final bool started;
    try {
      // Auto-renewable subscriptions also go through buyNonConsumable.
      started = await _iap.buyNonConsumable(purchaseParam: param);
    } on PlatformException catch (e, st) {
      if (e.code == kDuplicateTransactionCode) {
        final settled = await _settleExistingSubscription();
        if (settled != null) return settled;
        return const PurchaseResult(
          PurchaseOutcome.error,
          'A previous purchase is still finishing.',
          kDuplicateTransactionCode,
        );
      }
      _report(e, st, 'iap.buy');
      return PurchaseResult(
        PurchaseOutcome.error,
        'Purchase could not start.',
        e.code,
      );
    }
    if (!started) {
      return const PurchaseResult(
        PurchaseOutcome.error,
        'Purchase could not start.',
      );
    }
    return pending.future.timeout(
      _purchaseResultTimeout ??
          (_storeKit2Active
              ? kPurchaseResultGrace
              : const Duration(minutes: 5)),
      onTimeout: () {
        _reportVerifyFailure(kResultTimeoutCode);
        return const PurchaseResult(
          PurchaseOutcome.error,
          'No purchase result arrived.',
          kResultTimeoutCode,
        );
      },
    );
  }

  /// Before opening the purchase sheet, settles what this store account
  /// already owns; a non-null result means the sheet stays closed.
  /// 1. Unfinished Premium transactions are verified and finished (StoreKit
  ///    refuses a new purchase while one is unfinished).
  /// 2. An active Premium subscription is verified for this user instead of
  ///    letting the store say only "you are already subscribed".
  /// If the store cannot be read, null: this step never blocks a purchase.
  Future<PurchaseResult?> _settleExistingSubscription() async {
    try {
      final unfinished = await _unfinishedTransactions().timeout(
        kStoreQueryTimeout,
      );
      var verified = false;
      for (final t in unfinished) {
        if (!productIds.contains(t.productId)) continue;
        if (await _verifyOnce(t.id, productId: t.productId) == null) {
          verified = true;
        }
        await _finishQuietly(t.id);
      }
      if (verified) {
        _onPurchased?.call();
        return const PurchaseResult(PurchaseOutcome.success);
      }
    } catch (e, st) {
      _report(e, st, 'iap.unfinished');
    }

    try {
      final all = await _allTransactions().timeout(kStoreQueryTimeout);
      final latest = StoreTransaction.latestActive(all, _clock(), productIds);
      if (latest == null) return null;
      final failure = await _verifyOnce(latest.id, productId: latest.productId);
      if (failure == null) {
        _onPurchased?.call();
        return const PurchaseResult(
          PurchaseOutcome.success,
          null,
          kAlreadySubscribedCode,
        );
      }
      // The store no longer sees it active (refund, lapsed): allow buying.
      if (failure.startsWith('not_premium')) return null;
      return _verifiedResult(failure);
    } catch (e, st) {
      _report(e, st, 'iap.entitlements');
      return null;
    }
  }

  /// Restores purchases made on another device or before and returns the
  /// verified result. Needs a signed-in user, like [buy].
  Future<PurchaseResult> restorePurchases() async {
    if (_userId == null) {
      return const PurchaseResult(
        PurchaseOutcome.error,
        'Sign in before restoring.',
        kSignInRequiredCode,
      );
    }
    final available = await isAvailable().timeout(
      kStoreQueryTimeout,
      onTimeout: () => false,
    );
    if (!available) {
      return const PurchaseResult(PurchaseOutcome.unavailable);
    }
    try {
      await _iap.restorePurchases().timeout(kStoreQueryTimeout);
    } catch (e, st) {
      _report(e, st, 'iap.restore');
    }
    try {
      final all = await _allTransactions().timeout(kStoreQueryTimeout);
      final latest = StoreTransaction.latestActive(all, _clock(), productIds);
      if (latest == null) {
        return const PurchaseResult(
          PurchaseOutcome.error,
          null,
          kNothingToRestoreCode,
        );
      }
      final failure = await _verifyOnce(latest.id, productId: latest.productId);
      if (failure == null) _onPurchased?.call();
      return _verifiedResult(failure);
    } catch (e, st) {
      _report(e, st, 'iap.restoreVerify');
      return const PurchaseResult(PurchaseOutcome.error);
    }
  }

  /// Binds what this store account already owns without any store prompt
  /// (no restore sheet): the latest active Premium transaction is verified
  /// for the signed-in user. Used when the consent gate opens (CONSENT-01):
  /// a purchase the server refused while a parent had not confirmed was
  /// already finished, and nothing else would send it again. True when the
  /// server verified Premium.
  Future<bool> syncOwned() async {
    if (kIsWeb || _userId == null) return false;
    try {
      final all = await _allTransactions().timeout(kStoreQueryTimeout);
      final latest = StoreTransaction.latestActive(all, _clock(), productIds);
      if (latest == null) return false;
      final failure = await _verifyOnce(latest.id, productId: latest.productId);
      if (failure != null) return false;
      _onPurchased?.call();
      return true;
    } catch (e, st) {
      _report(e, st, 'iap.syncOwned');
      return false;
    }
  }
}
