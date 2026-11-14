import 'package:flutter_test/flutter_test.dart';
import 'package:resonia/domain/human_review/human_review_authorization.dart';
import 'package:resonia/domain/human_review/human_review_draft.dart';
import 'package:resonia/domain/human_review/human_review_feedback.dart';
import 'package:resonia/domain/human_review/human_review_qualification.dart';

void main() {
  final verifiedAt = DateTime.utc(2026, 11, 1);
  final assignedAt = DateTime.utc(2026, 11, 2);

  HumanReviewEducatorQualification qualification({
    HumanReviewSpecialty specialty = HumanReviewSpecialty.voice,
    String token = 'qualification-voice-1',
    String educator = 'educator-1',
    DateTime? validUntil,
    DateTime? revokedAt,
  }) => HumanReviewEducatorQualification(
    qualificationToken: token,
    educatorToken: educator,
    specialty: specialty,
    verifierToken: 'operator-1',
    evidenceReference: 'credential-1',
    rubricVersion: 'qualification-rubric-v1',
    verifiedAt: verifiedAt,
    validUntil: validUntil ?? verifiedAt.add(const Duration(days: 365)),
    revokedAt: revokedAt,
  );

  HumanReviewAssignment assignment({
    String qualificationToken = 'qualification-voice-1',
    String educator = 'educator-1',
    DateTime? accessUntil,
  }) => HumanReviewAssignment(
    id: 'assignment-1',
    requestToken: 'request-1',
    recordingToken: 'take-1',
    educatorToken: educator,
    qualificationToken: qualificationToken,
    assignedAt: assignedAt,
    accessUntil: accessUntil ?? assignedAt.add(const Duration(days: 3)),
  );

  HumanReviewWrittenFeedback feedback({
    HumanReviewAssignment? scopedAssignment,
    String educator = 'educator-1',
    DateTime? authoredAt,
  }) => HumanReviewWrittenFeedback(
    assignment: scopedAssignment ?? assignment(),
    educatorToken: educator,
    authoredAt: authoredAt ?? assignedAt.add(const Duration(hours: 2)),
    recordingDuration: const Duration(seconds: 60),
    strengths: [
      HumanReviewEvidenceNote(
        offset: const Duration(seconds: 4),
        observation: 'Giriş duyulur ve dengeli başlıyor.',
      ),
    ],
    priorities: const [],
    practiceAssignments: [task('voice-1'), task('voice-2'), task('voice-3')],
    followUpGoal: 'Aynı girişi bir hafta sonra yeniden kaydet.',
    rubricVersion: 'feedback-rubric-v1',
  );

  test('feedback is authorized only by matching active qualification', () {
    final result = HumanReviewAuthorizedFeedback(
      feedback: feedback(),
      goal: HumanReviewGoal.voice,
      qualification: qualification(),
    );

    expect(result.qualificationAssessment.eligible, isTrue);
    expect(result.feedback.assignment.id, 'assignment-1');
    expect(result.qualification.qualificationToken, 'qualification-voice-1');
  });

  test('adjacent specialty cannot authorize feedback', () {
    expect(
      () => HumanReviewAuthorizedFeedback(
        feedback: feedback(),
        goal: HumanReviewGoal.voice,
        qualification: qualification(specialty: HumanReviewSpecialty.choir),
      ),
      throwsStateError,
    );
  });

  test('qualification and educator token mismatches fail closed', () {
    expect(
      () => HumanReviewAuthorizedFeedback(
        feedback: feedback(
          scopedAssignment: assignment(
            qualificationToken: 'qualification-other',
          ),
        ),
        goal: HumanReviewGoal.voice,
        qualification: qualification(),
      ),
      throwsStateError,
    );
    expect(
      () => HumanReviewAuthorizedFeedback(
        feedback: feedback(
          scopedAssignment: assignment(educator: 'educator-2'),
          educator: 'educator-2',
        ),
        goal: HumanReviewGoal.voice,
        qualification: qualification(),
      ),
      throwsStateError,
    );
  });

  test('assignment cannot outlive qualification or revocation', () {
    final expiry = assignedAt.add(const Duration(days: 2));
    expect(
      () => HumanReviewAuthorizedFeedback(
        feedback: feedback(),
        goal: HumanReviewGoal.voice,
        qualification: qualification(validUntil: expiry),
      ),
      throwsStateError,
    );
    expect(
      () => HumanReviewAuthorizedFeedback(
        feedback: feedback(),
        goal: HumanReviewGoal.voice,
        qualification: qualification(
          revokedAt: assignedAt.add(const Duration(days: 1)),
        ),
      ),
      throwsStateError,
    );
  });

  test('authorship time is checked independently at the boundary', () {
    final record = qualification(
      revokedAt: assignedAt.add(const Duration(hours: 1)),
    );
    final shortAssignment = assignment(
      accessUntil: assignedAt.add(const Duration(minutes: 30)),
    );
    expect(
      () => HumanReviewAuthorizedFeedback(
        feedback: feedback(
          scopedAssignment: shortAssignment,
          authoredAt: assignedAt.add(const Duration(minutes: 30)),
        ),
        goal: HumanReviewGoal.voice,
        qualification: record,
      ),
      throwsStateError,
    );
  });

  test(
    'unavailable gateway never turns local authorization into delivery',
    () async {
      final authorized = HumanReviewAuthorizedFeedback(
        feedback: feedback(),
        goal: HumanReviewGoal.voice,
        qualification: qualification(),
      );
      const gateway = UnavailableHumanReviewAuthorizedFeedbackGateway();

      await expectLater(
        gateway.deliver(authorized, idempotencyKey: 'delivery-1'),
        throwsStateError,
      );
    },
  );
}

HumanReviewPracticeAssignment task(String id) => HumanReviewPracticeAssignment(
  exerciseId: id,
  objective: 'Girişi sabitle',
  instruction: 'Referansı dinleyip kontrollü tekrar yap.',
  successCondition: 'Üç girişte başlangıç duyulur ve kararlı olsun.',
  repetitions: 3,
  minutes: 5,
);
