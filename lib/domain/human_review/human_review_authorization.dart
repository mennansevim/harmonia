import 'human_review_draft.dart';
import 'human_review_feedback.dart';
import 'human_review_qualification.dart';

/// HUM-04 authorization envelope joining authored feedback to HUM-01 evidence.
///
/// This is still a local contract. It does not authenticate a person or prove
/// that the referenced qualification evidence exists in a trusted system.
final class HumanReviewAuthorizedFeedback {
  HumanReviewAuthorizedFeedback({
    required this.feedback,
    required this.goal,
    required this.qualification,
  }) : qualificationAssessment =
           HumanReviewQualificationAssessment.forAssignment(
             assignment: feedback.assignment,
             qualification: qualification,
             goal: goal,
           ) {
    if (!qualificationAssessment.eligible) {
      throw StateError(
        'Feedback assignment is not covered by the qualification',
      );
    }
    if (!qualification.permits(
      educatorToken: feedback.educatorToken,
      goal: goal,
      at: feedback.authoredAt,
    )) {
      throw StateError('Qualification does not permit feedback authorship');
    }
  }

  final HumanReviewWrittenFeedback feedback;
  final HumanReviewGoal goal;
  final HumanReviewEducatorQualification qualification;
  final HumanReviewQualificationAssessment qualificationAssessment;
}

abstract interface class HumanReviewAuthorizedFeedbackGateway {
  Future<String> deliver(
    HumanReviewAuthorizedFeedback authorizedFeedback, {
    required String idempotencyKey,
  });
}

/// Fail-closed until educator auth, evidence lookup, RBAC and audit exist.
final class UnavailableHumanReviewAuthorizedFeedbackGateway
    implements HumanReviewAuthorizedFeedbackGateway {
  const UnavailableHumanReviewAuthorizedFeedbackGateway();

  @override
  Future<String> deliver(
    HumanReviewAuthorizedFeedback authorizedFeedback, {
    required String idempotencyKey,
  }) => Future.error(
    StateError('Authorized educator feedback delivery is not available'),
  );
}
