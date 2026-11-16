import 'classroom_contract.dart';
import 'classroom_contract_codec.dart';

enum ClassroomDraftWriteResult { created, replayed }

/// Local-only bounded drafts for TEACH-01 contracts.
///
/// This interface is not a publication outbox. Reads require the caller's
/// current membership snapshot so a later local revocation closes visibility.
abstract interface class ClassroomDraftStore {
  ClassroomDraftWriteResult saveAssignment({
    required ClassroomMembership membership,
    required PrivateClassAssignment assignment,
    required String idempotencyKey,
  });

  ClassroomDraftWriteResult saveWeeklyReport({
    required ClassroomMembership membership,
    required ClassWeeklyReportSnapshot report,
    required String idempotencyKey,
  });

  PrivateClassAssignment? readAssignment({
    required String assignmentToken,
    required ClassroomMembership currentMembership,
    required DateTime at,
  });

  ClassWeeklyReportSnapshot? readWeeklyReport({
    required String reportToken,
    required ClassroomMembership currentMembership,
    required DateTime at,
  });

  int clearMembership(ClassroomMembership membership);
}

/// In-memory adapter for private local drafts.
///
/// There is no eviction: reaching a configured budget fails closed. This
/// adapter is not durable, encrypted, authenticated, multi-process safe or a
/// proof that an educator received anything.
final class LocalClassroomDraftStore implements ClassroomDraftStore {
  LocalClassroomDraftStore({this.maxDrafts = 100, this.maxCommands = 300}) {
    if (maxDrafts < 1 || maxCommands < 1) {
      throw ArgumentError('Classroom draft budgets must be positive');
    }
  }

  final int maxDrafts;
  final int maxCommands;
  final Map<String, _StoredDraft> _drafts = {};
  final Map<String, _StoredCommand> _commands = {};

  @override
  ClassroomDraftWriteResult saveAssignment({
    required ClassroomMembership membership,
    required PrivateClassAssignment assignment,
    required String idempotencyKey,
  }) {
    final encoded = ClassroomContractCodec.encodeAssignment(
      membership: membership,
      assignment: assignment,
    );
    return _save(
      kind: _DraftKind.assignment,
      token: assignment.assignmentToken,
      membership: membership,
      encoded: encoded,
      idempotencyKey: idempotencyKey,
    );
  }

  @override
  ClassroomDraftWriteResult saveWeeklyReport({
    required ClassroomMembership membership,
    required ClassWeeklyReportSnapshot report,
    required String idempotencyKey,
  }) {
    final encoded = ClassroomContractCodec.encodeWeeklyReport(
      membership: membership,
      report: report,
    );
    return _save(
      kind: _DraftKind.weeklyReport,
      token: report.reportToken,
      membership: membership,
      encoded: encoded,
      idempotencyKey: idempotencyKey,
    );
  }

  @override
  PrivateClassAssignment? readAssignment({
    required String assignmentToken,
    required ClassroomMembership currentMembership,
    required DateTime at,
  }) {
    _requireUtc(at, 'at');
    final token = _token(assignmentToken);
    final stored = _drafts[_draftKey(_DraftKind.assignment, token)];
    if (stored == null) return null;
    final decoded = ClassroomContractCodec.decodeAssignment(stored.encoded);
    if (!_sameMembership(decoded.membership, currentMembership) ||
        !decoded.assignment.isVisibleWith(currentMembership, at: at)) {
      return null;
    }
    return decoded.assignment;
  }

  @override
  ClassWeeklyReportSnapshot? readWeeklyReport({
    required String reportToken,
    required ClassroomMembership currentMembership,
    required DateTime at,
  }) {
    _requireUtc(at, 'at');
    final token = _token(reportToken);
    final stored = _drafts[_draftKey(_DraftKind.weeklyReport, token)];
    if (stored == null) return null;
    final decoded = ClassroomContractCodec.decodeWeeklyReport(stored.encoded);
    if (!_sameMembership(decoded.membership, currentMembership) ||
        !currentMembership.authorizes(
          educatorToken: decoded.report.educatorToken,
          learnerToken: decoded.report.learnerToken,
          at: at,
        )) {
      return null;
    }
    return decoded.report;
  }

  @override
  int clearMembership(ClassroomMembership membership) {
    final identity = _MembershipIdentity.fromMembership(membership);
    final draftKeys = [
      for (final entry in _drafts.entries)
        if (entry.value.membership.matches(identity)) entry.key,
    ];
    for (final key in draftKeys) {
      _drafts.remove(key);
    }
    final commandKeys = [
      for (final entry in _commands.entries)
        if (entry.value.membership.matches(identity)) entry.key,
    ];
    for (final key in commandKeys) {
      _commands.remove(key);
    }
    return draftKeys.length;
  }

  ClassroomDraftWriteResult _save({
    required _DraftKind kind,
    required String token,
    required ClassroomMembership membership,
    required String encoded,
    required String idempotencyKey,
  }) {
    final commandKey = _token(idempotencyKey);
    final normalizedToken = _token(token);
    final identity = _MembershipIdentity.fromMembership(membership);
    final key = _draftKey(kind, normalizedToken);
    final replay = _commands[commandKey];
    if (replay != null) {
      if (replay.kind != kind ||
          replay.token != normalizedToken ||
          !replay.membership.matches(identity) ||
          replay.encoded != encoded) {
        throw StateError('Classroom draft idempotency conflict');
      }
      return ClassroomDraftWriteResult.replayed;
    }

    final existing = _drafts[key];
    if (existing != null &&
        (!existing.membership.matches(identity) ||
            existing.encoded != encoded)) {
      throw StateError('Classroom draft token conflict');
    }
    if (_commands.length >= maxCommands) {
      throw StateError('Classroom draft command capacity reached');
    }
    if (existing == null && _drafts.length >= maxDrafts) {
      throw StateError('Classroom draft capacity reached');
    }

    _drafts[key] = _StoredDraft(membership: identity, encoded: encoded);
    _commands[commandKey] = _StoredCommand(
      kind: kind,
      token: normalizedToken,
      membership: identity,
      encoded: encoded,
    );
    return existing == null
        ? ClassroomDraftWriteResult.created
        : ClassroomDraftWriteResult.replayed;
  }
}

enum _DraftKind { assignment, weeklyReport }

final class _StoredDraft {
  const _StoredDraft({required this.membership, required this.encoded});

  final _MembershipIdentity membership;
  final String encoded;
}

final class _StoredCommand {
  const _StoredCommand({
    required this.kind,
    required this.token,
    required this.membership,
    required this.encoded,
  });

  final _DraftKind kind;
  final String token;
  final _MembershipIdentity membership;
  final String encoded;
}

final class _MembershipIdentity {
  const _MembershipIdentity({
    required this.membershipToken,
    required this.classToken,
    required this.educatorToken,
    required this.learnerToken,
    required this.consentVersion,
    required this.joinedAt,
    required this.accessUntil,
  });

  factory _MembershipIdentity.fromMembership(ClassroomMembership value) =>
      _MembershipIdentity(
        membershipToken: _token(value.membershipToken),
        classToken: _token(value.classToken),
        educatorToken: _token(value.educatorToken),
        learnerToken: _token(value.learnerToken),
        consentVersion: _token(value.consentVersion),
        joinedAt: value.joinedAt,
        accessUntil: value.accessUntil,
      );

  final String membershipToken;
  final String classToken;
  final String educatorToken;
  final String learnerToken;
  final String consentVersion;
  final DateTime joinedAt;
  final DateTime accessUntil;

  bool matches(_MembershipIdentity other) =>
      membershipToken == other.membershipToken &&
      classToken == other.classToken &&
      educatorToken == other.educatorToken &&
      learnerToken == other.learnerToken &&
      consentVersion == other.consentVersion &&
      joinedAt == other.joinedAt &&
      accessUntil == other.accessUntil;
}

String _draftKey(_DraftKind kind, String token) => '${kind.name}:$token';

bool _sameMembership(ClassroomMembership stored, ClassroomMembership current) =>
    stored.membershipToken == current.membershipToken &&
    stored.classToken == current.classToken &&
    stored.educatorToken == current.educatorToken &&
    stored.learnerToken == current.learnerToken &&
    stored.consentVersion == current.consentVersion &&
    stored.joinedAt == current.joinedAt &&
    stored.accessUntil == current.accessUntil;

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
  if (!value.isUtc) throw ArgumentError.value(value, name, 'must be UTC');
}
