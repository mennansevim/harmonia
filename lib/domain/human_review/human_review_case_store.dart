import 'human_review_case_codec.dart';
import 'human_review_operations.dart';

/// Revisioned local snapshot returned by [HumanReviewCaseSnapshotStore].
///
/// The revision is store-local optimistic-concurrency evidence. It is not an
/// authenticated server version, signature, audit sequence or access grant.
final class HumanReviewCaseSnapshot {
  const HumanReviewCaseSnapshot({
    required this.storageRevision,
    required this.serviceCase,
  });

  final int storageRevision;
  final HumanReviewServiceCase serviceCase;
}

abstract interface class HumanReviewCaseSnapshotStore {
  HumanReviewCaseSnapshot? read(String caseToken);

  HumanReviewCaseSnapshot write(
    HumanReviewServiceCase serviceCase, {
    required int expectedRevision,
    required String idempotencyKey,
  });
}

/// Bounded in-memory HUM-06 snapshot adapter for local workflows and tests.
///
/// Writes use compare-and-swap semantics: revision zero creates a case and
/// later writes must name the current revision. Idempotency outcomes are kept
/// for the lifetime of this object and never evicted. This adapter is not
/// durable, encrypted, authenticated, multi-process safe or a production
/// replacement for the HUM-06b backend transaction and audit boundary.
final class LocalHumanReviewCaseSnapshotStore
    implements HumanReviewCaseSnapshotStore {
  LocalHumanReviewCaseSnapshotStore({
    this.maxCases = 100,
    this.maxCommands = 1000,
  }) {
    if (maxCases < 1 || maxCases > 10000) {
      throw ArgumentError.value(maxCases, 'maxCases');
    }
    if (maxCommands < 1 || maxCommands > 100000) {
      throw ArgumentError.value(maxCommands, 'maxCommands');
    }
  }

  final int maxCases;
  final int maxCommands;
  final Map<String, _StoredCase> _cases = {};
  final Map<String, _StoredCommand> _commands = {};

  @override
  HumanReviewCaseSnapshot? read(String caseToken) {
    final stored = _cases[_token(caseToken)];
    return stored == null ? null : _snapshot(stored.revision, stored.payload);
  }

  @override
  HumanReviewCaseSnapshot write(
    HumanReviewServiceCase serviceCase, {
    required int expectedRevision,
    required String idempotencyKey,
  }) {
    if (expectedRevision < 0 || expectedRevision > 0x1FFFFFFFFFFFFF) {
      throw ArgumentError.value(expectedRevision, 'expectedRevision');
    }
    final key = _token(idempotencyKey);
    final payload = HumanReviewServiceCaseCodec.encode(serviceCase);
    final priorCommand = _commands[key];
    if (priorCommand != null) {
      if (priorCommand.caseToken != serviceCase.caseToken ||
          priorCommand.expectedRevision != expectedRevision ||
          priorCommand.requestPayload != payload) {
        throw StateError('Idempotency key reused for a different snapshot');
      }
      return _snapshot(priorCommand.resultRevision, priorCommand.resultPayload);
    }
    if (_commands.length >= maxCommands) {
      throw StateError('Local snapshot command capacity reached');
    }

    final current = _cases[serviceCase.caseToken];
    final currentRevision = current?.revision ?? 0;
    if (expectedRevision != currentRevision) {
      throw StateError('Snapshot revision conflict');
    }
    if (current == null && _cases.length >= maxCases) {
      throw StateError('Local snapshot case capacity reached');
    }

    if (current == null) {
      _requireInitialSnapshot(serviceCase);
    } else {
      final previous = HumanReviewServiceCaseCodec.decode(current.payload);
      _requireIdentity(previous, serviceCase);
      if (payload == current.payload) {
        return _recordCommand(
          key: key,
          caseToken: serviceCase.caseToken,
          expectedRevision: expectedRevision,
          requestPayload: payload,
          resultRevision: current.revision,
          resultPayload: current.payload,
        );
      }
      if (!serviceCase.lastTransitionAt!.isAfter(previous.lastTransitionAt!) ||
          serviceCase.recordingRevision < previous.recordingRevision) {
        throw StateError('Snapshot update is not monotonic');
      }
      _requireTransition(previous, serviceCase);
    }

    final next = _StoredCase(revision: currentRevision + 1, payload: payload);
    _cases[serviceCase.caseToken] = next;
    return _recordCommand(
      key: key,
      caseToken: serviceCase.caseToken,
      expectedRevision: expectedRevision,
      requestPayload: payload,
      resultRevision: next.revision,
      resultPayload: next.payload,
    );
  }

  HumanReviewCaseSnapshot _recordCommand({
    required String key,
    required String caseToken,
    required int expectedRevision,
    required String requestPayload,
    required int resultRevision,
    required String resultPayload,
  }) {
    _commands[key] = _StoredCommand(
      caseToken: caseToken,
      expectedRevision: expectedRevision,
      requestPayload: requestPayload,
      resultRevision: resultRevision,
      resultPayload: resultPayload,
    );
    return _snapshot(resultRevision, resultPayload);
  }

  static HumanReviewCaseSnapshot _snapshot(int revision, String payload) =>
      HumanReviewCaseSnapshot(
        storageRevision: revision,
        serviceCase: HumanReviewServiceCaseCodec.decode(payload),
      );

  static void _requireIdentity(
    HumanReviewServiceCase previous,
    HumanReviewServiceCase next,
  ) {
    if (next.caseToken != previous.caseToken ||
        next.requestToken != previous.requestToken ||
        next.createdAt != previous.createdAt ||
        next.goal != previous.goal ||
        next.qaRequired != previous.qaRequired) {
      throw StateError('Snapshot identity cannot change');
    }
  }

  static void _requireInitialSnapshot(HumanReviewServiceCase serviceCase) {
    if (serviceCase.status != HumanReviewServiceStatus.triage ||
        serviceCase.recordingRevision != 1 ||
        serviceCase.lastTransitionAt != serviceCase.createdAt) {
      throw StateError('Local case history must begin at initial triage');
    }
  }

  static void _requireTransition(
    HumanReviewServiceCase previous,
    HumanReviewServiceCase next,
  ) {
    if (!_allows(previous.status, next.status)) {
      throw StateError('Snapshot status transition is not allowed');
    }

    final isRerecordSubmission =
        previous.status == HumanReviewServiceStatus.needsRerecord &&
        next.status == HumanReviewServiceStatus.triage;
    if (isRerecordSubmission) {
      if (next.recordingRevision != previous.recordingRevision + 1) {
        throw StateError('Rerecord submission must advance one revision');
      }
      return;
    }
    if (next.recordingRevision != previous.recordingRevision ||
        next.recordingToken != previous.recordingToken) {
      throw StateError('Recording can change only after a rerecord request');
    }
    _requireAssignmentContinuity(previous, next);
  }

  static void _requireAssignmentContinuity(
    HumanReviewServiceCase previous,
    HumanReviewServiceCase next,
  ) {
    final startsAssignment =
        (previous.status == HumanReviewServiceStatus.triage ||
            previous.status == HumanReviewServiceStatus.waitlisted) &&
        next.status == HumanReviewServiceStatus.assigned;
    if (startsAssignment) {
      if (next.assignmentAssignedAt != next.lastTransitionAt ||
          next.reason != null) {
        throw StateError('Initial assignment snapshot is inconsistent');
      }
      return;
    }

    final preservesAssignment =
        (previous.status == HumanReviewServiceStatus.assigned &&
            next.status == HumanReviewServiceStatus.reviewing) ||
        (previous.status == HumanReviewServiceStatus.reviewing &&
            next.status == HumanReviewServiceStatus.delivered);
    if (preservesAssignment) {
      if (!_sameAssignment(previous, next) ||
          next.dueAt != previous.dueAt ||
          (next.status == HumanReviewServiceStatus.reviewing
              ? next.reason != previous.reason
              : next.reason != null)) {
        throw StateError('Active assignment snapshot cannot change');
      }
      return;
    }

    final isActiveSameState =
        previous.status == next.status &&
        (next.status == HumanReviewServiceStatus.assigned ||
            next.status == HumanReviewServiceStatus.reviewing);
    final isReassignment =
        (previous.status == HumanReviewServiceStatus.assigned ||
            previous.status == HumanReviewServiceStatus.reviewing) &&
        next.status == HumanReviewServiceStatus.assigned;
    if (!isActiveSameState && !isReassignment) return;

    if (_sameAssignment(previous, next)) {
      if (previous.status != next.status ||
          next.dueAt == null ||
          previous.dueAt == null ||
          !next.dueAt!.isAfter(previous.dueAt!) ||
          next.reason == null) {
        throw StateError('Due-date extension snapshot is inconsistent');
      }
      return;
    }
    if (next.educatorToken == previous.educatorToken ||
        next.assignmentAssignedAt != next.lastTransitionAt ||
        next.reason == null) {
      throw StateError('Reassignment snapshot is inconsistent');
    }
  }

  static bool _sameAssignment(
    HumanReviewServiceCase previous,
    HumanReviewServiceCase next,
  ) =>
      next.educatorToken == previous.educatorToken &&
      next.assignmentToken == previous.assignmentToken &&
      next.assignmentRecordingToken == previous.assignmentRecordingToken &&
      next.qualificationToken == previous.qualificationToken &&
      next.assignmentAssignedAt == previous.assignmentAssignedAt &&
      next.assignmentAccessUntil == previous.assignmentAccessUntil &&
      next.assignmentRevokedAt == previous.assignmentRevokedAt;

  static bool _allows(
    HumanReviewServiceStatus previous,
    HumanReviewServiceStatus next,
  ) => switch (previous) {
    HumanReviewServiceStatus.triage =>
      next == HumanReviewServiceStatus.assigned ||
          next == HumanReviewServiceStatus.needsRerecord ||
          next == HumanReviewServiceStatus.waitlisted ||
          next == HumanReviewServiceStatus.accessWithdrawn ||
          next == HumanReviewServiceStatus.cancelled,
    HumanReviewServiceStatus.assigned =>
      next == HumanReviewServiceStatus.assigned ||
          next == HumanReviewServiceStatus.reviewing ||
          next == HumanReviewServiceStatus.needsRerecord ||
          next == HumanReviewServiceStatus.accessWithdrawn ||
          next == HumanReviewServiceStatus.cancelled,
    HumanReviewServiceStatus.reviewing =>
      next == HumanReviewServiceStatus.assigned ||
          next == HumanReviewServiceStatus.reviewing ||
          next == HumanReviewServiceStatus.needsRerecord ||
          next == HumanReviewServiceStatus.delivered ||
          next == HumanReviewServiceStatus.accessWithdrawn ||
          next == HumanReviewServiceStatus.cancelled,
    HumanReviewServiceStatus.needsRerecord =>
      next == HumanReviewServiceStatus.triage ||
          next == HumanReviewServiceStatus.accessWithdrawn ||
          next == HumanReviewServiceStatus.cancelled,
    HumanReviewServiceStatus.waitlisted =>
      next == HumanReviewServiceStatus.assigned ||
          next == HumanReviewServiceStatus.accessWithdrawn ||
          next == HumanReviewServiceStatus.cancelled,
    HumanReviewServiceStatus.delivered ||
    HumanReviewServiceStatus.accessWithdrawn ||
    HumanReviewServiceStatus.cancelled => false,
  };
}

final class _StoredCase {
  const _StoredCase({required this.revision, required this.payload});

  final int revision;
  final String payload;
}

final class _StoredCommand {
  const _StoredCommand({
    required this.caseToken,
    required this.expectedRevision,
    required this.requestPayload,
    required this.resultRevision,
    required this.resultPayload,
  });

  final String caseToken;
  final int expectedRevision;
  final String requestPayload;
  final int resultRevision;
  final String resultPayload;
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
