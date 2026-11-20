import 'dart:convert';

import 'human_review_draft.dart';
import 'human_review_operations.dart';

/// Versioned local interchange for HUM-06 service-case snapshots.
///
/// The codec validates shape and workflow invariants. It does not provide
/// encryption, integrity signatures, authenticated storage or RBAC.
abstract final class HumanReviewServiceCaseCodec {
  static const schemaVersion = 1;
  static const maxEncodedBytes = 16 * 1024;

  static Map<String, Object?> toJson(HumanReviewServiceCase value) => {
    'schemaVersion': schemaVersion,
    'kind': 'human_review_service_case',
    'caseToken': value.caseToken,
    'requestToken': value.requestToken,
    'recordingToken': value.recordingToken,
    'goal': value.goal.name,
    'createdAt': value.createdAt.toIso8601String(),
    'status': value.status.name,
    'recordingRevision': value.recordingRevision,
    'qaRequired': value.qaRequired,
    'educatorToken': value.educatorToken,
    'assignmentToken': value.assignmentToken,
    'assignmentRecordingToken': value.assignmentRecordingToken,
    'qualificationToken': value.qualificationToken,
    'assignmentAssignedAt': _date(value.assignmentAssignedAt),
    'assignmentAccessUntil': _date(value.assignmentAccessUntil),
    'assignmentRevokedAt': _date(value.assignmentRevokedAt),
    'dueAt': _date(value.dueAt),
    'lastTransitionAt': _date(value.lastTransitionAt),
    'reason': value.reason,
    'deliveredAt': _date(value.deliveredAt),
    'deliveryToken': value.deliveryToken,
  };

  static String encode(HumanReviewServiceCase value) {
    final text = jsonEncode(toJson(value));
    _budget(text);
    return text;
  }

  static HumanReviewServiceCase decode(String text) {
    _budget(text);
    try {
      return fromJson(jsonDecode(text));
    } on FormatException {
      _invalid();
    }
  }

  static HumanReviewServiceCase fromJson(Object? value) {
    try {
      final data = _object(value, _keys);
      if (data['schemaVersion'] is! int ||
          data['schemaVersion'] != schemaVersion ||
          data['kind'] != 'human_review_service_case') {
        _invalid();
      }
      return HumanReviewServiceCase.restore(
        caseToken: _string(data['caseToken']),
        requestToken: _string(data['requestToken']),
        recordingToken: _string(data['recordingToken']),
        goal: _enum(data['goal'], HumanReviewGoal.values),
        createdAt: _requiredDate(data['createdAt']),
        status: _enum(data['status'], HumanReviewServiceStatus.values),
        recordingRevision: _integer(data['recordingRevision']),
        qaRequired: _boolean(data['qaRequired']),
        educatorToken: _optionalString(data['educatorToken']),
        assignmentToken: _optionalString(data['assignmentToken']),
        assignmentRecordingToken: _optionalString(
          data['assignmentRecordingToken'],
        ),
        qualificationToken: _optionalString(data['qualificationToken']),
        assignmentAssignedAt: _optionalDate(data['assignmentAssignedAt']),
        assignmentAccessUntil: _optionalDate(data['assignmentAccessUntil']),
        assignmentRevokedAt: _optionalDate(data['assignmentRevokedAt']),
        dueAt: _optionalDate(data['dueAt']),
        lastTransitionAt: _requiredDate(data['lastTransitionAt']),
        reason: _optionalString(data['reason'], maxLength: 300),
        deliveredAt: _optionalDate(data['deliveredAt']),
        deliveryToken: _optionalString(data['deliveryToken']),
      );
    } on ArgumentError {
      _invalid();
    } on StateError {
      _invalid();
    }
  }

  static const _keys = {
    'schemaVersion',
    'kind',
    'caseToken',
    'requestToken',
    'recordingToken',
    'goal',
    'createdAt',
    'status',
    'recordingRevision',
    'qaRequired',
    'educatorToken',
    'assignmentToken',
    'assignmentRecordingToken',
    'qualificationToken',
    'assignmentAssignedAt',
    'assignmentAccessUntil',
    'assignmentRevokedAt',
    'dueAt',
    'lastTransitionAt',
    'reason',
    'deliveredAt',
    'deliveryToken',
  };

  static String? _date(DateTime? value) => value?.toIso8601String();

  static Map<String, Object?> _object(Object? value, Set<String> keys) {
    if (value is! Map ||
        value.length != keys.length ||
        !value.keys.every((key) => key is String && keys.contains(key))) {
      _invalid();
    }
    return Map<String, Object?>.from(value);
  }

  static String _string(Object? value, {int maxLength = 100}) {
    if (value is! String || value.trim().isEmpty || value.length > maxLength) {
      _invalid();
    }
    return value;
  }

  static String? _optionalString(Object? value, {int maxLength = 100}) =>
      value == null ? null : _string(value, maxLength: maxLength);

  static int _integer(Object? value) {
    if (value is! int) _invalid();
    return value;
  }

  static bool _boolean(Object? value) {
    if (value is! bool) _invalid();
    return value;
  }

  static T _enum<T extends Enum>(Object? value, List<T> values) {
    final matches = values.where((entry) => entry.name == value);
    if (matches.length != 1) _invalid();
    return matches.single;
  }

  static DateTime _requiredDate(Object? value) {
    if (value is! String || !value.endsWith('Z')) _invalid();
    final parsed = DateTime.tryParse(value);
    if (parsed == null || !parsed.isUtc) _invalid();
    return parsed;
  }

  static DateTime? _optionalDate(Object? value) =>
      value == null ? null : _requiredDate(value);

  static void _budget(String text) {
    if (text.length > maxEncodedBytes ||
        utf8.encode(text).length > maxEncodedBytes) {
      _invalid();
    }
  }

  static Never _invalid() =>
      throw const FormatException('Invalid human review service case');
}

abstract interface class HumanReviewCaseSnapshotGateway {
  Future<void> save(
    HumanReviewServiceCase serviceCase, {
    required String idempotencyKey,
  });
}

final class UnavailableHumanReviewCaseSnapshotGateway
    implements HumanReviewCaseSnapshotGateway {
  const UnavailableHumanReviewCaseSnapshotGateway();

  @override
  Future<void> save(
    HumanReviewServiceCase serviceCase, {
    required String idempotencyKey,
  }) => Future.error(
    StateError('Human review snapshot storage is not available in this build'),
  );
}
