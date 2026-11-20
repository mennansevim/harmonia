import 'package:flutter/foundation.dart'
    show TargetPlatform, defaultTargetPlatform, kIsWeb;
import 'package:flutter/services.dart';
import 'package:url_launcher/url_launcher.dart';

/// Opens the store's subscription management page (ported from Rotori).
///
/// Rotori first tries StoreKit's `showManageSubscriptions` sheet through its
/// own native channel; Vocalart has no such channel yet, so the App Store
/// subscriptions link is used on iOS (it does not list TestFlight/sandbox
/// subscriptions). On Android it opens Google Play's page for this app: Play
/// policy wants the cancel path reachable from inside the app.
class SubscriptionManagement {
  SubscriptionManagement._();

  static final Uri _storeUrl = Uri.parse(
    'https://apps.apple.com/account/subscriptions',
  );
  static final Uri _playUrl = Uri.parse(
    'https://play.google.com/store/account/subscriptions'
    '?sku=premium&package=com.mennansevim.vocalart',
  );

  /// The link for [platform]; separate for tests.
  static Uri storeUrlFor(TargetPlatform platform) =>
      platform == TargetPlatform.android ? _playUrl : _storeUrl;

  static Future<void> open() async {
    try {
      await launchUrl(
        kIsWeb ? _storeUrl : storeUrlFor(defaultTargetPlatform),
        mode: LaunchMode.externalApplication,
      );
    } on PlatformException {
      // The store's own settings still manage it; give up quietly.
    }
  }
}
