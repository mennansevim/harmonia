import 'dart:async';

import 'package:flutter/foundation.dart';

import '../domain/resource.dart';
import '../domain/submission.dart';
import '../online/choir_backend.dart';
import 'choir_remote.dart';
import 'choir_store.dart';

/// Keeps the device's copy of the online choirs fresh (KORO-REF-01 F0).
///
/// [refresh] is what the screens call often and quietly: opening a choir,
/// changing tab, coming back to the app. It reads the server at most once
/// per [gap] and never while a screen holds it ([hold]: a take, practice).
/// [pull] reads now and reports refusals, for use after a write.
class ChoirSync {
  ChoirSync(this._store);
  final ChoirStore _store;

  static const gap = Duration(seconds: 60);

  final _failed = <String>{};

  /// The server's change counter at the last read. Not stored: a newer app
  /// may understand rows an older one skipped, so each start reads once.
  final _versions = <String, int>{};
  final _running = <String, Future<void>>{};
  final _waiting = <String>{};
  var _holds = 0;

  /// The last read of [choirId] failed: what is shown may be out of date.
  bool failed(String choirId) => _failed.contains(choirId);

  void forget(String choirId) => _versions.remove(choirId);
  void forgetAll() => _versions.clear();

  /// When [choirId] was last read, in UTC.
  DateTime? lastAt(String choirId) => _store.syncedAt[choirId];

  /// Stops [refresh] until the returned function is called; what was asked
  /// for meanwhile is read then.
  VoidCallback hold() {
    _holds++;
    var held = true;
    return () {
      if (!held) return;
      held = false;
      if (--_holds > 0) return;
      final ids = [..._waiting];
      _waiting.clear();
      for (final id in ids) {
        unawaited(refresh(id));
      }
    };
  }

  /// Reads [choirId] if it is due; never throws. [force] skips the [gap]
  /// (the person asked).
  Future<void> refresh(String choirId, {bool force = false}) {
    if (!_store.isOnline(choirId) || _store.remote?.userId == null) {
      return Future.value();
    }
    if (_holds > 0) {
      _waiting.add(choirId);
      return Future.value();
    }
    final running = _running[choirId];
    if (running != null) return running;
    final last = lastAt(choirId);
    if (!force &&
        !failed(choirId) &&
        last != null &&
        _store.now.difference(last).abs() < gap) {
      return Future.value();
    }
    return _running[choirId] = _quietly(choirId, force: force).whenComplete(() {
      // Not returned: whenComplete would wait for the removed future, which
      // is this one.
      _running.remove(choirId);
    });
  }

  /// Nothing changed on the server since the last read.
  Future<bool> _unchanged(String choirId) async {
    final seen = _versions[choirId];
    if (seen == null || failed(choirId)) return false;
    final int? now;
    try {
      now = await _store.remote!.version(choirId);
    } on ChoirBackendException {
      // The read that follows says what is wrong.
      return false;
    }
    if (now != seen || !_store.onlineChoirIds.contains(choirId)) return false;
    _store.syncedAt[choirId] = _store.now.toUtc();
    _store.touch();
    return true;
  }

  Future<void> _quietly(String choirId, {required bool force}) async {
    try {
      if (!force && await _unchanged(choirId)) return;
      await _read(choirId, quiet: true);
    } on ChoirBackendException {
      // Said by the "last updated" line; the old copy stays usable.
    } catch (error, stack) {
      FlutterError.reportError(
        FlutterErrorDetails(
          exception: error,
          stack: stack,
          library: 'choir sync',
        ),
      );
    }
  }

  /// Reads [choirId] now. Throws what the server refused with.
  Future<void> pull(String choirId) => _read(choirId, quiet: false);

  Future<void> _read(String choirId, {required bool quiet}) async {
    final remote = _store.remote;
    if (remote == null) return;
    final known = _store.onlineChoirIds.contains(choirId);
    for (var attempt = 1; ; attempt++) {
      final before = _store.revision;
      final OnlineSnapshot snap;
      try {
        snap = await remote.pull(choirId);
      } catch (_) {
        if (_store.onlineChoirIds.contains(choirId) && _failed.add(choirId)) {
          _store.touch();
        }
        rethrow;
      }
      // Left or signed out meanwhile: do not bring the choir back.
      if (known && !_store.onlineChoirIds.contains(choirId)) return;
      if (quiet && _holds > 0) {
        _waiting.add(choirId);
        return;
      }
      // Something was saved while the answer was on its way: it may not
      // know my own change yet, so ask again.
      if (_store.revision != before) {
        if (attempt < 3) continue;
        // Still changing: a quiet read leaves it for next time.
        if (quiet) return;
      }
      _failed.remove(choirId);
      return _merge(snap);
    }
  }

  /// Replaces this device's copy of an online choir with the server's.
  /// My unsent drafts stay; personal library items a singer added stay.
  Future<void> _merge(OnlineSnapshot snap) async {
    final id = snap.choir.id;
    _store.onlineChoirIds.add(id);
    final drafts = [
      for (final s in _store.submissions)
        if (s.choirId == id &&
            s.status == SubmissionStatus.draft &&
            _store.isMine(s.memberId))
          s,
    ];
    final me = _store.remote?.userId ?? _store.myId;
    final personal = snap.choir.conductorId == me
        ? const <ChoirResource>[]
        : [
            for (final r in _store.resources)
              if (r.choirId == id && r.authorId == me) r,
          ];
    // In place: the first choir is the one shown when none was picked.
    final at = _store.choirs.indexWhere((c) => c.id == id);
    if (at < 0) {
      _store.choirs.add(snap.choir);
    } else {
      _store.choirs[at] = snap.choir;
    }
    _store.members
      ..removeWhere((m) => m.choirId == id)
      ..addAll(snap.members);
    _store.references
      ..removeWhere((r) => r.choirId == id)
      ..addAll(snap.references);
    _store.assignments
      ..removeWhere((a) => a.choirId == id)
      ..addAll(snap.assignments);
    _store.resources
      ..removeWhere((r) => r.choirId == id)
      ..addAll(snap.resources)
      ..addAll(personal.where((p) => !snap.resources.any((r) => r.id == p.id)));
    _store.submissions
      ..removeWhere((s) => s.choirId == id)
      ..addAll(snap.submissions);
    _store.events
      ..removeWhere((e) => e.choirId == id)
      ..addAll(snap.events);
    _store.rsvps
      ..removeWhere((r) => r.choirId == id)
      ..addAll(snap.rsvps);
    _store.readyMarks
      ..removeWhere((r) => r.choirId == id)
      ..addAll(snap.readyMarks);
    _store.ranges
      ..removeWhere((r) => r.choirId == id)
      ..addAll(snap.ranges);
    if (snap.league case final l?) {
      _store.leagues[id] = l;
    } else {
      _store.leagues.remove(id);
    }
    _store.weeks
      ..removeWhere((w) => w.choirId == id)
      ..addAll(snap.weeks);
    _store.works
      ..removeWhere((w) => w.choirId == id)
      ..addAll(snap.works);
    if (snap.version case final v?) {
      _versions[id] = v;
      _store.workServers.add(id);
    } else {
      _versions.remove(id);
      _store.workServers.remove(id);
    }
    // A draft survives unless the server already has a newer sent take for
    // that piece (sent from another phone); a retake draft replaces the
    // returned one it came from.
    for (final d in drafts) {
      final server = _store.submissions
          .where(
            (s) =>
                s.choirId == id &&
                s.assignmentId == d.assignmentId &&
                s.pieceId == d.pieceId &&
                _store.isMine(s.memberId),
          )
          .firstOrNull;
      if (server == null) {
        _store.submissions.add(d);
      } else if (server.status == SubmissionStatus.revisionRequested) {
        _store.submissions
          ..remove(server)
          ..add(d);
      }
    }
    _store.syncedAt[id] = _store.now.toUtc();
    await _store.save();
  }
}
