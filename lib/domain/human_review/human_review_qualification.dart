import 'human_review_draft.dart';
import 'human_review_feedback.dart';

/// Local HUM-01 contract for educator qualification evidence.
///
/// Opaque tokens and this model do not verify a person's identity, credential
/// or teaching ability. A trusted backend must perform verification, retain
/// the evidence and audit every grant/revocation before an assignment is made.
enum HumanReviewSpecialty { conservatoryEar, choir, voice, instrument }

enum HumanReviewQualificationBlocker {
  assignmentQualificationMismatch,
  educatorMismatch,
  specialtyMismatch,
  assignmentPredatesVerification,
  qualificationExpired,
  qualificationRevoked,
  assignmentExceedsQualificationWindow,
}

final class HumanReviewEducatorQualification {
  HumanReviewEducatorQualification({
    required String qualificationToken,
    required String educatorToken,
    required this.specialty,
    required String verifierToken,
    required String evidenceReference,
    required String rubricVersion,
    required this.verifiedAt,
    required this.validUntil,
    this.revokedAt,
  }) : qualificationToken = _token(qualificationToken),
       educatorToken = _token(educatorToken),
       verifierToken = _token(verifierToken),
       evidenceReference = _token(evidenceReference),
       rubricVersion = _token(rubricVersion) {
    _requireUtc(verifiedAt, 'verifiedAt');
    _requireUtc(validUntil, 'validUntil');
    if (!validUntil.isAfter(verifiedAt)) {
      throw ArgumentError('validUntil must be after verifiedAt');
    }
    if (revokedAt case final value?) {
      _requireUtc(value, 'revokedAt');
      if (value.isBefore(verifiedAt)) {
        throw ArgumentError('revokedAt cannot predate verification');
      }
    }
  }

  final String qualificationToken;
  final String educatorToken;
  final HumanReviewSpecialty specialty;

  /// Opaque references only; clients must not infer who verified what.
  final String verifierToken;
  final String evidenceReference;
  final String rubricVersion;
  final DateTime verifiedAt;
  final DateTime validUntil;
  final DateTime? revokedAt;

  bool permits({
    required String educatorToken,
    required HumanReviewGoal goal,
    required DateTime at,
  }) {
    _requireUtc(at, 'at');
    return this.educatorToken == educatorToken &&
        specialty.supports(goal) &&
        !at.isBefore(verifiedAt) &&
        at.isBefore(validUntil) &&
        (revokedAt == null || at.isBefore(revokedAt!));
  }
}

extension on HumanReviewSpecialty {
  bool supports(HumanReviewGoal goal) => switch ((this, goal)) {
    (HumanReviewSpecialty.conservatoryEar, HumanReviewGoal.conservatoryEar) =>
      true,
    (HumanReviewSpecialty.choir, HumanReviewGoal.choir) => true,
    (HumanReviewSpecialty.voice, HumanReviewGoal.voice) => true,
    (HumanReviewSpecialty.instrument, HumanReviewGoal.instrument) => true,
    _ => false,
  };
}

final class HumanReviewQualificationAssessment {
  const HumanReviewQualificationAssessment._(this.blockers);

  factory HumanReviewQualificationAssessment.forAssignment({
    required HumanReviewAssignment assignment,
    required HumanReviewEducatorQualification qualification,
    required HumanReviewGoal goal,
  }) {
    final blockers = <HumanReviewQualificationBlocker>{};
    if (assignment.qualificationToken != qualification.qualificationToken) {
      blockers.add(
        HumanReviewQualificationBlocker.assignmentQualificationMismatch,
      );
    }
    if (assignment.educatorToken != qualification.educatorToken) {
      blockers.add(HumanReviewQualificationBlocker.educatorMismatch);
    }
    if (!qualification.specialty.supports(goal)) {
      blockers.add(HumanReviewQualificationBlocker.specialtyMismatch);
    }
    if (assignment.assignedAt.isBefore(qualification.verifiedAt)) {
      blockers.add(
        HumanReviewQualificationBlocker.assignmentPredatesVerification,
      );
    }
    if (!assignment.assignedAt.isBefore(qualification.validUntil)) {
      blockers.add(HumanReviewQualificationBlocker.qualificationExpired);
    }
    if (qualification.revokedAt case final revokedAt?) {
      if (!assignment.assignedAt.isBefore(revokedAt)) {
        blockers.add(HumanReviewQualificationBlocker.qualificationRevoked);
      }
    }
    final effectiveEnd =
        qualification.revokedAt == null ||
            qualification.validUntil.isBefore(qualification.revokedAt!)
        ? qualification.validUntil
        : qualification.revokedAt!;
    if (assignment.accessUntil.isAfter(effectiveEnd)) {
      blockers.add(
        HumanReviewQualificationBlocker.assignmentExceedsQualificationWindow,
      );
    }
    return HumanReviewQualificationAssessment._(Set.unmodifiable(blockers));
  }

  final Set<HumanReviewQualificationBlocker> blockers;
  bool get eligible => blockers.isEmpty;
}

abstract interface class HumanReviewQualificationGateway {
  Future<HumanReviewEducatorQualification> findByToken(
    String qualificationToken,
  );
}

/// Fail-closed until authenticated verification records and audit exist.
final class UnavailableHumanReviewQualificationGateway
    implements HumanReviewQualificationGateway {
  const UnavailableHumanReviewQualificationGateway();

  @override
  Future<HumanReviewEducatorQualification> findByToken(
    String qualificationToken,
  ) => Future.error(
    StateError('Educator qualification verification is not available'),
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
  if (!value.isUtc) throw ArgumentError.value(value, name, 'UTC required');
}
