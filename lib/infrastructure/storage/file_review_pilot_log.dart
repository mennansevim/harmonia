import 'dart:io';

import '../../trainer/domain/review_pilot_log.dart';
import '../../trainer/domain/review_pilot_sink.dart';
import 'json_file_store.dart';

/// One explicitly enrolled pilot per app-private directory. Use a single
/// instance for that directory. The caller must choose a location excluded
/// from platform backup before connecting this adapter to the app.
class FileReviewPilotLog implements ReviewPilotSink {
  FileReviewPilotLog(Future<Directory> Function() directory)
    : _store = JsonFileStore(directory, 'review_pilot_checkpoint');

  final JsonFileStore _store;
  Future<void> _pending = Future<void>.value();

  Future<T> _serial<T>(Future<T> Function() action) {
    final run = _pending.then((_) => action());
    _pending = run.then<void>((_) {}, onError: (Object _, StackTrace _) {});
    return run;
  }

  Future<void> enroll({
    required bool confirmed,
    required String participantCode,
    required DateTime at,
  }) => _serial(() async {
    if (!confirmed || await _store.read() != null) {
      throw StateError('Pilot enrollment not allowed');
    }
    final log = ReviewPilotLog(participantCode: participantCode, consentAt: at);
    await _store.write(log.toLocalCheckpoint());
  });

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

  /// Also removes temp files, even if the main document cannot be decoded.
  @override
  Future<void> revoke() => _serial(_store.delete);

  Future<ReviewPilotLog> _requireEnrollment() async {
    final json = await _store.read();
    if (json == null) throw StateError('Pilot is not enrolled');
    return ReviewPilotLog.fromLocalCheckpoint(json);
  }
}
