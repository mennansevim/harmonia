/// Deterministic HUM-07 capacity and unit-economics sensitivity model.
///
/// All monetary values are integer kuruş and all rates are basis points. The
/// model never authorizes a price, deadline, entitlement, payment or paid offer.
final class HumanReviewCapacityAssumptions {
  HumanReviewCapacityAssumptions({
    required this.activeSubscribers,
    required this.creditsPerSubscriber,
    required this.utilizationBasisPoints,
    required this.educatorCount,
    required this.monthlyMinutesPerEducator,
    required this.reviewMinutes,
    required this.clarificationMinutes,
    required this.qualityReviewBasisPoints,
    required this.qualityReviewMinutes,
  }) {
    _range(activeSubscribers, 1, 1000000, 'activeSubscribers');
    _range(creditsPerSubscriber, 1, 12, 'creditsPerSubscriber');
    _basisPoints(utilizationBasisPoints, 'utilizationBasisPoints');
    _range(educatorCount, 1, 10000, 'educatorCount');
    _range(monthlyMinutesPerEducator, 1, 100000, 'monthlyMinutesPerEducator');
    _range(reviewMinutes, 1, 240, 'reviewMinutes');
    _range(clarificationMinutes, 0, 120, 'clarificationMinutes');
    _basisPoints(qualityReviewBasisPoints, 'qualityReviewBasisPoints');
    _range(qualityReviewMinutes, 0, 240, 'qualityReviewMinutes');
    if (qualityReviewBasisPoints > 0 && qualityReviewMinutes == 0) {
      throw ArgumentError('Quality review demand requires non-zero minutes');
    }
  }

  final int activeSubscribers;
  final int creditsPerSubscriber;
  final int utilizationBasisPoints;
  final int educatorCount;
  final int monthlyMinutesPerEducator;
  final int reviewMinutes;
  final int clarificationMinutes;
  final int qualityReviewBasisPoints;
  final int qualityReviewMinutes;
}

final class HumanReviewCapacityReport {
  HumanReviewCapacityReport._({
    required this.requestedReviews,
    required this.qualityReviews,
    required this.requiredMinutes,
    required this.availableMinutes,
  });

  factory HumanReviewCapacityReport.from(
    HumanReviewCapacityAssumptions assumptions,
  ) {
    final requested = _ceilRatio(
      assumptions.activeSubscribers *
          assumptions.creditsPerSubscriber *
          assumptions.utilizationBasisPoints,
      10000,
    );
    final qualityReviews = _ceilRatio(
      requested * assumptions.qualityReviewBasisPoints,
      10000,
    );
    final required =
        requested *
            (assumptions.reviewMinutes + assumptions.clarificationMinutes) +
        qualityReviews * assumptions.qualityReviewMinutes;
    return HumanReviewCapacityReport._(
      requestedReviews: requested,
      qualityReviews: qualityReviews,
      requiredMinutes: required,
      availableMinutes:
          assumptions.educatorCount * assumptions.monthlyMinutesPerEducator,
    );
  }

  final int requestedReviews;
  final int qualityReviews;
  final int requiredMinutes;
  final int availableMinutes;

  int get headroomMinutes => availableMinutes - requiredMinutes;
  bool get hasCapacity => headroomMinutes >= 0;
  int get utilizationBasisPoints => availableMinutes == 0
      ? 10000
      : ((requiredMinutes * 10000) ~/ availableMinutes).clamp(0, 1000000);
}

final class HumanReviewEconomicsAssumptions {
  HumanReviewEconomicsAssumptions({
    required this.grossPriceKurus,
    required this.taxBasisPoints,
    required this.storeCommissionBasisPoints,
    required this.refundReserveBasisPoints,
    required this.digitalCostKurus,
    required this.supportCostKurus,
    required this.acquisitionAmortizedKurus,
    required this.contentAllocationKurus,
    required this.educatorCostPerReviewKurus,
    required this.qualityCostPerReviewKurus,
    required this.creditsPerSubscriber,
    required this.utilizationBasisPoints,
  }) {
    _range(grossPriceKurus, 1, 100000000, 'grossPriceKurus');
    _basisPoints(taxBasisPoints, 'taxBasisPoints');
    _basisPoints(storeCommissionBasisPoints, 'storeCommissionBasisPoints');
    _basisPoints(refundReserveBasisPoints, 'refundReserveBasisPoints');
    _money(digitalCostKurus, 'digitalCostKurus');
    _money(supportCostKurus, 'supportCostKurus');
    _money(acquisitionAmortizedKurus, 'acquisitionAmortizedKurus');
    _money(contentAllocationKurus, 'contentAllocationKurus');
    _money(educatorCostPerReviewKurus, 'educatorCostPerReviewKurus');
    _money(qualityCostPerReviewKurus, 'qualityCostPerReviewKurus');
    _range(creditsPerSubscriber, 1, 12, 'creditsPerSubscriber');
    _basisPoints(utilizationBasisPoints, 'utilizationBasisPoints');
  }

  final int grossPriceKurus;
  final int taxBasisPoints;
  final int storeCommissionBasisPoints;
  final int refundReserveBasisPoints;
  final int digitalCostKurus;
  final int supportCostKurus;
  final int acquisitionAmortizedKurus;
  final int contentAllocationKurus;
  final int educatorCostPerReviewKurus;
  final int qualityCostPerReviewKurus;
  final int creditsPerSubscriber;
  final int utilizationBasisPoints;
}

final class HumanReviewEconomicsReport {
  HumanReviewEconomicsReport._({
    required this.netStoreReceiptKurus,
    required this.refundReserveKurus,
    required this.expectedHumanServiceCostKurus,
    required this.otherCostKurus,
  });

  factory HumanReviewEconomicsReport.from(
    HumanReviewEconomicsAssumptions assumptions,
  ) {
    final beforeCommission =
        (assumptions.grossPriceKurus * 10000) ~/
        (10000 + assumptions.taxBasisPoints);
    final netStore =
        (beforeCommission * (10000 - assumptions.storeCommissionBasisPoints)) ~/
        10000;
    final refundReserve = _ceilRatio(
      assumptions.grossPriceKurus * assumptions.refundReserveBasisPoints,
      10000,
    );
    final expectedHumanCost = _ceilRatio(
      (assumptions.educatorCostPerReviewKurus +
              assumptions.qualityCostPerReviewKurus) *
          assumptions.creditsPerSubscriber *
          assumptions.utilizationBasisPoints,
      10000,
    );
    return HumanReviewEconomicsReport._(
      netStoreReceiptKurus: netStore,
      refundReserveKurus: refundReserve,
      expectedHumanServiceCostKurus: expectedHumanCost,
      otherCostKurus:
          assumptions.digitalCostKurus +
          assumptions.supportCostKurus +
          assumptions.acquisitionAmortizedKurus +
          assumptions.contentAllocationKurus,
    );
  }

  final int netStoreReceiptKurus;
  final int refundReserveKurus;
  final int expectedHumanServiceCostKurus;
  final int otherCostKurus;

  int get contributionKurus =>
      netStoreReceiptKurus -
      refundReserveKurus -
      expectedHumanServiceCostKurus -
      otherCostKurus;
  bool get hasPositiveContribution => contributionKurus > 0;
}

final class HumanReviewPilotEvidence {
  HumanReviewPilotEvidence({
    required String evidenceToken,
    required this.completedCases,
    required this.educatorCount,
    required this.onTimeBasisPoints,
    required this.qualityAcceptedBasisPoints,
    required this.measuredAt,
  }) : evidenceToken = _token(evidenceToken) {
    _range(completedCases, 1, 1000000, 'completedCases');
    _range(educatorCount, 1, 10000, 'educatorCount');
    _basisPoints(onTimeBasisPoints, 'onTimeBasisPoints');
    _basisPoints(qualityAcceptedBasisPoints, 'qualityAcceptedBasisPoints');
    _requireUtc(measuredAt, 'measuredAt');
  }

  final String evidenceToken;
  final int completedCases;
  final int educatorCount;
  final int onTimeBasisPoints;
  final int qualityAcceptedBasisPoints;
  final DateTime measuredAt;

  bool get meetsProposedPilotFloor =>
      completedCases >= 20 && educatorCount >= 3;
}

enum HumanReviewOfferBlocker {
  pilotEvidenceMissing,
  pilotSampleTooSmall,
  onTimeTargetMissed,
  qualityTargetMissed,
  highUseCapacityInsufficient,
  highUseContributionNonPositive,
  externalPricingAndLegalApprovalRequired,
}

final class HumanReviewOfferAssessment {
  HumanReviewOfferAssessment({
    required this.highUseCapacity,
    required this.highUseEconomics,
    this.pilotEvidence,
    this.minimumOnTimeBasisPoints = 9000,
    this.minimumQualityBasisPoints = 9000,
  }) {
    _basisPoints(minimumOnTimeBasisPoints, 'minimumOnTimeBasisPoints');
    _basisPoints(minimumQualityBasisPoints, 'minimumQualityBasisPoints');
  }

  final HumanReviewCapacityReport highUseCapacity;
  final HumanReviewEconomicsReport highUseEconomics;
  final HumanReviewPilotEvidence? pilotEvidence;
  final int minimumOnTimeBasisPoints;
  final int minimumQualityBasisPoints;

  Set<HumanReviewOfferBlocker> get blockers {
    final result = <HumanReviewOfferBlocker>{
      HumanReviewOfferBlocker.externalPricingAndLegalApprovalRequired,
    };
    final evidence = pilotEvidence;
    if (evidence == null) {
      result.add(HumanReviewOfferBlocker.pilotEvidenceMissing);
    } else {
      if (!evidence.meetsProposedPilotFloor) {
        result.add(HumanReviewOfferBlocker.pilotSampleTooSmall);
      }
      if (evidence.onTimeBasisPoints < minimumOnTimeBasisPoints) {
        result.add(HumanReviewOfferBlocker.onTimeTargetMissed);
      }
      if (evidence.qualityAcceptedBasisPoints < minimumQualityBasisPoints) {
        result.add(HumanReviewOfferBlocker.qualityTargetMissed);
      }
    }
    if (!highUseCapacity.hasCapacity) {
      result.add(HumanReviewOfferBlocker.highUseCapacityInsufficient);
    }
    if (!highUseEconomics.hasPositiveContribution) {
      result.add(HumanReviewOfferBlocker.highUseContributionNonPositive);
    }
    return Set.unmodifiable(result);
  }

  /// Analytical readiness is not authorization to publish or charge.
  bool get analyticallySustainable =>
      blockers.length == 1 &&
      blockers.contains(
        HumanReviewOfferBlocker.externalPricingAndLegalApprovalRequired,
      );

  bool get paidOfferAuthorized => false;
}

abstract interface class HumanReviewPilotEvidenceGateway {
  Future<HumanReviewPilotEvidence> loadLatest();
}

final class UnavailableHumanReviewPilotEvidenceGateway
    implements HumanReviewPilotEvidenceGateway {
  const UnavailableHumanReviewPilotEvidenceGateway();

  @override
  Future<HumanReviewPilotEvidence> loadLatest() => Future.error(
    StateError('Human review pilot evidence is not available in this build'),
  );
}

int _ceilRatio(int numerator, int denominator) =>
    numerator == 0 ? 0 : (numerator + denominator - 1) ~/ denominator;

void _range(int value, int min, int max, String name) {
  if (value < min || value > max) {
    throw ArgumentError.value(value, name);
  }
}

void _basisPoints(int value, String name) => _range(value, 0, 10000, name);

void _money(int value, String name) => _range(value, 0, 100000000, name);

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
