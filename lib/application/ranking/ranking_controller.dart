import 'dart:async';

import 'package:flutter/foundation.dart';

import '../../domain/models/exercise_result.dart';
import '../../domain/ranking/melody_duel.dart';
import '../../domain/ranking/ranked_attempt.dart';
import 'ranking_backend.dart';

/// Where the local ranking record lives (one small JSON document).
abstract interface class RankingPersistence {
  Future<Map<String, Object?>?> read();
  Future<void> write(Map<String, Object?> doc);
  Future<void> delete();
}

class MemoryRankingPersistence implements RankingPersistence {
  Map<String, Object?>? doc;
  @override
  Future<Map<String, Object?>?> read() async => doc;
  @override
  Future<void> write(Map<String, Object?> d) async => doc = d;
  @override
  Future<void> delete() async => doc = null;
}

/// One finished round as the boards see it.
class RankRecord {
  const RankRecord({
    required this.board,
    required this.attempt,
    required this.personalBest,
    required this.improved,
    required this.ranked,
    required this.daily,
  });
  final String board;
  final RankedAttempt attempt;

  /// The learner's best on this board after this round (on this device).
  final RankedAttempt personalBest;

  /// This round beat the earlier best.
  final bool improved;

  /// This round is the one that goes to the board: an exercise board's new
  /// best, or the day's first attempt of a daily challenge.
  final bool ranked;
  final bool daily;
}

/// Personal bests on the device, and — once the learner joined and their
/// account may (consent gate) — the shared boards. Rankings never change
/// a rubric, a step or a level: they read finished, valid touch rounds.
/// Offline or signed out, only the device's own bests show; nothing is
/// queued for later.
class RankingController extends ChangeNotifier {
  RankingController({
    required this._persistence,
    this.backend,
    this.duels,
    bool Function()? canUseAccount,
    this.weeklyXp,
  }) : _canUseAccount = canUseAccount ?? (() => false);

  /// This week's (local Monday) XP, reported after each ranked round so
  /// the weekly league does not go stale; null = never reported here.
  final ({DateTime monday, int xp}) Function()? weeklyXp;

  final RankingPersistence _persistence;
  RankingBackend? backend;

  /// Melody duels between friends (DUEL-01); null while the server has no
  /// `duel_*` functions.
  DuelBackend? duels;
  final bool Function() _canUseAccount;

  /// Days of daily first attempts kept on the device.
  static const keepDays = 60;

  bool loaded = false;
  RankingProfile? profile;
  final Map<String, RankedAttempt> best = {};

  /// Daily challenge id → the day's first attempt.
  final Map<String, RankedAttempt> dailyFirst = {};
  final Map<String, RankRecord> _bySession = {};

  /// The last server error code, for the screens.
  String? lastError;

  bool get online => backend != null && _canUseAccount();
  bool get joined => profile != null;
  bool get canRank => online && joined;

  /// Duels need the rankings (a nickname, friends) and the duel server.
  bool get canDuel => canRank && duels != null;

  Future<void> load() async {
    try {
      final doc = await _persistence.read();
      if (doc != null) {
        final b = doc['best'];
        if (b is Map) {
          for (final e in b.entries) {
            final a = RankedAttempt.fromJson(e.value);
            if (a != null && boardPattern.hasMatch('${e.key}')) {
              best['${e.key}'] = a;
            }
          }
        }
        final d = doc['dailyFirst'];
        if (d is Map) {
          for (final e in d.entries) {
            final a = RankedAttempt.fromJson(e.value);
            if (a != null) dailyFirst['${e.key}'] = a;
          }
        }
        final p = doc['profile'];
        if (p is Map && p['nickname'] is String && p['friendCode'] is String) {
          profile = RankingProfile(
            nickname: p['nickname']! as String,
            friendCode: p['friendCode']! as String,
          );
        }
      }
    } catch (_) {
      // An unreadable record starts over; bests are a convenience.
    }
    loaded = true;
    notifyListeners();
  }

  /// Writes run one after another, so [forget] can wait for the last one
  /// before it deletes the record.
  /// Null while nothing is being written; no future is made before the
  /// first write, so the chain runs in the zone that saves.
  Future<void>? _writing;

  Future<void> _save() {
    final previous = _writing;
    late final Future<void> current;
    current = (previous == null ? _write() : previous.then((_) => _write()))
        .whenComplete(() {
          if (identical(_writing, current)) _writing = null;
        });
    return _writing = current;
  }

  /// "Delete my data": the device record and everything read from it go
  /// (nickname, friend code, bests, daily attempts). Nothing is sent to the
  /// shared boards. Throws when the record cannot be deleted; safe to repeat.
  Future<void> forget() async {
    profile = null;
    best.clear();
    dailyFirst.clear();
    _bySession.clear();
    lastError = null;
    notifyListeners();
    await _writing;
    await _persistence.delete();
  }

  Future<void> _write() async {
    final cutoff = DateTime.now().toUtc().subtract(
      const Duration(days: keepDays),
    );
    dailyFirst.removeWhere((_, a) => a.at.isBefore(cutoff));
    try {
      await _persistence.write({
        'version': 1,
        'best': {for (final e in best.entries) e.key: e.value.toJson()},
        'dailyFirst': {
          for (final e in dailyFirst.entries) e.key: e.value.toJson(),
        },
        if (profile != null)
          'profile': {
            'nickname': profile!.nickname,
            'friendCode': profile!.friendCode,
          },
      });
    } catch (_) {}
  }

  /// Records a finished round on the device. [dailyChallengeId] marks a
  /// daily challenge (its id is its board). Null for a round that is not
  /// ranked (unmeasured, not touch, no answer times). The same round
  /// again returns the same record.
  RankRecord? record(ExerciseResult r, {String? dailyChallengeId}) {
    final seen = _bySession[r.sessionId];
    if (seen != null) return seen;
    final attempt = RankedAttempt.fromResult(r);
    if (attempt == null) return null;
    final board =
        dailyChallengeId ?? exerciseBoard(r.exerciseId, r.contentVersion);
    if (board == null || !boardPattern.hasMatch(board)) return null;
    final before = best[board];
    final improved = isBetter(attempt, before);
    if (improved) best[board] = attempt;
    final daily = dailyChallengeId != null;
    var ranked = improved;
    if (daily) {
      ranked = !dailyFirst.containsKey(board);
      if (ranked) dailyFirst[board] = attempt;
    }
    final rec = RankRecord(
      board: board,
      attempt: attempt,
      personalBest: best[board]!,
      improved: improved && before != null,
      ranked: ranked,
      daily: daily,
    );
    _bySession[r.sessionId] = rec;
    _save();
    // Called while a result card builds: listeners hear it after the frame.
    scheduleMicrotask(notifyListeners);
    return rec;
  }

  /// Sends [rec] when it is the ranked attempt, then reads the board.
  /// Null when the boards are not reachable for this learner.
  Future<BoardStanding?> standingFor(
    RankRecord rec, {
    bool friendsOnly = false,
  }) async {
    final b = backend;
    if (b == null || !canRank) return null;
    try {
      if (rec.ranked) await b.submit(rec.board, rec.attempt);
      // A daily challenge played after the first attempt: the first one
      // (kept on the device) may still be unsent, e.g. joined just now.
      if (rec.daily && !rec.ranked) {
        final first = dailyFirst[rec.board];
        if (first != null) await b.submit(rec.board, first);
      }
      final week = weeklyXp?.call();
      if (week != null) await b.reportWeek(week.monday, week.xp);
      lastError = null;
      return await b.board(rec.board, friendsOnly: friendsOnly);
    } on RankingError catch (e) {
      lastError = e.code;
      return null;
    } catch (_) {
      lastError = 'offline';
      return null;
    }
  }

  Future<BoardStanding?> boardStanding(
    String board, {
    bool friendsOnly = false,
  }) => _call((b) => b.board(board, friendsOnly: friendsOnly));

  /// Reads the profile from the server (after sign-in, or on opening the
  /// boards); a learner who left elsewhere is shown as not joined.
  Future<void> refreshProfile() async {
    final b = backend;
    if (b == null || !online) return;
    try {
      profile = await b.me();
      lastError = null;
      await _save();
    } on RankingError catch (e) {
      lastError = e.code;
    } catch (_) {
      lastError = 'offline';
    }
    notifyListeners();
  }

  Future<bool> join(String nickname) async {
    final p = await _call((b) => b.join(nickname.trim()));
    if (p == null) return false;
    profile = p;
    await _save();
    notifyListeners();
    return true;
  }

  /// Leaves the boards on the server and forgets the profile here; the
  /// device's own bests stay (they never left the device).
  Future<bool> leave() async {
    final ok = await _call((b) async {
      await b.leave();
      return true;
    });
    if (ok != true) return false;
    profile = null;
    await _save();
    notifyListeners();
    return true;
  }

  Future<void> reportWeek(DateTime monday, int xp) async {
    if (!canRank) return;
    await _call((b) async {
      await b.reportWeek(monday, xp);
      return true;
    });
  }

  Future<BoardStanding?> weekStanding(
    DateTime monday, {
    bool friendsOnly = false,
  }) => _call((b) => b.week(monday, friendsOnly: friendsOnly));

  Future<RankingFriend?> addFriend(String code) =>
      _call((b) => b.addFriend(code.trim().toUpperCase()));

  Future<bool> removeFriend(String friendCode) async =>
      await _call((b) async {
        await b.removeFriend(friendCode);
        return true;
      }) ??
      false;

  Future<List<RankingFriend>?> friends() => _call((b) => b.friends());

  Future<List<MelodyDuel>?> duelList() => _duel((d) => d.list());

  Future<String?> createDuel({
    required String friendCode,
    required String melodyId,
    required String contentVersion,
    required DuelScore score,
  }) => _duel(
    (d) => d.create(
      friendCode: friendCode,
      melodyId: melodyId,
      contentVersion: contentVersion,
      score: score,
    ),
  );

  Future<bool> answerDuel(String id, DuelScore score) async =>
      await _duel((d) async {
        await d.answer(id, score);
        return true;
      }) ??
      false;

  Future<bool> declineDuel(String id) async =>
      await _duel((d) async {
        await d.decline(id);
        return true;
      }) ??
      false;

  Future<T?> _duel<T>(Future<T> Function(DuelBackend d) f) {
    final d = duels;
    if (d == null) {
      lastError = 'offline';
      notifyListeners();
      return Future.value();
    }
    return _call((_) => f(d));
  }

  Future<T?> _call<T>(Future<T> Function(RankingBackend b) f) async {
    final b = backend;
    if (b == null || !online) {
      lastError = backend == null ? 'offline' : 'not_signed_in';
      notifyListeners();
      return null;
    }
    try {
      final v = await f(b);
      lastError = null;
      notifyListeners();
      return v;
    } on RankingError catch (e) {
      lastError = e.code;
    } catch (_) {
      lastError = 'offline';
    }
    notifyListeners();
    return null;
  }
}

/// User text for a [RankingError] code.
String rankingErrorText(
  String code,
  String Function(String tr, String en) tr,
) => switch (code) {
  'not_signed_in' => tr(
    'Sıralama için hesabınla giriş yap.',
    'Sign in to your account for the rankings.',
  ),
  'consent_required' => tr(
    'Sıralama için hesabın onaylı olmalı (18 yaş altı veli onayı).',
    'Rankings need a confirmed account (a parent confirms under 18).',
  ),
  'not_joined' => tr('Önce sıralamaya katıl.', 'Join the rankings first.'),
  'nickname_invalid' => tr(
    'Takma ad 3–20 karakter olmalı: harf, rakam, boşluk, nokta, tire.',
    'A nickname is 3–20 characters: letters, digits, space, dot, dash.',
  ),
  'nickname_taken' => tr(
    'Bu takma ad alınmış. Başka bir ad dene.',
    'That nickname is taken. Try another.',
  ),
  'code_unknown' => tr(
    'Bu arkadaş kodu bulunamadı.',
    'That friend code was not found.',
  ),
  'own_code' => tr('Bu senin kendi kodun.', 'That is your own code.'),
  'not_friends' => tr(
    'Düello yalnız arkadaşlar arasında olur.',
    'Duels are only between friends.',
  ),
  'duel_closed' => tr('Bu düello kapandı.', 'This duel is closed.'),
  'too_many' => tr(
    'Bu arkadaşa çok sayıda açık düello var. Önce onlar bitsin.',
    'Too many open duels with this friend. Let those finish first.',
  ),
  'implausible' || 'out_of_window' => tr(
    'Bu sonuç sıralamaya alınamadı.',
    'This result could not be ranked.',
  ),
  _ => tr(
    'Sıralamaya şu an ulaşılamıyor. Sonucun cihazında kayıtlı.',
    'The rankings cannot be reached now. Your result is saved here.',
  ),
};
