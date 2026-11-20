import 'dart:async';

import 'package:supabase_flutter/supabase_flutter.dart';

import '../../application/account_consent_controller.dart';
import '../../domain/account_consent.dart';

/// CONSENT-01 against Supabase: the `declare_birth_year` and
/// `my_account_consent` RPCs and the `parent-consent` Edge Function
/// (contract: supabase/PARENTAL_CONSENT.md).
class SupabaseConsentBackend implements ConsentBackend {
  SupabaseConsentBackend(this.client);
  final SupabaseClient client;

  static const _rpcCodes = [
    'under_minimum_age',
    'birth_year_already_set',
    'birth_year_invalid',
  ];

  @override
  Future<AccountConsent> myConsent() =>
      _rpc(() => client.rpc<dynamic>('my_account_consent'));

  @override
  Future<AccountConsent> declareBirthYear(int year) => _rpc(
    () => client.rpc<dynamic>('declare_birth_year', params: {'y': year}),
  );

  Future<AccountConsent> _rpc(Future<dynamic> Function() call) async {
    try {
      return AccountConsent.fromJson(await call());
    } on PostgrestException catch (e) {
      final m = e.message.toLowerCase();
      if (m.contains('not signed in')) {
        throw const ConsentException('unauthorized');
      }
      for (final code in _rpcCodes) {
        if (m.contains(code)) throw ConsentException(code);
      }
      throw ConsentException(e.code ?? 'unknown');
    } on ConsentException {
      rethrow;
    } catch (_) {
      throw const ConsentException('network');
    }
  }

  @override
  Future<ParentConsentSent> requestParentConsent(
    String parentEmail, {
    String? parentName,
  }) async {
    try {
      final response = await client.functions.invoke(
        'parent-consent',
        body: {'parentEmail': parentEmail, 'parentName': ?parentName},
      );
      return _sent(response.data);
    } on FunctionException catch (e) {
      throw parentConsentError(e.status, e.details);
    } catch (_) {
      throw const ConsentException('network');
    }
  }

  static ParentConsentSent _sent(Object? data) {
    final m = data is Map ? data : const {};
    final expires = m['expiresAt'];
    return ParentConsentSent(
      parentEmailMasked: m['parentEmailMasked'] as String?,
      expiresAt: expires is String ? DateTime.tryParse(expires)?.toUtc() : null,
    );
  }
}

/// Maps a `parent-consent` refusal (`{error, reason?, retryAfterSeconds?}`)
/// to a [ConsentException]. A cooldown 429 without a number waits the
/// server's 60 s; the daily limit carries no wait.
ConsentException parentConsentError(int status, Object? body) {
  final m = body is Map ? body : const {};
  final error = m['error'];
  final code = error is String && error.isNotEmpty
      ? error
      : status == 401
      ? 'unauthorized'
      : 'http_$status';
  int? wait = (m['retryAfterSeconds'] as num?)?.toInt();
  if (code == 'rate_limited' && wait == null && m['reason'] == 'cooldown') {
    wait = parentEmailCooldown.inSeconds;
  }
  return ConsentException(code, retryAfterSeconds: wait);
}
