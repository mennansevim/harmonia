import '../learning/weekly_practice_report.dart';

/// Local-only TEACH-01a authorization snapshot.
///
/// Tokens are opaque references, not authenticated identities. This object
/// does not create an account, send a class code or prove educator status.
final class ClassroomMembership {
  ClassroomMembership._({
    required this.membershipToken,
    required this.classToken,
    required this.educatorToken,
    required this.learnerToken,
    required this.consentVersion,
    required this.joinedAt,
    required this.accessUntil,
    this.revokedAt,
  });

  factory ClassroomMembership.authorized({
    required String membershipToken,
    required String classToken,
    required String educatorToken,
    required String learnerToken,
    required String consentVersion,
    required DateTime joinedAt,
    required DateTime accessUntil,
  }) {
    _requireUtc(joinedAt, 'joinedAt');
    _requireUtc(accessUntil, 'accessUntil');
    if (!accessUntil.isAfter(joinedAt)) {
      throw ArgumentError('Classroom access must end after joining');
    }
    return ClassroomMembership._(
      membershipToken: _token(membershipToken),
      classToken: _token(classToken),
      educatorToken: _token(educatorToken),
      learnerToken: _token(learnerToken),
      consentVersion: _token(consentVersion),
      joinedAt: joinedAt,
      accessUntil: accessUntil,
    );
  }

  final String membershipToken;
  final String classToken;
  final String educatorToken;
  final String learnerToken;
  final String consentVersion;
  final DateTime joinedAt;
  final DateTime accessUntil;
  final DateTime? revokedAt;

  bool authorizes({
    required String educatorToken,
    required String learnerToken,
    required DateTime at,
  }) {
    _requireUtc(at, 'at');
    return this.educatorToken == _token(educatorToken) &&
        this.learnerToken == _token(learnerToken) &&
        !at.isBefore(joinedAt) &&
        at.isBefore(accessUntil) &&
        (revokedAt == null || at.isBefore(revokedAt!));
  }

  ClassroomMembership revoke({required DateTime at}) {
    _requireUtc(at, 'at');
    if (revokedAt != null) throw StateError('Membership is already revoked');
    if (at.isBefore(joinedAt) || !at.isBefore(accessUntil)) {
      throw StateError('Revocation must occur during active access');
    }
    return ClassroomMembership._(
      membershipToken: membershipToken,
      classToken: classToken,
      educatorToken: educatorToken,
      learnerToken: learnerToken,
      consentVersion: consentVersion,
      joinedAt: joinedAt,
      accessUntil: accessUntil,
      revokedAt: at,
    );
  }
}

/// One private exercise assignment for one explicitly linked learner.
///
/// It carries no audio, score, diagnosis, free-text message or class roster.
final class PrivateClassAssignment {
  PrivateClassAssignment._({
    required this.assignmentToken,
    required this.membershipToken,
    required this.classToken,
    required this.educatorToken,
    required this.learnerToken,
    required this.exerciseId,
    required this.assignedAt,
    required this.dueAt,
  });

  factory PrivateClassAssignment.create({
    required ClassroomMembership membership,
    required String assignmentToken,
    required String educatorToken,
    required String learnerToken,
    required String exerciseId,
    required DateTime assignedAt,
    required DateTime dueAt,
  }) {
    _requireUtc(assignedAt, 'assignedAt');
    _requireUtc(dueAt, 'dueAt');
    if (!membership.authorizes(
      educatorToken: educatorToken,
      learnerToken: learnerToken,
      at: assignedAt,
    )) {
      throw StateError('Assignment requires active exact membership');
    }
    if (!dueAt.isAfter(assignedAt) || dueAt.isAfter(membership.accessUntil)) {
      throw ArgumentError('Assignment due date is outside membership access');
    }
    return PrivateClassAssignment._(
      assignmentToken: _token(assignmentToken),
      membershipToken: membership.membershipToken,
      classToken: membership.classToken,
      educatorToken: membership.educatorToken,
      learnerToken: membership.learnerToken,
      exerciseId: _token(exerciseId),
      assignedAt: assignedAt,
      dueAt: dueAt,
    );
  }

  final String assignmentToken;
  final String membershipToken;
  final String classToken;
  final String educatorToken;
  final String learnerToken;
  final String exerciseId;
  final DateTime assignedAt;
  final DateTime dueAt;

  bool isVisibleWith(ClassroomMembership membership, {required DateTime at}) =>
      membership.membershipToken == membershipToken &&
      membership.classToken == classToken &&
      membership.authorizes(
        educatorToken: educatorToken,
        learnerToken: learnerToken,
        at: at,
      );
}

/// Minimal exercise activity shared in a private weekly class report.
final class ClassExerciseActivity {
  ClassExerciseActivity._({
    required this.exerciseId,
    required this.validRounds,
  });

  final String exerciseId;
  final int validRounds;
}

/// Privacy-minimized snapshot derived from [WeeklyPracticeReport].
///
/// It intentionally drops activity titles and carries no attempts, timestamps,
/// score values, error details, raw audio or free text. Practice volume is not
/// a learning-progress or exam-readiness claim.
final class ClassWeeklyReportSnapshot {
  ClassWeeklyReportSnapshot._({
    required this.reportToken,
    required this.membershipToken,
    required this.classToken,
    required this.educatorToken,
    required this.learnerToken,
    required this.generatedAt,
    required this.activeDays,
    required this.validRounds,
    required this.incompleteMeasurements,
    required this.previousValidRounds,
    required this.comparison,
    required this.activities,
  });

  factory ClassWeeklyReportSnapshot.fromLocalReport({
    required ClassroomMembership membership,
    required String reportToken,
    required String educatorToken,
    required String learnerToken,
    required DateTime generatedAt,
    required WeeklyPracticeReport report,
  }) {
    _requireUtc(generatedAt, 'generatedAt');
    if (!membership.authorizes(
      educatorToken: educatorToken,
      learnerToken: learnerToken,
      at: generatedAt,
    )) {
      throw StateError('Weekly report requires active exact membership');
    }
    _count(report.activeDays, 0, 7, 'activeDays');
    _count(report.validRounds, 0, 10000, 'validRounds');
    _count(report.incompleteMeasurements, 0, 10000, 'incompleteMeasurements');
    _count(report.previousValidRounds, 0, 10000, 'previousValidRounds');
    if (report.activities.length > 100) {
      throw ArgumentError('Weekly report activity limit exceeded');
    }
    final activities = <ClassExerciseActivity>[];
    final seen = <String>{};
    for (final activity in report.activities) {
      final exerciseId = _token(activity.exerciseId);
      _count(activity.validRounds, 1, 10000, 'activity.validRounds');
      if (!seen.add(exerciseId)) {
        throw ArgumentError('Weekly report exercise ids must be unique');
      }
      activities.add(
        ClassExerciseActivity._(
          exerciseId: exerciseId,
          validRounds: activity.validRounds,
        ),
      );
    }
    return ClassWeeklyReportSnapshot._(
      reportToken: _token(reportToken),
      membershipToken: membership.membershipToken,
      classToken: membership.classToken,
      educatorToken: membership.educatorToken,
      learnerToken: membership.learnerToken,
      generatedAt: generatedAt,
      activeDays: report.activeDays,
      validRounds: report.validRounds,
      incompleteMeasurements: report.incompleteMeasurements,
      previousValidRounds: report.previousValidRounds,
      comparison: report.comparison,
      activities: List.unmodifiable(activities),
    );
  }

  final String reportToken;
  final String membershipToken;
  final String classToken;
  final String educatorToken;
  final String learnerToken;
  final DateTime generatedAt;
  final int activeDays;
  final int validRounds;
  final int incompleteMeasurements;
  final int previousValidRounds;
  final PracticeVolumeComparison comparison;
  final List<ClassExerciseActivity> activities;
}

abstract interface class ClassroomGateway {
  Future<String> publishAssignment(
    PrivateClassAssignment assignment, {
    required String idempotencyKey,
  });

  Future<String> publishWeeklyReport(
    ClassWeeklyReportSnapshot report, {
    required String idempotencyKey,
  });
}

/// Fail-closed until authenticated accounts, consent audit and teacher RBAC
/// exist. No class code, assignment or report leaves the device in this build.
final class UnavailableClassroomGateway implements ClassroomGateway {
  const UnavailableClassroomGateway();

  @override
  Future<String> publishAssignment(
    PrivateClassAssignment assignment, {
    required String idempotencyKey,
  }) => Future.error(
    StateError('Private classroom assignments are not available in this build'),
  );

  @override
  Future<String> publishWeeklyReport(
    ClassWeeklyReportSnapshot report, {
    required String idempotencyKey,
  }) => Future.error(
    StateError('Private classroom reports are not available in this build'),
  );
}

String _token(String value) {
  final normalized = value.trim();
  if (normalized.isEmpty ||
      normalized.length > 100 ||
      !RegExp(r'^[a-zA-Z0-9._-]+$').hasMatch(normalized)) {
    throw ArgumentError.value(value, 'value');
  }
  return normalized;
}

void _requireUtc(DateTime value, String name) {
  if (!value.isUtc) throw ArgumentError.value(value, name, 'must be UTC');
}

void _count(int value, int min, int max, String name) {
  if (value < min || value > max) throw ArgumentError.value(value, name);
}
