import 'dart:io';

import '../../trainer/domain/review_pilot_log.dart';
import '../../trainer/domain/review_pilot_sink.dart';
import 'json_file_store.dart';

enum ReviewPilotStatus { notEnrolled, collecting, windowEnded, cleanupRequired }

/// One explicitly enrolled pilot per app-private directory. Use a single
/// instance for that directory. The caller must choose a location excluded
/// from platform backup before connecting this adapter to the app.
class FileReviewPilotLog implements ReviewPilotSink {
  FileReviewPilotLog(this._directory)
    : _store = JsonFileStore(_directory, 'review_pilot_checkpoint');

  final Future<Directory> Function() _directory;
  final JsonFileStore _store;
  Future<void> _pending = Future<void>.value();
  bool _withdrawalPending = false;

  Future<File> _marker() async =>
      File('${(await _directory()).path}/review_pilot_withdrawal_pending');

  Future<bool> _needsCleanup() async =>
      _withdrawalPending || await (await _marker()).exists();

  Future<T> _serial<T>(Future<T> Function() action) {
    final run = _pending.then((_) => action());
    _pending = run.then<void>((_) {}, onError: (Object _, StackTrace _) {});
    return run;
  }

  Future<ReviewPilotStatus> statusAt(DateTime at) => _serial(() async {
    if (await _needsCleanup()) return ReviewPilotStatus.cleanupRequired;
    final json = await _store.read();
    if (json == null) return ReviewPilotStatus.notEnrolled;
    return ReviewPilotLog.fromLocalCheckpoint(json).windowEndedAt(at)
        ? ReviewPilotStatus.windowEnded
        : ReviewPilotStatus.collecting;
  });

  Future<void> enroll({
    required bool confirmed,
    required String participantCode,
    required DateTime at,
  }) => _serial(() async {
    if (!confirmed || await _needsCleanup() || await _store.read() != null) {
      throw StateError('Pilot enrollment not allowed');
    }
    final log = ReviewPilotLog(participantCode: participantCode, consentAt: at);
    await _store.write(log.toLocalCheckpoint());
  });

  @override
  Future<void> recordIntroduction({
    required DateTime at,
    required String cardCode,
  }) => _record((log) => log.recordIntroduction(at: at, cardCode: cardCode));

  @override
  Future<void> recordReview({
    required DateTime at,
    required String cardCode,
    required bool firstAttemptCorrect,
    required double halfLifeDaysBefore,
    required double halfLifeDaysAfter,
  }) => _record(
    (log) => log.recordReview(
      at: at,
      cardCode: cardCode,
      firstAttemptCorrect: firstAttemptCorrect,
      halfLifeDaysBefore: halfLifeDaysBefore,
      halfLifeDaysAfter: halfLifeDaysAfter,
    ),
  );

  @override
  Future<void> recordGate({
    required DateTime at,
    required String gateCode,
    required int correct,
    required int total,
    required bool consolidated,
  }) => _record(
    (log) => log.recordGate(
      at: at,
      gateCode: gateCode,
      correct: correct,
      total: total,
      consolidated: consolidated,
    ),
  );

  Future<void> _record(void Function(ReviewPilotLog log) append) =>
      _serial(() async {
        final log = await _requireEnrollment();
        append(log);
        await _store.write(log.toLocalCheckpoint());
      });

  Future<String> exportJson({required bool confirmed, required DateTime at}) =>
      _serial(() async {
        if (!confirmed) throw StateError('Pilot export not allowed');
        return (await _requireEnrollment()).exportJson(confirmed: true, at: at);
      });

  /// Mark withdrawal before deleting any data. An interrupted cleanup must
  /// not restore consent after reopening, even if the old log still exists.
  @override
  Future<void> revoke() => _serial(() async {
    _withdrawalPending = true;
    final marker = await _marker();
    // Fixed marker; no participant fields or timestamp. Its presence, not
    // its contents, blocks reopening even if a write was interrupted.
    await marker.writeAsString('1', flush: true);
    await _store.delete();
    await marker.delete();
    _withdrawalPending = false;
  });

  Future<ReviewPilotLog> _requireEnrollment() async {
    if (await _needsCleanup()) {
      throw StateError('Pilot withdrawal cleanup required');
    }
    final json = await _store.read();
    if (json == null) throw StateError('Pilot is not enrolled');
    return ReviewPilotLog.fromLocalCheckpoint(json);
  }
}
