import 'package:flutter_test/flutter_test.dart';
import 'package:resonia/domain/human_review/human_review_credit_ledger.dart';
import 'package:resonia/domain/human_review/human_review_draft.dart';
import 'package:resonia/domain/human_review/human_review_request_binding.dart';

void main() {
  final createdAt = DateTime.utc(2026, 11, 13, 9);

  HumanReviewDraft draft({
    bool consentGranted = true,
    int recordingSeconds = 60,
  }) => HumanReviewDraft(
    goal: HumanReviewGoal.conservatoryEar,
    question: 'Aralık girişlerimi nasıl daha kararlı tutabilirim?',
    progressScope: HumanReviewProgressScope.sevenDays,
    createdAt: createdAt,
    recording: HumanReviewRecordingSelection(
      localToken: 'take-1',
      duration: Duration(seconds: recordingSeconds),
      byteLength: 2048,
      codec: 'wav',
    ),
    consentVersion: consentGranted ? 'pilot-v1' : null,
    consentGranted: consentGranted,
  );

  HumanReviewCreditLedger ledger() => HumanReviewCreditLedger(
    grants: [
      HumanReviewCreditGrant(
        id: 'grant-1',
        units: 1,
        validFrom: createdAt.subtract(const Duration(days: 1)),
        validUntil: createdAt.add(const Duration(days: 30)),
      ),
    ],
  );

  test('complete draft binds the exact ledger request and recording', () {
    final credits = ledger();
    final reservation = credits.reserve(
      requestToken: 'request-1',
      idempotencyKey: 'reserve-1',
      at: createdAt,
    );
    final bound = HumanReviewBoundRequest(
      draft: draft(),
      reservation: reservation,
    );

    expect(bound.requestToken, 'request-1');
    expect(bound.recordingToken, 'take-1');
    expect(bound.goal, HumanReviewGoal.conservatoryEar);
    expect(bound.readyForLocalTriage, isFalse);
  });

  test('consumed credit is ready only for local triage contract', () {
    final credits = ledger();
    final reserved = credits.reserve(
      requestToken: 'request-1',
      idempotencyKey: 'reserve-1',
      at: createdAt,
    );
    final consumed = credits.consume(
      reservationId: reserved.id,
      idempotencyKey: 'consume-1',
      at: createdAt.add(const Duration(minutes: 1)),
    );

    expect(
      HumanReviewBoundRequest(
        draft: draft(),
        reservation: consumed,
      ).readyForLocalTriage,
      isTrue,
    );
  });

  test('incomplete draft cannot consume the meaning of a credit', () {
    final reservation = ledger().reserve(
      requestToken: 'request-1',
      idempotencyKey: 'reserve-1',
      at: createdAt,
    );

    expect(
      () => HumanReviewBoundRequest(
        draft: draft(consentGranted: false),
        reservation: reservation,
      ),
      throwsStateError,
    );
    expect(
      () => HumanReviewBoundRequest(
        draft: draft(recordingSeconds: 20),
        reservation: reservation,
      ),
      throwsStateError,
    );
  });

  test('reservation cannot predate its draft', () {
    final reservation = ledger().reserve(
      requestToken: 'request-1',
      idempotencyKey: 'reserve-1',
      at: createdAt.subtract(const Duration(minutes: 1)),
    );

    expect(
      () => HumanReviewBoundRequest(draft: draft(), reservation: reservation),
      throwsStateError,
    );
  });

  test('restored credit cannot remain attached to an active request', () {
    final credits = ledger();
    final reserved = credits.reserve(
      requestToken: 'request-1',
      idempotencyKey: 'reserve-1',
      at: createdAt,
    );
    final restored = credits.restore(
      reservationId: reserved.id,
      idempotencyKey: 'restore-1',
      at: createdAt.add(const Duration(minutes: 1)),
    );

    expect(
      () => HumanReviewBoundRequest(draft: draft(), reservation: restored),
      throwsStateError,
    );
  });
}
