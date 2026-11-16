import 'package:flutter_test/flutter_test.dart';
import 'package:resonia/domain/human_review/human_review_case_store.dart';
import 'package:resonia/domain/human_review/human_review_credit_ledger.dart';
import 'package:resonia/domain/human_review/human_review_draft.dart';
import 'package:resonia/domain/human_review/human_review_feedback.dart';
import 'package:resonia/domain/human_review/human_review_operations.dart';
import 'package:resonia/domain/human_review/human_review_request_binding.dart';

void main() {
  final t0 = DateTime.utc(2026, 11, 15, 13);

  HumanReviewServiceCase triage({
    String caseToken = 'case-1',
    String requestToken = 'request-1',
  }) {
    final draft = HumanReviewDraft(
      goal: HumanReviewGoal.voice,
      question: 'Giriş sesimi nasıl daha kararlı tutabilirim?',
      progressScope: HumanReviewProgressScope.sevenDays,
      createdAt: t0.subtract(const Duration(hours: 3)),
      recording: HumanReviewRecordingSelection(
        localToken: 'take-1',
        duration: const Duration(seconds: 60),
        byteLength: 2048,
        codec: 'wav',
      ),
      consentVersion: 'pilot-v1',
      consentGranted: true,
    );
    final ledger = HumanReviewCreditLedger(
      grants: [
        HumanReviewCreditGrant(
          id: 'grant-$requestToken',
          units: 1,
          validFrom: t0.subtract(const Duration(days: 1)),
          validUntil: t0.add(const Duration(days: 30)),
        ),
      ],
    );
    final reserved = ledger.reserve(
      requestToken: requestToken,
      idempotencyKey: 'reserve-$requestToken',
      at: t0.subtract(const Duration(hours: 2)),
    );
    final consumed = ledger.consume(
      reservationId: reserved.id,
      idempotencyKey: 'consume-$requestToken',
      at: t0.subtract(const Duration(hours: 1)),
    );
    return HumanReviewServiceCase.triage(
      caseToken: caseToken,
      request: HumanReviewBoundRequest(draft: draft, reservation: consumed),
      createdAt: t0,
      acceptedPilotOrdinal: 1,
    );
  }

  HumanReviewServiceCase assigned(HumanReviewServiceCase value) => value.assign(
    assignment: HumanReviewAssignment(
      id: 'assignment-1',
      requestToken: value.requestToken,
      recordingToken: value.recordingToken,
      educatorToken: 'educator-1',
      qualificationToken: 'qualification-voice-1',
      assignedAt: t0.add(const Duration(minutes: 1)),
      accessUntil: t0.add(const Duration(days: 3)),
    ),
    dueAt: t0.add(const Duration(days: 2)),
  );

  test('create, update and read use monotonic storage revisions', () {
    final store = LocalHumanReviewCaseSnapshotStore();
    final first = store.write(
      triage(),
      expectedRevision: 0,
      idempotencyKey: 'write-1',
    );
    final second = store.write(
      assigned(first.serviceCase),
      expectedRevision: first.storageRevision,
      idempotencyKey: 'write-2',
    );

    expect(first.storageRevision, 1);
    expect(second.storageRevision, 2);
    expect(store.read('case-1')?.storageRevision, 2);
    expect(
      store.read('case-1')?.serviceCase.status,
      HumanReviewServiceStatus.assigned,
    );
  });

  test('stale writer cannot replace the latest snapshot', () {
    final store = LocalHumanReviewCaseSnapshotStore();
    final original = triage();
    store.write(original, expectedRevision: 0, idempotencyKey: 'write-1');
    store.write(
      assigned(original),
      expectedRevision: 1,
      idempotencyKey: 'write-2',
    );

    expect(
      () => store.write(
        original,
        expectedRevision: 1,
        idempotencyKey: 'stale-write',
      ),
      throwsStateError,
    );
    expect(store.read('case-1')?.storageRevision, 2);
  });

  test(
    'exact command replay returns its original outcome without rollback',
    () {
      final store = LocalHumanReviewCaseSnapshotStore();
      final original = triage();
      final first = store.write(
        original,
        expectedRevision: 0,
        idempotencyKey: 'write-1',
      );
      store.write(
        assigned(original),
        expectedRevision: 1,
        idempotencyKey: 'write-2',
      );
      final replay = store.write(
        original,
        expectedRevision: 0,
        idempotencyKey: 'write-1',
      );

      expect(replay.storageRevision, first.storageRevision);
      expect(replay.serviceCase.status, HumanReviewServiceStatus.triage);
      expect(store.read('case-1')?.storageRevision, 2);
    },
  );

  test('idempotency key cannot describe another payload or case', () {
    final store = LocalHumanReviewCaseSnapshotStore();
    final original = triage();
    store.write(original, expectedRevision: 0, idempotencyKey: 'shared-key');

    expect(
      () => store.write(
        assigned(original),
        expectedRevision: 1,
        idempotencyKey: 'shared-key',
      ),
      throwsStateError,
    );
    expect(
      () => store.write(
        triage(caseToken: 'case-2', requestToken: 'request-2'),
        expectedRevision: 0,
        idempotencyKey: 'shared-key',
      ),
      throwsStateError,
    );
  });

  test('same payload is a no-op even with a fresh command key', () {
    final store = LocalHumanReviewCaseSnapshotStore();
    final original = triage();
    store.write(original, expectedRevision: 0, idempotencyKey: 'write-1');
    final duplicate = store.write(
      original,
      expectedRevision: 1,
      idempotencyKey: 'write-2',
    );

    expect(duplicate.storageRevision, 1);
    expect(store.read('case-1')?.storageRevision, 1);
  });

  test('identity changes and non-monotonic updates fail closed', () {
    final store = LocalHumanReviewCaseSnapshotStore();
    final original = triage();
    store.write(original, expectedRevision: 0, idempotencyKey: 'write-1');

    expect(
      () => store.write(
        triage(requestToken: 'request-other'),
        expectedRevision: 1,
        idempotencyKey: 'identity-change',
      ),
      throwsStateError,
    );
    expect(
      () => store.write(
        HumanReviewServiceCase.restore(
          caseToken: original.caseToken,
          requestToken: original.requestToken,
          recordingToken: original.recordingToken,
          goal: original.goal,
          createdAt: original.createdAt,
          status: HumanReviewServiceStatus.waitlisted,
          recordingRevision: original.recordingRevision,
          qaRequired: original.qaRequired,
          lastTransitionAt: original.lastTransitionAt!,
          reason: 'Kapasite bekleniyor.',
        ),
        expectedRevision: 1,
        idempotencyKey: 'same-time-change',
      ),
      throwsStateError,
    );
  });

  test('local history cannot begin from a later workflow state', () {
    final store = LocalHumanReviewCaseSnapshotStore();

    expect(
      () => store.write(
        assigned(triage()),
        expectedRevision: 0,
        idempotencyKey: 'skip-initial-triage',
      ),
      throwsStateError,
    );
    expect(store.read('case-1'), isNull);
  });

  test('valid snapshots cannot skip required workflow states', () {
    final store = LocalHumanReviewCaseSnapshotStore();
    final original = triage();
    final reviewing = assigned(original).startReview(
      educatorToken: 'educator-1',
      at: t0.add(const Duration(minutes: 2)),
    );
    store.write(original, expectedRevision: 0, idempotencyKey: 'write-1');

    expect(
      () => store.write(
        reviewing,
        expectedRevision: 1,
        idempotencyKey: 'skip-assigned',
      ),
      throwsStateError,
    );
    expect(
      store.read('case-1')?.serviceCase.status,
      HumanReviewServiceStatus.triage,
    );
  });

  test('terminal snapshots cannot be reopened', () {
    final store = LocalHumanReviewCaseSnapshotStore();
    final original = triage();
    final withdrawn = original.withdrawAccess(
      reason: 'Kullanıcı erişim iznini geri çekti.',
      at: t0.add(const Duration(minutes: 1)),
    );
    final reopened = HumanReviewServiceCase.restore(
      caseToken: original.caseToken,
      requestToken: original.requestToken,
      recordingToken: original.recordingToken,
      goal: original.goal,
      createdAt: original.createdAt,
      status: HumanReviewServiceStatus.triage,
      recordingRevision: original.recordingRevision,
      qaRequired: original.qaRequired,
      lastTransitionAt: t0.add(const Duration(minutes: 2)),
    );
    store.write(original, expectedRevision: 0, idempotencyKey: 'write-1');
    store.write(withdrawn, expectedRevision: 1, idempotencyKey: 'withdraw');

    expect(
      () =>
          store.write(reopened, expectedRevision: 2, idempotencyKey: 'reopen'),
      throwsStateError,
    );
  });

  test('recording identity changes only through requested rerecord flow', () {
    final store = LocalHumanReviewCaseSnapshotStore();
    final original = triage();
    final forgedWaitlist = HumanReviewServiceCase.restore(
      caseToken: original.caseToken,
      requestToken: original.requestToken,
      recordingToken: 'take-forged',
      goal: original.goal,
      createdAt: original.createdAt,
      status: HumanReviewServiceStatus.waitlisted,
      recordingRevision: original.recordingRevision,
      qaRequired: original.qaRequired,
      lastTransitionAt: t0.add(const Duration(minutes: 1)),
      reason: 'Kapasite bekleniyor.',
    );
    store.write(original, expectedRevision: 0, idempotencyKey: 'write-1');

    expect(
      () => store.write(
        forgedWaitlist,
        expectedRevision: 1,
        idempotencyKey: 'forged-recording',
      ),
      throwsStateError,
    );

    final requested = original.requestRerecord(
      reason: 'Giriş bölümü duyulmuyor.',
      at: t0.add(const Duration(minutes: 2)),
    );
    final resubmitted = requested.submitRerecord(
      recordingToken: 'take-2',
      at: t0.add(const Duration(minutes: 3)),
    );
    store.write(requested, expectedRevision: 1, idempotencyKey: 'request-new');
    final saved = store.write(
      resubmitted,
      expectedRevision: 2,
      idempotencyKey: 'submit-new',
    );

    expect(saved.storageRevision, 3);
    expect(saved.serviceCase.recordingToken, 'take-2');
    expect(saved.serviceCase.recordingRevision, 2);
  });

  test('same-state due-date extension remains a legal update', () {
    final store = LocalHumanReviewCaseSnapshotStore();
    final original = triage();
    final active = assigned(original);
    final delayed = active.extendDueDate(
      at: t0.add(const Duration(days: 1)),
      newDueAt: t0.add(const Duration(days: 2, hours: 12)),
      reason: 'Eğitimci planlı süre uzatımı istedi.',
    );
    store.write(original, expectedRevision: 0, idempotencyKey: 'write-1');
    store.write(active, expectedRevision: 1, idempotencyKey: 'assign');
    final forgedAssignment = HumanReviewServiceCase.restore(
      caseToken: active.caseToken,
      requestToken: active.requestToken,
      recordingToken: active.recordingToken,
      goal: active.goal,
      createdAt: active.createdAt,
      status: HumanReviewServiceStatus.assigned,
      recordingRevision: active.recordingRevision,
      qaRequired: active.qaRequired,
      lastTransitionAt: t0.add(const Duration(hours: 2)),
      educatorToken: active.educatorToken,
      assignmentToken: 'assignment-forged',
      assignmentRecordingToken: active.assignmentRecordingToken,
      qualificationToken: active.qualificationToken,
      assignmentAssignedAt: active.assignmentAssignedAt,
      assignmentAccessUntil: active.assignmentAccessUntil,
      dueAt: active.dueAt,
      reason: 'Sahte atama değişikliği.',
    );
    expect(
      () => store.write(
        forgedAssignment,
        expectedRevision: 2,
        idempotencyKey: 'forge-assignment',
      ),
      throwsStateError,
    );
    final saved = store.write(
      delayed,
      expectedRevision: 2,
      idempotencyKey: 'extend-due',
    );

    expect(saved.storageRevision, 3);
    expect(saved.serviceCase.status, HumanReviewServiceStatus.assigned);
    expect(saved.serviceCase.dueAt, delayed.dueAt);
  });

  test('case and command capacities fail closed without eviction', () {
    final caseBoundStore = LocalHumanReviewCaseSnapshotStore(
      maxCases: 1,
      maxCommands: 10,
    );
    final original = triage();
    caseBoundStore.write(
      original,
      expectedRevision: 0,
      idempotencyKey: 'write-1',
    );

    expect(
      () => caseBoundStore.write(
        triage(caseToken: 'case-2', requestToken: 'request-2'),
        expectedRevision: 0,
        idempotencyKey: 'write-2',
      ),
      throwsStateError,
    );
    expect(caseBoundStore.read('case-1'), isNotNull);

    final commandBoundStore = LocalHumanReviewCaseSnapshotStore(
      maxCases: 1,
      maxCommands: 1,
    );
    commandBoundStore.write(
      original,
      expectedRevision: 0,
      idempotencyKey: 'command-1',
    );
    expect(
      () => commandBoundStore.write(
        original,
        expectedRevision: 1,
        idempotencyKey: 'command-2',
      ),
      throwsStateError,
    );
    expect(
      commandBoundStore
          .write(original, expectedRevision: 0, idempotencyKey: 'command-1')
          .storageRevision,
      1,
    );
  });

  test('unsafe revisions, keys and constructor limits are rejected', () {
    final store = LocalHumanReviewCaseSnapshotStore();
    expect(
      () => store.write(
        triage(),
        expectedRevision: -1,
        idempotencyKey: 'write-1',
      ),
      throwsArgumentError,
    );
    expect(
      () => store.write(
        triage(),
        expectedRevision: 0x20000000000000,
        idempotencyKey: 'write-too-large',
      ),
      throwsArgumentError,
    );
    expect(
      () => store.write(
        triage(),
        expectedRevision: 0,
        idempotencyKey: 'not safe',
      ),
      throwsArgumentError,
    );
    expect(
      () => LocalHumanReviewCaseSnapshotStore(maxCases: 0),
      throwsArgumentError,
    );
  });
}
