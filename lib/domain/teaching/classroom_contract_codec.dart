import 'dart:convert';

import '../learning/weekly_practice_report.dart';
import 'classroom_contract.dart';

/// Versioned local interchange for privacy-minimized TEACH-01 contracts.
///
/// This codec validates shape, chronology and membership binding. It does not
/// provide authentication, encryption, signatures, durable storage or
/// delivery. Unsupported schema versions fail closed instead of migrating
/// consent or identity data implicitly.
abstract final class ClassroomContractCodec {
  static const schemaVersion = 1;
  static const maxEncodedBytes = 24 * 1024;

  static String encodeAssignment({
    required ClassroomMembership membership,
    required PrivateClassAssignment assignment,
  }) {
    final text = jsonEncode(
      assignmentToJson(membership: membership, assignment: assignment),
    );
    _budget(text);
    return text;
  }

  static Map<String, Object?> assignmentToJson({
    required ClassroomMembership membership,
    required PrivateClassAssignment assignment,
  }) {
    _requireAssignmentBinding(membership, assignment);
    return {
      'schemaVersion': schemaVersion,
      'kind': 'private_class_assignment',
      'membership': _membershipToJson(membership),
      'payload': {
        'assignmentToken': assignment.assignmentToken,
        'exerciseId': assignment.exerciseId,
        'assignedAt': assignment.assignedAt.toIso8601String(),
        'dueAt': assignment.dueAt.toIso8601String(),
      },
    };
  }

  static DecodedClassroomAssignment decodeAssignment(String text) {
    _budget(text);
    try {
      return assignmentFromJson(jsonDecode(text));
    } on FormatException {
      _invalid();
    }
  }

  static DecodedClassroomAssignment assignmentFromJson(Object? value) {
    try {
      final root = _root(value, 'private_class_assignment');
      final membership = _membershipFromJson(root['membership']);
      final payload = _object(root['payload'], _assignmentKeys);
      final assignment = PrivateClassAssignment.create(
        membership: membership,
        assignmentToken: _string(payload['assignmentToken']),
        educatorToken: membership.educatorToken,
        learnerToken: membership.learnerToken,
        exerciseId: _string(payload['exerciseId']),
        assignedAt: _date(payload['assignedAt']),
        dueAt: _date(payload['dueAt']),
      );
      return DecodedClassroomAssignment(
        membership: membership,
        assignment: assignment,
      );
    } on ArgumentError {
      _invalid();
    } on StateError {
      _invalid();
    }
  }

  static String encodeWeeklyReport({
    required ClassroomMembership membership,
    required ClassWeeklyReportSnapshot report,
  }) {
    final text = jsonEncode(
      weeklyReportToJson(membership: membership, report: report),
    );
    _budget(text);
    return text;
  }

  static Map<String, Object?> weeklyReportToJson({
    required ClassroomMembership membership,
    required ClassWeeklyReportSnapshot report,
  }) {
    _requireReportBinding(membership, report);
    return {
      'schemaVersion': schemaVersion,
      'kind': 'class_weekly_report',
      'membership': _membershipToJson(membership),
      'payload': {
        'reportToken': report.reportToken,
        'generatedAt': report.generatedAt.toIso8601String(),
        'activeDays': report.activeDays,
        'validRounds': report.validRounds,
        'incompleteMeasurements': report.incompleteMeasurements,
        'previousValidRounds': report.previousValidRounds,
        'comparison': report.comparison.name,
        'activities': [
          for (final activity in report.activities)
            {
              'exerciseId': activity.exerciseId,
              'validRounds': activity.validRounds,
            },
        ],
      },
    };
  }

  static DecodedClassroomWeeklyReport decodeWeeklyReport(String text) {
    _budget(text);
    try {
      return weeklyReportFromJson(jsonDecode(text));
    } on FormatException {
      _invalid();
    }
  }

  static DecodedClassroomWeeklyReport weeklyReportFromJson(Object? value) {
    try {
      final root = _root(value, 'class_weekly_report');
      final membership = _membershipFromJson(root['membership']);
      final payload = _object(root['payload'], _reportKeys);
      final activitiesValue = payload['activities'];
      if (activitiesValue is! List || activitiesValue.length > 100) {
        _invalid();
      }
      final activities = <WeeklyExerciseActivity>[
        for (final raw in activitiesValue) _activityFromJson(raw),
      ];
      final localReport = WeeklyPracticeReport(
        activeDays: _integer(payload['activeDays']),
        validRounds: _integer(payload['validRounds']),
        incompleteMeasurements: _integer(payload['incompleteMeasurements']),
        previousValidRounds: _integer(payload['previousValidRounds']),
        comparison: _enum(
          payload['comparison'],
          PracticeVolumeComparison.values,
        ),
        activities: List.unmodifiable(activities),
      );
      final report = ClassWeeklyReportSnapshot.fromLocalReport(
        membership: membership,
        reportToken: _string(payload['reportToken']),
        educatorToken: membership.educatorToken,
        learnerToken: membership.learnerToken,
        generatedAt: _date(payload['generatedAt']),
        report: localReport,
      );
      return DecodedClassroomWeeklyReport(
        membership: membership,
        report: report,
      );
    } on ArgumentError {
      _invalid();
    } on StateError {
      _invalid();
    }
  }

  static const _rootKeys = {'schemaVersion', 'kind', 'membership', 'payload'};
  static const _membershipKeys = {
    'membershipToken',
    'classToken',
    'educatorToken',
    'learnerToken',
    'consentVersion',
    'joinedAt',
    'accessUntil',
    'revokedAt',
  };
  static const _assignmentKeys = {
    'assignmentToken',
    'exerciseId',
    'assignedAt',
    'dueAt',
  };
  static const _reportKeys = {
    'reportToken',
    'generatedAt',
    'activeDays',
    'validRounds',
    'incompleteMeasurements',
    'previousValidRounds',
    'comparison',
    'activities',
  };
  static const _activityKeys = {'exerciseId', 'validRounds'};

  static Map<String, Object?> _root(Object? value, String kind) {
    final root = _object(value, _rootKeys);
    if (root['schemaVersion'] is! int ||
        root['schemaVersion'] != schemaVersion ||
        root['kind'] != kind) {
      _invalid();
    }
    return root;
  }

  static Map<String, Object?> _membershipToJson(
    ClassroomMembership membership,
  ) => {
    'membershipToken': membership.membershipToken,
    'classToken': membership.classToken,
    'educatorToken': membership.educatorToken,
    'learnerToken': membership.learnerToken,
    'consentVersion': membership.consentVersion,
    'joinedAt': membership.joinedAt.toIso8601String(),
    'accessUntil': membership.accessUntil.toIso8601String(),
    'revokedAt': membership.revokedAt?.toIso8601String(),
  };

  static ClassroomMembership _membershipFromJson(Object? value) {
    final data = _object(value, _membershipKeys);
    var membership = ClassroomMembership.authorized(
      membershipToken: _string(data['membershipToken']),
      classToken: _string(data['classToken']),
      educatorToken: _string(data['educatorToken']),
      learnerToken: _string(data['learnerToken']),
      consentVersion: _string(data['consentVersion']),
      joinedAt: _date(data['joinedAt']),
      accessUntil: _date(data['accessUntil']),
    );
    final revokedAt = _optionalDate(data['revokedAt']);
    if (revokedAt != null) membership = membership.revoke(at: revokedAt);
    return membership;
  }

  static WeeklyExerciseActivity _activityFromJson(Object? value) {
    final data = _object(value, _activityKeys);
    return WeeklyExerciseActivity(
      exerciseId: _string(data['exerciseId']),
      title: '',
      validRounds: _integer(data['validRounds']),
    );
  }

  static void _requireAssignmentBinding(
    ClassroomMembership membership,
    PrivateClassAssignment assignment,
  ) {
    if (assignment.membershipToken != membership.membershipToken ||
        assignment.classToken != membership.classToken ||
        assignment.educatorToken != membership.educatorToken ||
        assignment.learnerToken != membership.learnerToken ||
        !membership.authorizes(
          educatorToken: assignment.educatorToken,
          learnerToken: assignment.learnerToken,
          at: assignment.assignedAt,
        )) {
      throw StateError('Assignment is not bound to membership');
    }
  }

  static void _requireReportBinding(
    ClassroomMembership membership,
    ClassWeeklyReportSnapshot report,
  ) {
    if (report.membershipToken != membership.membershipToken ||
        report.classToken != membership.classToken ||
        report.educatorToken != membership.educatorToken ||
        report.learnerToken != membership.learnerToken ||
        !membership.authorizes(
          educatorToken: report.educatorToken,
          learnerToken: report.learnerToken,
          at: report.generatedAt,
        )) {
      throw StateError('Weekly report is not bound to membership');
    }
  }

  static Map<String, Object?> _object(Object? value, Set<String> keys) {
    if (value is! Map ||
        value.length != keys.length ||
        !value.keys.every((key) => key is String && keys.contains(key))) {
      _invalid();
    }
    return Map<String, Object?>.from(value);
  }

  static String _string(Object? value) {
    if (value is! String || value.trim().isEmpty || value.length > 100) {
      _invalid();
    }
    return value;
  }

  static int _integer(Object? value) {
    if (value is! int) _invalid();
    return value;
  }

  static T _enum<T extends Enum>(Object? value, List<T> values) {
    final matches = values.where((entry) => entry.name == value);
    if (matches.length != 1) _invalid();
    return matches.single;
  }

  static DateTime _date(Object? value) {
    if (value is! String || !value.endsWith('Z')) _invalid();
    final parsed = DateTime.tryParse(value);
    if (parsed == null || !parsed.isUtc) _invalid();
    return parsed;
  }

  static DateTime? _optionalDate(Object? value) =>
      value == null ? null : _date(value);

  static void _budget(String text) {
    if (text.length > maxEncodedBytes ||
        utf8.encode(text).length > maxEncodedBytes) {
      _invalid();
    }
  }

  static Never _invalid() =>
      throw const FormatException('Invalid classroom contract snapshot');
}

final class DecodedClassroomAssignment {
  const DecodedClassroomAssignment({
    required this.membership,
    required this.assignment,
  });

  final ClassroomMembership membership;
  final PrivateClassAssignment assignment;
}

final class DecodedClassroomWeeklyReport {
  const DecodedClassroomWeeklyReport({
    required this.membership,
    required this.report,
  });

  final ClassroomMembership membership;
  final ClassWeeklyReportSnapshot report;
}
