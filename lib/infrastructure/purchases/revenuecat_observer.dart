// RevenueCat — yalnız GÖZLEMCİ (observer mode / PurchasesAreCompletedByMyApp).
//
// Satın almayı uygulamanın kendi `in_app_purchase` kodu yapar ve bitirir;
// yetkinin TEK kaynağı hâlâ Supabase `subscriptions` tablosudur
// (`verify-subscription` + mağaza bildirimleri). RevenueCat burada yalnız
// işlemleri okuyup gelir analitiği (MRR, deneme → ücretli dönüşüm, churn,
// kohort) üretir. Hiçbir yetki kararı RevenueCat'e bakmaz.
//
// Güvenlik kuralları:
// - Varsayılan değerler RevenueCat'in PUBLIC SDK anahtarlarıdır (gizli
//   değildir, uygulamaya gömülmek için tasarlanmıştır). Gerekirse
//   `--dart-define=REVENUECAT_IOS_KEY=...` / `REVENUECAT_ANDROID_KEY=...` ile
//   ezilir; boş verilirse her çağrı sessizce no-op olur. Web ve masaüstünde
//   anahtar seçilmez, yine no-op.
// - Hiçbir hata satın alma akışına sızmaz; hepsi yutulur.
// - RevenueCat kullanıcı kimliği = Supabase `auth.users.id`, böylece aynı
//   kullanıcı iOS ve Android'de tek müşteri olarak görünür.

import 'dart:async';
import 'dart:io' show Platform;

import 'package:flutter/foundation.dart';
import 'package:purchases_flutter/purchases_flutter.dart';

class RevenueCatObserver {
  RevenueCatObserver._();

  static const String _iosKey = String.fromEnvironment(
    'REVENUECAT_IOS_KEY',
    defaultValue: 'appl_ZJKVjgyHNWZLvAgaCLURgCaPxcU',
  );
  static const String _androidKey = String.fromEnvironment(
    'REVENUECAT_ANDROID_KEY',
    defaultValue: 'goog_oQojnsOMBSgNNaoiejxVxRKYdXI',
  );

  static bool _ready = false;
  static String? _userId;
  static StreamSubscription<String?>? _auth;

  /// Bu derlemede RevenueCat açık mı (platform destekli ve anahtar verilmiş).
  static bool get enabled => _ready;

  static String get _key {
    if (kIsWeb) return '';
    if (Platform.isIOS) return _iosKey;
    if (Platform.isAndroid) return _androidKey;
    return '';
  }

  /// Açılışta bir kez, Supabase başlatıldıktan sonra çağrılır.
  /// [userChanges] her oturum değişikliğinde güncel kullanıcı kimliğini verir.
  static Future<void> start({
    required String? currentUserId,
    required Stream<String?> userChanges,
  }) async {
    final key = _key;
    if (key.isEmpty || _ready) return;
    try {
      final config = PurchasesConfiguration(key)
        ..appUserID = currentUserId
        ..purchasesAreCompletedBy = PurchasesAreCompletedByMyApp(
          storeKitVersion: StoreKitVersion.storeKit2,
        );
      await Purchases.configure(config);
      _ready = true;
      _userId = currentUserId;
      if (currentUserId != null) unawaited(_sync());
      _auth = userChanges.listen((id) => unawaited(_identify(id)));
    } catch (e) {
      debugPrint('RevenueCat configure failed: $e');
    }
  }

  static Future<void> _identify(String? userId) async {
    if (!_ready || userId == _userId) return;
    final previous = _userId;
    _userId = userId;
    try {
      if (userId == null) {
        if (previous != null) await Purchases.logOut();
      } else {
        await Purchases.logIn(userId);
        // RevenueCat önerisi: geçmiş abonelikleri her açılışta değil,
        // giriş yapıldığında senkronla.
        await _sync();
      }
    } catch (e) {
      debugPrint('RevenueCat identify failed: $e');
    }
  }

  static Future<void> _sync() async {
    try {
      await Purchases.syncPurchasesForResult();
    } catch (e) {
      debugPrint('RevenueCat sync failed: $e');
    }
  }

  /// Uygulamanın kendi kodu yeni bir satın almayı tamamladığında çağrılır
  /// (sunucu doğrulamasından sonra). iOS'ta StoreKit 2 işlemini RevenueCat'e
  /// hemen bildirir; Android'de satın almaları senkronlar.
  static void recordPurchase(String productId) {
    if (!_ready) return;
    unawaited(() async {
      try {
        if (Platform.isIOS) {
          await Purchases.recordPurchase(productId);
        } else {
          await Purchases.syncPurchasesForResult();
        }
      } catch (e) {
        debugPrint('RevenueCat recordPurchase failed: $e');
      }
    }());
  }

  @visibleForTesting
  static Future<void> resetForTest() async {
    await _auth?.cancel();
    _auth = null;
    _ready = false;
    _userId = null;
  }
}
