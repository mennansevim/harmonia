import 'package:flutter_test/flutter_test.dart';
import 'package:resonia/domain/learning/weekly_practice_report.dart';
import 'package:resonia/domain/teaching/classroom_contract.dart';

void main() {
  final joined = DateTime.utc(2026, 11, 15, 18);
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

  WeeklyPracticeReport report({
    List<WeeklyExerciseActivity> activities = const [],
  }) => WeeklyPracticeReport(
    activeDays: 3,
    validRounds: 5,
    incompleteMeasurements: 1,
    previousValidRounds: 4,
    comparison: PracticeVolumeComparison.increased,
    activities: activities,
  );

  test('membership authorizes only exact identities inside consent access', () {
    final value = membership();

    expect(
      value.authorizes(
        educatorToken: 'educator-1',
        learnerToken: 'learner-1',
        at: joined,
      ),
      isTrue,
    );
    expect(
      value.authorizes(
        educatorToken: 'educator-other',
        learnerToken: 'learner-1',
        at: joined,
      ),
      isFalse,
    );
    expect(
      value.authorizes(
        educatorToken: 'educator-1',
        learnerToken: 'learner-1',
        at: accessUntil,
      ),
      isFalse,
    );
  });

  test('revocation is terminal and immediately closes visibility', () {
    final at = joined.add(const Duration(days: 2));
    final revoked = membership().revoke(at: at);

    expect(
      revoked.authorizes(
        educatorToken: 'educator-1',
        learnerToken: 'learner-1',
        at: at,
      ),
      isFalse,
    );
    expect(() => revoked.revoke(at: at), throwsStateError);
  });

  test('private assignment binds one linked learner and exercise', () {
    final link = membership();
    final assignedAt = joined.add(const Duration(hours: 1));
    final value = PrivateClassAssignment.create(
      membership: link,
      assignmentToken: 'assignment-1',
      educatorToken: 'educator-1',
      learnerToken: 'learner-1',
      exerciseId: 'rhythm-imitation-1',
      assignedAt: assignedAt,
      dueAt: assignedAt.add(const Duration(days: 7)),
    );

    expect(value.classToken, 'class-1');
    expect(value.learnerToken, 'learner-1');
    expect(value.exerciseId, 'rhythm-imitation-1');
    expect(
      value.isVisibleWith(link, at: assignedAt.add(const Duration(days: 1))),
      isTrue,
    );
  });

  test('assignment rejects identity mismatch and out-of-access due date', () {
    final link = membership();
    final assignedAt = joined.add(const Duration(hours: 1));

    expect(
      () => PrivateClassAssignment.create(
        membership: link,
        assignmentToken: 'assignment-1',
        educatorToken: 'educator-1',
        learnerToken: 'learner-other',
        exerciseId: 'rhythm-imitation-1',
        assignedAt: assignedAt,
        dueAt: assignedAt.add(const Duration(days: 7)),
      ),
      throwsStateError,
    );
    expect(
      () => PrivateClassAssignment.create(
        membership: link,
        assignmentToken: 'assignment-1',
        educatorToken: 'educator-1',
        learnerToken: 'learner-1',
        exerciseId: 'rhythm-imitation-1',
        assignedAt: assignedAt,
        dueAt: accessUntil.add(const Duration(seconds: 1)),
      ),
      throwsArgumentError,
    );
  });

  test('weekly class report is minimized and snapshots activity', () {
    final source = <WeeklyExerciseActivity>[
      const WeeklyExerciseActivity(
        exerciseId: 'rhythm-imitation-1',
        title: 'Private learner-facing title',
        validRounds: 3,
      ),
    ];
    final value = ClassWeeklyReportSnapshot.fromLocalReport(
      membership: membership(),
      reportToken: 'report-1',
      educatorToken: 'educator-1',
      learnerToken: 'learner-1',
      generatedAt: joined.add(const Duration(days: 7)),
      report: report(activities: source),
    );
    source.add(
      const WeeklyExerciseActivity(
        exerciseId: 'late-mutation',
        title: 'Late',
        validRounds: 1,
      ),
    );

    expect(value.activeDays, 3);
    expect(value.validRounds, 5);
    expect(value.activities.single.exerciseId, 'rhythm-imitation-1');
    expect(value.activities.single.validRounds, 3);
    expect(value.activities, hasLength(1));
    expect(
      () => value.activities.add(value.activities.single),
      throwsUnsupportedError,
    );
  });

  test('revoked membership and duplicate activities fail closed', () {
    final revoked = membership().revoke(
      at: joined.add(const Duration(days: 2)),
    );
    expect(
      () => ClassWeeklyReportSnapshot.fromLocalReport(
        membership: revoked,
        reportToken: 'report-1',
        educatorToken: 'educator-1',
        learnerToken: 'learner-1',
        generatedAt: joined.add(const Duration(days: 3)),
        report: report(),
      ),
      throwsStateError,
    );
    expect(
      () => ClassWeeklyReportSnapshot.fromLocalReport(
        membership: membership(),
        reportToken: 'report-1',
        educatorToken: 'educator-1',
        learnerToken: 'learner-1',
        generatedAt: joined.add(const Duration(days: 3)),
        report: report(
          activities: const [
            WeeklyExerciseActivity(
              exerciseId: 'same',
              title: 'One',
              validRounds: 1,
            ),
            WeeklyExerciseActivity(
              exerciseId: 'same',
              title: 'Two',
              validRounds: 1,
            ),
          ],
        ),
      ),
      throwsArgumentError,
    );
  });

  test('gateway remains unavailable and performs no fake publication', () {
    final link = membership();
    final assignment = PrivateClassAssignment.create(
      membership: link,
      assignmentToken: 'assignment-1',
      educatorToken: 'educator-1',
      learnerToken: 'learner-1',
      exerciseId: 'rhythm-imitation-1',
      assignedAt: joined.add(const Duration(hours: 1)),
      dueAt: joined.add(const Duration(days: 7)),
    );
    final weekly = ClassWeeklyReportSnapshot.fromLocalReport(
      membership: link,
      reportToken: 'report-1',
      educatorToken: 'educator-1',
      learnerToken: 'learner-1',
      generatedAt: joined.add(const Duration(days: 7)),
      report: report(),
    );
    const gateway = UnavailableClassroomGateway();

    expect(
      gateway.publishAssignment(assignment, idempotencyKey: 'publish-1'),
      throwsStateError,
    );
    expect(
      gateway.publishWeeklyReport(weekly, idempotencyKey: 'publish-2'),
      throwsStateError,
    );
  });

  test('unsafe tokens and local timestamps are rejected', () {
    expect(
      () => ClassroomMembership.authorized(
        membershipToken: 'not safe',
        classToken: 'class-1',
        educatorToken: 'educator-1',
        learnerToken: 'learner-1',
        consentVersion: 'v1',
        joinedAt: joined,
        accessUntil: accessUntil,
      ),
      throwsArgumentError,
    );
    expect(
      () => ClassroomMembership.authorized(
        membershipToken: 'membership-1',
        classToken: 'class-1',
        educatorToken: 'educator-1',
        learnerToken: 'learner-1',
        consentVersion: 'v1',
        joinedAt: DateTime(2026, 11, 15),
        accessUntil: accessUntil,
      ),
      throwsArgumentError,
    );
  });
}
