import 'package:flutter/foundation.dart' show TargetPlatform;
import 'package:flutter_test/flutter_test.dart';
import 'package:resonia/infrastructure/purchases/subscription_management.dart';

void main() {
  test('Android goes to Google Play subscriptions for this app', () {
    final uri = SubscriptionManagement.storeUrlFor(TargetPlatform.android);
    expect(uri.host, 'play.google.com');
    expect(uri.queryParameters['package'], 'com.mennansevim.vocalart');
    expect(uri.queryParameters['sku'], 'premium');
  });

  test('iOS uses the App Store subscriptions link', () {
    final uri = SubscriptionManagement.storeUrlFor(TargetPlatform.iOS);
    expect(uri.host, 'apps.apple.com');
  });
}
