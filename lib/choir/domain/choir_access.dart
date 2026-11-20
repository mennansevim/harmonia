import 'choir.dart';
import 'event.dart';
import 'league.dart';
import 'range_result.dart';
import 'submission.dart';

/// Who may see and hear what inside one choir (CHOIR-B, 2026-11-10 user
/// decision). The server enforces the same rules in Postgres RLS
/// (`supabase/migrations`); this is the copy the app uses to decide what to
/// show, and the reference both are tested against.
///
/// - Everyone in the choir sees who has sent what (status, never audio).
/// - A take is heard by its singer, the other singers of the same part
///   (section leader included) and the conductor once it reaches them.
/// - The conductor gets a take only after the part's section leader
///   forwards it, unless the part has no other leader.
/// - Feedback is read by the singer, the part's leaders and the conductor
///   (when the take reached them); never by other singers.
/// - The conductor writes the calendar; every member sees it and answers
///   for themself. An answer is read by its member and the conductor only.
/// - A singer with a part marks a piece ready; like "sent", every member
///   sees who did. The ladder step a singer reached stays on their device.
/// - A singer may share their own range test result with the choir. The
///   conductor sees every shared result; a singer sees the others' only
///   after sharing their own (STRAT-03 Faz 3.3, K5 pending: reciprocity).
/// - The conductor switches the choir's weekly league on and sets its goal.
///   A singer may report their week's practice days; like range results,
///   the conductor sees every report and a singer the others' only after
///   reporting their own (STRAT-03 Faz 5a).
/// - Nothing crosses choirs, and drafts stay with their singer.
class ChoirAccess {
  ChoirAccess(this.members);

  /// The choir's current members (any choir's rows are filtered by id).
  final List<ChoirMember> members;

  ChoirMember? _member(String choirId, String userId) {
    for (final m in members) {
      if (m.choirId == choirId && m.userId == userId) return m;
    }
    return null;
  }

  /// Someone other than the singer leads the take's part.
  bool partHasOtherLeader(Submission s) => members.any(
    (m) => m.choirId == s.choirId && m.leads(s.part) && m.userId != s.memberId,
  );

  /// The take has reached the conductor.
  bool conductorSees(Submission s) {
    if (s.status == SubmissionStatus.draft) return false;
    return s.forwardedAt != null || !partHasOtherLeader(s);
  }

  /// [viewer] is in [s]'s choir: they see its status row.
  bool canSeeStatus(ChoirMember viewer, Submission s) =>
      _member(s.choirId, viewer.userId) != null;

  bool canListen(ChoirMember viewer, Submission s) {
    final me = _member(s.choirId, viewer.userId);
    if (me == null) return false;
    if (me.userId == s.memberId) return true;
    if (s.status == SubmissionStatus.draft) return false;
    if (me.isConductor) return conductorSees(s);
    return me.isSinger && me.part == s.part;
  }

  bool canReadFeedback(ChoirMember viewer, Submission s) {
    final me = _member(s.choirId, viewer.userId);
    if (me == null) return false;
    if (me.userId == s.memberId) return true;
    if (s.status == SubmissionStatus.draft) return false;
    if (me.isConductor) return conductorSees(s);
    return me.leads(s.part);
  }

  /// The leader may forward or return it now.
  bool canLeaderAct(ChoirMember viewer, Submission s) {
    final me = _member(s.choirId, viewer.userId);
    return me != null &&
        me.userId != s.memberId &&
        me.leads(s.part) &&
        s.awaitsLeader;
  }

  /// The conductor may accept or return it now.
  bool canConductorReview(ChoirMember viewer, Submission s) {
    final me = _member(s.choirId, viewer.userId);
    return me != null &&
        me.isConductor &&
        s.awaitsConductor &&
        conductorSees(s);
  }

  /// Only the conductor writes the calendar.
  bool canEditEvents(String choirId, ChoirMember viewer) =>
      _member(choirId, viewer.userId)?.isConductor ?? false;

  /// Every member sees the choir's events.
  bool canSeeEvent(ChoirMember viewer, ChoirEvent e) =>
      _member(e.choirId, viewer.userId) != null;

  /// Every member answers for themself.
  bool canAnswer(ChoirMember viewer, ChoirEvent e) =>
      _member(e.choirId, viewer.userId) != null;

  /// An answer is read by the member who gave it and by the conductor.
  bool canSeeRsvp(ChoirMember viewer, EventRsvp r) {
    final me = _member(r.choirId, viewer.userId);
    return me != null && (me.userId == r.memberId || me.isConductor);
  }

  /// A singer with a part says "I can hold this alone".
  bool canMarkReady(String choirId, ChoirMember viewer) {
    final me = _member(choirId, viewer.userId);
    return me != null && me.isSinger && me.part != null;
  }

  /// Like "sent": every member sees who marked a piece ready.
  bool canSeeReady(ChoirMember viewer, ReadyMark r) =>
      _member(r.choirId, viewer.userId) != null;

  /// A singer shares (or withdraws) their own range result.
  bool canShareRange(String choirId, ChoirMember viewer) {
    final me = _member(choirId, viewer.userId);
    return me != null && me.isSinger;
  }

  /// The conductor sees every shared result; a singer their own, and the
  /// others' once [viewerShared] (their own is on the board).
  bool canSeeRange(
    ChoirMember viewer,
    SharedRange r, {
    required bool viewerShared,
  }) {
    final me = _member(r.choirId, viewer.userId);
    if (me == null) return false;
    return me.isConductor || me.userId == r.memberId || viewerShared;
  }

  /// The conductor runs the league.
  bool canSetLeague(String choirId, ChoirMember viewer) =>
      _member(choirId, viewer.userId)?.isConductor ?? false;

  /// A singer with a part reports their own week.
  bool canReportWeek(String choirId, ChoirMember viewer) {
    final me = _member(choirId, viewer.userId);
    return me != null && me.isSinger && me.part != null;
  }

  /// Like range results: the conductor all, a singer their own, and the
  /// others' once they reported.
  bool canSeeWeek(
    ChoirMember viewer,
    PracticeWeek w, {
    required bool viewerReported,
  }) {
    final me = _member(w.choirId, viewer.userId);
    if (me == null) return false;
    return me.isConductor || me.userId == w.memberId || viewerReported;
  }
}
