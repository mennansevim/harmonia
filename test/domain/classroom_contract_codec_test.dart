import 'package:flutter_test/flutter_test.dart';
import 'package:resonia/domain/learning/weekly_practice_report.dart';
import 'package:resonia/domain/teaching/classroom_contract.dart';
import 'package:resonia/domain/teaching/classroom_contract_codec.dart';

void main() {
  final joined = DateTime.utc(2026, 11, 16, 8);
  final accessUntil = joined.add(const Duration(days: 90));

  ClassroomMembership membership() => ClassroomMembership.authorized(
    membershipToken: 'membership-1',
    classToken: 'class-1',
    educatorToken: 'educator-1',
    learnerToken: 'learner-1',
    consentVersion: 'class-consent-v1',
    joinedAt: joined,
    accessUntil: accessUntil,
  );

  PrivateClassAssignment assignment(ClassroomMembership link) =>
      PrivateClassAssignment.create(
        membership: link,
        assignmentToken: 'assignment-1',
        educatorToken: 'educator-1',
        learnerToken: 'learner-1',
        exerciseId: 'rhythm-imitation-1',
        assignedAt: joined.add(const Duration(hours: 1)),
        dueAt: joined.add(const Duration(days: 7)),
      );

  ClassWeeklyReportSnapshot report(ClassroomMembership link) =>
      ClassWeeklyReportSnapshot.fromLocalReport(
        membership: link,
        reportToken: 'report-1',
        educatorToken: 'educator-1',
        learnerToken: 'learner-1',
        generatedAt: joined.add(const Duration(days: 7)),
        report: const WeeklyPracticeReport(
          activeDays: 3,
          validRounds: 5,
          incompleteMeasurements: 1,
          previousValidRounds: 4,
          comparison: PracticeVolumeComparison.increased,
          activities: [
            WeeklyExerciseActivity(
              exerciseId: 'rhythm-imitation-1',
              title: 'Must not cross the codec boundary',
              validRounds: 3,
            ),
          ],
        ),
      );

  Map<String, Object?> assignmentJson() => Map<String, Object?>.from(
    ClassroomContractCodec.assignmentToJson(
      membership: membership(),
      assignment: assignment(membership()),
    ),
  );

  Map<String, Object?> reportJson() => Map<String, Object?>.from(
    ClassroomContractCodec.weeklyReportToJson(
      membership: membership(),
      report: report(membership()),
    ),
  );

  test('assignment round-trip preserves exact membership and scope', () {
    final link = membership();
    final original = assignment(link);
    final restored = ClassroomContractCodec.decodeAssignment(
      ClassroomContractCodec.encodeAssignment(
        membership: link,
        assignment: original,
      ),
    );

    expect(restored.membership.consentVersion, 'class-consent-v1');
    expect(restored.assignment.assignmentToken, original.assignmentToken);
    expect(restored.assignment.exerciseId, original.exerciseId);
    expect(restored.assignment.assignedAt, original.assignedAt);
    expect(restored.assignment.dueAt, original.dueAt);
  });

  test('revocation is preserved and closes restored assignment visibility', () {
    final link = membership();
    final original = assignment(link);
    final revokedAt = joined.add(const Duration(days: 2));
    final revoked = link.revoke(at: revokedAt);
    final restored = ClassroomContractCodec.decodeAssignment(
      ClassroomContractCodec.encodeAssignment(
        membership: revoked,
        assignment: original,
      ),
    );

    expect(restored.membership.revokedAt, revokedAt);
    expect(
      restored.assignment.isVisibleWith(restored.membership, at: revokedAt),
      isFalse,
    );
  });

  test('weekly report round-trip contains no title and stays immutable', () {
    final link = membership();
    final original = report(link);
    final encoded = ClassroomContractCodec.encodeWeeklyReport(
      membership: link,
      report: original,
    );
    final restored = ClassroomContractCodec.decodeWeeklyReport(encoded);

    expect(encoded, isNot(contains('Must not cross')));
    expect(restored.report.comparison, PracticeVolumeComparison.increased);
    expect(restored.report.activities.single.exerciseId, 'rhythm-imitation-1');
    expect(restored.report.activities.single.validRounds, 3);
    expect(
      () => restored.report.activities.add(restored.report.activities.single),
      throwsUnsupportedError,
    );
  });

  test('schema, kind, unknown fields and scalar types are strict', () {
    final valid = assignmentJson();
    final payload = Map<String, Object?>.from(valid['payload']! as Map);
    for (final bad in [
      {...valid, 'schemaVersion': 2},
      {...valid, 'schemaVersion': 1.0},
      {...valid, 'kind': 'class_weekly_report'},
      {...valid, 'extra': true},
      {
        ...valid,
        'payload': {...payload, 'dueAt': 1},
      },
    ]) {
      expect(
        () => ClassroomContractCodec.assignmentFromJson(bad),
        throwsFormatException,
      );
    }
  });

  test('nested membership and report activity shapes are strict', () {
    final assignmentValue = assignmentJson();
    final member = Map<String, Object?>.from(
      assignmentValue['membership']! as Map,
    );
    expect(
      () => ClassroomContractCodec.assignmentFromJson({
        ...assignmentValue,
        'membership': {...member, 'learnerName': 'Private name'},
      }),
      throwsFormatException,
    );

    final reportValue = reportJson();
    final payload = Map<String, Object?>.from(reportValue['payload']! as Map);
    final activities = List<Object?>.from(payload['activities']! as List);
    final activity = Map<String, Object?>.from(activities.single! as Map);
    expect(
      () => ClassroomContractCodec.weeklyReportFromJson({
        ...reportValue,
        'payload': {
          ...payload,
          'activities': [
            {...activity, 'score': 100},
          ],
        },
      }),
      throwsFormatException,
    );
  });

  test('revocation chronology blocks assignment and report reconstruction', () {
    for (final source in [assignmentJson(), reportJson()]) {
      final member = Map<String, Object?>.from(source['membership']! as Map);
      final bad = {
        ...source,
        'membership': {
          ...member,
          'revokedAt': joined
              .add(const Duration(minutes: 30))
              .toIso8601String(),
        },
      };
      if (source['kind'] == 'private_class_assignment') {
        expect(
          () => ClassroomContractCodec.assignmentFromJson(bad),
          throwsFormatException,
        );
      } else {
        expect(
          () => ClassroomContractCodec.weeklyReportFromJson(bad),
          throwsFormatException,
        );
      }
    }
  });

  test(
    'invalid comparison, duplicate activities and unsafe token fail closed',
    () {
      final valid = reportJson();
      final payload = Map<String, Object?>.from(valid['payload']! as Map);
      final activities = List<Object?>.from(payload['activities']! as List);
      for (final badPayload in [
        {...payload, 'comparison': 'better'},
        {
          ...payload,
          'activities': [...activities, ...activities],
        },
        {...payload, 'reportToken': 'private report token'},
      ]) {
        expect(
          () => ClassroomContractCodec.weeklyReportFromJson({
            ...valid,
            'payload': badPayload,
          }),
          throwsFormatException,
        );
      }
    },
  );

  test('malformed and oversized input errors expose no private token', () {
    const privateToken = 'private-student-token';
    for (final text in [
      '{"learnerToken":"$privateToken"',
      'x' * (ClassroomContractCodec.maxEncodedBytes + 1),
    ]) {
      expect(
        () => ClassroomContractCodec.decodeAssignment(text),
        throwsA(
          isA<FormatException>().having(
            (error) => error.message,
            'message',
            isNot(contains(privateToken)),
          ),
        ),
      );
    }
  });

  test('encoding rejects a contract bound to another membership', () {
    final originalLink = membership();
    final original = assignment(originalLink);
    final other = ClassroomMembership.authorized(
      membershipToken: 'membership-2',
      classToken: 'class-1',
      educatorToken: 'educator-1',
      learnerToken: 'learner-1',
      consentVersion: 'class-consent-v1',
      joinedAt: joined,
      accessUntil: accessUntil,
    );

    expect(
      () => ClassroomContractCodec.encodeAssignment(
        membership: other,
        assignment: original,
      ),
      throwsStateError,
    );
  });
}
