import 'package:supabase_flutter/supabase_flutter.dart';

import '../../application/ranking/ranking_backend.dart';
import '../../domain/ranking/ranked_attempt.dart';

/// [RankingBackend] over the `rank_*` RPCs (supabase/migrations/
/// 20261204120000_rankings.sql). Error messages are the RPCs' codes.
class SupabaseRankingBackend implements RankingBackend {
  SupabaseRankingBackend(this.client);
  final SupabaseClient client;

  static const _codes = {
    'not_signed_in',
    'consent_required',
    'not_joined',
    'nickname_invalid',
    'nickname_taken',
    'code_unknown',
    'own_code',
    'implausible',
    'out_of_window',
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

  static String _date(DateTime d) =>
      '${d.year.toString().padLeft(4, '0')}-'
      '${d.month.toString().padLeft(2, '0')}-'
      '${d.day.toString().padLeft(2, '0')}';

  static RankingProfile? _profile(Object? json) {
    if (json is! Map) return null;
    final n = json['nickname'], c = json['friendCode'];
    if (n is! String || c is! String) return null;
    return RankingProfile(nickname: n, friendCode: c);
  }

  static BoardStanding _standing(Object? json) {
    if (json is! Map) throw const RankingError('offline');
    int? asInt(Object? v) => v is int ? v : (v is num ? v.toInt() : null);
    final top = <BoardEntry>[];
    for (final row in (json['top'] as List? ?? const [])) {
      if (row is! Map) continue;
      top.add(
        BoardEntry(
          rank: asInt(row['rank']) ?? 0,
          nickname: '${row['nickname']}',
          correct: asInt(row['correct']),
          total: asInt(row['total']),
          answerMs: asInt(row['answerMs']),
          xp: asInt(row['xp']),
          me: row['me'] == true,
          friend: row['friend'] == true,
        ),
      );
    }
    return BoardStanding(
      myRank: asInt(json['myRank']),
      count: asInt(json['count']) ?? 0,
      top: top,
    );
  }

  @override
  Future<RankingProfile?> me() =>
      _call(() async => _profile(await client.rpc('rank_me')));

  @override
  Future<RankingProfile> join(String nickname) => _call(() async {
    final p = _profile(
      await client.rpc('rank_join', params: {'nick': nickname}),
    );
    if (p == null) throw const RankingError('offline');
    return p;
  });

  @override
  Future<void> leave() => _call(() => client.rpc('rank_leave'));

  @override
  Future<void> submit(String board, RankedAttempt a) => _call(
    () => client.rpc(
      'rank_submit',
      params: {'b': board, 'c': a.correct, 't': a.total, 'ms': a.answerMs},
    ),
  );

  @override
  Future<BoardStanding> board(String board, {bool friendsOnly = false}) =>
      _call(
        () async => _standing(
          await client.rpc(
            'rank_board',
            params: {'b': board, 'friends_only': friendsOnly, 'top_n': 10},
          ),
        ),
      );

  @override
  Future<void> reportWeek(DateTime monday, int xp) => _call(
    () => client.rpc('rank_report_week', params: {'w': _date(monday), 'x': xp}),
  );

  @override
  Future<BoardStanding> week(DateTime monday, {bool friendsOnly = false}) =>
      _call(
        () async => _standing(
          await client.rpc(
            'rank_week',
            params: {
              'w': _date(monday),
              'friends_only': friendsOnly,
              'top_n': 10,
            },
          ),
        ),
      );

  @override
  Future<RankingFriend> addFriend(String code) => _call(() async {
    final p = _profile(
      await client.rpc('rank_add_friend', params: {'code': code}),
    );
    if (p == null) throw const RankingError('code_unknown');
    return RankingFriend(nickname: p.nickname, friendCode: p.friendCode);
  });

  @override
  Future<void> removeFriend(String friendCode) => _call(
    () => client.rpc('rank_remove_friend', params: {'code': friendCode}),
  );

  @override
  Future<List<RankingFriend>> friends() => _call(() async {
    final rows = await client.rpc('rank_friend_list');
    return [
      for (final r in (rows as List? ?? const []))
        if (_profile(r) case final p?)
          RankingFriend(nickname: p.nickname, friendCode: p.friendCode),
    ];
  });
}
