import 'package:flutter_test/flutter_test.dart';
import 'package:resonia/domain/human_review/human_review_case_codec.dart';
import 'package:resonia/domain/human_review/human_review_credit_ledger.dart';
import 'package:resonia/domain/human_review/human_review_draft.dart';
import 'package:resonia/domain/human_review/human_review_feedback.dart';
import 'package:resonia/domain/human_review/human_review_operations.dart';
import 'package:resonia/domain/human_review/human_review_request_binding.dart';

void main() {
  final t0 = DateTime.utc(2026, 11, 15, 8);

  HumanReviewServiceCase triage() {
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
          id: 'grant-1',
          units: 1,
          validFrom: t0.subtract(const Duration(days: 1)),
          validUntil: t0.add(const Duration(days: 30)),
        ),
      ],
    );
    final reserved = ledger.reserve(
      requestToken: 'request-1',
      idempotencyKey: 'reserve-1',
      at: t0.subtract(const Duration(hours: 2)),
    );
    final consumed = ledger.consume(
      reservationId: reserved.id,
      idempotencyKey: 'consume-1',
      at: t0.subtract(const Duration(hours: 1)),
    );
    return HumanReviewServiceCase.triage(
      caseToken: 'case-1',
      request: HumanReviewBoundRequest(draft: draft, reservation: consumed),
      createdAt: t0,
      acceptedPilotOrdinal: 1,
    );
  }

  HumanReviewServiceCase assigned() => triage().assign(
    assignment: HumanReviewAssignment(
      id: 'assignment-1',
      requestToken: 'request-1',
      recordingToken: 'take-1',
      educatorToken: 'educator-1',
      qualificationToken: 'qualification-voice-1',
      assignedAt: t0.add(const Duration(minutes: 1)),
      accessUntil: t0.add(const Duration(days: 3)),
    ),
    dueAt: t0.add(const Duration(days: 2)),
  );

  Map<String, Object?> json(HumanReviewServiceCase value) =>
      Map<String, Object?>.from(HumanReviewServiceCaseCodec.toJson(value));

  test('triage and assigned snapshots round-trip exactly', () {
    for (final value in [triage(), assigned()]) {
      final restored = HumanReviewServiceCaseCodec.decode(
        HumanReviewServiceCaseCodec.encode(value),
      );
      expect(
        HumanReviewServiceCaseCodec.toJson(restored),
        HumanReviewServiceCaseCodec.toJson(value),
      );
    }
  });

  test('rerecord snapshot keeps the new recording and drops assignment', () {
    final value = assigned()
        .requestRerecord(
          reason: 'Kayıt gürültülü.',
          at: t0.add(const Duration(hours: 1)),
        )
        .submitRerecord(
          recordingToken: 'take-2',
          at: t0.add(const Duration(hours: 2)),
        );
    final restored = HumanReviewServiceCaseCodec.decode(
      HumanReviewServiceCaseCodec.encode(value),
    );
    expect(restored.recordingToken, 'take-2');
    expect(restored.recordingRevision, 2);
    expect(restored.assignmentToken, isNull);
  });

  test('schema, kind, unknown fields and scalar types are strict', () {
    final valid = json(triage());
    for (final bad in [
      {...valid, 'schemaVersion': 2},
      {...valid, 'kind': 'feedback'},
      {...valid, 'extra': true},
      {...valid, 'recordingRevision': 1.0},
      {...valid, 'qaRequired': 1},
    ]) {
      expect(
        () => HumanReviewServiceCaseCodec.fromJson(bad),
        throwsFormatException,
      );
    }
  });

  test('assignment completeness and recording continuity fail closed', () {
    final valid = json(assigned());
    for (final bad in [
      {...valid, 'educatorToken': null},
      {...valid, 'assignmentRecordingToken': 'take-other'},
      {...valid, 'dueAt': null},
      {...valid, 'status': 'triage'},
    ]) {
      expect(
        () => HumanReviewServiceCaseCodec.fromJson(bad),
        throwsFormatException,
      );
    }
  });

  test('chronology, terminal reason and delivery evidence are validated', () {
    final valid = json(triage());
    for (final bad in [
      {...valid, 'lastTransitionAt': '2026-11-15T07:59:59.000Z'},
      {...valid, 'status': 'cancelled'},
      {...valid, 'deliveryToken': 'delivery-1'},
      {...valid, 'createdAt': '2026-11-15T11:00:00+03:00'},
    ]) {
      expect(
        () => HumanReviewServiceCaseCodec.fromJson(bad),
        throwsFormatException,
      );
    }
  });

  test('delivered snapshot cannot outlive assignment access', () {
    final valid = json(assigned());
    final afterAccess = t0.add(const Duration(days: 4)).toIso8601String();
    final bad = {
      ...valid,
      'status': 'delivered',
      'deliveredAt': afterAccess,
      'deliveryToken': 'delivery-1',
      'lastTransitionAt': afterAccess,
    };

    expect(
      () => HumanReviewServiceCaseCodec.fromJson(bad),
      throwsFormatException,
    );
  });

  test('malformed and oversized input exposes no source content', () {
    const privateText = 'private-student-recording-token';
    for (final text in [
      '{"recordingToken":"$privateText"',
      'x' * (HumanReviewServiceCaseCodec.maxEncodedBytes + 1),
    ]) {
      expect(
        () => HumanReviewServiceCaseCodec.decode(text),
        throwsA(
          isA<FormatException>().having(
            (error) => error.message,
            'message',
            isNot(contains(privateText)),
          ),
        ),
      );
    }
  });

  test('snapshot gateway stays unavailable without trusted storage', () async {
    const gateway = UnavailableHumanReviewCaseSnapshotGateway();
    await expectLater(
      gateway.save(triage(), idempotencyKey: 'save-1'),
      throwsStateError,
    );
  });
}
