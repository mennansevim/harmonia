import 'dart:io';
import 'dart:math';

import 'package:flutter/foundation.dart';
import 'package:path_provider/path_provider.dart';

import '../../infrastructure/storage/json_file_store.dart';
import '../audio/audio_codec.dart';
import '../domain/assignment.dart';
import '../domain/assignment_edit.dart';
import '../domain/choir.dart';
import '../domain/choir_access.dart';
import '../domain/event.dart';
import '../domain/choir_json.dart' show writeTime;
import '../domain/festival.dart';
import '../domain/league.dart';
import '../domain/range_result.dart';
import '../domain/part_ladder.dart';
import '../domain/resource.dart';
import '../domain/submission.dart';
import '../domain/work.dart';
import 'choir_remote.dart';
import 'choir_sync.dart';
import 'work_repo.dart';

abstract interface class ChoirPersistence {
  Future<Map<String, Object?>?> read();
  Future<void> write(Map<String, Object?> document);
  Future<void> delete();
}

class FileChoirPersistence implements ChoirPersistence {
  final _store = JsonFileStore(
    getApplicationSupportDirectory,
    'choir',
    maxBytes: 8 << 20,
  );
  @override
  Future<Map<String, Object?>?> read() => _store.read();
  @override
  Future<void> write(Map<String, Object?> document) => _store.write(document);
  @override
  Future<void> delete() => _store.delete();
}

class MemoryChoirPersistence implements ChoirPersistence {
  Map<String, Object?>? document;
  @override
  Future<Map<String, Object?>?> read() async => document;
  @override
  Future<void> write(Map<String, Object?> document) async =>
      this.document = document;
  @override
  Future<void> delete() async => document = null;
}

/// Media ids are the file names, so a bundle's id is checked against this
/// before it ever touches a path.
final mediaIdPattern = RegExp(r'^[a-f0-9]{16,64}\.[a-z0-9]{1,5}$');

/// Choir data for the screens. Choirs made here or joined by package live on
/// the device (ADR-036). Online choirs (ADR-041, [onlineChoirIds]) are a
/// cached mirror of the server: changes go to [remote] first, then the
/// mirror is pulled again; files are fetched on first use ([ensureMedia]).
class ChoirStore extends ChangeNotifier {
  ChoirStore({
    required this.persistence,
    required this.mediaRoot,
    DateTime Function()? clock,
    Random? random,
  }) : _clock = clock ?? DateTime.now,
       _random = random ?? Random.secure();

  static const schema = 1;

  final ChoirPersistence persistence;
  final Future<Directory> Function() mediaRoot;
  final DateTime Function() _clock;
  final Random _random;

  DateTime get now => _clock();

  bool loaded = false;
  String? loadError;
  late String myId;
  String? myName;

  /// The singer agreed to their voice being recorded and shared with the
  /// conductor (asked once, before the first recording).
  bool recordingConsent = false;

  final choirs = <Choir>[];
  final members = <ChoirMember>[];
  final references = <ReferenceAsset>[];
  final assignments = <Assignment>[];
  final submissions = <Submission>[];
  final resources = <ChoirResource>[];
  final events = <ChoirEvent>[];

  /// The repertoire; read and changed through [workRepo].
  final works = <Work>[];
  late final workRepo = WorkRepo(this);

  /// Online choirs whose server keeps works (KORO-REF-01 F2).
  final workServers = <String>{};

  /// My answers; in an online choir the conductor also holds everyone's.
  final rsvps = <EventRsvp>[];
  final readyMarks = <ReadyMark>[];

  /// Range results shared with my choirs (mine and those I may see).
  final ranges = <SharedRange>[];

  /// The weekly league of each choir that has one, and the reports I see.
  final leagues = <String, ChoirLeague>{};

  /// Festivals whose deadline I asked to be reminded of: id → name and the
  /// last day to apply (UTC date). Device only.
  final watchedFestivals = <String, ({String name, DateTime applyBy})>{};
  final weeks = <PracticeWeek>[];

  /// The furthest [PartStep] I reached per piece (`assignment/piece`, and
  /// [passageKey] for a piece of a work → step index). Stays on this device: a practice trace, not a result.
  final ladder = <String, int>{};

  /// The choir server, once the person signed in (ADR-041).
  ChoirRemote? remote;

  /// Shrinks a WAV before it goes to the choir's Drive. Null sends it as is.
  AudioCodec? codec;

  /// Choirs whose rows mirror the server.
  final onlineChoirIds = <String>{};

  /// When each online choir was last read from the server.
  final syncedAt = <String, DateTime>{};

  /// Decides when the mirror is read again, and merges what comes back.
  late final sync = ChoirSync(this);

  /// Counts saves: a server answer asked for before a save is out of date.
  int get revision => _revision;
  var _revision = 0;

  bool isOnline(String choirId) =>
      remote != null && onlineChoirIds.contains(choirId);

  /// Who "I" am in [choirId]: the account on the server, this device's id
  /// elsewhere.
  String meId(String choirId) =>
      isOnline(choirId) ? (remote!.userId ?? myId) : myId;

  /// [memberId] is me, by this device's id or by my account.
  bool isMine(String memberId) =>
      memberId == myId ||
      (remote?.userId != null && memberId == remote!.userId);

  String newHex() {
    final buffer = StringBuffer();
    for (var i = 0; i < 16; i++) {
      buffer.write(_random.nextInt(256).toRadixString(16).padLeft(2, '0'));
    }
    return buffer.toString();
  }

  Future<void> load() async {
    try {
      final doc = await persistence.read();
      if (doc == null) {
        myId = newHex();
      } else {
        _restore(doc);
      }
    } on FormatException catch (e) {
      // Never wipe unreadable data: the screen says so and writes nothing.
      myId = newHex();
      loadError = e.message;
    }
    loaded = true;
    notifyListeners();
  }

  void _restore(Map<String, Object?> doc) {
    if (doc['schema'] != schema) {
      throw const FormatException('Unknown choir schema');
    }
    myId = doc['myId'] as String;
    myName = doc['myName'] as String?;
    recordingConsent = doc['recordingConsent'] == true;
    Iterable<Map<String, Object?>> rows(String key) =>
        (doc[key] as List<Object?>).cast<Map<String, Object?>>();
    choirs.addAll(rows('choirs').map(Choir.fromJson));
    members.addAll(rows('members').map(ChoirMember.fromJson));
    references.addAll(rows('references').map(ReferenceAsset.fromJson));
    assignments.addAll(rows('assignments').map(Assignment.fromJson));
    submissions.addAll(rows('submissions').map(Submission.fromJson));
    resources.addAll(rows('resources').map(ChoirResource.fromJson));
    // Written since the calendar; older files have none of these.
    Iterable<Map<String, Object?>> late(String key) =>
        ((doc[key] as List<Object?>?) ?? const []).cast<Map<String, Object?>>();
    events.addAll(late('events').map(ChoirEvent.fromJson));
    rsvps.addAll(late('rsvps').map(EventRsvp.fromJson));
    readyMarks.addAll(late('readyMarks').map(ReadyMark.fromJson));
    ranges.addAll(late('ranges').map(SharedRange.fromJson));
    for (final l in late('leagues').map(ChoirLeague.fromJson)) {
      leagues[l.choirId] = l;
    }
    weeks.addAll(late('weeks').map(PracticeWeek.fromJson));
    works.addAll(late('works').map(Work.fromJson));
    workServers.addAll(
      ((doc['workServers'] as List<Object?>?) ?? const []).cast<String>(),
    );
    for (final f in late('watchedFestivals')) {
      final id = f['id'], name = f['name'], by = f['applyBy'];
      if (id is String && name is String && by is String) {
        final d = DateTime.tryParse(by);
        if (d != null) {
          watchedFestivals[id] = (
            name: name,
            applyBy: DateTime.utc(d.year, d.month, d.day),
          );
        }
      }
    }
    final steps = doc['ladder'];
    if (steps is Map) {
      for (final e in steps.entries) {
        final v = e.value;
        if (e.key is String && v is int && v >= 0) {
          ladder[e.key as String] = v.clamp(0, PartStep.values.length - 1);
        }
      }
    }
    onlineChoirIds.addAll(
      ((doc['online'] as List<Object?>?) ?? const []).cast<String>(),
    );
    final synced = doc['syncedAt'];
    if (synced is Map) {
      for (final e in synced.entries) {
        final at = DateTime.tryParse('${e.value}');
        if (e.key is String && at != null) syncedAt[e.key as String] = at;
      }
    }
  }

  Map<String, Object?> _toJson() => {
    'schema': schema,
    'myId': myId,
    'myName': myName,
    'recordingConsent': recordingConsent,
    'choirs': [for (final c in choirs) c.toJson()],
    'members': [for (final m in members) m.toJson()],
    'references': [for (final r in references) r.toJson()],
    'assignments': [for (final a in assignments) a.toJson()],
    'submissions': [for (final s in submissions) s.toJson()],
    'resources': [for (final r in resources) r.toJson()],
    'events': [for (final e in events) e.toJson()],
    'rsvps': [for (final r in rsvps) r.toJson()],
    'readyMarks': [for (final r in readyMarks) r.toJson()],
    'ranges': [for (final r in ranges) r.toJson()],
    'leagues': [for (final l in leagues.values) l.toJson()],
    'weeks': [for (final w in weeks) w.toJson()],
    'works': [for (final w in works) w.toJson()],
    'workServers': workServers.toList(),
    'watchedFestivals': [
      for (final e in watchedFestivals.entries)
        {
          'id': e.key,
          'name': e.value.name,
          'applyBy': writeTime(e.value.applyBy),
        },
    ],
    'ladder': ladder,
    'online': onlineChoirIds.toList(),
    'syncedAt': {for (final e in syncedAt.entries) e.key: writeTime(e.value)},
  };

  Future<void> save() async {
    _revision++;
    if (loadError != null) return;
    await persistence.write(_toJson());
    notifyListeners();
  }

  /// Redraws the screens after a change that is not stored (sync state).
  void touch() => notifyListeners();

  // Queries

  Choir? choir(String id) => choirs.where((c) => c.id == id).firstOrNull;
  bool isConductor(Choir c) => c.conductorId == meId(c.id);

  ChoirMember? meIn(String choirId) => members
      .where((m) => m.choirId == choirId && m.userId == meId(choirId))
      .firstOrNull;

  /// The rules of who hears and decides what (CHOIR-B).
  ChoirAccess accessIn(String choirId) => ChoirAccess([
    for (final m in members)
      if (m.choirId == choirId) m,
  ]);

  /// [s]'s recording may be played by me.
  bool canListen(Submission s) {
    final me = meIn(s.choirId);
    return me != null && accessIn(s.choirId).canListen(me, s);
  }

  /// I lead [s]'s part and it waits for me.
  bool leadsReview(Submission s) {
    final me = meIn(s.choirId);
    return me != null && accessIn(s.choirId).canLeaderAct(me, s);
  }

  /// I may close [s] now, as conductor or as its part's leader.
  bool canDecide(Submission s) {
    final me = meIn(s.choirId);
    if (me == null) return false;
    final access = accessIn(s.choirId);
    return access.canConductorReview(me, s) || access.canLeaderAct(me, s);
  }

  /// Sent takes of my part by others, newest first: what I may hear.
  List<Submission> partTakes(String assignmentId, String pieceId) =>
      submissions
          .where(
            (s) =>
                s.assignmentId == assignmentId &&
                s.pieceId == pieceId &&
                !isMine(s.memberId) &&
                s.status != SubmissionStatus.draft &&
                canListen(s),
          )
          .toList()
        ..sort((a, b) => b.submittedAt!.compareTo(a.submittedAt!));

  List<ChoirMember> singersOf(String choirId) =>
      members.where((m) => m.choirId == choirId && m.isSinger).toList()
        ..sort((a, b) {
          final byPart = (a.part?.index ?? 9) - (b.part?.index ?? 9);
          return byPart != 0 ? byPart : a.displayName.compareTo(b.displayName);
        });

  ReferenceAsset? reference(String id) =>
      references.where((r) => r.id == id).firstOrNull;

  /// Soonest due first; those with no due date last.
  List<Assignment> assignmentsOf(String choirId) =>
      assignments.where((a) => a.choirId == choirId).toList()..sort((a, b) {
        if (a.dueAt == null || b.dueAt == null) {
          return a.dueAt == b.dueAt
              ? b.createdAt.compareTo(a.createdAt)
              : a.dueAt == null
              ? 1
              : -1;
        }
        return a.dueAt!.compareTo(b.dueAt!);
      });

  List<ChoirResource> resourcesOf(String choirId) =>
      resources.where((r) => r.choirId == choirId).toList()
        ..sort((a, b) => b.createdAt.compareTo(a.createdAt));

  Submission? mySubmission(String assignmentId, String pieceId) => submissions
      .where(
        (s) =>
            s.assignmentId == assignmentId &&
            s.pieceId == pieceId &&
            isMine(s.memberId),
      )
      .firstOrNull;

  List<Submission> submissionsOf(String assignmentId) => submissions
      .where(
        (s) =>
            s.assignmentId == assignmentId &&
            s.status != SubmissionStatus.draft,
      )
      .toList();

  /// Takes waiting for my decision, oldest first: the conductor's (only
  /// those that reached them), or a section leader's part.
  List<Submission> reviewQueue(String choirId) =>
      submissions.where((s) => s.choirId == choirId && canDecide(s)).toList()
        ..sort((a, b) => a.submittedAt!.compareTo(b.submittedAt!));

  /// A singer's work still to send, soonest due first, for the Today card.
  (Choir, Assignment)? nextDue() {
    (Choir, Assignment)? best;
    for (final choir in choirs) {
      final me = meIn(choir.id);
      if (me == null || !me.isSinger || me.part == null) continue;
      for (final a in assignmentsOf(choir.id)) {
        if (a.isClosed) continue;
        if (a.dueAt == null || !a.includes(me.part!) || a.isLate(now)) continue;
        final open = a.pieces.any((p) {
          final s = mySubmission(a.id, p.id);
          return s == null ||
              s.status == SubmissionStatus.draft ||
              s.status == SubmissionStatus.revisionRequested;
        });
        if (!open) continue;
        if (best == null || a.dueAt!.isBefore(best.$2.dueAt!)) {
          best = (choir, a);
        }
      }
    }
    return best;
  }

  // Calendar

  /// Soonest first.
  List<ChoirEvent> eventsOf(String choirId) =>
      events.where((e) => e.choirId == choirId).toList()
        ..sort((a, b) => a.startsAt.compareTo(b.startsAt));

  ChoirEvent? event(String id) => events.where((e) => e.id == id).firstOrNull;

  /// The next rehearsal or concert of any of my choirs within [within].
  (Choir, ChoirEvent)? nextEvent({Duration within = const Duration(days: 7)}) {
    (Choir, ChoirEvent)? best;
    final limit = now.add(within);
    for (final choir in choirs) {
      if (meIn(choir.id) == null) continue;
      for (final e in eventsOf(choir.id)) {
        if (!e.isUpcoming(now) || e.startsAt.isAfter(limit)) continue;
        if (best == null || e.startsAt.isBefore(best.$2.startsAt)) {
          best = (choir, e);
        }
      }
    }
    return best;
  }

  EventRsvp? myRsvp(ChoirEvent e) => rsvps
      .where((r) => r.eventId == e.id && r.memberId == meId(e.choirId))
      .firstOrNull;

  /// The answers I may read: all of them as conductor, mine otherwise.
  List<EventRsvp> rsvpsOf(ChoirEvent e) {
    final me = meIn(e.choirId);
    if (me == null) return const [];
    final access = accessIn(e.choirId);
    return [
      for (final r in rsvps)
        if (r.eventId == e.id && access.canSeeRsvp(me, r)) r,
    ];
  }

  Future<void> saveEvent(ChoirEvent e) async {
    final me = meIn(e.choirId);
    if (me == null || !accessIn(e.choirId).canEditEvents(e.choirId, me)) {
      throw StateError('Only the conductor edits the calendar');
    }
    if (isOnline(e.choirId)) await remote!.putEvent(e);
    events
      ..removeWhere((x) => x.id == e.id)
      ..add(e);
    await save();
  }

  Future<void> removeEvent(ChoirEvent e) async {
    final me = meIn(e.choirId);
    if (me == null || !accessIn(e.choirId).canEditEvents(e.choirId, me)) {
      throw StateError('Only the conductor edits the calendar');
    }
    if (isOnline(e.choirId)) await remote!.deleteEvent(e);
    events.removeWhere((x) => x.id == e.id);
    rsvps.removeWhere((r) => r.eventId == e.id);
    await save();
  }

  /// My answer to [e]; null takes it back. In a choir that lives on this
  /// device the answer stays here: there is no server to carry it.
  Future<void> answerEvent(
    ChoirEvent e,
    RsvpAnswer? answer, {
    String note = '',
  }) async {
    final me = meIn(e.choirId);
    if (me == null) return;
    if (isOnline(e.choirId)) await remote!.setRsvp(e, answer, note: note);
    rsvps.removeWhere((r) => r.eventId == e.id && r.memberId == me.userId);
    if (answer != null) {
      rsvps.add(
        EventRsvp(
          choirId: e.choirId,
          eventId: e.id,
          memberId: me.userId,
          answer: answer,
          updatedAt: now.toUtc(),
          note: note.trim(),
        ),
      );
    }
    await save();
  }

  // Part ladder and "ready"

  static String _ladderKey(String assignmentId, String pieceId) =>
      '$assignmentId/$pieceId';

  AssignmentPiece? _piece(String assignmentId, String pieceId) => assignments
      .where((a) => a.id == assignmentId)
      .firstOrNull
      ?.piece(pieceId);

  /// The furthest step I practised of this piece, or null. For a passage of
  /// a work it counts wherever that passage was given, also before the
  /// conductor made the work.
  PartStep? ladderStep(String assignmentId, String pieceId) {
    var best = ladder[_ladderKey(assignmentId, pieceId)] ?? -1;
    final piece = _piece(assignmentId, pieceId);
    final passage = piece == null ? null : passageKey(piece);
    if (passage != null) {
      best = max(best, ladder[passage] ?? -1);
      for (final a in assignments) {
        for (final p in a.pieces) {
          if (passageKey(p) == passage) {
            best = max(best, ladder[_ladderKey(a.id, p.id)] ?? -1);
          }
        }
      }
    }
    return best < 0 ? null : PartStep.values[best];
  }

  /// Remembers that I practised [step]; never moves backwards.
  Future<void> reachStep(
    String assignmentId,
    String pieceId,
    PartStep step,
  ) async {
    final piece = _piece(assignmentId, pieceId);
    var moved = false;
    for (final key in [
      _ladderKey(assignmentId, pieceId),
      if (piece != null) ?passageKey(piece),
    ]) {
      if ((ladder[key] ?? -1) >= step.index) continue;
      ladder[key] = step.index;
      moved = true;
    }
    if (moved) await save();
  }

  bool isReady(String assignmentId, String pieceId) {
    final choirId = assignments
        .where((a) => a.id == assignmentId)
        .firstOrNull
        ?.choirId;
    if (choirId == null) return false;
    final me = meId(choirId);
    return readyMarks.any(
      (r) =>
          r.assignmentId == assignmentId &&
          r.pieceId == pieceId &&
          r.memberId == me,
    );
  }

  /// "I can hold my part alone": my own word, shown to the choir as such.
  Future<void> setReady(
    Assignment assignment,
    String pieceId, {
    required bool ready,
  }) async {
    final choirId = assignment.choirId;
    final me = meIn(choirId);
    if (me == null || !accessIn(choirId).canMarkReady(choirId, me)) return;
    if (isOnline(choirId)) {
      await remote!.setReady(choirId, assignment.id, pieceId, ready: ready);
    }
    readyMarks.removeWhere(
      (r) =>
          r.assignmentId == assignment.id &&
          r.pieceId == pieceId &&
          r.memberId == me.userId,
    );
    if (ready) {
      readyMarks.add(
        ReadyMark(
          choirId: choirId,
          assignmentId: assignment.id,
          pieceId: pieceId,
          memberId: me.userId,
          part: me.part!,
          markedAt: now.toUtc(),
        ),
      );
    }
    await save();
  }

  /// How many current singers of [part] marked this piece ready.
  int readyIn(Assignment assignment, String pieceId, ChoirPart part) =>
      readyCount(
        assignmentId: assignment.id,
        pieceId: pieceId,
        part: part,
        members: [
          for (final m in members)
            if (m.choirId == assignment.choirId) m,
        ],
        marks: readyMarks,
      );

  // Range board (STRAT-03 Faz 3.3)

  /// Choirs where I may share a range result: those I sing in.
  List<Choir> rangeChoirs() => [
    for (final c in choirs)
      if (meIn(c.id) case final me? when accessIn(c.id).canShareRange(c.id, me))
        c,
  ];

  /// My shared result in [choirId], if any.
  SharedRange? myRange(String choirId) => ranges
      .where((r) => r.choirId == choirId && r.memberId == meId(choirId))
      .firstOrNull;

  /// Shares my microphone range test with [choirId]; replaces an earlier
  /// one. A device choir keeps it here only (nobody else can see it).
  Future<void> shareRange(
    String choirId, {
    required int lowMidi,
    required int highMidi,
    required int matchScore,
    required String modelVersion,
    required DateTime measuredAt,
  }) async {
    final me = meIn(choirId);
    if (me == null || !accessIn(choirId).canShareRange(choirId, me)) return;
    final result = SharedRange(
      choirId: choirId,
      memberId: me.userId,
      lowMidi: lowMidi,
      highMidi: highMidi,
      matchScore: matchScore,
      modelVersion: modelVersion,
      measuredAt: measuredAt.toUtc(),
    );
    if (isOnline(choirId)) {
      await remote!.shareRange(result);
      // Sharing opens the others' results: read them now.
      await syncOnline(choirId);
      return;
    }
    ranges
      ..removeWhere((r) => r.choirId == choirId && r.memberId == me.userId)
      ..add(result);
    await save();
  }

  /// Takes my result off [choirId]'s board.
  Future<void> unshareRange(String choirId) async {
    if (isOnline(choirId)) {
      await remote!.unshareRange(choirId);
      await syncOnline(choirId);
      return;
    }
    ranges.removeWhere(
      (r) => r.choirId == choirId && r.memberId == meId(choirId),
    );
    await save();
  }

  /// The board as I may see it: the conductor everyone's, a singer the
  /// others' only once their own is shared.
  List<RangeStanding> rangeBoardOf(
    String choirId, {
    required String modelVersion,
    RangeSort sort = RangeSort.match,
    ChoirPart? part,
  }) {
    final me = meIn(choirId);
    if (me == null) return const [];
    final access = accessIn(choirId);
    final shared = myRange(choirId) != null;
    return rangeBoard(
      results: [
        for (final r in ranges)
          if (r.choirId == choirId &&
              access.canSeeRange(me, r, viewerShared: shared))
            r,
      ],
      members: [
        for (final m in members)
          if (m.choirId == choirId) m,
      ],
      modelVersion: modelVersion,
      sort: sort,
      part: part,
    );
  }

  // Festival reminders (STRAT-03 Faz 6.3)

  /// Turns the deadline reminder for [f] on or off. Only an open call with
  /// a known deadline can be watched. The plan is rebuilt when the app goes
  /// to the background, and fires only when reminders are on in Settings.
  Future<void> watchFestival(Festival f, {required bool on}) async {
    if (on) {
      if (!f.isOpen(now)) return;
      watchedFestivals[f.id] = (name: f.name, applyBy: f.applyBy!);
    } else {
      watchedFestivals.remove(f.id);
    }
    await save();
  }

  /// Watched deadlines still ahead, as local calendar dates.
  List<(String, DateTime)> festivalDeadlines() {
    final today = DateTime.utc(now.year, now.month, now.day);
    return [
      for (final w in watchedFestivals.values)
        if (!w.applyBy.isBefore(today))
          (w.name, DateTime(w.applyBy.year, w.applyBy.month, w.applyBy.day)),
    ];
  }

  // Weekly league (STRAT-03 Faz 5a)

  ChoirLeague? leagueOf(String choirId) => leagues[choirId];

  /// Conductor: switches the league and sets the shared goal.
  Future<void> setLeague(
    String choirId, {
    required bool enabled,
    required int goalDays,
  }) async {
    final me = meIn(choirId);
    if (me == null || !accessIn(choirId).canSetLeague(choirId, me)) return;
    final league = ChoirLeague(
      choirId: choirId,
      enabled: enabled,
      goalDays: goalDays,
    );
    if (isOnline(choirId)) await remote!.setLeague(league);
    leagues[choirId] = league;
    await save();
  }

  /// My report for [weekStart], if I sent one.
  PracticeWeek? myWeek(String choirId, DateTime weekStart) => weeks
      .where(
        (w) =>
            w.choirId == choirId &&
            w.memberId == meId(choirId) &&
            w.weekStart == weekStart,
      )
      .firstOrNull;

  /// Whether I take part in [choirId]'s league (any report of mine).
  bool inLeague(String choirId) =>
      weeks.any((w) => w.choirId == choirId && w.memberId == meId(choirId));

  /// Reports my practice days for the week of [now].
  Future<void> reportWeek(
    String choirId, {
    required int days,
    int? accuracy,
  }) async {
    final me = meIn(choirId);
    if (me == null || !accessIn(choirId).canReportWeek(choirId, me)) return;
    if (leagueOf(choirId)?.enabled != true) return;
    final week = PracticeWeek(
      choirId: choirId,
      memberId: me.userId,
      weekStart: weekStartOf(now),
      days: days,
      accuracy: accuracy,
    );
    if (isOnline(choirId)) {
      await remote!.reportWeek(week);
      // Reporting opens the others' weeks: read them now.
      await syncOnline(choirId);
      return;
    }
    weeks
      ..removeWhere(
        (w) =>
            w.choirId == choirId &&
            w.memberId == me.userId &&
            w.weekStart == week.weekStart,
      )
      ..add(week);
    await save();
  }

  /// Takes all my reports off [choirId]'s league.
  Future<void> leaveLeague(String choirId) async {
    if (isOnline(choirId)) {
      await remote!.leaveLeague(choirId);
      await syncOnline(choirId);
      return;
    }
    weeks.removeWhere(
      (w) => w.choirId == choirId && w.memberId == meId(choirId),
    );
    await save();
  }

  /// The reports I may see this week (the conductor all; a singer the
  /// others' once in the league).
  List<PracticeWeek> visibleWeeks(String choirId) {
    final me = meIn(choirId);
    if (me == null) return const [];
    final access = accessIn(choirId);
    final reported = inLeague(choirId);
    return [
      for (final w in weeks)
        if (w.choirId == choirId &&
            access.canSeeWeek(me, w, viewerReported: reported))
          w,
    ];
  }

  // Media

  Future<Directory> _mediaDir() async {
    final dir = Directory('${(await mediaRoot()).path}/choir_media');
    if (!await dir.exists()) await dir.create(recursive: true);
    return dir;
  }

  Future<String> mediaPath(String id) async {
    if (!mediaIdPattern.hasMatch(id)) throw ArgumentError('Bad media id');
    return '${(await _mediaDir()).path}/$id';
  }

  /// The local path of [id], fetched from the server first when this is an
  /// online choir's file not yet on the device.
  Future<String> ensureMedia(String id) async {
    final path = await mediaPath(id);
    final file = File(path);
    if (!await file.exists() && remote != null) {
      final part = File('$path.part');
      await remote!.download(id, part);
      await part.rename(path);
    }
    return path;
  }

  /// Gives a local file the server's media id, so it is never fetched back.
  Future<String> _adopt(String localId, String serverId) async {
    if (localId == serverId) return serverId;
    final from = File(await mediaPath(localId));
    final to = await mediaPath(serverId);
    if (await from.exists()) await from.rename(to);
    return serverId;
  }

  Future<String> _uploadLocal(
    String choirId,
    RemoteMediaKind kind,
    String localId, {
    String label = '',
    String? work,
    String? shelf,
    String? part,
  }) async {
    final source = await mediaPath(localId);
    final shrunk = await _compressed(localId);
    final String id;
    try {
      id = await remote!.upload(
        choirId,
        kind,
        File(shrunk?.path ?? source),
        label: label,
        work: work,
        shelf: shelf,
        part: part,
      );
    } catch (_) {
      if (shrunk != null) await deleteMedia(shrunk.id);
      rethrow;
    }
    if (shrunk == null) return _adopt(localId, id);
    // The device keeps what the choir hears; the WAV is not needed again.
    await deleteMedia(localId);
    return _adopt(shrunk.id, id);
  }

  /// A WAV goes to Drive as AAC, about seven times smaller. Null when there
  /// is nothing to shrink or the platform could not: the WAV goes as it is,
  /// so a take is never lost to the codec.
  Future<({String id, String path})?> _compressed(String localId) async {
    final codec = this.codec;
    if (codec == null || !localId.endsWith('.wav')) return null;
    final id = '${localId.substring(0, localId.length - 4)}.m4a';
    final path = await mediaPath(id);
    try {
      final sourcePath = await mediaPath(localId);
      final sourceBytes = await File(sourcePath).length();
      await codec.compress(sourcePath, path);
      final compressedBytes = await File(path).length();
      // A platform codec can succeed yet produce a larger container for a
      // very short or unusual clip. That is not compression, so keep the
      // lossless WAV and do not spend extra upload/storage bytes.
      if (compressedBytes > 0 && compressedBytes < sourceBytes) {
        return (id: id, path: path);
      }
    } catch (_) {}
    await deleteMedia(id);
    return null;
  }

  // Online mirror

  /// Reads [choirId] from the server now (after a write, or when asked).
  Future<void> syncOnline(String choirId) => sync.pull(choirId);

  /// Drops an online choir I no longer belong to (left, removed, deleted).
  Future<void> forgetOnline(String choirId) async {
    final choir = this.choir(choirId);
    onlineChoirIds.remove(choirId);
    if (choir != null) {
      await forgetChoir(choir);
    } else {
      syncedAt.remove(choirId);
      await save();
    }
  }

  /// Copies a picked or recorded file in; the source is left alone.
  Future<String> addMedia(String sourcePath, String fileName) async {
    final dot = fileName.lastIndexOf('.');
    final raw = dot < 0 ? '' : fileName.substring(dot + 1).toLowerCase();
    final ext = RegExp(r'^[a-z0-9]{1,5}$').hasMatch(raw) ? raw : 'bin';
    final id = '${newHex()}.$ext';
    await File(sourcePath).copy(await mediaPath(id));
    return id;
  }

  Future<void> deleteMedia(String? id) async {
    if (id == null) return;
    final file = File(await mediaPath(id));
    if (await file.exists()) await file.delete();
  }

  // Conductor

  Future<Choir> createChoir(String name, String conductorName) async {
    myName = conductorName.trim();
    final choir = Choir(
      id: newHex(),
      name: name.trim(),
      conductorId: myId,
      createdAt: now.toUtc(),
    );
    choirs.add(choir);
    members.add(
      ChoirMember(
        userId: myId,
        choirId: choir.id,
        displayName: myName!,
        role: ChoirRole.conductor,
        joinedAt: now.toUtc(),
      ),
    );
    await save();
    return choir;
  }

  Future<ReferenceAsset> addMidi({
    required Choir choir,
    required String sourcePath,
    required String fileName,
    required RightsDeclaration rights,
    required Map<int, ChoirPart> trackParts,
    String? work,
  }) async {
    var id = await addMedia(sourcePath, fileName);
    if (isOnline(choir.id)) {
      id = await _uploadLocal(
        choir.id,
        RemoteMediaKind.repertoire,
        id,
        label: fileName,
        work: work,
      );
    }
    final asset = ReferenceAsset(
      id: id,
      choirId: choir.id,
      kind: ReferenceKind.midi,
      fileName: fileName,
      rights: rights,
      uploadedAt: now.toUtc(),
      trackParts: trackParts,
    );
    if (isOnline(choir.id)) await remote!.putReference(asset);
    references.add(asset);
    await save();
    return asset;
  }

  /// Throws [ArgumentError] when a file is missing or has no declared right
  /// to be shared.
  Future<void> publish(Assignment assignment) async {
    final problems = assignment.publishProblems({
      for (final r in references) r.id: r,
    });
    if (problems.isNotEmpty) throw ArgumentError(problems.join('; '));
    await replaceAssignment(assignment);
  }

  /// Stores [assignment] as it is, without checking its files or takes.
  Future<void> replaceAssignment(Assignment assignment) async {
    if (isOnline(assignment.choirId)) {
      await remote!.putAssignment(assignment);
    }
    assignments
      ..removeWhere((a) => a.id == assignment.id)
      ..add(assignment);
    await save();
  }

  void needConductor(String choirId) {
    final choir = this.choir(choirId);
    if (choir == null || !isConductor(choir)) {
      throw StateError('Only the conductor edits assignments');
    }
  }

  /// The assignment as it stands now: an online choir is read first, so a
  /// take sent a moment ago counts.
  Future<Assignment> _freshAssignment(Assignment a) async {
    needConductor(a.choirId);
    if (isOnline(a.choirId)) await syncOnline(a.choirId);
    return assignments.where((x) => x.id == a.id).firstOrNull ??
        (throw const AssignmentEditRefused([AssignmentEditProblem.gone]));
  }

  /// Puts [next] in place of the assignment with its id. Throws
  /// [AssignmentEditRefused] when a sent take depends on what would change.
  Future<void> updateAssignment(Assignment next) async {
    final before = await _freshAssignment(next);
    final problems = assignmentEditProblems(
      before: before,
      after: next,
      sent: submissionsOf(next.id),
    );
    if (problems.isNotEmpty) throw AssignmentEditRefused(problems);
    await publish(next);
  }

  /// Closes [a] to new takes, or opens it again. Takes and feedback stay.
  Future<void> setAssignmentClosed(Assignment a, {required bool closed}) async {
    final now = await _freshAssignment(a);
    // Nothing new goes out, so its files are not checked again: one whose
    // MIDI is gone can still be closed.
    await replaceAssignment(now.withClosedAt(closed ? this.now.toUtc() : null));
  }

  /// Only an online assignment nobody sent a take for can go: a package
  /// handed out by a device choir cannot be called back.
  bool canDeleteAssignment(Assignment a) =>
      isOnline(a.choirId) && submissionsOf(a.id).isEmpty;

  Future<void> deleteAssignment(Assignment a) async {
    final now = await _freshAssignment(a);
    if (!canDeleteAssignment(now)) {
      throw const AssignmentEditRefused([AssignmentEditProblem.hasTakes]);
    }
    await remote!.deleteAssignment(now);
    assignments.removeWhere((x) => x.id == now.id);
    readyMarks.removeWhere((r) => r.assignmentId == now.id);
    ladder.removeWhere((k, _) => k.startsWith('${now.id}/'));
    await save();
  }

  /// MIDI files of [choirId] a new piece can use again, newest first.
  List<ReferenceAsset> midiOf(String choirId) => [
    for (final r in references)
      if (r.choirId == choirId && r.kind == ReferenceKind.midi && r.shareable)
        r,
  ]..sort((a, b) => b.uploadedAt.compareTo(a.uploadedAt));

  /// The work titles a file was given for, to tell files apart.
  Set<String> worksOf(ReferenceAsset ref) => {
    for (final a in assignments)
      for (final p in a.pieces)
        if (p.midiReferenceId == ref.id) p.title,
  };

  /// A score with a [folder] goes beside its work's MIDI in Drive.
  Future<void> addResource(ChoirResource resource, {String? folder}) async {
    var item = resource;
    final choir = this.choir(resource.choirId);
    // The conductor's library goes to the choir; a singer's stays personal.
    if (choir != null && isOnline(choir.id) && isConductor(choir)) {
      if (item.fileId != null) {
        item = ChoirResource(
          id: item.id,
          choirId: item.choirId,
          kind: item.kind,
          title: item.title,
          authorId: item.authorId,
          createdAt: item.createdAt,
          text: item.text,
          fileId: await _uploadLocal(
            choir.id,
            RemoteMediaKind.repertoire,
            item.fileId!,
            label: item.title,
            work: item.kind == ResourceKind.score ? folder : null,
            shelf: switch (item.kind) {
              ResourceKind.score => 'score',
              ResourceKind.rehearsalRecording => 'rehearsal',
              ResourceKind.note => 'other',
            },
          ),
          fileName: item.fileName,
          rehearsalOn: item.rehearsalOn,
        );
      }
      await remote!.putResource(item);
    }
    resources.add(item);
    await save();
  }

  Future<void> removeResource(ChoirResource resource) async {
    final choir = this.choir(resource.choirId);
    if (choir != null && isOnline(choir.id) && isConductor(choir)) {
      await remote!.deleteResource(resource);
    }
    resources.removeWhere((r) => r.id == resource.id);
    await deleteMedia(resource.fileId);
    await save();
  }

  Future<void> markListened(Submission s) async {
    final me = meIn(s.choirId);
    if (me == null || s.status != SubmissionStatus.submitted || !canDecide(s)) {
      return;
    }
    if (isOnline(s.choirId)) {
      // Best effort: listening is a hint, not a decision.
      try {
        await remote!.markListened(s);
      } catch (_) {}
    }
    _replace(s.markListened(me, now.toUtc()));
    await save();
  }

  /// A section leader forwards [submission] to the conductor or returns it
  /// for a retake (that needs a note).
  Future<Submission> leaderDecide({
    required Submission submission,
    required bool forward,
    String text = '',
    List<FeedbackTag> tags = const [],
    List<FeedbackMark> marks = const [],
    String? voiceNoteId,
  }) async {
    final me = meIn(submission.choirId)!;
    var voice = voiceNoteId;
    if (voice != null && isOnline(submission.choirId)) {
      voice = await _uploadVoice(submission, voice);
    }
    final next = forward
        ? submission.forward(
            leader: me,
            now: now.toUtc(),
            text: text,
            tags: tags,
            marks: marks,
            voiceNoteId: voice,
          )
        : submission.requestRetake(
            leader: me,
            now: now.toUtc(),
            text: text,
            tags: tags,
            marks: marks,
            voiceNoteId: voice,
          );
    if (isOnline(submission.choirId)) {
      await remote!.leaderDecide(
        submission,
        forward: forward,
        note: next.feedback.length > submission.feedback.length
            ? next.feedback.last
            : null,
      );
      await syncOnline(submission.choirId);
      return submissions.firstWhere((s) => s.id == submission.id);
    }
    _replace(next);
    await save();
    return next;
  }

  Future<Submission> review({
    required Submission submission,
    required ReviewOutcome outcome,
    String text = '',
    List<FeedbackTag> tags = const [],
    List<FeedbackMark> marks = const [],
    String? voiceNoteId,
  }) async {
    var voice = voiceNoteId;
    if (voice != null && isOnline(submission.choirId)) {
      voice = await _uploadVoice(submission, voice);
    }
    final next = submission.review(
      conductor: meIn(submission.choirId)!,
      outcome: outcome,
      now: now.toUtc(),
      text: text,
      tags: tags,
      marks: marks,
      voiceNoteId: voice,
    );
    if (isOnline(submission.choirId)) {
      await remote!.conductorReview(
        submission,
        accept: outcome == ReviewOutcome.accepted,
        note: next.feedback.last,
      );
      await syncOnline(submission.choirId);
      return submissions.firstWhere((s) => s.id == submission.id);
    }
    _replace(next);
    await save();
    return next;
  }

  void _replace(Submission next) {
    final at = submissions.indexWhere((s) => s.id == next.id);
    if (at < 0) {
      submissions.add(next);
    } else {
      submissions[at] = next;
    }
  }

  // Singer

  Future<void> setConsent() async {
    recordingConsent = true;
    await save();
  }

  /// Keeps a take as the draft of this piece, replacing any earlier one.
  /// After a revision request this opens the next attempt.
  Future<Submission> keepTake({
    required Assignment assignment,
    required AssignmentPiece piece,
    required String sourcePath,
    required String fileName,
    required int durationMs,
    required TakeKind kind,
  }) async {
    var draft = mySubmission(assignment.id, piece.id);
    final previous = draft?.recordingId;
    if (draft?.status == SubmissionStatus.revisionRequested) {
      draft = draft!.retake();
    }
    draft ??= Submission.start(
      id: newHex(),
      assignment: assignment,
      pieceId: piece.id,
      member: meIn(assignment.choirId)!,
    );
    final id = await addMedia(sourcePath, fileName);
    final next = draft.clearRecording().attachRecording(
      assignment: assignment,
      recordingId: id,
      durationMs: durationMs,
      kind: kind,
    );
    _replace(next);
    await save();
    await deleteMedia(previous);
    return next;
  }

  /// The singer deletes an unsent take.
  Future<void> discardTake(Submission draft) async {
    await deleteMedia(draft.recordingId);
    _replace(draft.clearRecording());
    await save();
  }

  /// My unsent takes in [choirId] whose assignment or piece is gone, or no
  /// longer for my part: the conductor changed it, so no screen leads to
  /// them and they can no longer be sent.
  List<Submission> strayDrafts(String choirId) {
    final part = meIn(choirId)?.part;
    bool reachable(Submission s) => assignments.any(
      (a) =>
          a.id == s.assignmentId &&
          a.piece(s.pieceId) != null &&
          part != null &&
          a.includes(part),
    );
    return [
      for (final s in submissions)
        if (s.choirId == choirId &&
            s.status == SubmissionStatus.draft &&
            s.recordingId != null &&
            isMine(s.memberId) &&
            !reachable(s))
          s,
    ];
  }

  /// Deletes a draft for good, with its recording.
  Future<void> removeDraft(Submission draft) async {
    submissions.removeWhere((s) => s.id == draft.id);
    await save();
    await deleteMedia(draft.recordingId);
  }

  /// Sent means handed to the OS share sheet; the app cannot know that the
  /// conductor received it. In an online choir it means uploaded and
  /// accepted by the server.
  Future<Submission> markSent(Submission draft) async {
    if (isOnline(draft.choirId)) return _sendOnline(draft);
    final next = draft.submit(now.toUtc());
    _replace(next);
    await save();
    return next;
  }

  /// The folder of the work a take belongs to.
  String? _workOf(Submission s) {
    final piece = _piece(s.assignmentId, s.pieceId);
    return piece == null ? null : workRepo.folderOf(piece);
  }

  /// A voice note goes beside the take it answers, named for its singer.
  Future<String> _uploadVoice(Submission s, String localId) => _uploadLocal(
    s.choirId,
    RemoteMediaKind.voiceNote,
    localId,
    work: _workOf(s),
    part: s.part.name,
    label:
        members
            .where((m) => m.choirId == s.choirId && m.userId == s.memberId)
            .firstOrNull
            ?.displayName ??
        '',
  );

  Future<Submission> _sendOnline(Submission draft) async {
    final assignment = assignments.firstWhere(
      (a) => a.id == draft.assignmentId,
    );
    final id = await _uploadLocal(
      draft.choirId,
      RemoteMediaKind.take,
      draft.recordingId!,
      work: _workOf(draft),
      label: '${assignment.title} · deneme ${draft.attempt}',
    );
    final withUpload = draft.clearRecording().attachRecording(
      assignment: assignment,
      recordingId: id,
      durationMs: draft.durationMs!,
      kind: draft.takeKind!,
    );
    // Keep the uploaded name locally until the server has it.
    _replace(withUpload);
    await save();
    await remote!.submitTake(withUpload.submit(now.toUtc()));
    await syncOnline(draft.choirId);
    return mySubmission(draft.assignmentId, draft.pieceId)!;
  }

  /// Leaves a choir and removes everything of it from this device.
  Future<void> forgetChoir(Choir choir) async {
    final ids = <String?>[
      ...references.where((r) => r.choirId == choir.id).map((r) => r.id),
      ...resources.where((r) => r.choirId == choir.id).map((r) => r.fileId),
      for (final s in submissions.where((s) => s.choirId == choir.id)) ...[
        s.recordingId,
        ...s.feedback.map((f) => f.voiceNoteId),
      ],
    ];
    final gone = {
      for (final a in assignments)
        if (a.choirId == choir.id) a.id,
      for (final w in works)
        if (w.choirId == choir.id) workKeyPrefix(w.id).split('/').first,
    };
    onlineChoirIds.remove(choir.id);
    syncedAt.remove(choir.id);
    choirs.removeWhere((c) => c.id == choir.id);
    members.removeWhere((m) => m.choirId == choir.id);
    references.removeWhere((r) => r.choirId == choir.id);
    assignments.removeWhere((a) => a.choirId == choir.id);
    submissions.removeWhere((s) => s.choirId == choir.id);
    resources.removeWhere((r) => r.choirId == choir.id);
    ladder.removeWhere((k, _) => gone.contains(k.split('/').first));
    events.removeWhere((e) => e.choirId == choir.id);
    rsvps.removeWhere((r) => r.choirId == choir.id);
    readyMarks.removeWhere((r) => r.choirId == choir.id);
    ranges.removeWhere((r) => r.choirId == choir.id);
    leagues.remove(choir.id);
    weeks.removeWhere((w) => w.choirId == choir.id);
    works.removeWhere((w) => w.choirId == choir.id);
    workServers.remove(choir.id);
    sync.forget(choir.id);
    await Future.wait(ids.map(deleteMedia));
    await save();
  }

  /// "Delete my data": everything, including the media folder.
  Future<void> clearAll() async {
    choirs.clear();
    members.clear();
    references.clear();
    assignments.clear();
    submissions.clear();
    resources.clear();
    events.clear();
    rsvps.clear();
    readyMarks.clear();
    ranges.clear();
    leagues.clear();
    weeks.clear();
    works.clear();
    workServers.clear();
    sync.forgetAll();
    watchedFestivals.clear();
    ladder.clear();
    onlineChoirIds.clear();
    syncedAt.clear();
    myName = null;
    recordingConsent = false;
    myId = newHex();
    loadError = null;
    final dir = await _mediaDir();
    if (await dir.exists()) await dir.delete(recursive: true);
    await persistence.delete();
    notifyListeners();
  }
}
