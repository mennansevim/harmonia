import 'package:flutter_test/flutter_test.dart';
import 'package:resonia/domain/human_review/human_review_draft.dart';
import 'package:resonia/domain/human_review/human_review_feedback.dart';
import 'package:resonia/domain/human_review/human_review_qualification.dart';

void main() {
  final verifiedAt = DateTime.utc(2026, 11, 1);

  HumanReviewEducatorQualification qualification({
    String qualificationToken = 'qualification-voice-1',
    String educatorToken = 'educator-1',
    HumanReviewSpecialty specialty = HumanReviewSpecialty.voice,
    DateTime? validUntil,
    DateTime? revokedAt,
  }) => HumanReviewEducatorQualification(
    qualificationToken: qualificationToken,
    educatorToken: educatorToken,
    specialty: specialty,
    verifierToken: 'operator-1',
    evidenceReference: 'credential-record-1',
    rubricVersion: 'qualification-rubric-v1',
    verifiedAt: verifiedAt,
    validUntil: validUntil ?? verifiedAt.add(const Duration(days: 365)),
    revokedAt: revokedAt,
  );

  HumanReviewAssignment assignment({
    String qualificationToken = 'qualification-voice-1',
    String educatorToken = 'educator-1',
    DateTime? assignedAt,
    DateTime? accessUntil,
  }) {
    final start = assignedAt ?? verifiedAt.add(const Duration(days: 1));
    return HumanReviewAssignment(
      id: 'assignment-1',
      requestToken: 'request-1',
      recordingToken: 'take-1',
      educatorToken: educatorToken,
      qualificationToken: qualificationToken,
      assignedAt: start,
      accessUntil: accessUntil ?? start.add(const Duration(days: 3)),
    );
  }

  test('matching active qualification permits the exact review goal', () {
    final record = qualification();
    final at = verifiedAt.add(const Duration(days: 2));
    expect(
      record.permits(
        educatorToken: 'educator-1',
        goal: HumanReviewGoal.voice,
        at: at,
      ),
      isTrue,
    );
    final assessment = HumanReviewQualificationAssessment.forAssignment(
      assignment: assignment(),
      qualification: record,
      goal: HumanReviewGoal.voice,
    );
    expect(assessment.eligible, isTrue);
    expect(assessment.blockers, isEmpty);
  });

  test('specialties do not silently authorize adjacent goals', () {
    final record = qualification(specialty: HumanReviewSpecialty.choir);
    expect(
      record.permits(
        educatorToken: 'educator-1',
        goal: HumanReviewGoal.voice,
        at: verifiedAt.add(const Duration(days: 2)),
      ),
      isFalse,
    );
    expect(
      HumanReviewQualificationAssessment.forAssignment(
        assignment: assignment(),
        qualification: record,
        goal: HumanReviewGoal.voice,
      ).blockers,
      contains(HumanReviewQualificationBlocker.specialtyMismatch),
    );
  });

  test('assignment must match qualification and educator tokens', () {
    final result = HumanReviewQualificationAssessment.forAssignment(
      assignment: assignment(
        qualificationToken: 'qualification-other',
        educatorToken: 'educator-2',
      ),
      qualification: qualification(),
      goal: HumanReviewGoal.voice,
    );
    expect(
      result.blockers,
      containsAll({
        HumanReviewQualificationBlocker.assignmentQualificationMismatch,
        HumanReviewQualificationBlocker.educatorMismatch,
      }),
    );
  });

  test('assignment cannot predate verification or start at expiry', () {
    final before = HumanReviewQualificationAssessment.forAssignment(
      assignment: assignment(
        assignedAt: verifiedAt.subtract(const Duration(hours: 1)),
        accessUntil: verifiedAt.add(const Duration(hours: 1)),
      ),
      qualification: qualification(),
      goal: HumanReviewGoal.voice,
    );
    expect(
      before.blockers,
      contains(HumanReviewQualificationBlocker.assignmentPredatesVerification),
    );

    final expiry = verifiedAt.add(const Duration(days: 10));
    final expired = HumanReviewQualificationAssessment.forAssignment(
      assignment: assignment(
        assignedAt: expiry,
        accessUntil: expiry.add(const Duration(hours: 1)),
      ),
      qualification: qualification(validUntil: expiry),
      goal: HumanReviewGoal.voice,
    );
    expect(
      expired.blockers,
      contains(HumanReviewQualificationBlocker.qualificationExpired),
    );
  });

  test('revocation boundary fails closed', () {
    final revokedAt = verifiedAt.add(const Duration(days: 2));
    final record = qualification(revokedAt: revokedAt);
    expect(
      record.permits(
        educatorToken: 'educator-1',
        goal: HumanReviewGoal.voice,
        at: revokedAt,
      ),
      isFalse,
    );
    final result = HumanReviewQualificationAssessment.forAssignment(
      assignment: assignment(
        assignedAt: revokedAt,
        accessUntil: revokedAt.add(const Duration(hours: 1)),
      ),
      qualification: record,
      goal: HumanReviewGoal.voice,
    );
    expect(
      result.blockers,
      contains(HumanReviewQualificationBlocker.qualificationRevoked),
    );
  });

  test('assignment access cannot outlive qualification or revocation', () {
    final validUntil = verifiedAt.add(const Duration(days: 4));
    final result = HumanReviewQualificationAssessment.forAssignment(
      assignment: assignment(
        accessUntil: validUntil.add(const Duration(seconds: 1)),
      ),
      qualification: qualification(validUntil: validUntil),
      goal: HumanReviewGoal.voice,
    );
    expect(
      result.blockers,
      contains(
        HumanReviewQualificationBlocker.assignmentExceedsQualificationWindow,
      ),
    );
  });

  test('unsafe tokens, local time and invalid windows are rejected', () {
    expect(
      () => qualification(qualificationToken: '../qualification'),
      throwsArgumentError,
    );
    expect(
      () => HumanReviewEducatorQualification(
        qualificationToken: 'qualification',
        educatorToken: 'educator',
        specialty: HumanReviewSpecialty.voice,
        verifierToken: 'operator',
        evidenceReference: 'evidence',
        rubricVersion: 'v1',
        verifiedAt: DateTime(2026, 11, 1),
        validUntil: DateTime.utc(2026, 11, 2),
      ),
      throwsArgumentError,
    );
    expect(() => qualification(validUntil: verifiedAt), throwsArgumentError);
    expect(
      () => qualification(
        revokedAt: verifiedAt.subtract(const Duration(seconds: 1)),
      ),
      throwsArgumentError,
    );
  });

  test(
    'blockers are immutable and unavailable gateway never fabricates proof',
    () async {
      final result = HumanReviewQualificationAssessment.forAssignment(
        assignment: assignment(qualificationToken: 'other'),
        qualification: qualification(),
        goal: HumanReviewGoal.voice,
      );
      expect(() => result.blockers.clear(), throwsUnsupportedError);

      const gateway = UnavailableHumanReviewQualificationGateway();
      await expectLater(
        gateway.findByToken('qualification-voice-1'),
        throwsStateError,
      );
    },
  );
}
