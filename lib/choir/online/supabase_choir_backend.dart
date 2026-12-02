import 'dart:async';
import 'dart:convert';
import 'dart:io';
import 'dart:math';

import 'package:crypto/crypto.dart';
import 'package:flutter/foundation.dart';
import 'package:google_sign_in/google_sign_in.dart';
import 'package:sign_in_with_apple/sign_in_with_apple.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import '../domain/choir.dart';
import 'choir_backend.dart';
import '../domain/festival.dart';

/// [ChoirBackend] on Supabase (ADR-041). Writes go only through the SQL
/// functions in `supabase/migrations`; reads rely on RLS.
class SupabaseChoirBackend implements ChoirBackend {
  SupabaseChoirBackend(this.client);
  final SupabaseClient client;

  @override
  String? get userId => client.auth.currentUser?.id;

  @override
  String? get email => client.auth.currentUser?.email;

  @override
  Stream<String?> get userChanges =>
      client.auth.onAuthStateChange.map((s) => s.session?.user.id);

  @override
  Future<void> sendEmailCode(String email) =>
      _call(() => client.auth.signInWithOtp(email: email.trim()));

  @override
  Future<void> verifyEmailCode(String email, String code) => _call(
    () => client.auth.verifyOTP(
      type: OtpType.email,
      email: email.trim(),
      token: code.trim(),
    ),
  );

  @override
  Future<String?> signInWithApple() => _call(() async {
    // Apple embeds the hash of the nonce in its token; the server gets the
    // raw one and checks they match, so a token cannot be replayed.
    final random = Random.secure();
    final raw = base64Url.encode([
      for (var i = 0; i < 32; i++) random.nextInt(256),
    ]);
    final AuthorizationCredentialAppleID credential;
    try {
      credential = await SignInWithApple.getAppleIDCredential(
        scopes: const [
          AppleIDAuthorizationScopes.email,
          AppleIDAuthorizationScopes.fullName,
        ],
        nonce: sha256.convert(utf8.encode(raw)).toString(),
      );
    } on SignInWithAppleAuthorizationException catch (e) {
      if (e.code == AuthorizationErrorCode.canceled) return null;
      throw ChoirBackendException(BackendProblem.unknown, e.message);
    }
    final token = credential.identityToken;
    if (token == null) {
      throw const ChoirBackendException(
        BackendProblem.unknown,
        'Apple returned no identity token',
      );
    }
    await client.auth.signInWithIdToken(
      provider: OAuthProvider.apple,
      idToken: token,
      nonce: raw,
    );
    final name = credential.givenName?.trim();
    return name == null || name.isEmpty ? null : name;
  });

  @override
  Future<GoogleSignInOutcome> signInWithGoogle() => _call(() async {
    if (_nativeGoogle) {
      final outcome = await _signInWithGoogleNatively();
      if (outcome != null) return outcome;
    }
    final opened = await client.auth.signInWithOAuth(
      OAuthProvider.google,
      redirectTo: googleReturnLink,
      // The system browser, not an in-app view: Google refuses embedded
      // views, and the return link reopens the app (PKCE, so the code in
      // the link is useless without this device's verifier).
      authScreenLaunchMode: LaunchMode.externalApplication,
      queryParams: const {'prompt': 'select_account'},
    );
    return opened ? GoogleSignInOutcome.browser : GoogleSignInOutcome.notOpened;
  });

  /// Google's sheet inside the app: iOS names its own client
  /// ([GoogleClients.ios]); Android's Credential Manager asks for the web
  /// (server) client and finds the Android client by package name and
  /// signing-key SHA-1 in the same Google project. A key without its
  /// Android client fails to start the sheet and falls back to the browser.
  static bool get _nativeGoogle {
    if (kIsWeb) return false;
    return switch (defaultTargetPlatform) {
      TargetPlatform.iOS => GoogleClients.ios.isNotEmpty,
      TargetPlatform.android => GoogleClients.web.isNotEmpty,
      _ => false,
    };
  }

  /// `GoogleSignIn.initialize` runs once per process. Google writes the
  /// value it is given into the ID token as is; the server compares the
  /// SHA-256 of the raw nonce sent with the token against it. So Google
  /// gets the hash and the server the raw value (as with Apple).
  static Future<void>? _googleInit;
  static String? _googleRawNonce;

  static Future<void> _ensureGoogle() async {
    final pending = _googleInit;
    if (pending != null) return pending;
    final random = Random.secure();
    final raw = base64Url.encode([
      for (var i = 0; i < 32; i++) random.nextInt(256),
    ]);
    final started = GoogleSignIn.instance.initialize(
      // Android takes no client ID here, only the server one.
      clientId: defaultTargetPlatform == TargetPlatform.iOS
          ? GoogleClients.ios
          : null,
      serverClientId: GoogleClients.web,
      nonce: sha256.convert(utf8.encode(raw)).toString(),
    );
    _googleInit = started;
    try {
      await started;
      _googleRawNonce = raw;
    } on Object {
      _googleInit = null;
      _googleRawNonce = null;
      rethrow;
    }
  }

  /// The in-app sheet. Null when it could not start at all, so the caller
  /// falls back to the browser; closing it counts as done (no browser
  /// opens right after the person said no).
  Future<GoogleSignInOutcome?> _signInWithGoogleNatively() async {
    final GoogleSignInAccount account;
    try {
      await _ensureGoogle();
      if (!GoogleSignIn.instance.supportsAuthenticate()) return null;
      account = await GoogleSignIn.instance.authenticate(
        scopeHint: const ['email', 'profile'],
      );
    } on GoogleSignInException catch (e) {
      return switch (e.code) {
        GoogleSignInExceptionCode.canceled ||
        GoogleSignInExceptionCode.interrupted => GoogleSignInOutcome.canceled,
        _ => null,
      };
    }
    final idToken = account.authentication.idToken;
    if (idToken == null) {
      throw const ChoirBackendException(
        BackendProblem.unknown,
        'Google returned no identity token',
      );
    }
    // No access token on purpose (as in Rotori): the server would check it
    // against the token's at_hash, and one fetched separately may not match.
    await client.auth.signInWithIdToken(
      provider: OAuthProvider.google,
      idToken: idToken,
      nonce: _googleRawNonce,
    );
    return GoogleSignInOutcome.signedIn;
  }

  @override
  Future<void> signOut() => _call(() async {
    if (_nativeGoogle && _googleInit != null) {
      try {
        // The next Google sign-in shows the account choice again.
        await GoogleSignIn.instance.signOut();
      } on Object {
        // The server sign-out below still has to happen.
      }
    }
    await client.auth.signOut();
  });

  @override
  Future<void> deleteAccount() => _call(() async {
    try {
      await client.functions.invoke('account/delete', body: const {});
    } on FunctionException catch (e) {
      if (e.status == 409) {
        throw const ChoirBackendException(BackendProblem.conductsChoir);
      }
      rethrow;
    }
    // The user is gone on the server; only this device's session is left.
    try {
      await client.auth.signOut(scope: SignOutScope.local);
    } on AuthException {
      // Already invalid: nothing more to end.
    }
  });

  @override
  Future<List<OnlineChoir>> myChoirs() => _call(() async {
    final me = userId;
    if (me == null) return const <OnlineChoir>[];
    final rows = await client
        .from('members')
        .select('*, choirs(id, name, conductor_id, created_at)')
        .eq('user_id', me)
        .order('joined_at', ascending: true);
    return [
      for (final row in rows)
        OnlineChoir(
          choir: _choir(row['choirs'] as Map<String, dynamic>),
          me: _member(row),
        ),
    ];
  });

  @override
  Future<List<JoinRequest>> myJoinRequests() => _call(() async {
    if (userId == null) return const <JoinRequest>[];
    final rows = await client.rpc('my_join_requests') as List<dynamic>;
    return [
      for (final r in rows.cast<Map<String, dynamic>>())
        JoinRequest(
          id: r['id'] as String,
          choirId: r['choir_id'] as String,
          userId: userId!,
          displayName: '',
          choirName: r['choir_name'] as String,
          wantedPart: _part(r['wanted_part']),
          status: JoinStatus.values.byName(r['status'] as String),
          createdAt: DateTime.parse(r['created_at'] as String),
        ),
    ];
  });

  @override
  Future<String> createChoir(String name, String conductorName) => _call(
    () async =>
        await client.rpc(
              'create_choir',
              params: {'choir_name': name, 'conductor_name': conductorName},
            )
            as String,
  );

  @override
  Future<void> deleteChoir(String choirId) =>
      _call(() => client.rpc('delete_choir', params: {'c': choirId}));

  @override
  Future<String> createInvite(
    String choirId, {
    int validDays = 14,
    int? maxUses,
  }) => _call(
    () async =>
        await client.rpc(
              'create_invite',
              params: {
                'c': choirId,
                'valid_days': validDays,
                'max_uses': maxUses,
              },
            )
            as String,
  );

  @override
  Future<List<Invite>> invites(String choirId) => _call(() async {
    final rows = await client
        .from('invites')
        .select()
        .eq('choir_id', choirId)
        .order('created_at', ascending: false);
    return [
      for (final r in rows)
        Invite(
          code: r['code'] as String,
          choirId: r['choir_id'] as String,
          createdAt: DateTime.parse(r['created_at'] as String),
          expiresAt: DateTime.parse(r['expires_at'] as String),
          maxUses: r['max_uses'] as int?,
          uses: r['uses'] as int,
          revoked: r['revoked'] as bool,
        ),
    ];
  });

  @override
  Future<void> revokeInvite(String code) =>
      _call(() => client.rpc('revoke_invite', params: {'invite_code': code}));

  @override
  Future<String> previewInvite(String code) => _call(
    () async =>
        await client.rpc('preview_invite', params: {'invite_code': code})
            as String,
  );

  @override
  Future<String> requestJoin(String code, String name, ChoirPart? part) =>
      _call(
        () async =>
            await client.rpc(
                  'request_join',
                  params: {
                    'invite_code': code,
                    'name': name.trim(),
                    'wanted': part?.name,
                  },
                )
                as String,
      );

  @override
  Future<void> cancelJoinRequest(String requestId) => _call(
    () => client.rpc('cancel_join_request', params: {'request_id': requestId}),
  );

  @override
  Future<List<JoinRequest>> joinRequests(String choirId) => _call(() async {
    final rows = await client
        .from('join_requests')
        .select()
        .eq('choir_id', choirId)
        .eq('status', 'pending')
        .order('created_at', ascending: true);
    return [
      for (final r in rows)
        JoinRequest(
          id: r['id'] as String,
          choirId: r['choir_id'] as String,
          userId: r['user_id'] as String,
          displayName: r['display_name'] as String,
          wantedPart: _part(r['wanted_part']),
          status: JoinStatus.values.byName(r['status'] as String),
          createdAt: DateTime.parse(r['created_at'] as String),
        ),
    ];
  });

  @override
  Future<void> decideJoin(
    String requestId, {
    required bool approve,
    ChoirPart? part,
  }) => _call(
    () => client.rpc(
      'decide_join',
      params: {'request_id': requestId, 'approve': approve, 'part': part?.name},
    ),
  );

  @override
  Future<List<ChoirMember>> members(String choirId) => _call(() async {
    final rows = await client
        .from('members')
        .select()
        .eq('choir_id', choirId)
        .order('display_name', ascending: true);
    return [for (final r in rows) _member(r)];
  });

  @override
  Future<void> setMemberPart(String choirId, String userId, ChoirPart part) =>
      _call(
        () => client.rpc(
          'set_member_part',
          params: {'c': choirId, 'singer': userId, 'p': part.name},
        ),
      );

  @override
  Future<void> setSectionLeader(String choirId, String userId, bool leads) =>
      _call(
        () => client.rpc(
          'set_section_leader',
          params: {'c': choirId, 'singer': userId, 'leads': leads},
        ),
      );

  @override
  Future<void> removeMember(String choirId, String userId) => _call(
    () => client.rpc('remove_member', params: {'c': choirId, 'who': userId}),
  );

  @override
  Future<DriveStatus> driveStatus(String choirId) => _call(() async {
    final rows =
        await client.rpc('drive_status', params: {'c': choirId}) as List;
    if (rows.isEmpty) return const DriveStatus(connected: false);
    final r = rows.first as Map<String, dynamic>;
    return DriveStatus(
      connected: r['connected'] as bool? ?? false,
      email: r['google_email'] as String?,
    );
  });

  @override
  Future<List<Festival>> festivals() => _call(() async {
    try {
      final rows = await client
          .from('festivals')
          .select()
          .eq('published', true);
      return [
        for (final r in rows)
          Festival.fromJson({
            'id': r['id'],
            'name': r['name'],
            'city': r['city'],
            'countryCode': r['country_code'],
            'region': r['region'],
            'kind': r['kind'],
            'officialUrl': r['official_url'],
            'startsOn': r['starts_on'],
            'endsOn': r['ends_on'],
            'applyBy': r['apply_by'],
            'earlyApplyBy': r['early_apply_by'],
            'summaryTr': r['summary_tr'],
            'summaryEn': r['summary_en'],
            'checkedOn': r['checked_on'],
            'check': r['check_kind'],
          }),
      ];
    } on PostgrestException catch (e) {
      // A server not migrated to the guide yet: the bundled list stands.
      if (e.code == '42P01' || e.code == 'PGRST205') return const [];
      rethrow;
    }
  });

  @override
  Future<Uri> startDriveConnect(String choirId) => _call(() async {
    final res = await client.functions.invoke(
      'drive-oauth/start',
      body: {'choirId': choirId},
    );
    return Uri.parse((res.data as Map)['url'] as String);
  });

  static Choir _choir(Map<String, dynamic> r) => Choir(
    id: r['id'] as String,
    name: r['name'] as String,
    conductorId: r['conductor_id'] as String,
    createdAt: DateTime.parse(r['created_at'] as String),
  );

  static ChoirMember _member(Map<String, dynamic> r) => ChoirMember(
    userId: r['user_id'] as String,
    choirId: r['choir_id'] as String,
    displayName: r['display_name'] as String,
    role: ChoirRole.values.byName(r['role'] as String),
    part: _part(r['part']),
    leadsPart: r['leads_part'] as bool? ?? false,
    joinedAt: DateTime.parse(r['joined_at'] as String),
  );

  static ChoirPart? _part(Object? name) =>
      name == null ? null : ChoirPart.values.byName(name as String);

  /// Server texts become [ChoirBackendException]s.
  static Future<T> _call<T>(Future<T> Function() body) async {
    try {
      return await body();
    } on PostgrestException catch (e) {
      throw ChoirBackendException.fromMessage(e.message);
    } on FunctionException catch (e) {
      throw ChoirBackendException(
        e.status == 403 ? BackendProblem.notAllowed : BackendProblem.unknown,
        '${e.details}',
      );
    } on AuthRetryableFetchException catch (e) {
      throw ChoirBackendException(BackendProblem.offline, e.message);
    } on AuthException catch (e) {
      throw ChoirBackendException.fromMessage(e.message);
    } on SocketException catch (e) {
      throw ChoirBackendException(BackendProblem.offline, e.message);
    } on TimeoutException catch (e) {
      throw ChoirBackendException(BackendProblem.offline, '$e');
    } on Exception catch (e) {
      // package:http's ClientException: no connection.
      if ('$e'.startsWith('ClientException')) {
        throw ChoirBackendException(BackendProblem.offline, '$e');
      }
      rethrow;
    }
  }
}
