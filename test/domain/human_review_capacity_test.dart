import 'package:flutter_test/flutter_test.dart';
import 'package:resonia/domain/human_review/human_review_capacity.dart';

void main() {
  HumanReviewCapacityAssumptions capacity({
    int subscribers = 1000,
    int utilization = 7000,
    int educators = 4,
    int minutesPerEducator = 3000,
  }) => HumanReviewCapacityAssumptions(
    activeSubscribers: subscribers,
    creditsPerSubscriber: 1,
    utilizationBasisPoints: utilization,
    educatorCount: educators,
    monthlyMinutesPerEducator: minutesPerEducator,
    reviewMinutes: 12,
    clarificationMinutes: 3,
    qualityReviewBasisPoints: 1500,
    qualityReviewMinutes: 10,
  );

  HumanReviewEconomicsAssumptions economics({
    int utilization = 7000,
    int price = 44900,
    int educatorCost = 40000,
  }) => HumanReviewEconomicsAssumptions(
    grossPriceKurus: price,
    taxBasisPoints: 2000,
    storeCommissionBasisPoints: 1500,
    refundReserveBasisPoints: 500,
    digitalCostKurus: 600,
    supportCostKurus: 400,
    acquisitionAmortizedKurus: 2500,
    contentAllocationKurus: 500,
    educatorCostPerReviewKurus: educatorCost,
    qualityCostPerReviewKurus: 6000,
    creditsPerSubscriber: 1,
    utilizationBasisPoints: utilization,
  );

  test('capacity demand rounds conservatively and includes QA minutes', () {
    final report = HumanReviewCapacityReport.from(
      capacity(subscribers: 3, utilization: 5000),
    );
    expect(report.requestedReviews, 2);
    expect(report.qualityReviews, 1);
    expect(report.requiredMinutes, 40);
  });

  test('zero utilization creates no demand without inventing service', () {
    final report = HumanReviewCapacityReport.from(capacity(utilization: 0));
    expect(report.requestedReviews, 0);
    expect(report.requiredMinutes, 0);
    expect(report.hasCapacity, isTrue);
  });

  test('high-use capacity fails when educator minutes are insufficient', () {
    final report = HumanReviewCapacityReport.from(
      capacity(utilization: 10000, educators: 1, minutesPerEducator: 1000),
    );
    expect(report.requestedReviews, 1000);
    expect(report.hasCapacity, isFalse);
    expect(report.headroomMinutes, lessThan(0));
  });

  test('economics uses integer kurus and explicit reserves', () {
    final report = HumanReviewEconomicsReport.from(economics(utilization: 0));
    expect(report.netStoreReceiptKurus, 31803);
    expect(report.refundReserveKurus, 2245);
    expect(report.expectedHumanServiceCostKurus, 0);
    expect(report.otherCostKurus, 4000);
    expect(report.contributionKurus, 25558);
  });

  test('high utilization exposes non-positive Plus contribution', () {
    final report = HumanReviewEconomicsReport.from(
      economics(utilization: 10000),
    );
    expect(report.expectedHumanServiceCostKurus, 46000);
    expect(report.hasPositiveContribution, isFalse);
  });

  test('pilot floor requires twenty cases and three educators', () {
    final insufficient = HumanReviewPilotEvidence(
      evidenceToken: 'pilot-19',
      completedCases: 19,
      educatorCount: 3,
      onTimeBasisPoints: 9500,
      qualityAcceptedBasisPoints: 9500,
      measuredAt: DateTime.utc(2026, 11, 11),
    );
    final sufficient = HumanReviewPilotEvidence(
      evidenceToken: 'pilot-20',
      completedCases: 20,
      educatorCount: 3,
      onTimeBasisPoints: 9500,
      qualityAcceptedBasisPoints: 9500,
      measuredAt: DateTime.utc(2026, 11, 11),
    );
    expect(insufficient.meetsProposedPilotFloor, isFalse);
    expect(sufficient.meetsProposedPilotFloor, isTrue);
  });

  test('missing pilot and weak high-use case block the offer', () {
    final assessment = HumanReviewOfferAssessment(
      highUseCapacity: HumanReviewCapacityReport.from(
        capacity(utilization: 10000, educators: 1, minutesPerEducator: 1000),
      ),
      highUseEconomics: HumanReviewEconomicsReport.from(
        economics(utilization: 10000),
      ),
    );
    expect(
      assessment.blockers,
      containsAll({
        HumanReviewOfferBlocker.pilotEvidenceMissing,
        HumanReviewOfferBlocker.highUseCapacityInsufficient,
        HumanReviewOfferBlocker.highUseContributionNonPositive,
        HumanReviewOfferBlocker.externalPricingAndLegalApprovalRequired,
      }),
    );
    expect(assessment.analyticallySustainable, isFalse);
    expect(assessment.paidOfferAuthorized, isFalse);
  });

  test(
    'strong local numbers still require external pricing and legal approval',
    () {
      final evidence = HumanReviewPilotEvidence(
        evidenceToken: 'pilot-strong',
        completedCases: 20,
        educatorCount: 3,
        onTimeBasisPoints: 9500,
        qualityAcceptedBasisPoints: 9500,
        measuredAt: DateTime.utc(2026, 11, 11),
      );
      final assessment = HumanReviewOfferAssessment(
        highUseCapacity: HumanReviewCapacityReport.from(
          capacity(
            subscribers: 100,
            utilization: 10000,
            educators: 5,
            minutesPerEducator: 3000,
          ),
        ),
        highUseEconomics: HumanReviewEconomicsReport.from(
          economics(utilization: 10000, price: 99900, educatorCost: 10000),
        ),
        pilotEvidence: evidence,
      );
      expect(assessment.analyticallySustainable, isTrue);
      expect(assessment.blockers, {
        HumanReviewOfferBlocker.externalPricingAndLegalApprovalRequired,
      });
      expect(assessment.paidOfferAuthorized, isFalse);
    },
  );

  test('weak pilot timeliness and quality remain explicit blockers', () {
    final assessment = HumanReviewOfferAssessment(
      highUseCapacity: HumanReviewCapacityReport.from(
        capacity(subscribers: 10, utilization: 10000),
      ),
      highUseEconomics: HumanReviewEconomicsReport.from(
        economics(utilization: 10000, price: 99900, educatorCost: 10000),
      ),
      pilotEvidence: HumanReviewPilotEvidence(
        evidenceToken: 'pilot-weak',
        completedCases: 20,
        educatorCount: 3,
        onTimeBasisPoints: 8999,
        qualityAcceptedBasisPoints: 8999,
        measuredAt: DateTime.utc(2026, 11, 11),
      ),
    );
    expect(
      assessment.blockers,
      containsAll({
        HumanReviewOfferBlocker.onTimeTargetMissed,
        HumanReviewOfferBlocker.qualityTargetMissed,
      }),
    );
  });

  test('unsafe assumptions and local timestamps fail closed', () {
    expect(() => capacity(utilization: 10001), throwsArgumentError);
    expect(
      () => HumanReviewCapacityAssumptions(
        activeSubscribers: 1,
        creditsPerSubscriber: 1,
        utilizationBasisPoints: 1000,
        educatorCount: 1,
        monthlyMinutesPerEducator: 100,
        reviewMinutes: 10,
        clarificationMinutes: 0,
        qualityReviewBasisPoints: 1,
        qualityReviewMinutes: 0,
      ),
      throwsArgumentError,
    );
    expect(
      () => HumanReviewPilotEvidence(
        evidenceToken: 'bad token',
        completedCases: 20,
        educatorCount: 3,
        onTimeBasisPoints: 9000,
        qualityAcceptedBasisPoints: 9000,
        measuredAt: DateTime(2026, 11, 11),
      ),
      throwsArgumentError,
    );
  });

  test(
    'pilot evidence gateway remains unavailable without a backend',
    () async {
      const gateway = UnavailableHumanReviewPilotEvidenceGateway();
      await expectLater(gateway.loadLatest(), throwsStateError);
    },
  );
}
