import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import '../infrastructure/purchases/purchase_service.dart';

/// The server's answer to "does this user have Premium?" (PAY-03).
///
/// - `true`/`false`: the server's verdict.
/// - `null`: could not ask (offline, signed out, RPC error). Null is not
///   "no Premium": the value in memory stays as it is.
typedef EntitlementFetcher = Future<bool?> Function();

/// `public.my_entitlement()` (Rotori contract): `{isPremium, expiresAt, …}`.
EntitlementFetcher supabaseEntitlementFetcher(
  SupabaseClient client, {
  PurchaseErrorReporter? report,
}) => () async {
  try {
    if (client.auth.currentUser == null) return null;
    final data = await client.rpc<dynamic>('my_entitlement');
    if (data is Map && data['isPremium'] is bool) {
      return data['isPremium'] as bool;
    }
    return null;
  } catch (e, st) {
    report?.call(e, st, 'premium.entitlement');
    return null;
  }
};

/// Premium as the server verified it, held in memory only.
///
/// Ported from Rotori's `PremiumNotifier` without its offline cache, grace
/// windows or debug flag: a stored boolean would be a forgeable entitlement
/// (PAY-02), so after each launch Premium is off until `my_entitlement()`
/// answers. It is asked on start, on every sign-in and after the server
/// verified a purchase or restore; sign-out drops it to false at once.
///
/// It also owns the [PurchaseService] stream: purchase events are only
/// listened to while someone is signed in, because a purchase is tied to an
/// account on the server.
class PremiumEntitlement extends ChangeNotifier
    implements ValueListenable<bool> {
  PremiumEntitlement({
    required this._userId,
    required this._userChanges,
    required this._fetch,
    this.purchases,
  });

  /// The real app: Supabase auth and the server RPC.
  factory PremiumEntitlement.supabase(SupabaseClient client) {
    return PremiumEntitlement(
      userId: () => client.auth.currentUser?.id,
      userChanges: client.auth.onAuthStateChange.map((s) => s.session?.user.id),
      fetch: supabaseEntitlementFetcher(client),
      purchases: PurchaseService(supabase: client),
    );
  }

  final String? Function() _userId;
  final Stream<Object?> _userChanges;
  final EntitlementFetcher _fetch;

  /// Null when this build cannot sell (tests, unsupported platform).
  final PurchaseService? purchases;

  /// Called when the server refused a stream-delivered purchase for want
  /// of a parent's confirmation (CONSENT-01); the app refreshes consent.
  void Function()? onConsentRequired;

  StreamSubscription<Object?>? _auth;
  String? _owner;
  bool _isPremium = false;
  bool _disposed = false;

  /// Whether the server says the signed-in user has Premium. Default false.
  bool get isPremium => _isPremium;

  @override
  bool get value => _isPremium;

  /// The signed-in user id, or null.
  String? get userId => _userId();
  bool get signedIn => userId != null;

  void start() {
    _auth ??= _userChanges.listen((_) => _userChanged());
    _userChanged();
  }

  void _userChanged() {
    final user = _userId();
    if (user != _owner) {
      _owner = user;
      _set(false);
    }
    if (user == null) {
      purchases?.stop();
    } else {
      purchases?.listen(
        onPurchased: refresh,
        onConsentRequired: () => onConsentRequired?.call(),
      );
    }
    unawaited(refresh());
    if (!_disposed) notifyListeners();
  }

  /// Asks the server again. A null answer keeps the current value; an
  /// answer for a user who has since signed out or changed is dropped.
  Future<void> refresh() async {
    final owner = _userId();
    if (owner == null) {
      _set(false);
      return;
    }
    final answer = await _fetch();
    if (_disposed || answer == null || _userId() != owner) return;
    _set(answer);
  }

  /// The consent gate opened for the signed-in user (CONSENT-01): what the
  /// store account already owns is bound silently, then Premium is asked
  /// again. A purchase refused while consent was missing is retried here.
  Future<void> consentAllowed() async {
    final service = purchases;
    if (_disposed || service == null || !signedIn) return;
    await service.syncOwned();
    if (!_disposed) await refresh();
  }

  void _set(bool value) {
    if (_disposed || value == _isPremium) return;
    _isPremium = value;
    notifyListeners();
  }

  @override
  void dispose() {
    _disposed = true;
    _auth?.cancel();
    purchases?.dispose();
    super.dispose();
  }
}

/// Puts the entitlement above the navigator. Absent when the build cannot
/// sell (no server, unsupported platform, tests): screens then show the
/// "not on sale" state.
class PremiumScope extends InheritedNotifier<PremiumEntitlement> {
  const PremiumScope({
    super.key,
    required PremiumEntitlement entitlement,
    required super.child,
  }) : super(notifier: entitlement);

  static PremiumEntitlement? maybeOf(BuildContext context) =>
      context.dependOnInheritedWidgetOfExactType<PremiumScope>()?.notifier;
}
