import 'package:flutter_test/flutter_test.dart';
import 'package:resonia/domain/learning/weekly_practice_report.dart';
import 'package:resonia/domain/teaching/classroom_contract.dart';
import 'package:resonia/domain/teaching/classroom_draft_store.dart';

void main() {
  final joined = DateTime.utc(2026, 11, 16, 8);
  final accessUntil = joined.add(const Duration(days: 90));

  ClassroomMembership membership({String token = 'membership-1'}) =>
      ClassroomMembership.authorized(
        membershipToken: token,
        classToken: 'class-1',
        educatorToken: 'educator-1',
        learnerToken: 'learner-1',
        consentVersion: 'class-consent-v1',
        joinedAt: joined,
        accessUntil: accessUntil,
      );

  PrivateClassAssignment assignment(
    ClassroomMembership link, {
    String token = 'assignment-1',
    int dueDays = 7,
  }) => PrivateClassAssignment.create(
    membership: link,
    assignmentToken: token,
    educatorToken: 'educator-1',
    learnerToken: 'learner-1',
    exerciseId: 'rhythm-imitation-1',
    assignedAt: joined.add(const Duration(hours: 1)),
    dueAt: joined.add(Duration(days: dueDays)),
  );

  ClassWeeklyReportSnapshot report(
    ClassroomMembership link, {
    String token = 'report-1',
  }) => ClassWeeklyReportSnapshot.fromLocalReport(
    membership: link,
    reportToken: token,
    educatorToken: 'educator-1',
    learnerToken: 'learner-1',
    generatedAt: joined.add(const Duration(days: 7)),
    report: const WeeklyPracticeReport(
      activeDays: 2,
      validRounds: 3,
      incompleteMeasurements: 1,
      previousValidRounds: 2,
      comparison: PracticeVolumeComparison.increased,
      activities: [
        WeeklyExerciseActivity(
          exerciseId: 'rhythm-imitation-1',
          title: 'Local title',
          validRounds: 3,
        ),
      ],
    ),
  );

  test('saves and reads one exact assignment only while access is active', () {
    final link = membership();
    final store = LocalClassroomDraftStore();
    expect(
      store.saveAssignment(
        membership: link,
        assignment: assignment(link),
        idempotencyKey: 'save-assignment-1',
      ),
      ClassroomDraftWriteResult.created,
    );

    final restored = store.readAssignment(
      assignmentToken: 'assignment-1',
      currentMembership: link,
      at: joined.add(const Duration(days: 1)),
    );
    expect(restored?.exerciseId, 'rhythm-imitation-1');
    expect(
      store.readAssignment(
        assignmentToken: 'missing',
        currentMembership: link,
        at: joined.add(const Duration(days: 1)),
      ),
      isNull,
    );
  });

  test('exact idempotency replay does not create a second draft', () {
    final link = membership();
    final value = assignment(link);
    final store = LocalClassroomDraftStore(maxDrafts: 1, maxCommands: 2);
    store.saveAssignment(
      membership: link,
      assignment: value,
      idempotencyKey: 'save-1',
    );

    expect(
      store.saveAssignment(
        membership: link,
        assignment: value,
        idempotencyKey: 'save-1',
      ),
      ClassroomDraftWriteResult.replayed,
    );
    expect(
      store.saveAssignment(
        membership: link,
        assignment: value,
        idempotencyKey: 'save-2',
      ),
      ClassroomDraftWriteResult.replayed,
    );
  });

  test('idempotency and immutable draft token conflicts fail closed', () {
    final link = membership();
    final store = LocalClassroomDraftStore();
    store.saveAssignment(
      membership: link,
      assignment: assignment(link),
      idempotencyKey: 'save-1',
    );

    expect(
      () => store.saveAssignment(
        membership: link,
        assignment: assignment(link, token: 'assignment-2'),
        idempotencyKey: 'save-1',
      ),
      throwsStateError,
    );
    expect(
      () => store.saveAssignment(
        membership: link,
        assignment: assignment(link, dueDays: 8),
        idempotencyKey: 'save-2',
      ),
      throwsStateError,
    );
  });

  test('current revocation closes assignment and report reads', () {
    final link = membership();
    final store = LocalClassroomDraftStore();
    store.saveAssignment(
      membership: link,
      assignment: assignment(link),
      idempotencyKey: 'save-assignment',
    );
    store.saveWeeklyReport(
      membership: link,
      report: report(link),
      idempotencyKey: 'save-report',
    );
    final revokedAt = joined.add(const Duration(days: 10));
    final revoked = link.revoke(at: revokedAt);

    expect(
      store.readAssignment(
        assignmentToken: 'assignment-1',
        currentMembership: revoked,
        at: revokedAt,
      ),
      isNull,
    );
    expect(
      store.readWeeklyReport(
        reportToken: 'report-1',
        currentMembership: revoked,
        at: revokedAt,
      ),
      isNull,
    );
  });

  test('another membership cannot enumerate stored drafts', () {
    final link = membership();
    final store = LocalClassroomDraftStore();
    store.saveAssignment(
      membership: link,
      assignment: assignment(link),
      idempotencyKey: 'save-1',
    );

    expect(
      store.readAssignment(
        assignmentToken: 'assignment-1',
        currentMembership: membership(token: 'membership-2'),
        at: joined.add(const Duration(days: 1)),
      ),
      isNull,
    );
  });

  test('weekly report is restored from minimized immutable payload', () {
    final link = membership();
    final store = LocalClassroomDraftStore();
    store.saveWeeklyReport(
      membership: link,
      report: report(link),
      idempotencyKey: 'save-report',
    );

    final restored = store.readWeeklyReport(
      reportToken: 'report-1',
      currentMembership: link,
      at: joined.add(const Duration(days: 8)),
    );
    expect(restored?.validRounds, 3);
    expect(restored?.activities.single.exerciseId, 'rhythm-imitation-1');
    expect(
      () => restored!.activities.add(restored.activities.single),
      throwsUnsupportedError,
    );
  });

  test('draft and command capacities fail without evicting existing data', () {
    final link = membership();
    final draftBound = LocalClassroomDraftStore(maxDrafts: 1, maxCommands: 3);
    draftBound.saveAssignment(
      membership: link,
      assignment: assignment(link),
      idempotencyKey: 'save-1',
    );
    expect(
      () => draftBound.saveWeeklyReport(
        membership: link,
        report: report(link),
        idempotencyKey: 'save-2',
      ),
      throwsStateError,
    );
    expect(
      draftBound.readAssignment(
        assignmentToken: 'assignment-1',
        currentMembership: link,
        at: joined.add(const Duration(days: 1)),
      ),
      isNotNull,
    );

    final commandBound = LocalClassroomDraftStore(maxDrafts: 2, maxCommands: 1);
    commandBound.saveAssignment(
      membership: link,
      assignment: assignment(link),
      idempotencyKey: 'save-1',
    );
    expect(
      () => commandBound.saveAssignment(
        membership: link,
        assignment: assignment(link),
        idempotencyKey: 'save-2',
      ),
      throwsStateError,
    );
  });

  test('clear removes membership drafts and command replay state', () {
    final link = membership();
    final store = LocalClassroomDraftStore(maxDrafts: 2, maxCommands: 2);
    store.saveAssignment(
      membership: link,
      assignment: assignment(link),
      idempotencyKey: 'save-1',
    );
    store.saveWeeklyReport(
      membership: link,
      report: report(link),
      idempotencyKey: 'save-2',
    );

    expect(store.clearMembership(link), 2);
    expect(
      store.readAssignment(
        assignmentToken: 'assignment-1',
        currentMembership: link,
        at: joined.add(const Duration(days: 1)),
      ),
      isNull,
    );
    expect(
      store.saveAssignment(
        membership: link,
        assignment: assignment(link),
        idempotencyKey: 'save-1',
      ),
      ClassroomDraftWriteResult.created,
    );
  });

  test('clear requires the exact membership identity, not only its token', () {
    final link = membership();
    final store = LocalClassroomDraftStore();
    store.saveAssignment(
      membership: link,
      assignment: assignment(link),
      idempotencyKey: 'save-1',
    );
    final conflicting = ClassroomMembership.authorized(
      membershipToken: link.membershipToken,
      classToken: 'class-other',
      educatorToken: link.educatorToken,
      learnerToken: link.learnerToken,
      consentVersion: link.consentVersion,
      joinedAt: joined,
      accessUntil: accessUntil,
    );

    expect(store.clearMembership(conflicting), 0);
    expect(
      store.readAssignment(
        assignmentToken: 'assignment-1',
        currentMembership: link,
        at: joined.add(const Duration(days: 1)),
      ),
      isNotNull,
    );
  });

  test('unsafe keys, local time and invalid budgets are rejected', () {
    final link = membership();
    final store = LocalClassroomDraftStore();
    expect(
      () => store.saveAssignment(
        membership: link,
        assignment: assignment(link),
        idempotencyKey: 'unsafe key',
      ),
      throwsArgumentError,
    );
    expect(
      () => store.readAssignment(
        assignmentToken: 'assignment-1',
        currentMembership: link,
        at: DateTime(2026, 11, 17),
      ),
      throwsArgumentError,
    );
    expect(() => LocalClassroomDraftStore(maxDrafts: 0), throwsArgumentError);
  });
}
