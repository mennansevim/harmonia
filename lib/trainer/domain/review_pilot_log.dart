import 'dart:convert';

import 'review_memory.dart';

/// Data boundary for the four-week review-card pilot. Nothing is collected
/// until a caller supplies an explicit grant. This class does not perform IO.
class ReviewPilotLog {
  ReviewPilotLog({required this.participantCode, required DateTime consentAt})
    : _start = consentAt.toUtc() {
    if (!_token.hasMatch(participantCode)) {
      throw ArgumentError('Expected an opaque pilot participant code');
    }
  }

  static const duration = Duration(days: 28);
  static const maxEvents = 4096;
  static final _token = RegExp(r'^[A-Za-z0-9_-]{1,32}$');

  final String participantCode;
  final DateTime _start;
  final _events = <Map<String, Object>>[];
  final _seenCards = <String>{};
  int? _lastUs;
  bool _revoked = false;

  bool windowEndedAt(DateTime at) => at.toUtc().difference(_start) >= duration;

  /// Records an actually observed first exposure, not a historical guess.
  void recordIntroduction({required DateTime at, required String cardCode}) {
    _validateCode(cardCode);
    if (_seenCards.contains(cardCode)) {
      throw StateError('Card already observed');
    }
    _append(at, {'type': 'introduction', 'card': cardCode});
    _seenCards.add(cardCode);
  }

  /// An answer can belong to a card seen before the pilot. Without a logged
  /// introduction the pilot must not calculate its seven-day first answer.
  void recordReview({
    required DateTime at,
    required String cardCode,
    required bool firstAttemptCorrect,
    required double halfLifeDaysBefore,
    required double halfLifeDaysAfter,
  }) {
    _validateCode(cardCode);
    if (!_validHalfLife(halfLifeDaysBefore) ||
        !_validHalfLife(halfLifeDaysAfter)) {
      throw ArgumentError('Invalid pilot half-life');
    }
    _append(at, {
      'type': 'review',
      'card': cardCode,
      'firstAttemptCorrect': firstAttemptCorrect,
      'halfLifeDaysBefore': halfLifeDaysBefore,
      'halfLifeDaysAfter': halfLifeDaysAfter,
    });
    _seenCards.add(cardCode);
  }

  void recordGate({
    required DateTime at,
    required String gateCode,
    required int correct,
    required int total,
    required bool consolidated,
  }) {
    _validateCode(gateCode);
    if (total < 1 || total > 1000 || correct < 0 || correct > total) {
      throw ArgumentError('Invalid pilot gate counts');
    }
    _append(at, {
      'type': 'gate',
      'gate': gateCode,
      'correct': correct,
      'total': total,
      'consolidated': consolidated,
    });
  }

  void _validateCode(String code) {
    if (!_token.hasMatch(code)) throw ArgumentError('Expected opaque code');
  }

  bool _validHalfLife(double days) =>
      days.isFinite && days >= minHalfLifeDays && days <= maxHalfLifeDays;

  void _append(DateTime at, Map<String, Object> event) {
    if (_revoked) throw StateError('Pilot permission revoked');
    if (_events.length >= maxEvents) throw StateError('Pilot event budget');
    final us = at.toUtc().difference(_start).inMicroseconds;
    if (us < 0 ||
        us >= duration.inMicroseconds ||
        (_lastUs != null && us < _lastUs!)) {
      throw ArgumentError('Event outside pilot window or non-chronological');
    }
    _events.add({...event, 'elapsedUs': us});
    _lastUs = us;
  }

  void revoke() {
    _revoked = true;
    _events.clear();
    _seenCards.clear();
    _lastUs = null;
  }

  /// Private storage format, separate from the participant's export.
  /// The absolute consent timestamp is required to resume the same window.
  Map<String, Object?> toLocalCheckpoint() {
    if (_revoked) throw StateError('Pilot permission revoked');
    return {
      'checkpointVersion': 1,
      'memoryModel': memoryModelVersion,
      'participantCode': participantCode,
      'consentAtUtc': _start.toIso8601String(),
      'events': [for (final event in _events) Map.of(event)],
    };
  }

  factory ReviewPilotLog.fromLocalCheckpoint(Map<String, Object?> document) {
    final code = document['participantCode'];
    final stamp = document['consentAtUtc'];
    final events = document['events'];
    if (document['checkpointVersion'] != 1 ||
        document['memoryModel'] != memoryModelVersion ||
        code is! String ||
        stamp is! String ||
        events is! List ||
        events.length > maxEvents) {
      throw const FormatException('Invalid pilot checkpoint');
    }
    final start = DateTime.tryParse(stamp);
    if (start == null || !start.isUtc || start.toIso8601String() != stamp) {
      throw const FormatException('Invalid pilot checkpoint time');
    }
    T field<T>(Map<String, Object?> event, String key) {
      final value = event[key];
      if (value is T) return value;
      throw const FormatException('Invalid pilot checkpoint event');
    }

    try {
      final log = ReviewPilotLog(participantCode: code, consentAt: start);
      for (final event in events) {
        if (event is! Map<String, Object?>) {
          throw const FormatException('Invalid pilot checkpoint event');
        }
        final us = field<int>(event, 'elapsedUs');
        if (us < 0 || us >= duration.inMicroseconds) {
          throw const FormatException('Pilot event outside window');
        }
        final at = start.add(Duration(microseconds: us));
        switch (event['type']) {
          case 'introduction':
            log.recordIntroduction(
              at: at,
              cardCode: field<String>(event, 'card'),
            );
          case 'review':
            log.recordReview(
              at: at,
              cardCode: field<String>(event, 'card'),
              firstAttemptCorrect: field<bool>(event, 'firstAttemptCorrect'),
              halfLifeDaysBefore: field<num>(
                event,
                'halfLifeDaysBefore',
              ).toDouble(),
              halfLifeDaysAfter: field<num>(
                event,
                'halfLifeDaysAfter',
              ).toDouble(),
            );
          case 'gate':
            log.recordGate(
              at: at,
              gateCode: field<String>(event, 'gate'),
              correct: field<int>(event, 'correct'),
              total: field<int>(event, 'total'),
              consolidated: field<bool>(event, 'consolidated'),
            );
          default:
            throw const FormatException('Unknown pilot checkpoint event');
        }
      }
      return log;
    } on ArgumentError {
      throw const FormatException('Invalid pilot checkpoint values');
    } on StateError {
      throw const FormatException('Invalid pilot checkpoint sequence');
    }
  }

  /// Returns a local document only after a separate explicit export action.
  /// Revocation cannot recall a document already exported by the participant.
  String exportJson({required bool confirmed, required DateTime at}) {
    final us = at.toUtc().difference(_start).inMicroseconds;
    if (_revoked || !confirmed || us < (_lastUs ?? 0)) {
      throw StateError('Pilot export not allowed');
    }
    return jsonEncode({
      'schemaVersion': 1,
      'participantCode': participantCode,
      'memoryModel': memoryModelVersion,
      'observedThroughUs': us.clamp(0, duration.inMicroseconds),
      'events': _events,
    });
  }
}
