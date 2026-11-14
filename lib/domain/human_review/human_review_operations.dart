import 'human_review_delivery.dart';
import 'human_review_draft.dart';
import 'human_review_feedback.dart';
import 'human_review_request_binding.dart';

/// Local-only HUM-06 service-operation contract.
///
/// This model records safe state transitions and review recommendations. It
/// does not revoke storage access, restore a service credit, issue a payment
/// refund, authenticate staff or prove that a notification was delivered.
enum HumanReviewServiceStatus {
  triage,
  assigned,
  reviewing,
  needsRerecord,
  waitlisted,
  delivered,
  accessWithdrawn,
  cancelled,
}

final class HumanReviewServiceCase {
  HumanReviewServiceCase._({
    required this.caseToken,
    required this.requestToken,
    required this.recordingToken,
    required this.goal,
    required this.createdAt,
    required this.status,
    required this.recordingRevision,
    required this.qaRequired,
    this.educatorToken,
    this.assignmentToken,
    this.assignmentRecordingToken,
    this.qualificationToken,
    this.assignmentAssignedAt,
    this.assignmentAccessUntil,
    this.assignmentRevokedAt,
    this.dueAt,
    this.lastTransitionAt,
    this.reason,
    this.deliveredAt,
    this.deliveryToken,
  });

  factory HumanReviewServiceCase.triage({
    required String caseToken,
    required HumanReviewBoundRequest request,
    required DateTime createdAt,
    required int acceptedPilotOrdinal,
  }) {
    _requireUtc(createdAt, 'createdAt');
    if (acceptedPilotOrdinal < 1) {
      throw ArgumentError.value(acceptedPilotOrdinal, 'acceptedPilotOrdinal');
    }
    if (!request.readyForLocalTriage ||
        request.reservation.consumedAt == null) {
      throw StateError('Triage requires a consumed request credit');
    }
    if (createdAt.isBefore(request.reservation.consumedAt!)) {
      throw StateError('Service case cannot predate credit consumption');
    }
    return HumanReviewServiceCase._(
      caseToken: _token(caseToken),
      requestToken: request.requestToken,
      recordingToken: request.recordingToken,
      goal: request.goal,
      createdAt: createdAt,
      status: HumanReviewServiceStatus.triage,
      recordingRevision: 1,
      qaRequired: acceptedPilotOrdinal <= 20,
      lastTransitionAt: createdAt,
    );
  }

  final String caseToken;
  final String requestToken;
  final String recordingToken;
  final HumanReviewGoal goal;
  final DateTime createdAt;
  final HumanReviewServiceStatus status;
  final int recordingRevision;

  /// A policy flag only; it is not evidence that independent QA occurred.
  final bool qaRequired;
  final String? educatorToken;
  final String? assignmentToken;
  final String? assignmentRecordingToken;
  final String? qualificationToken;
  final DateTime? assignmentAssignedAt;
  final DateTime? assignmentAccessUntil;
  final DateTime? assignmentRevokedAt;
  final DateTime? dueAt;
  final DateTime? lastTransitionAt;
  final String? reason;
  final DateTime? deliveredAt;
  final String? deliveryToken;

  HumanReviewServiceCase assign({
    required HumanReviewAssignment assignment,
    required DateTime dueAt,
  }) {
    final at = assignment.assignedAt;
    _chronology(at);
    _requireUtc(dueAt, 'dueAt');
    if (status != HumanReviewServiceStatus.triage &&
        status != HumanReviewServiceStatus.waitlisted) {
      throw StateError('Only triage or waitlisted cases can be assigned');
    }
    if (requestToken != assignment.requestToken) {
      throw StateError('Assignment request does not match the service case');
    }
    if (recordingToken != assignment.recordingToken) {
      throw StateError('Assignment recording does not match the service case');
    }
    final accessEnd = _assignmentAccessEnd(assignment);
    if (!accessEnd.isAfter(at)) {
      throw StateError('Assignment has no active access window');
    }
    if (!dueAt.isAfter(at) || dueAt.isAfter(accessEnd)) {
      throw ArgumentError('dueAt must stay inside assignment access');
    }
    return _copy(
      status: HumanReviewServiceStatus.assigned,
      educatorToken: assignment.educatorToken,
      assignmentToken: assignment.id,
      assignmentRecordingToken: assignment.recordingToken,
      qualificationToken: assignment.qualificationToken,
      assignmentAssignedAt: assignment.assignedAt,
      assignmentAccessUntil: assignment.accessUntil,
      assignmentRevokedAt: assignment.revokedAt,
      dueAt: dueAt,
      lastTransitionAt: at,
      clearReason: true,
    );
  }

  HumanReviewServiceCase startReview({
    required String educatorToken,
    required DateTime at,
  }) {
    _chronology(at);
    if (status != HumanReviewServiceStatus.assigned) {
      throw StateError('Only an assigned case can enter review');
    }
    if (this.educatorToken != _token(educatorToken)) {
      throw StateError('Only the assigned educator can start review');
    }
    if (assignmentAccessUntil == null ||
        !at.isBefore(assignmentAccessUntil!) ||
        (assignmentRevokedAt != null && !at.isBefore(assignmentRevokedAt!))) {
      throw StateError('Assignment access is not active');
    }
    return _copy(
      status: HumanReviewServiceStatus.reviewing,
      lastTransitionAt: at,
    );
  }

  HumanReviewServiceCase reassign({
    required String fromEducatorToken,
    required HumanReviewAssignment replacementAssignment,
    required String reason,
    required DateTime dueAt,
  }) {
    final at = replacementAssignment.assignedAt;
    _chronology(at);
    _requireUtc(dueAt, 'dueAt');
    if (status != HumanReviewServiceStatus.assigned &&
        status != HumanReviewServiceStatus.reviewing) {
      throw StateError('Only an active assignment can be reassigned');
    }
    final from = _token(fromEducatorToken);
    final to = replacementAssignment.educatorToken;
    if (educatorToken != from) {
      throw StateError('Previous educator does not match active assignment');
    }
    if (from == to) throw ArgumentError('Replacement educator must differ');
    if (requestToken != replacementAssignment.requestToken) {
      throw StateError('Replacement request does not match the service case');
    }
    if (recordingToken != replacementAssignment.recordingToken) {
      throw StateError('Replacement recording does not match the service case');
    }
    final accessEnd = _assignmentAccessEnd(replacementAssignment);
    if (!accessEnd.isAfter(at)) {
      throw StateError('Replacement has no active access window');
    }
    if (!dueAt.isAfter(at) || dueAt.isAfter(accessEnd)) {
      throw ArgumentError('dueAt must stay inside replacement access');
    }
    return _copy(
      status: HumanReviewServiceStatus.assigned,
      educatorToken: to,
      assignmentToken: replacementAssignment.id,
      assignmentRecordingToken: replacementAssignment.recordingToken,
      qualificationToken: replacementAssignment.qualificationToken,
      assignmentAssignedAt: replacementAssignment.assignedAt,
      assignmentAccessUntil: replacementAssignment.accessUntil,
      assignmentRevokedAt: replacementAssignment.revokedAt,
      dueAt: dueAt,
      lastTransitionAt: at,
      reason: _text(reason, maxLength: 300),
    );
  }

  HumanReviewServiceCase requestRerecord({
    required String reason,
    required DateTime at,
  }) {
    _chronology(at);
    if (status != HumanReviewServiceStatus.triage &&
        status != HumanReviewServiceStatus.assigned &&
        status != HumanReviewServiceStatus.reviewing) {
      throw StateError('A rerecord cannot be requested from this state');
    }
    return _copy(
      status: HumanReviewServiceStatus.needsRerecord,
      lastTransitionAt: at,
      reason: _text(reason, maxLength: 300),
      clearEducator: true,
      clearAssignment: true,
      clearDueAt: true,
    );
  }

  HumanReviewServiceCase submitRerecord({
    required String recordingToken,
    required DateTime at,
  }) {
    _chronology(at);
    if (status != HumanReviewServiceStatus.needsRerecord) {
      throw StateError('No rerecord is currently requested');
    }
    final nextRecordingToken = _token(recordingToken);
    return HumanReviewServiceCase._(
      caseToken: caseToken,
      requestToken: requestToken,
      recordingToken: nextRecordingToken,
      goal: goal,
      createdAt: createdAt,
      status: HumanReviewServiceStatus.triage,
      recordingRevision: recordingRevision + 1,
      qaRequired: qaRequired,
      lastTransitionAt: at,
    );
  }

  HumanReviewServiceCase waitlist({
    required String reason,
    required DateTime at,
  }) {
    _chronology(at);
    if (status != HumanReviewServiceStatus.triage) {
      throw StateError('Only a triage case can be waitlisted');
    }
    return _copy(
      status: HumanReviewServiceStatus.waitlisted,
      lastTransitionAt: at,
      reason: _text(reason, maxLength: 300),
    );
  }

  HumanReviewServiceCase extendDueDate({
    required DateTime at,
    required DateTime newDueAt,
    required String reason,
  }) {
    _chronology(at);
    _requireUtc(newDueAt, 'newDueAt');
    if (status != HumanReviewServiceStatus.assigned &&
        status != HumanReviewServiceStatus.reviewing) {
      throw StateError('Only an active assignment can be delayed');
    }
    if (dueAt == null || !newDueAt.isAfter(dueAt!) || !newDueAt.isAfter(at)) {
      throw ArgumentError(
        'A delayed due date must move forward and stay future',
      );
    }
    final accessEnd =
        assignmentRevokedAt == null ||
            assignmentAccessUntil!.isBefore(assignmentRevokedAt!)
        ? assignmentAccessUntil
        : assignmentRevokedAt;
    if (accessEnd == null || newDueAt.isAfter(accessEnd)) {
      throw ArgumentError(
        'A delayed due date must stay inside assignment access',
      );
    }
    return _copy(
      dueAt: newDueAt,
      lastTransitionAt: at,
      reason: _text(reason, maxLength: 300),
    );
  }

  HumanReviewServiceCase deliver({
    required HumanReviewEducatorDelivery delivery,
  }) {
    final at = delivery.deliveredAt;
    _chronology(at);
    if (status != HumanReviewServiceStatus.reviewing) {
      throw StateError('Only a reviewed case can be delivered');
    }
    if (requestToken != delivery.feedback.assignment.requestToken) {
      throw StateError('Delivery request does not match the service case');
    }
    if (goal != delivery.authorization.goal) {
      throw StateError('Delivery goal does not match the service case');
    }
    if (educatorToken != delivery.feedback.educatorToken) {
      throw StateError('Only the active educator can deliver');
    }
    if (!_matchesAssignment(delivery.feedback.assignment)) {
      throw StateError('Delivery assignment does not match the service case');
    }
    return _copy(
      status: HumanReviewServiceStatus.delivered,
      deliveredAt: at,
      deliveryToken: delivery.deliveryToken,
      lastTransitionAt: at,
      clearReason: true,
    );
  }

  HumanReviewServiceCase withdrawAccess({
    required String reason,
    required DateTime at,
  }) {
    _chronology(at);
    if (status == HumanReviewServiceStatus.delivered ||
        status == HumanReviewServiceStatus.accessWithdrawn ||
        status == HumanReviewServiceStatus.cancelled) {
      throw StateError('Access cannot be withdrawn from this state');
    }
    return _copy(
      status: HumanReviewServiceStatus.accessWithdrawn,
      lastTransitionAt: at,
      reason: _text(reason, maxLength: 300),
      clearEducator: true,
      clearAssignment: true,
      clearDueAt: true,
    );
  }

  HumanReviewServiceCase cancel({
    required String reason,
    required DateTime at,
  }) {
    _chronology(at);
    if (status == HumanReviewServiceStatus.delivered ||
        status == HumanReviewServiceStatus.accessWithdrawn ||
        status == HumanReviewServiceStatus.cancelled) {
      throw StateError('Case cannot be cancelled from this state');
    }
    return _copy(
      status: HumanReviewServiceStatus.cancelled,
      lastTransitionAt: at,
      reason: _text(reason, maxLength: 300),
      clearEducator: true,
      clearAssignment: true,
      clearDueAt: true,
    );
  }

  void _chronology(DateTime at) {
    _requireUtc(at, 'at');
    if (at.isBefore(lastTransitionAt ?? createdAt)) {
      throw StateError('Transition cannot move backwards in time');
    }
  }

  bool _matchesAssignment(HumanReviewAssignment assignment) =>
      assignmentToken == assignment.id &&
      recordingToken == assignment.recordingToken &&
      assignmentRecordingToken == assignment.recordingToken &&
      qualificationToken == assignment.qualificationToken &&
      assignmentAssignedAt == assignment.assignedAt &&
      assignmentAccessUntil == assignment.accessUntil &&
      assignmentRevokedAt == assignment.revokedAt;

  HumanReviewServiceCase _copy({
    HumanReviewServiceStatus? status,
    String? educatorToken,
    String? assignmentToken,
    String? assignmentRecordingToken,
    String? qualificationToken,
    DateTime? assignmentAssignedAt,
    DateTime? assignmentAccessUntil,
    DateTime? assignmentRevokedAt,
    DateTime? dueAt,
    DateTime? lastTransitionAt,
    String? reason,
    DateTime? deliveredAt,
    String? deliveryToken,
    bool clearEducator = false,
    bool clearAssignment = false,
    bool clearDueAt = false,
    bool clearReason = false,
  }) => HumanReviewServiceCase._(
    caseToken: caseToken,
    requestToken: requestToken,
    recordingToken: recordingToken,
    goal: goal,
    createdAt: createdAt,
    status: status ?? this.status,
    recordingRevision: recordingRevision,
    qaRequired: qaRequired,
    educatorToken: clearEducator ? null : educatorToken ?? this.educatorToken,
    assignmentToken: clearAssignment
        ? null
        : assignmentToken ?? this.assignmentToken,
    assignmentRecordingToken: clearAssignment
        ? null
        : assignmentRecordingToken ?? this.assignmentRecordingToken,
    qualificationToken: clearAssignment
        ? null
        : qualificationToken ?? this.qualificationToken,
    assignmentAssignedAt: clearAssignment
        ? null
        : assignmentAssignedAt ?? this.assignmentAssignedAt,
    assignmentAccessUntil: clearAssignment
        ? null
        : assignmentAccessUntil ?? this.assignmentAccessUntil,
    assignmentRevokedAt: clearAssignment
        ? null
        : assignmentRevokedAt ?? this.assignmentRevokedAt,
    dueAt: clearDueAt ? null : dueAt ?? this.dueAt,
    lastTransitionAt: lastTransitionAt ?? this.lastTransitionAt,
    reason: clearReason ? null : reason ?? this.reason,
    deliveredAt: deliveredAt ?? this.deliveredAt,
    deliveryToken: deliveryToken ?? this.deliveryToken,
  );
}

enum HumanReviewQualityOutcome { accepted, revisionRequired }

final class HumanReviewQualityCheck {
  HumanReviewQualityCheck({
    required HumanReviewServiceCase serviceCase,
    required HumanReviewEducatorDelivery delivery,
    required String qualityReviewerToken,
    required String permissionReference,
    required String rubricVersion,
    required this.outcome,
    required String note,
    required this.checkedAt,
  }) : caseToken = serviceCase.caseToken,
       deliveryToken = delivery.deliveryToken,
       deliveryEducatorToken = delivery.feedback.educatorToken,
       qualityReviewerToken = _token(qualityReviewerToken),
       permissionReference = _token(permissionReference),
       rubricVersion = _token(rubricVersion),
       note = _text(note, maxLength: 800) {
    _requireUtc(checkedAt, 'checkedAt');
    if (serviceCase.status != HumanReviewServiceStatus.delivered ||
        serviceCase.deliveredAt == null) {
      throw StateError('Quality check requires a delivered case');
    }
    if (serviceCase.requestToken != delivery.feedback.assignment.requestToken ||
        serviceCase.deliveryToken != delivery.deliveryToken ||
        serviceCase.deliveredAt != delivery.deliveredAt ||
        serviceCase.goal != delivery.authorization.goal ||
        !serviceCase._matchesAssignment(delivery.feedback.assignment)) {
      throw StateError('Delivery does not match the service case');
    }
    if (deliveryEducatorToken != serviceCase.educatorToken) {
      throw StateError('Delivery educator does not match the service case');
    }
    if (deliveryEducatorToken == qualityReviewerToken) {
      throw ArgumentError('Quality review must be independent');
    }
    if (checkedAt.isBefore(serviceCase.deliveredAt!)) {
      throw ArgumentError('Quality check cannot predate delivery');
    }
  }

  final String caseToken;
  final String deliveryToken;
  final String deliveryEducatorToken;
  final String qualityReviewerToken;
  final String permissionReference;
  final String rubricVersion;
  final HumanReviewQualityOutcome outcome;
  final String note;
  final DateTime checkedAt;
}

enum HumanReviewAppealResolution {
  upheld,
  replacementReviewRecommended,
  serviceCreditReviewRecommended,
}

final class HumanReviewAppeal {
  HumanReviewAppeal._({
    required this.appealToken,
    required this.caseToken,
    required this.deliveryToken,
    required this.openedAt,
    required this.reason,
    this.resolvedAt,
    this.resolverToken,
    this.resolution,
    this.resolutionNote,
  });

  factory HumanReviewAppeal.open({
    required HumanReviewServiceCase serviceCase,
    required HumanReviewEducatorDelivery delivery,
    required String appealToken,
    required String reason,
    required DateTime openedAt,
    required DateTime appealUntil,
  }) {
    _requireUtc(openedAt, 'openedAt');
    _requireUtc(appealUntil, 'appealUntil');
    if (serviceCase.status != HumanReviewServiceStatus.delivered ||
        serviceCase.deliveredAt == null) {
      throw StateError('Only a delivered case can be appealed');
    }
    if (serviceCase.requestToken != delivery.feedback.assignment.requestToken ||
        serviceCase.deliveryToken != delivery.deliveryToken ||
        serviceCase.educatorToken != delivery.feedback.educatorToken ||
        serviceCase.deliveredAt != delivery.deliveredAt ||
        serviceCase.goal != delivery.authorization.goal ||
        !serviceCase._matchesAssignment(delivery.feedback.assignment)) {
      throw StateError('Appeal delivery does not match the service case');
    }
    if (openedAt.isBefore(serviceCase.deliveredAt!) ||
        !openedAt.isBefore(appealUntil)) {
      throw StateError('Appeal is outside the allowed window');
    }
    return HumanReviewAppeal._(
      appealToken: _token(appealToken),
      caseToken: serviceCase.caseToken,
      deliveryToken: delivery.deliveryToken,
      openedAt: openedAt,
      reason: _text(reason, maxLength: 800),
    );
  }

  final String appealToken;
  final String caseToken;
  final String deliveryToken;
  final DateTime openedAt;
  final String reason;
  final DateTime? resolvedAt;
  final String? resolverToken;
  final HumanReviewAppealResolution? resolution;
  final String? resolutionNote;
  bool get isResolved => resolution != null;

  HumanReviewAppeal resolve({
    required String resolverToken,
    required HumanReviewAppealResolution resolution,
    required String note,
    required DateTime at,
  }) {
    _requireUtc(at, 'at');
    if (isResolved) throw StateError('Appeal is already resolved');
    if (at.isBefore(openedAt)) {
      throw StateError('Resolution cannot predate appeal');
    }
    return HumanReviewAppeal._(
      appealToken: appealToken,
      caseToken: caseToken,
      deliveryToken: deliveryToken,
      openedAt: openedAt,
      reason: reason,
      resolvedAt: at,
      resolverToken: _token(resolverToken),
      resolution: resolution,
      resolutionNote: _text(note, maxLength: 800),
    );
  }
}

abstract interface class HumanReviewOperationsGateway {
  Future<String> recordCase(
    HumanReviewServiceCase serviceCase, {
    required String idempotencyKey,
  });

  Future<String> recordAppeal(
    HumanReviewAppeal appeal, {
    required String idempotencyKey,
  });
}

final class UnavailableHumanReviewOperationsGateway
    implements HumanReviewOperationsGateway {
  const UnavailableHumanReviewOperationsGateway();

  @override
  Future<String> recordCase(
    HumanReviewServiceCase serviceCase, {
    required String idempotencyKey,
  }) => Future.error(
    StateError('Human review operations are not available in this build'),
  );

  @override
  Future<String> recordAppeal(
    HumanReviewAppeal appeal, {
    required String idempotencyKey,
  }) => Future.error(
    StateError('Human review appeals are not available in this build'),
  );
}

DateTime _assignmentAccessEnd(HumanReviewAssignment assignment) =>
    assignment.revokedAt == null ||
        assignment.accessUntil.isBefore(assignment.revokedAt!)
    ? assignment.accessUntil
    : assignment.revokedAt!;

String _token(String value) {
  final normalized = value.trim();
  if (normalized.isEmpty ||
      normalized.length > 100 ||
      !RegExp(r'^[a-zA-Z0-9._-]+$').hasMatch(normalized)) {
    throw ArgumentError.value(value, 'value');
  }
  return normalized;
}

String _text(String value, {required int maxLength}) {
  final normalized = value.trim();
  if (normalized.isEmpty ||
      normalized.length > maxLength ||
      normalized.runes.any((rune) => rune < 0x20 && rune != 0x0A)) {
    throw ArgumentError.value(value, 'value');
  }
  return normalized;
}

void _requireUtc(DateTime value, String name) {
  if (!value.isUtc) throw ArgumentError.value(value, name, 'UTC required');
}
