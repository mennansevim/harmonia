import 'dart:convert';
import 'dart:io';
import 'dart:math';

import 'package:resonia/choir/data/choir_remote.dart';
import 'package:resonia/choir/domain/assignment.dart';
import 'package:resonia/choir/domain/assignment_edit.dart';
import 'package:resonia/choir/domain/choir.dart';
import 'package:resonia/choir/domain/choir_access.dart';
import 'package:resonia/choir/domain/event.dart';
import 'package:resonia/choir/domain/league.dart';
import 'package:resonia/choir/domain/range_result.dart';
import 'package:resonia/choir/domain/resource.dart';
import 'package:resonia/choir/domain/submission.dart';
import 'package:resonia/choir/domain/work.dart';
import 'package:resonia/choir/online/choir_backend.dart';

import 'fake_choir_backend.dart';

/// Files and work of the fake server: what the SQL functions and the media
/// Edge Function hold, with the same rules (ChoirAccess).
class FakeWorkServer {
  FakeWorkServer(this.server, this.dir);
  final FakeChoirServer server;
  final Directory dir;

  final references = <ReferenceAsset>[];
  final resources = <ChoirResource>[];
  final assignments = <Assignment>[];
  final submissions = <Submission>[];
  final events = <ChoirEvent>[];
  final rsvps = <EventRsvp>[];
  final readyMarks = <ReadyMark>[];
  final ranges = <SharedRange>[];

  final leagues = <String, ChoirLeague>{};
  final weeks = <PracticeWeek>[];

  /// Works, the change counter and the guards around sent takes: off until
  /// the server is migrated (20261222120100_choir_works.sql).
  var migrated = false;
  final works = <Work>[];
  var _version = 0;
  String? _seen;

  /// Counts up whenever anything of the choir is different.
  int versionOf(String choirId) {
    final now = jsonEncode([
      for (final m in server.members)
        if (m.choirId == choirId) m.toJson(),
      for (final l in <List<Object>>[
        [for (final x in references) x.toJson()],
        [for (final x in resources) x.toJson()],
        [for (final x in assignments) x.toJson()],
        [for (final x in submissions) x.toJson()],
        [for (final x in events) x.toJson()],
        [for (final x in rsvps) x.toJson()],
        [for (final x in readyMarks) x.toJson()],
        [for (final x in ranges) x.toJson()],
        [for (final x in weeks) x.toJson()],
        [for (final x in works) x.toJson()],
        [for (final x in leagues.values) x.toJson()],
      ])
        l,
    ]);
    if (now != _seen) {
      _seen = now;
      _version++;
    }
    return _version;
  }

  /// choir/member → when the range was last shared (one per 20 hours).
  final rangeSharedAt = <String, DateTime>{};

  /// media id → (choir, kind, owner).
  final media = <String, (String, RemoteMediaKind, String)>{};
  final _random = Random(7);

  String newMediaId(String ext) {
    final b = StringBuffer();
    for (var i = 0; i < 32; i++) {
      b.write(_random.nextInt(16).toRadixString(16));
    }
    return '$b.$ext';
  }
}

class FakeChoirRemote implements ChoirRemote {
  FakeChoirRemote(this.work, this.backend);
  final FakeWorkServer work;
  final FakeChoirBackend backend;

  /// Refuses assignments once this many more went through.
  int? failAssignmentAfter;

  FakeChoirServer get _server => work.server;

  /// Where each upload asked to go: (kind, work, shelf, part, label).
  final uploads = <(RemoteMediaKind, String?, String?, String?, String)>[];

  @override
  String? get userId => backend.userId;

  Never _deny([String m = 'not allowed']) =>
      throw ChoirBackendException.fromMessage(m);

  ChoirMember _me(String choirId) => _server.member(choirId, userId) ?? _deny();

  ChoirAccess _access(String choirId) => ChoirAccess([
    for (final m in _server.members)
      if (m.choirId == choirId) m,
  ]);

  void _needDrive(String choirId) {
    if (!_server.drives.containsKey(choirId)) {
      throw const ChoirBackendException(BackendProblem.driveMissing);
    }
  }

  /// Reads so far, and what to do before answering one (a slow or broken
  /// network).
  var pulls = 0;
  Future<void> Function()? beforePull, afterPull;

  @override
  Future<OnlineSnapshot> pull(String choirId) async {
    pulls++;
    await beforePull?.call();
    final snap = _snapshot(choirId);
    await afterPull?.call();
    return snap;
  }

  var versionAsks = 0;
  @override
  Future<int?> version(String choirId) async {
    versionAsks++;
    await beforePull?.call();
    return work.migrated && _server.member(choirId, userId) != null
        ? work.versionOf(choirId)
        : null;
  }

  @override
  Future<void> putWork(Work w) async {
    _conductor(w.choirId);
    if (!work.migrated) _deny('invalid input value for enum item_kind');
    if (w.midiIds.any((id) => !work.references.any((r) => r.id == id))) {
      _deny('unknown reference');
    }
    final old = work.works.where((x) => x.id == w.id).firstOrNull;
    if (old != null && old.folder != w.folder) _deny('work folder is fixed');
    work.works
      ..removeWhere((x) => x.id == w.id)
      ..add(w);
  }

  @override
  Future<void> deleteWork(Work w) async {
    _conductor(w.choirId);
    if (work.assignments.any((a) => a.pieces.any((p) => p.workId == w.id))) {
      _deny('work is in use');
    }
    work.works.removeWhere((x) => x.id == w.id);
  }

  OnlineSnapshot _snapshot(String choirId) {
    final me = _me(choirId);
    final access = _access(choirId);
    return OnlineSnapshot(
      version: work.migrated ? work.versionOf(choirId) : null,
      works: [
        for (final w in work.works)
          if (w.choirId == choirId) w,
      ],
      choir: _server.choirs.firstWhere((c) => c.id == choirId),
      members: [
        for (final m in _server.members)
          if (m.choirId == choirId) m,
      ],
      references: [
        for (final r in work.references)
          if (r.choirId == choirId) r,
      ],
      resources: [
        for (final r in work.resources)
          if (r.choirId == choirId) r,
      ],
      assignments: [
        for (final a in work.assignments)
          if (a.choirId == choirId) a,
      ],
      submissions: [
        for (final s in work.submissions)
          if (s.choirId == choirId && access.canSeeStatus(me, s))
            access.canReadFeedback(me, s)
                ? s
                : Submission.fromJson({...s.toJson(), 'feedback': const []}),
      ],
      events: [
        for (final e in work.events)
          if (e.choirId == choirId && access.canSeeEvent(me, e)) e,
      ],
      rsvps: [
        for (final r in work.rsvps)
          if (r.choirId == choirId && access.canSeeRsvp(me, r)) r,
      ],
      readyMarks: [
        for (final r in work.readyMarks)
          if (r.choirId == choirId && access.canSeeReady(me, r)) r,
      ],
      ranges: [
        for (final r in work.ranges)
          if (r.choirId == choirId &&
              access.canSeeRange(
                me,
                r,
                viewerShared: work.ranges.any(
                  (o) => o.choirId == choirId && o.memberId == me.userId,
                ),
              ))
            r,
      ],
      league: work.leagues[choirId],
      weeks: [
        for (final w in work.weeks)
          if (w.choirId == choirId &&
              access.canSeeWeek(
                me,
                w,
                viewerReported: work.weeks.any(
                  (o) => o.choirId == choirId && o.memberId == me.userId,
                ),
              ))
            w,
      ],
    );
  }

  @override
  Future<void> putEvent(ChoirEvent event) async {
    _conductor(event.choirId);
    work.events
      ..removeWhere((e) => e.id == event.id)
      ..add(event);
  }

  @override
  Future<void> deleteEvent(ChoirEvent event) async {
    _conductor(event.choirId);
    work.events.removeWhere((e) => e.id == event.id);
    work.rsvps.removeWhere((r) => r.eventId == event.id);
  }

  @override
  Future<void> setRsvp(
    ChoirEvent event,
    RsvpAnswer? answer, {
    String note = '',
  }) async {
    final me = _me(event.choirId);
    if (!work.events.any((e) => e.id == event.id)) _deny('no such event');
    work.rsvps.removeWhere(
      (r) => r.eventId == event.id && r.memberId == me.userId,
    );
    if (answer == null) return;
    work.rsvps.add(
      EventRsvp(
        choirId: event.choirId,
        eventId: event.id,
        memberId: me.userId,
        answer: answer,
        updatedAt: _server.now,
        note: note.trim(),
      ),
    );
  }

  @override
  Future<void> shareRange(SharedRange result) async {
    final me = _me(result.choirId);
    if (!_access(result.choirId).canShareRange(result.choirId, me)) {
      _deny('only a singer shares a range');
    }
    if (result.memberId != me.userId) _deny('not your result');
    if (result.measuredAt.isAfter(
      _server.now.add(const Duration(minutes: 5)),
    )) {
      _deny('measured in the future');
    }
    final key = '${result.choirId}/${me.userId}';
    final last = work.rangeSharedAt[key];
    final mine = work.ranges.any(
      (r) => r.choirId == result.choirId && r.memberId == me.userId,
    );
    if (mine &&
        last != null &&
        last.isAfter(_server.now.subtract(const Duration(hours: 20)))) {
      _deny('once a day');
    }
    work.rangeSharedAt[key] = _server.now;
    work.ranges
      ..removeWhere(
        (r) => r.choirId == result.choirId && r.memberId == me.userId,
      )
      ..add(result);
  }

  @override
  Future<void> setLeague(ChoirLeague league) async {
    final me = _me(league.choirId);
    if (!_access(league.choirId).canSetLeague(league.choirId, me)) {
      _deny('only the conductor edits');
    }
    work.leagues[league.choirId] = league;
  }

  @override
  Future<void> reportWeek(PracticeWeek week) async {
    final me = _me(week.choirId);
    if (!_access(week.choirId).canReportWeek(week.choirId, me)) {
      _deny('only a singer with a part reports');
    }
    if (week.memberId != me.userId) _deny('not your week');
    if (work.leagues[week.choirId]?.enabled != true) _deny('league is off');
    final today = DateTime.utc(
      _server.now.year,
      _server.now.month,
      _server.now.day,
    );
    if (week.weekStart.isAfter(today) ||
        week.weekStart.isBefore(today.subtract(const Duration(days: 13)))) {
      _deny('not this week');
    }
    work.weeks
      ..removeWhere(
        (w) =>
            w.choirId == week.choirId &&
            w.memberId == me.userId &&
            w.weekStart == week.weekStart,
      )
      ..add(week);
  }

  @override
  Future<void> leaveLeague(String choirId) async {
    final me = _me(choirId);
    work.weeks.removeWhere(
      (w) => w.choirId == choirId && w.memberId == me.userId,
    );
  }

  @override
  Future<void> unshareRange(String choirId) async {
    final me = _me(choirId);
    work.ranges.removeWhere(
      (r) => r.choirId == choirId && r.memberId == me.userId,
    );
  }

  @override
  Future<void> setReady(
    String choirId,
    String assignmentId,
    String pieceId, {
    required bool ready,
  }) async {
    final me = _me(choirId);
    if (!_access(choirId).canMarkReady(choirId, me)) {
      _deny('only a singer with a part marks ready');
    }
    final known = work.assignments.any(
      (a) =>
          a.choirId == choirId &&
          a.id == assignmentId &&
          a.pieces.any((p) => p.id == pieceId),
    );
    if (!known) _deny('no such piece');
    work.readyMarks.removeWhere(
      (r) =>
          r.assignmentId == assignmentId &&
          r.pieceId == pieceId &&
          r.memberId == me.userId,
    );
    if (!ready) return;
    work.readyMarks.add(
      ReadyMark(
        choirId: choirId,
        assignmentId: assignmentId,
        pieceId: pieceId,
        memberId: me.userId,
        part: me.part!,
        markedAt: _server.now,
      ),
    );
  }

  @override
  Future<String> upload(
    String choirId,
    RemoteMediaKind kind,
    File file, {
    String label = '',
    String? work,
    String? shelf,
    String? part,
  }) async {
    uploads.add((kind, work, shelf, part, label));
    final me = _me(choirId);
    final ok = switch (kind) {
      RemoteMediaKind.repertoire => me.isConductor,
      RemoteMediaKind.take => me.isSinger && me.part != null,
      RemoteMediaKind.voiceNote => me.isConductor || me.leadsPart,
    };
    if (!ok) _deny();
    _needDrive(choirId);
    final ext = file.path.split('.').last;
    final id = this.work.newMediaId(ext);
    await file.copy('${this.work.dir.path}/$id');
    this.work.media[id] = (choirId, kind, me.userId);
    return id;
  }

  @override
  Future<void> download(String mediaId, File to) async {
    final m = work.media[mediaId] ?? _deny('no such file');
    final me = _me(m.$1);
    final access = _access(m.$1);
    final ok =
        m.$3 == me.userId ||
        switch (m.$2) {
          RemoteMediaKind.repertoire => true,
          RemoteMediaKind.take => work.submissions.any(
            (s) => s.recordingId == mediaId && access.canListen(me, s),
          ),
          RemoteMediaKind.voiceNote => work.submissions.any(
            (s) =>
                s.feedback.any((f) => f.voiceNoteId == mediaId) &&
                access.canReadFeedback(me, s),
          ),
        };
    if (!ok) _deny('no such file');
    await File('${work.dir.path}/$mediaId').copy(to.path);
  }

  void _conductor(String choirId) {
    if (!_me(choirId).isConductor) _deny('only the conductor edits');
  }

  @override
  Future<void> putReference(ReferenceAsset asset) async {
    _conductor(asset.choirId);
    work.references
      ..removeWhere((r) => r.id == asset.id)
      ..add(asset);
  }

  @override
  Future<void> putResource(ChoirResource resource) async {
    _conductor(resource.choirId);
    work.resources
      ..removeWhere((r) => r.id == resource.id)
      ..add(resource);
  }

  @override
  Future<void> deleteResource(ChoirResource resource) async {
    _conductor(resource.choirId);
    work.resources.removeWhere((r) => r.id == resource.id);
  }

  @override
  Future<void> putAssignment(Assignment assignment) async {
    _conductor(assignment.choirId);
    if (failAssignmentAfter case final left?) {
      if (left == 0) _deny('unknown reference');
      failAssignmentAfter = left - 1;
    }
    for (final p in assignment.pieces) {
      final ref = p.midiReferenceId;
      if (ref != null && !work.references.any((r) => r.id == ref)) {
        _deny('unknown reference');
      }
      if (work.migrated &&
          p.workId != null &&
          !work.works.any((w) => w.id == p.workId)) {
        _deny('unknown work');
      }
    }
    final old = work.assignments
        .where((a) => a.id == assignment.id)
        .firstOrNull;
    if (work.migrated &&
        old != null &&
        assignmentEditProblems(
          before: old,
          after: assignment,
          sent: work.submissions.where((s) => s.assignmentId == old.id),
        ).isNotEmpty) {
      _deny('assignment has takes');
    }
    work.assignments
      ..removeWhere((a) => a.id == assignment.id)
      ..add(assignment);
  }

  @override
  Future<void> deleteAssignment(Assignment assignment) async {
    _conductor(assignment.choirId);
    if (work.migrated &&
        work.submissions.any((s) => s.assignmentId == assignment.id)) {
      _deny('assignment has takes');
    }
    work.assignments.removeWhere((a) => a.id == assignment.id);
    work.readyMarks.removeWhere((r) => r.assignmentId == assignment.id);
  }

  @override
  Future<void> submitTake(Submission take) async {
    final me = _me(take.choirId);
    final file = work.media[take.recordingId];
    if (!me.isSinger ||
        file == null ||
        file.$3 != me.userId ||
        file.$2 != RemoteMediaKind.take) {
      _deny('take needs a recording');
    }
    final assignment = work.assignments.firstWhere(
      (a) => a.id == take.assignmentId,
    );
    if (work.migrated && assignment.isClosed) _deny('assignment is closed');
    final at = work.submissions.indexWhere(
      (s) =>
          s.assignmentId == take.assignmentId &&
          s.pieceId == take.pieceId &&
          s.memberId == me.userId,
    );
    var base = at < 0
        ? Submission.start(
            id: 'sub-${work.submissions.length + 1}',
            assignment: assignment,
            pieceId: take.pieceId,
            member: me,
          )
        : work.submissions[at];
    if (base.status == SubmissionStatus.revisionRequested) {
      base = base.retake();
    } else if (base.status != SubmissionStatus.draft) {
      _deny('take already sent');
    }
    final sent = base
        .attachRecording(
          assignment: assignment,
          recordingId: take.recordingId!,
          durationMs: take.durationMs!,
          kind: take.takeKind!,
        )
        .submit(_server.now);
    if (at < 0) {
      work.submissions.add(sent);
    } else {
      work.submissions[at] = sent;
    }
  }

  int _index(Submission s) {
    final i = work.submissions.indexWhere((x) => x.id == s.id);
    if (i < 0) _deny('no such take');
    return i;
  }

  @override
  Future<void> markListened(Submission s) async {
    final i = _index(s);
    work.submissions[i] = work.submissions[i].markListened(
      _me(s.choirId),
      _server.now,
    );
  }

  @override
  Future<void> leaderDecide(
    Submission s, {
    required bool forward,
    Feedback? note,
  }) async {
    final i = _index(s);
    final me = _me(s.choirId);
    final current = work.submissions[i];
    work.submissions[i] = forward
        ? current.forward(
            leader: me,
            now: _server.now,
            text: note?.text ?? '',
            tags: note?.tags ?? const [],
            marks: note?.marks ?? const [],
            voiceNoteId: note?.voiceNoteId,
          )
        : current.requestRetake(
            leader: me,
            now: _server.now,
            text: note?.text ?? '',
            tags: note?.tags ?? const [],
            marks: note?.marks ?? const [],
            voiceNoteId: note?.voiceNoteId,
          );
  }

  @override
  Future<void> conductorReview(
    Submission s, {
    required bool accept,
    required Feedback note,
  }) async {
    final i = _index(s);
    final me = _me(s.choirId);
    final current = work.submissions[i];
    if (!_access(s.choirId).canConductorReview(me, current)) _deny();
    work.submissions[i] = current.review(
      conductor: me,
      outcome: accept
          ? ReviewOutcome.accepted
          : ReviewOutcome.revisionRequested,
      now: _server.now,
      text: note.text,
      tags: note.tags,
      marks: note.marks,
      voiceNoteId: note.voiceNoteId,
    );
  }
}
