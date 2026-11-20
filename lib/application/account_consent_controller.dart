import 'dart:async';

import 'package:flutter/widgets.dart';

import '../domain/account_consent.dart';

/// A consent call the server refused, with its fixed label (see
/// [consentErrorText]).
class ConsentException implements Exception {
  const ConsentException(this.code, {this.retryAfterSeconds});
  final String code;

  /// 429 cooldown: seconds until the next send is allowed, when known.
  final int? retryAfterSeconds;

  @override
  String toString() => 'ConsentException($code)';
}

/// The answer to a parent e-mail request.
class ParentConsentSent {
  const ParentConsentSent({this.parentEmailMasked, this.expiresAt});
  final String? parentEmailMasked;
  final DateTime? expiresAt;
}

/// The server side of CONSENT-01 (supabase/PARENTAL_CONSENT.md). Every
/// method throws [ConsentException] on a refusal.
abstract interface class ConsentBackend {
  Future<AccountConsent> myConsent();
  Future<AccountConsent> declareBirthYear(int year);
  Future<ParentConsentSent> requestParentConsent(
    String parentEmail, {
    String? parentName,
  });
}

/// Cooldown between parent e-mails (server: 60 s).
const Duration parentEmailCooldown = Duration(seconds: 60);

/// The signed-in account's age and parental consent, as the server says,
/// held in memory only (like `PremiumEntitlement`): refreshed on sign-in
/// and app resume, dropped on sign-out.
///
/// A birth year chosen before sign-in is kept here in memory and declared
/// right after sign-in. Under 13 nothing goes to the server and
/// [underAgeBlocked] stays set for this run of the app, so the same device
/// does not simply offer the question again.
class AccountConsentController extends ChangeNotifier {
  AccountConsentController(
    this.backend, {
    required this._userId,
    required this._userChanges,
    DateTime Function()? clock,
  }) : _clock = clock ?? DateTime.now;

  final ConsentBackend backend;
  final String? Function() _userId;
  final Stream<Object?> _userChanges;
  final DateTime Function() _clock;

  StreamSubscription<Object?>? _auth;
  String? _owner;
  bool _disposed = false;
  Future<void>? _refreshing;
  int? _refreshRevision;
  int _ownerRevision = 0;

  AccountConsent? _consent;
  int? _pendingBirthYear;
  bool _underAgeBlocked = false;
  DateTime? _cooldownUntil;

  /// The server's answer for the signed-in user; null before it arrives.
  AccountConsent? get consent => _consent;

  /// A birth year chosen before sign-in, not yet declared.
  int? get pendingBirthYear => _pendingBirthYear;

  /// An under-13 year was entered on this device in this run.
  bool get underAgeBlocked => _underAgeBlocked;

  DateTime get now => _clock();
  int get currentYear => _clock().toUtc().year;
  bool get signedIn => _userId() != null;

  ConsentGate get gate {
    if (!signedIn) return ConsentGate.signedOut;
    final c = _consent;
    if (c == null) return ConsentGate.unknown;
    if (c.status == ConsentStatus.undeclared) return ConsentGate.needsBirthYear;
    return c.allowsAccountActions
        ? ConsentGate.allowed
        : ConsentGate.needsParent;
  }

  /// Seconds before another parent e-mail may be sent; 0 when it may.
  int get resendWaitSeconds {
    final last = _consent?.lastSentAt;
    var until = _cooldownUntil;
    if (last != null) {
      final fromServer = last.add(parentEmailCooldown);
      if (until == null || fromServer.isAfter(until)) until = fromServer;
    }
    if (until == null) return 0;
    final left = until.difference(_clock()).inMilliseconds;
    return left <= 0 ? 0 : (left / 1000).ceil();
  }

  void start() {
    _auth ??= _userChanges.listen((_) => _userChanged());
    _userChanged();
  }

  void _userChanged() {
    final user = _userId();
    if (user == _owner) return;
    // A year typed before someone else's sign-in must not follow a
    // sign-out to the next account.
    if (user == null && _owner != null) _pendingBirthYear = null;
    _owner = user;
    _ownerRevision++;
    _consent = null;
    _cooldownUntil = null;
    _notify();
    if (user != null) unawaited(refresh());
  }

  /// Chooses a birth year before sign-in. Returns its band; under 13 the
  /// year is not kept and [underAgeBlocked] is set.
  AgeBand rememberBirthYear(int year) {
    final band = ageBandFor(year, currentYear);
    if (band == AgeBand.underMinimum) {
      _pendingBirthYear = null;
      _underAgeBlocked = true;
    } else {
      _pendingBirthYear = year;
    }
    _notify();
    return band;
  }

  /// Asks the server again. Concurrent calls share one request; an answer
  /// for a user who has since changed is dropped. Never throws.
  Future<void> refresh() {
    final owner = _userId();
    if (owner == null) return Future<void>.value();
    final revision = _ownerRevision;
    final active = _refreshing;
    if (active != null && _refreshRevision == revision) return active;

    late final Future<void> request;
    request = _refresh(owner, revision).whenComplete(() {
      if (identical(_refreshing, request)) {
        _refreshing = null;
        _refreshRevision = null;
      }
    });
    _refreshing = request;
    _refreshRevision = revision;
    return request;
  }

  Future<void> _refresh(String owner, int revision) async {
    AccountConsent answer;
    try {
      answer = await backend.myConsent();
    } catch (_) {
      return; // Unknown: keep what is known; the server still enforces.
    }
    if (_disposed || _userId() != owner || _ownerRevision != revision) return;
    _consent = answer;
    _notify();
    final year = _pendingBirthYear;
    if (answer.status == ConsentStatus.undeclared && year != null) {
      try {
        await declareBirthYear(year);
      } on ConsentException {
        // Shown when the user next meets a gate.
      }
    }
  }

  /// Declares the signed-in user's birth year. Under 13 (checked here
  /// first) the server is not called: throws `under_minimum_age` and sets
  /// [underAgeBlocked]; the screen then removes the account.
  Future<AccountConsent> declareBirthYear(int year) async {
    if (ageBandFor(year, currentYear) == AgeBand.underMinimum) {
      _pendingBirthYear = null;
      _underAgeBlocked = true;
      _notify();
      throw const ConsentException('under_minimum_age');
    }
    final owner = _userId();
    final revision = _ownerRevision;
    try {
      final answer = await backend.declareBirthYear(year);
      _pendingBirthYear = null;
      if (!_disposed && _userId() == owner) _consent = answer;
      _notify();
      return answer;
    } on ConsentException catch (e) {
      if (e.code == 'under_minimum_age') {
        _pendingBirthYear = null;
        _underAgeBlocked = true;
        _notify();
      } else if (e.code == 'birth_year_already_set') {
        _pendingBirthYear = null;
        // Not [refresh]: this may run inside it and would wait on itself.
        if (owner != null && _userId() == owner && _ownerRevision == revision) {
          await _refresh(owner, revision);
        }
      }
      rethrow;
    }
  }

  /// Sends (or re-sends) the confirmation link to a parent. On a 429 the
  /// cooldown is kept so the screen can count down.
  Future<void> sendParentEmail(String email, {String? name}) async {
    final owner = _userId();
    final revision = _ownerRevision;
    try {
      final sent = await backend.requestParentConsent(
        email.trim(),
        parentName: name == null || name.trim().isEmpty ? null : name.trim(),
      );
      if (_disposed || _userId() != owner || _ownerRevision != revision) {
        return;
      }
      final at = _clock().toUtc();
      _cooldownUntil = at.add(parentEmailCooldown);
      final c = _consent ?? AccountConsent.undeclared;
      _consent = c.copyWith(
        status: ConsentStatus.pending,
        parentEmailMasked: sent.parentEmailMasked,
        expiresAt: sent.expiresAt,
        lastSentAt: at,
      );
      _notify();
    } on ConsentException catch (e) {
      final wait = e.retryAfterSeconds;
      if (e.code == 'rate_limited' && wait != null && wait > 0) {
        _cooldownUntil = _clock().toUtc().add(Duration(seconds: wait));
        _notify();
      } else if (e.code == 'already_confirmed' ||
          e.code == 'consent_not_required' ||
          e.code == 'consent_revoked') {
        if (_userId() == owner && _ownerRevision == revision) await refresh();
      }
      rethrow;
    }
  }

  void _notify() {
    if (!_disposed) notifyListeners();
  }

  @override
  void dispose() {
    _disposed = true;
    _auth?.cancel();
    super.dispose();
  }
}

/// Puts the consent state above the navigator. Present only in builds
/// with a server; without it no gate is shown and sign-in asks no age.
class AccountConsentScope extends InheritedNotifier<AccountConsentController> {
  const AccountConsentScope({
    super.key,
    required AccountConsentController controller,
    required super.child,
  }) : super(notifier: controller);

  static AccountConsentController? maybeOf(BuildContext context) => context
      .dependOnInheritedWidgetOfExactType<AccountConsentScope>()
      ?.notifier;

  static AccountConsentController? read(BuildContext context) =>
      context.getInheritedWidgetOfExactType<AccountConsentScope>()?.notifier;
}
