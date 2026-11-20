import 'package:flutter_test/flutter_test.dart';
import 'package:resonia/domain/human_review/human_review_authorization.dart';
import 'package:resonia/domain/human_review/human_review_credit_ledger.dart';
import 'package:resonia/domain/human_review/human_review_delivery.dart';
import 'package:resonia/domain/human_review/human_review_draft.dart';
import 'package:resonia/domain/human_review/human_review_feedback.dart';
import 'package:resonia/domain/human_review/human_review_operations.dart';
import 'package:resonia/domain/human_review/human_review_qualification.dart';
import 'package:resonia/domain/human_review/human_review_request_binding.dart';

void main() {
  final t0 = DateTime.utc(2026, 11, 9, 9);

  HumanReviewBoundRequest boundRequest(
    String requestToken, {
    bool consume = true,
    HumanReviewGoal goal = HumanReviewGoal.voice,
  }) {
    final draft = HumanReviewDraft(
      goal: goal,
      question: 'Giriş sesimi nasıl daha kararlı tutabilirim?',
      progressScope: HumanReviewProgressScope.sevenDays,
      createdAt: t0.subtract(const Duration(hours: 3)),
      recording: HumanReviewRecordingSelection(
        localToken: 'take-1',
        duration: const Duration(seconds: 60),
        byteLength: 1024,
        codec: 'wav',
      ),
      consentVersion: 'pilot-v1',
      consentGranted: true,
    );
    final ledger = HumanReviewCreditLedger(
      grants: [
        HumanReviewCreditGrant(
          id: 'grant-1',
          units: 1,
          validFrom: t0.subtract(const Duration(days: 1)),
          validUntil: t0.add(const Duration(days: 30)),
        ),
      ],
    );
    final reserved = ledger.reserve(
      requestToken: requestToken,
      idempotencyKey: 'reserve-$requestToken',
      at: t0.subtract(const Duration(hours: 2)),
    );
    final reservation = consume
        ? ledger.consume(
            reservationId: reserved.id,
            idempotencyKey: 'consume-$requestToken',
            at: t0.subtract(const Duration(hours: 1)),
          )
        : reserved;
    return HumanReviewBoundRequest(draft: draft, reservation: reservation);
  }

  HumanReviewAssignment educatorAssignment({
    String assignmentToken = 'assignment-1',
    String requestToken = 'request-1',
    String recordingToken = 'take-1',
    String educatorToken = 'educator-a',
    HumanReviewGoal goal = HumanReviewGoal.voice,
    DateTime? assignedAt,
    DateTime? accessUntil,
    DateTime? revokedAt,
  }) => HumanReviewAssignment(
    id: assignmentToken,
    requestToken: requestToken,
    recordingToken: recordingToken,
    educatorToken: educatorToken,
    qualificationToken: 'qualification-${goal.name}-1',
    assignedAt: assignedAt ?? t0.add(const Duration(minutes: 1)),
    accessUntil: accessUntil ?? t0.add(const Duration(days: 3)),
    revokedAt: revokedAt,
  );

  HumanReviewServiceCase assignedCase({
    int ordinal = 1,
    HumanReviewGoal goal = HumanReviewGoal.voice,
    DateTime? assignmentAccessUntil,
    DateTime? assignmentRevokedAt,
    DateTime? dueAt,
  }) =>
      HumanReviewServiceCase.triage(
        caseToken: 'case-1',
        request: boundRequest('request-1', goal: goal),
        createdAt: t0,
        acceptedPilotOrdinal: ordinal,
      ).assign(
        assignment: educatorAssignment(
          goal: goal,
          accessUntil: assignmentAccessUntil,
          revokedAt: assignmentRevokedAt,
        ),
        dueAt: dueAt ?? t0.add(const Duration(days: 2)),
      );

  HumanReviewEducatorDelivery educatorDelivery({
    String requestToken = 'request-1',
    String educatorToken = 'educator-a',
    String deliveryToken = 'delivery-1',
    String assignmentToken = 'assignment-1',
    String recordingToken = 'take-1',
    HumanReviewGoal goal = HumanReviewGoal.voice,
    DateTime? assignmentAccessUntil,
    DateTime? assignmentRevokedAt,
    DateTime? deliveredAt,
  }) {
    final specialty = switch (goal) {
      HumanReviewGoal.conservatoryEar => HumanReviewSpecialty.conservatoryEar,
      HumanReviewGoal.choir => HumanReviewSpecialty.choir,
      HumanReviewGoal.voice => HumanReviewSpecialty.voice,
      HumanReviewGoal.instrument => HumanReviewSpecialty.instrument,
    };
    final qualificationToken = 'qualification-${goal.name}-1';
    final assignment = educatorAssignment(
      assignmentToken: assignmentToken,
      requestToken: requestToken,
      recordingToken: recordingToken,
      educatorToken: educatorToken,
      goal: goal,
      accessUntil: assignmentAccessUntil,
      revokedAt: assignmentRevokedAt,
    );
    HumanReviewPracticeAssignment task(String id) =>
        HumanReviewPracticeAssignment(
          exerciseId: id,
          objective: 'Girişi sabitle',
          instruction: 'Üç kontrollü tekrar yap.',
          successCondition: 'Üç giriş kararlı duyulsun.',
          repetitions: 3,
          minutes: 5,
        );
    final feedback = HumanReviewWrittenFeedback(
      assignment: assignment,
      educatorToken: educatorToken,
      authoredAt: t0.add(const Duration(minutes: 90)),
      recordingDuration: const Duration(seconds: 60),
      strengths: [
        HumanReviewEvidenceNote(
          offset: const Duration(seconds: 10),
          observation: 'İlk giriş dengeli.',
        ),
      ],
      priorities: [
        HumanReviewEvidenceNote(
          offset: const Duration(seconds: 20),
          observation: 'İkinci giriş gecikiyor.',
        ),
      ],
      practiceAssignments: [task('ex-1'), task('ex-2'), task('ex-3')],
      followUpGoal: 'Bir hafta sonra aynı cümleyi kaydet.',
      rubricVersion: 'rubric-v1',
    );
    final qualification = HumanReviewEducatorQualification(
      qualificationToken: qualificationToken,
      educatorToken: educatorToken,
      specialty: specialty,
      verifierToken: 'operator-1',
      evidenceReference: 'credential-1',
      rubricVersion: 'qualification-rubric-v1',
      verifiedAt: t0.subtract(const Duration(days: 1)),
      validUntil: t0.add(const Duration(days: 30)),
    );
    return HumanReviewEducatorDelivery(
      deliveryToken: deliveryToken,
      authorization: HumanReviewAuthorizedFeedback(
        feedback: feedback,
        goal: goal,
        qualification: qualification,
      ),
      educatorDisplayName: 'Doğrulanacak Eğitimci',
      deliveredAt: deliveredAt ?? t0.add(const Duration(hours: 2)),
    );
  }

  HumanReviewServiceCase deliveredCase({int ordinal = 1}) =>
      assignedCase(ordinal: ordinal)
          .startReview(
            educatorToken: 'educator-a',
            at: t0.add(const Duration(hours: 1)),
          )
          .deliver(delivery: educatorDelivery());

  test('first twenty accepted pilot cases require independent QA', () {
    expect(
      HumanReviewServiceCase.triage(
        caseToken: 'case-20',
        request: boundRequest('request-20'),
        createdAt: t0,
        acceptedPilotOrdinal: 20,
      ).qaRequired,
      isTrue,
    );
    expect(
      HumanReviewServiceCase.triage(
        caseToken: 'case-21',
        request: boundRequest('request-21'),
        createdAt: t0,
        acceptedPilotOrdinal: 21,
      ).qaRequired,
      isFalse,
    );
  });

  test('triage requires a consumed credit bound to the complete draft', () {
    expect(
      () => HumanReviewServiceCase.triage(
        caseToken: 'case-reserved',
        request: boundRequest('request-reserved', consume: false),
        createdAt: t0,
        acceptedPilotOrdinal: 1,
      ),
      throwsStateError,
    );
    expect(
      () => HumanReviewServiceCase.triage(
        caseToken: 'case-backdated',
        request: boundRequest('request-backdated'),
        createdAt: t0.subtract(const Duration(hours: 2)),
        acceptedPilotOrdinal: 1,
      ),
      throwsStateError,
    );
  });

  test('assignment identity and access stay bound to the service case', () {
    final triage = HumanReviewServiceCase.triage(
      caseToken: 'case-assignment-boundary',
      request: boundRequest('request-1'),
      createdAt: t0,
      acceptedPilotOrdinal: 1,
    );
    expect(
      () => triage.assign(
        assignment: educatorAssignment(requestToken: 'request-other'),
        dueAt: t0.add(const Duration(days: 2)),
      ),
      throwsStateError,
    );
    expect(
      () => triage.assign(
        assignment: educatorAssignment(recordingToken: 'take-other'),
        dueAt: t0.add(const Duration(days: 2)),
      ),
      throwsStateError,
    );
    expect(
      () => triage.assign(
        assignment: educatorAssignment(),
        dueAt: t0.add(const Duration(days: 4)),
      ),
      throwsArgumentError,
    );

    final assigned = triage.assign(
      assignment: educatorAssignment(),
      dueAt: t0.add(const Duration(days: 2)),
    );
    expect(assigned.assignmentToken, 'assignment-1');
    expect(assigned.recordingToken, 'take-1');
    expect(assigned.assignmentRecordingToken, 'take-1');
    expect(assigned.qualificationToken, 'qualification-voice-1');
    expect(
      () => assigned.startReview(
        educatorToken: 'educator-a',
        at: t0.add(const Duration(days: 3)),
      ),
      throwsStateError,
    );
  });

  test('assignment and review are educator scoped', () {
    final assigned = assignedCase();
    expect(
      () => assigned.startReview(
        educatorToken: 'educator-b',
        at: t0.add(const Duration(hours: 1)),
      ),
      throwsStateError,
    );
    final reviewing = assigned.startReview(
      educatorToken: 'educator-a',
      at: t0.add(const Duration(hours: 1)),
    );
    expect(reviewing.status, HumanReviewServiceStatus.reviewing);
  });

  test('service delivery requires the authorized request and educator', () {
    final reviewing = assignedCase().startReview(
      educatorToken: 'educator-a',
      at: t0.add(const Duration(hours: 1)),
    );
    expect(
      () => reviewing.deliver(
        delivery: educatorDelivery(requestToken: 'request-other'),
      ),
      throwsStateError,
    );
    expect(
      () => reviewing.deliver(
        delivery: educatorDelivery(educatorToken: 'educator-b'),
      ),
      throwsStateError,
    );
    expect(
      () => reviewing.deliver(
        delivery: educatorDelivery(goal: HumanReviewGoal.conservatoryEar),
      ),
      throwsStateError,
    );
    expect(
      () => reviewing.deliver(
        delivery: educatorDelivery(assignmentToken: 'assignment-other'),
      ),
      throwsStateError,
    );
    expect(
      () => reviewing.deliver(
        delivery: educatorDelivery(recordingToken: 'take-other'),
      ),
      throwsStateError,
    );
    expect(
      () => reviewing.deliver(
        delivery: educatorDelivery(
          assignmentAccessUntil: t0.add(const Duration(days: 4)),
        ),
      ),
      throwsStateError,
    );

    final delivered = reviewing.deliver(delivery: educatorDelivery());
    expect(delivered.deliveryToken, 'delivery-1');
    expect(delivered.deliveredAt, educatorDelivery().deliveredAt);
  });

  test('service delivery requires access to remain active at delivery', () {
    final accessUntil = t0.add(const Duration(minutes: 105));
    final dueAt = t0.add(const Duration(minutes: 100));
    final expired =
        assignedCase(
          assignmentAccessUntil: accessUntil,
          dueAt: dueAt,
        ).startReview(
          educatorToken: 'educator-a',
          at: t0.add(const Duration(hours: 1)),
        );
    expect(
      () => expired.deliver(
        delivery: educatorDelivery(
          assignmentAccessUntil: accessUntil,
          deliveredAt: accessUntil,
        ),
      ),
      throwsStateError,
    );

    final revokedAt = t0.add(const Duration(minutes: 105));
    final revoked = assignedCase(assignmentRevokedAt: revokedAt, dueAt: dueAt)
        .startReview(
          educatorToken: 'educator-a',
          at: t0.add(const Duration(hours: 1)),
        );
    expect(
      () => revoked.deliver(
        delivery: educatorDelivery(
          assignmentRevokedAt: revokedAt,
          deliveredAt: revokedAt,
        ),
      ),
      throwsStateError,
    );
  });

  test('rerecord clears access and returns a new revision to triage', () {
    final rerecord = assignedCase().requestRerecord(
      reason: 'Background noise prevents a bounded review.',
      at: t0.add(const Duration(hours: 1)),
    );
    expect(rerecord.status, HumanReviewServiceStatus.needsRerecord);
    expect(rerecord.educatorToken, isNull);
    expect(rerecord.assignmentToken, isNull);
    expect(rerecord.assignmentRecordingToken, isNull);
    expect(rerecord.qualificationToken, isNull);
    expect(rerecord.dueAt, isNull);

    final resubmitted = rerecord.submitRerecord(
      recordingToken: 'recording-v2',
      at: t0.add(const Duration(hours: 2)),
    );
    expect(resubmitted.status, HumanReviewServiceStatus.triage);
    expect(resubmitted.recordingRevision, 2);
    expect(resubmitted.recordingToken, 'recording-v2');
    expect(resubmitted.qaRequired, isTrue);
    expect(
      () => resubmitted.assign(
        assignment: educatorAssignment(),
        dueAt: t0.add(const Duration(days: 2)),
      ),
      throwsStateError,
    );
    final reassigned = resubmitted.assign(
      assignment: educatorAssignment(
        assignmentToken: 'assignment-v2',
        recordingToken: 'recording-v2',
        assignedAt: t0.add(const Duration(hours: 3)),
      ),
      dueAt: t0.add(const Duration(days: 2)),
    );
    expect(reassigned.assignmentRecordingToken, 'recording-v2');
  });

  test(
    'reassignment requires the active educator and a different replacement',
    () {
      final assigned = assignedCase();
      expect(
        () => assigned.reassign(
          fromEducatorToken: 'educator-b',
          replacementAssignment: educatorAssignment(
            assignmentToken: 'assignment-2',
            educatorToken: 'educator-c',
            assignedAt: t0.add(const Duration(hours: 1)),
            accessUntil: t0.add(const Duration(days: 5)),
          ),
          reason: 'Availability changed.',
          dueAt: t0.add(const Duration(days: 4)),
        ),
        throwsStateError,
      );
      final replacement = assigned.reassign(
        fromEducatorToken: 'educator-a',
        replacementAssignment: educatorAssignment(
          assignmentToken: 'assignment-2',
          educatorToken: 'educator-c',
          assignedAt: t0.add(const Duration(hours: 1)),
          accessUntil: t0.add(const Duration(days: 5)),
        ),
        reason: 'Availability changed.',
        dueAt: t0.add(const Duration(days: 4)),
      );
      expect(replacement.educatorToken, 'educator-c');
      expect(replacement.assignmentToken, 'assignment-2');
      expect(replacement.status, HumanReviewServiceStatus.assigned);
    },
  );

  test('delay only moves an active due date forward', () {
    final assigned = assignedCase();
    expect(
      () => assigned.extendDueDate(
        at: t0.add(const Duration(hours: 2)),
        newDueAt: t0.add(const Duration(days: 1)),
        reason: 'Capacity changed.',
      ),
      throwsArgumentError,
    );
    expect(
      () => assigned.extendDueDate(
        at: t0.add(const Duration(days: 5)),
        newDueAt: t0.add(const Duration(days: 4)),
        reason: 'A past replacement deadline is invalid.',
      ),
      throwsArgumentError,
    );
    final delayed = assigned.extendDueDate(
      at: t0.add(const Duration(hours: 2)),
      newDueAt: t0.add(const Duration(days: 3)),
      reason: 'Capacity changed.',
    );
    expect(delayed.dueAt, t0.add(const Duration(days: 3)));
    expect(
      () => assigned.extendDueDate(
        at: t0.add(const Duration(hours: 2)),
        newDueAt: t0.add(const Duration(days: 4)),
        reason: 'Access cannot be silently extended with the deadline.',
      ),
      throwsArgumentError,
    );
  });

  test(
    'access withdrawal is terminal and does not claim credit restoration',
    () {
      final withdrawn = assignedCase().withdrawAccess(
        reason: 'Student withdrew sharing permission.',
        at: t0.add(const Duration(hours: 1)),
      );
      expect(withdrawn.status, HumanReviewServiceStatus.accessWithdrawn);
      expect(withdrawn.educatorToken, isNull);
      expect(withdrawn.dueAt, isNull);
      expect(
        () => withdrawn.assign(
          assignment: educatorAssignment(
            assignmentToken: 'assignment-2',
            educatorToken: 'educator-b',
            assignedAt: t0.add(const Duration(hours: 2)),
            accessUntil: t0.add(const Duration(days: 5)),
          ),
          dueAt: t0.add(const Duration(days: 4)),
        ),
        throwsStateError,
      );
    },
  );

  test('independent QA requires permission and follows delivery', () {
    final delivered = deliveredCase();
    final check = HumanReviewQualityCheck(
      serviceCase: delivered,
      delivery: educatorDelivery(),
      qualityReviewerToken: 'qa-reviewer-1',
      permissionReference: 'permission-v1',
      rubricVersion: 'rubric-v1',
      outcome: HumanReviewQualityOutcome.accepted,
      note: 'Evidence and tasks follow the approved rubric.',
      checkedAt: t0.add(const Duration(hours: 3)),
    );
    expect(check.caseToken, delivered.caseToken);
    expect(
      () => HumanReviewQualityCheck(
        serviceCase: delivered,
        delivery: educatorDelivery(),
        qualityReviewerToken: 'educator-a',
        permissionReference: 'permission-v1',
        rubricVersion: 'rubric-v1',
        outcome: HumanReviewQualityOutcome.accepted,
        note: 'Self review is not independent.',
        checkedAt: t0.add(const Duration(hours: 3)),
      ),
      throwsArgumentError,
    );
    expect(
      () => HumanReviewQualityCheck(
        serviceCase: delivered,
        delivery: educatorDelivery(deliveryToken: 'delivery-other'),
        qualityReviewerToken: 'qa-reviewer-1',
        permissionReference: 'permission-v1',
        rubricVersion: 'rubric-v1',
        outcome: HumanReviewQualityOutcome.accepted,
        note: 'Another delivery must not be accepted for this case.',
        checkedAt: t0.add(const Duration(hours: 3)),
      ),
      throwsStateError,
    );
    expect(
      () => HumanReviewQualityCheck(
        serviceCase: delivered,
        delivery: educatorDelivery(recordingToken: 'take-other'),
        qualityReviewerToken: 'qa-reviewer-1',
        permissionReference: 'permission-v1',
        rubricVersion: 'rubric-v1',
        outcome: HumanReviewQualityOutcome.accepted,
        note: 'Another recording must not replace the delivered review.',
        checkedAt: t0.add(const Duration(hours: 3)),
      ),
      throwsStateError,
    );
    expect(
      () => HumanReviewQualityCheck(
        serviceCase: delivered,
        delivery: educatorDelivery(assignmentToken: 'assignment-other'),
        qualityReviewerToken: 'qa-reviewer-1',
        permissionReference: 'permission-v1',
        rubricVersion: 'rubric-v1',
        outcome: HumanReviewQualityOutcome.accepted,
        note: 'A parallel assignment must not replace the delivered review.',
        checkedAt: t0.add(const Duration(hours: 3)),
      ),
      throwsStateError,
    );
    expect(
      () => HumanReviewQualityCheck(
        serviceCase: delivered,
        delivery: educatorDelivery(goal: HumanReviewGoal.conservatoryEar),
        qualityReviewerToken: 'qa-reviewer-1',
        permissionReference: 'permission-v1',
        rubricVersion: 'rubric-v1',
        outcome: HumanReviewQualityOutcome.accepted,
        note: 'A different goal must not replace the delivered review.',
        checkedAt: t0.add(const Duration(hours: 3)),
      ),
      throwsStateError,
    );
  });

  test('appeal opens only in window and resolves once', () {
    final delivered = deliveredCase();
    final appeal = HumanReviewAppeal.open(
      serviceCase: delivered,
      delivery: educatorDelivery(),
      appealToken: 'appeal-1',
      reason: 'The delivered tasks do not match the selected goal.',
      openedAt: t0.add(const Duration(days: 1)),
      appealUntil: t0.add(const Duration(days: 8)),
    );
    final resolved = appeal.resolve(
      resolverToken: 'quality-lead-1',
      resolution: HumanReviewAppealResolution.replacementReviewRecommended,
      note: 'Independent replacement review should be considered.',
      at: t0.add(const Duration(days: 2)),
    );
    expect(resolved.isResolved, isTrue);
    expect(appeal.deliveryToken, 'delivery-1');
    expect(
      () => HumanReviewAppeal.open(
        serviceCase: delivered,
        delivery: educatorDelivery(deliveryToken: 'delivery-other'),
        appealToken: 'appeal-other-delivery',
        reason: 'Another delivery must not be appealable through this case.',
        openedAt: t0.add(const Duration(days: 1)),
        appealUntil: t0.add(const Duration(days: 8)),
      ),
      throwsStateError,
    );
    expect(
      () => HumanReviewAppeal.open(
        serviceCase: delivered,
        delivery: educatorDelivery(recordingToken: 'take-other'),
        appealToken: 'appeal-other-recording',
        reason: 'Another recording must not enter this appeal.',
        openedAt: t0.add(const Duration(days: 1)),
        appealUntil: t0.add(const Duration(days: 8)),
      ),
      throwsStateError,
    );
    expect(
      () => HumanReviewAppeal.open(
        serviceCase: delivered,
        delivery: educatorDelivery(assignmentToken: 'assignment-other'),
        appealToken: 'appeal-other-assignment',
        reason: 'A parallel assignment must not enter this appeal.',
        openedAt: t0.add(const Duration(days: 1)),
        appealUntil: t0.add(const Duration(days: 8)),
      ),
      throwsStateError,
    );
    expect(
      () => HumanReviewAppeal.open(
        serviceCase: delivered,
        delivery: educatorDelivery(goal: HumanReviewGoal.conservatoryEar),
        appealToken: 'appeal-other-goal',
        reason: 'A different goal must not be appealable through this case.',
        openedAt: t0.add(const Duration(days: 1)),
        appealUntil: t0.add(const Duration(days: 8)),
      ),
      throwsStateError,
    );
    expect(
      () => resolved.resolve(
        resolverToken: 'quality-lead-2',
        resolution: HumanReviewAppealResolution.upheld,
        note: 'A second resolution is invalid.',
        at: t0.add(const Duration(days: 3)),
      ),
      throwsStateError,
    );
  });

  test(
    'service-credit resolution is a recommendation, not a ledger mutation',
    () {
      final appeal =
          HumanReviewAppeal.open(
            serviceCase: deliveredCase(),
            delivery: educatorDelivery(),
            appealToken: 'appeal-credit',
            reason: 'The service could not be used as delivered.',
            openedAt: t0.add(const Duration(days: 1)),
            appealUntil: t0.add(const Duration(days: 8)),
          ).resolve(
            resolverToken: 'quality-lead-1',
            resolution:
                HumanReviewAppealResolution.serviceCreditReviewRecommended,
            note:
                'Credit eligibility must be decided by the authorized ledger.',
            at: t0.add(const Duration(days: 2)),
          );
      expect(
        appeal.resolution,
        HumanReviewAppealResolution.serviceCreditReviewRecommended,
      );
    },
  );

  test('unsafe time and text fail closed', () {
    expect(
      () => HumanReviewServiceCase.triage(
        caseToken: 'case-local-time',
        request: boundRequest('request-local-time'),
        createdAt: DateTime(2026, 11, 9),
        acceptedPilotOrdinal: 1,
      ),
      throwsArgumentError,
    );
    expect(
      () => assignedCase().cancel(
        reason: 'bad\u0000reason',
        at: t0.add(const Duration(hours: 1)),
      ),
      throwsArgumentError,
    );
    expect(
      () => assignedCase().cancel(
        reason: 'Student cancelled.',
        at: t0.subtract(const Duration(minutes: 1)),
      ),
      throwsStateError,
    );
  });

  test('operations gateway stays fail closed without a backend', () async {
    const gateway = UnavailableHumanReviewOperationsGateway();
    final serviceCase = assignedCase();
    await expectLater(
      gateway.recordCase(serviceCase, idempotencyKey: 'case-write-1'),
      throwsStateError,
    );
    final appeal = HumanReviewAppeal.open(
      serviceCase: deliveredCase(),
      delivery: educatorDelivery(),
      appealToken: 'appeal-2',
      reason: 'A bounded appeal reason.',
      openedAt: t0.add(const Duration(days: 1)),
      appealUntil: t0.add(const Duration(days: 8)),
    );
    await expectLater(
      gateway.recordAppeal(appeal, idempotencyKey: 'appeal-write-1'),
      throwsStateError,
    );
  });
}
