import 'package:supabase_flutter/supabase_flutter.dart';

import '../../application/ranking/ranking_backend.dart';
import '../../domain/ranking/melody_duel.dart';

/// Whether the `duel_*` functions exist on the server
/// (supabase/migrations/20261206120000_melody_duels.sql, applied to the
/// remote project on 2026-12-06). Builds have them on; a build pointed at a
/// server without that migration turns them off with
/// `--dart-define=DUEL_SERVER=false`, so it never shows a duel button that
/// cannot work.
const duelServerEnabled = bool.fromEnvironment(
  'DUEL_SERVER',
  defaultValue: true,
);

/// [DuelBackend] over the `duel_*` RPCs. Error messages are their codes.
class SupabaseDuelBackend implements DuelBackend {
  SupabaseDuelBackend(this.client);
  final SupabaseClient client;

  static const _codes = {
    'not_signed_in',
    'consent_required',
    'not_joined',
    'not_friends',
    'code_unknown',
    'duel_closed',
    'too_many',
    'implausible',
  };

  Future<T> _call<T>(Future<T> Function() f) async {
    try {
      return await f();
    } on PostgrestException catch (e) {
      final code = _codes.firstWhere(
        (c) => e.message.contains(c),
        orElse: () => 'offline',
      );
      throw RankingError(code);
    }
  }

  @override
  Future<String> create({
    required String friendCode,
    required String melodyId,
    required String contentVersion,
    required DuelScore score,
  }) => _call(() async {
    final id = await client.rpc(
      'duel_create',
      params: {
        'code': friendCode,
        'melody': melodyId,
        'version': contentVersion,
        'r': score.right,
        's': score.steps,
      },
    );
    if (id is! String) throw const RankingError('offline');
    return id;
  });

  @override
  Future<void> answer(String duelId, DuelScore score) => _call(
    () => client.rpc(
      'duel_answer',
      params: {'duel': duelId, 'r': score.right, 's': score.steps},
    ),
  );

  @override
  Future<void> decline(String duelId) =>
      _call(() => client.rpc('duel_decline', params: {'duel': duelId}));

  @override
  Future<List<MelodyDuel>> list() => _call(() async {
    final rows = await client.rpc('duel_list');
    return [
      for (final r in (rows as List? ?? const [])) ?MelodyDuel.fromJson(r),
    ];
  });
}
