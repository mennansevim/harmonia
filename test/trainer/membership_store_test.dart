// Membership page with a store (PAY-03): prices only from the store, the
// signed-out path through the choir email-code sign-in and back, the empty
// catalog state, buy, restore and the other-account way out. All fakes; no
// real StoreKit/Play.

import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:in_app_purchase/in_app_purchase.dart';
import 'package:resonia/application/account_consent_controller.dart';
import 'package:resonia/application/premium_entitlement.dart';
import 'package:resonia/choir/online/consent_screens.dart';
import 'package:resonia/domain/account_consent.dart';
import 'package:resonia/choir/online/online_choir_controller.dart';
import 'package:resonia/infrastructure/purchases/purchase_service.dart';
import 'package:resonia/trainer/domain/pro_plan.dart';
import 'package:resonia/trainer/settings/membership_screen.dart';
import 'package:resonia/trainer/ui/kit.dart';

import '../choir/support/fake_choir_backend.dart';
import '../choir/support/fake_consent_backend.dart';

// Test fixtures standing in for the store's answer.
final _monthly = ProductDetails(
  id: kAppStoreMonthlyProductId,
  title: 'Premium Aylık',
  description: '',
  price: '₺99,00',
  rawPrice: 99,
  currencyCode: 'TRY',
);
final _yearly = ProductDetails(
  id: kAppStoreYearlyProductId,
  title: 'Premium Yıllık',
  description: '',
  price: '₺600,00',
  rawPrice: 600,
  currencyCode: 'TRY',
);

class _Purchases extends PurchaseService {
  _Purchases(this.catalog) : super(playStore: false);
  ProductCatalog catalog;
  PurchaseResult buyResult = const PurchaseResult(PurchaseOutcome.success);
  PurchaseResult restoreResult = const PurchaseResult(PurchaseOutcome.success);
  final bought = <(String, String?)>[];
  int restores = 0;

  @override
  Future<ProductCatalog> loadCatalog() async => catalog;

  @override
  Future<PurchaseResult> buy(ProductDetails product, {String? offerToken}) {
    bought.add((product.id, offerToken));
    return Future.value(buyResult);
  }

  @override
  Future<PurchaseResult> restorePurchases() async {
    restores++;
    return restoreResult;
  }

  @override
  void listen({
    required void Function() onPurchased,
    void Function(String message)? onError,
    void Function()? onConsentRequired,
  }) {}

  @override
  void stop() {}
}

void main() {
  late FakeChoirServer server;
  late FakeChoirBackend backend;
  late _Purchases purchases;
  late bool serverPremium;

  setUp(() {
    server = FakeChoirServer();
    backend = FakeChoirBackend(server);
    serverPremium = false;
    purchases = _Purchases(
      ProductCatalog(
        ProductCatalogStatus.ready,
        monthly: _monthly,
        yearly: _yearly,
        yearlyTrialDays: 7,
      ),
    );
  });

  Future<PremiumEntitlement> open(
    WidgetTester tester, {
    FakeConsentBackend? consentServer,
    bool sales = true,
  }) async {
    tester.view.physicalSize = const Size(1200, 2600);
    tester.view.devicePixelRatio = 2;
    addTearDown(tester.view.reset);
    final online = OnlineChoirController(backend)..start();
    addTearDown(online.dispose);
    final premium = PremiumEntitlement(
      userId: () => backend.userId,
      userChanges: backend.userChanges,
      fetch: () async => backend.userId == null ? null : serverPremium,
      purchases: purchases,
    )..start();
    addTearDown(premium.dispose);
    final app = MaterialApp(
      theme: trainerTheme(),
      locale: const Locale('tr'),
      supportedLocales: const [Locale('en'), Locale('tr')],
      localizationsDelegates: GlobalMaterialLocalizations.delegates,
      home: MembershipScreen(sales: sales),
    );
    AccountConsentController? consent;
    if (consentServer != null) {
      consent = AccountConsentController(
        consentServer,
        userId: () => backend.userId,
        userChanges: backend.userChanges,
      )..start();
      addTearDown(consent.dispose);
    }
    await tester.pumpWidget(
      OnlineChoirScope(
        controller: online,
        child: PremiumScope(
          entitlement: premium,
          child: consent == null
              ? app
              : AccountConsentScope(controller: consent, child: app),
        ),
      ),
    );
    await tester.pumpAndSettle();
    return premium;
  }

  Future<void> tap(WidgetTester tester, Finder f) async {
    await tester.ensureVisible(f);
    await tester.pumpAndSettle();
    await tester.tap(f);
    await tester.pumpAndSettle();
  }

  String ctaLabel(WidgetTester tester) =>
      tester.widget<BigButton>(find.byKey(const Key('membership_cta'))).label;

  testWidgets('signed out: store prices, sign in by email code, back to the '
      'same offer', (tester) async {
    await open(tester);

    // Prices are the store's, yearly with its trial and monthly equivalent.
    expect(find.text('₺600,00 / yıl'), findsOneWidget);
    expect(find.text('7 gün ücretsiz, sonra ₺600,00 / yıl'), findsOneWidget);
    expect(find.textContaining('aylık ₺50,00'), findsOneWidget);
    expect(find.text('Fiyat henüz belirlenmedi'), findsNothing);
    expect(ctaLabel(tester), 'Satın almak için giriş yap');
    expect(find.byKey(const Key('membership_sign_in_note')), findsOneWidget);
    expect(find.byKey(const Key('membership_auto_renew')), findsOneWidget);
    expect(find.byKey(const Key('membership_privacy')), findsOneWidget);

    // Pick monthly first: the choice must survive the sign-in round trip.
    await tap(tester, find.byKey(const Key('membership_period_monthly')));
    expect(find.text('₺99,00 / ay'), findsOneWidget);

    await tap(tester, find.byKey(const Key('membership_cta')));
    expect(purchases.bought, isEmpty);
    expect(find.byKey(const Key('sign_in_email')), findsOneWidget);
    await tester.enterText(
      find.byKey(const Key('sign_in_email')),
      'ogrenci@ornek.org',
    );
    await tester.pump();
    await tap(tester, find.byKey(const Key('sign_in_consent')));
    await tap(tester, find.byKey(const Key('sign_in_send')));
    await tester.enterText(find.byKey(const Key('sign_in_code')), '123456');
    await tester.pump();
    await tap(tester, find.byKey(const Key('sign_in_verify')));

    // Back on membership, signed in, monthly still chosen.
    expect(find.byType(MembershipScreen), findsOneWidget);
    expect(find.text('₺99,00 / ay'), findsOneWidget);
    expect(ctaLabel(tester), 'Premium’a geç');

    await tap(tester, find.byKey(const Key('membership_cta')));
    expect(purchases.bought, [(kAppStoreMonthlyProductId, null)]);
  });

  testWidgets('signed in, yearly: trial label, buy, Premium from the server', (
    tester,
  ) async {
    server.sentCodes['a@b.org'] = '';
    await backend.verifyEmailCode('a@b.org', '');
    final premium = await open(tester);
    expect(ctaLabel(tester), '7 gün ücretsiz dene');

    serverPremium = true; // The server verified the purchase.
    await tap(tester, find.byKey(const Key('membership_cta')));

    expect(purchases.bought, [(kAppStoreYearlyProductId, null)]);
    expect(premium.isPremium, isTrue);
    expect(find.byKey(const Key('membership_active')), findsOneWidget);
    expect(find.byKey(const Key('membership_manage')), findsOneWidget);
    expect(find.byKey(const Key('membership_cta')), findsNothing);
  });

  testWidgets('no products from the store: price not set, nothing to buy, '
      'restore still reachable', (tester) async {
    purchases.catalog = const ProductCatalog(
      ProductCatalogStatus.notConfigured,
    );
    await open(tester);

    expect(find.text('Fiyat henüz belirlenmedi'), findsOneWidget);
    final cta = tester.widget<BigButton>(
      find.byKey(const Key('membership_cta')),
    );
    expect(cta.onPressed, isNull);
    expect(find.textContaining('₺'), findsNothing);
    expect(find.byKey(const Key('membership_restore')), findsOneWidget);
    expect(find.byKey(const Key('membership_retry')), findsNothing);
  });

  testWidgets('sales switch off (shipped default): store products are not '
      'offered, nothing can be bought', (tester) async {
    expect(ProPlan.salesEnabled, isFalse);
    server.sentCodes['a@b.org'] = '';
    await backend.verifyEmailCode('a@b.org', '');
    await open(tester, sales: false);

    expect(find.textContaining('₺'), findsNothing);
    expect(find.text('Henüz satışta değil'), findsOneWidget);
    final cta = tester.widget<BigButton>(
      find.byKey(const Key('membership_cta')),
    );
    expect(cta.onPressed, isNull);
    expect(find.byKey(const Key('membership_restore')), findsNothing);
    expect(purchases.bought, isEmpty);
  });

  testWidgets('store unreachable offers a retry', (tester) async {
    purchases.catalog = const ProductCatalog(
      ProductCatalogStatus.storeUnavailable,
    );
    await open(tester);
    expect(find.byKey(const Key('membership_retry')), findsOneWidget);

    purchases.catalog = ProductCatalog(
      ProductCatalogStatus.ready,
      monthly: _monthly,
    );
    await tap(tester, find.byKey(const Key('membership_retry')));
    expect(find.text('₺99,00 / ay'), findsOneWidget);
  });

  testWidgets('restore tied to another account shows the store way out', (
    tester,
  ) async {
    server.sentCodes['a@b.org'] = '';
    await backend.verifyEmailCode('a@b.org', '');
    purchases.restoreResult = const PurchaseResult(
      PurchaseOutcome.error,
      null,
      kOtherAccountCode,
    );
    await open(tester);

    await tap(tester, find.byKey(const Key('membership_restore')));

    expect(purchases.restores, 1);
    expect(find.byKey(const Key('membership_error')), findsOneWidget);
    expect(find.byKey(const Key('membership_manage_link')), findsOneWidget);
  });

  testWidgets('voided Play restore explains that Premium stays closed', (
    tester,
  ) async {
    server.sentCodes['a@b.org'] = '';
    await backend.verifyEmailCode('a@b.org', '');
    purchases.restoreResult = const PurchaseResult(
      PurchaseOutcome.error,
      null,
      kPurchaseVoidedCode,
    );
    await open(tester);

    await tap(tester, find.byKey(const Key('membership_restore')));

    expect(
      find.textContaining('mağaza tarafından iade edildi'),
      findsOneWidget,
    );
    expect(find.byKey(const Key('membership_manage_link')), findsNothing);
  });

  testWidgets('Sandbox restore cannot unlock live Premium', (tester) async {
    server.sentCodes['a@b.org'] = '';
    await backend.verifyEmailCode('a@b.org', '');
    purchases.restoreResult = const PurchaseResult(
      PurchaseOutcome.error,
      null,
      kPurchaseEnvironmentDisabledCode,
    );
    await open(tester);

    await tap(tester, find.byKey(const Key('membership_restore')));

    expect(
      find.textContaining('Test satın almaları canlı Premium açamaz'),
      findsOneWidget,
    );
    expect(find.byKey(const Key('membership_manage_link')), findsNothing);
  });

  testWidgets('signed out restore goes to sign-in, not the store', (
    tester,
  ) async {
    await open(tester);

    await tap(tester, find.byKey(const Key('membership_restore')));

    expect(purchases.restores, 0);
    expect(find.byKey(const Key('sign_in_email')), findsOneWidget);
  });

  group('parental consent (CONSENT-01)', () {
    Future<void> signIn() async {
      server.sentCodes['genc@ornek.org'] = '';
      await backend.verifyEmailCode('genc@ornek.org', '');
    }

    testWidgets('a minor waiting for a parent: buy and restore open the '
        'consent step, the store is not called', (tester) async {
      await signIn();
      final consentServer = FakeConsentBackend()
        ..current = FakeConsentBackend.minor(sent: true);
      await open(tester, consentServer: consentServer);

      expect(find.byKey(const Key('consent_gate')), findsOneWidget);
      await tap(tester, find.byKey(const Key('membership_cta')));
      expect(find.byType(ParentConsentScreen), findsOneWidget);
      expect(purchases.bought, isEmpty);

      Navigator.of(tester.element(find.byType(ParentConsentScreen))).pop();
      await tester.pumpAndSettle();
      await tap(tester, find.byKey(const Key('membership_restore')));
      expect(find.byType(ParentConsentScreen), findsOneWidget);
      expect(purchases.restores, 0);
    });

    testWidgets('confirmed minor buys as usual', (tester) async {
      await signIn();
      final consentServer = FakeConsentBackend()
        ..current = FakeConsentBackend.minor(sent: true);
      consentServer.confirm();
      await open(tester, consentServer: consentServer);

      expect(find.byKey(const Key('consent_gate')), findsNothing);
      await tap(tester, find.byKey(const Key('membership_cta')));
      expect(purchases.bought, hasLength(1));
    });

    testWidgets('a server refusal reads as a consent message', (tester) async {
      await signIn();
      purchases.buyResult = const PurchaseResult(
        PurchaseOutcome.error,
        null,
        kParentalConsentRequired,
      );
      await open(
        tester,
        consentServer: FakeConsentBackend()
          ..current = const AccountConsent(
            status: ConsentStatus.notRequired,
            ageBand: AgeBand.adult,
          ),
      );

      await tap(tester, find.byKey(const Key('membership_cta')));
      expect(
        find.text(consentErrorText(kParentalConsentRequired, (t, _) => t)),
        findsOneWidget,
      );
    });
  });
}
