import 'human_review_credit_ledger.dart';
import 'human_review_draft.dart';

/// Local-only binding between a complete review draft and one ledger-issued
/// credit reservation. It does not upload audio, accept a request, authenticate
/// a student or prove that a backend transaction exists.
final class HumanReviewBoundRequest {
  HumanReviewBoundRequest({required this.draft, required this.reservation}) {
    if (!draft.locallyComplete) {
      throw StateError('Only a locally complete draft can bind a credit');
    }
    if (reservation.reservedAt.isBefore(draft.createdAt)) {
      throw StateError('Credit reservation cannot predate the draft');
    }
    if (reservation.status == HumanReviewCreditReservationStatus.restored) {
      throw StateError('A restored credit cannot bind an active request');
    }
  }

  final HumanReviewDraft draft;
  final HumanReviewCreditReservation reservation;

  String get requestToken => reservation.requestToken;
  HumanReviewGoal get goal => draft.goal;
  String get recordingToken => draft.recording!.localToken;
  bool get readyForLocalTriage =>
      reservation.status == HumanReviewCreditReservationStatus.consumed;
}
