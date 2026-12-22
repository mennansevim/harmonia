import 'package:flutter/material.dart';

import '../../trainer/app/scope.dart';
import '../../trainer/ui/kit.dart';
import '../domain/league.dart';
import '../domain/assignment.dart';
import '../domain/choir.dart';
import '../domain/submission.dart';
import 'assignment_editor.dart';
import 'assignment_screen.dart';
import 'choir_refresh.dart';
import 'choir_scope.dart';
import 'choir_tab.dart';
import 'choir_text.dart';
import 'events_screen.dart';
import 'festivals_screen.dart';
import 'league_screen.dart';
import 'library_screen.dart';
import 'range_board_screen.dart';
import 'review_screen.dart';
import 'rehearsal_warm_up_screen.dart';
import 'works_screen.dart';
import 'works_text.dart';

Future<void> shareChoirPackage(BuildContext context, Choir choir) async {
  final scope = ChoirScope.read(context);
  final origin = shareOrigin(context);
  final path = await scope.bundles.exportChoir(choir);
  await scope.files.share(path, origin: origin);
}

/// One choir. The same place for both roles; a conductor sees the queue and
/// the tools, a singer sees their work. As a tab of the choir mode it leaves
/// out what the other tabs hold (all assignments, the calendar, members);
/// pushed on its own it is the only way to them (KORO-REF-01 F0).
class ChoirScreen extends StatelessWidget {
  const ChoirScreen({super.key, required this.choirId});
  final String choirId;

  @override
  Widget build(BuildContext context) {
    final store = ChoirScope.of(context).store;
    final text = CT.of(context);
    final choir = store.choir(choirId);
    if (choir == null) return const ChoirPage(title: '', children: []);
    final conductor = store.isConductor(choir);
    final me = store.meIn(choirId);
    final work = store.assignmentsOf(choirId);
    final mine = conductor
        ? work
        : [
            for (final a in work)
              if (me?.part != null && a.includes(me!.part!)) a,
          ];
    final queue = store.reviewQueue(choirId);
    final online = store.isOnline(choirId);
    final leads = me?.leadsPart ?? false;
    final singers = store.singersOf(choirId);
    void push(Widget screen) => Navigator.of(
      context,
    ).push(MaterialPageRoute<void>(builder: (_) => screen));

    final nextEvent = store
        .eventsOf(choirId)
        .where((e) => e.isUpcoming(store.now))
        .firstOrNull;
    final asTab = ChoirTabFrame.of(context);
    final latest = mine.where((a) => !a.isClosed).firstOrNull;
    final others = asTab
        ? const <Assignment>[]
        : [
            for (final a in mine)
              if (!a.isClosed && a != latest) a,
            for (final a in mine)
              if (a.isClosed) a,
          ];
    return ChoirPage(
      title: choir.name,
      crumb: conductor ? text.crumbConductor : text.crumbMember,
      bottom: conductor
          ? BigButton(
              key: const Key('choir_new_assignment'),
              label: text.newAssignment,
              icon: Ic.plus,
              onPressed: () => push(AssignmentEditor(choir: choir)),
            )
          : online
          ? null
          : OutlinedButton.icon(
              key: const Key('choir_open_file'),
              onPressed: () => openBundleFlow(context),
              icon: const Icon(Ic.fileInput, size: 18),
              label: Text(text.openWorkFile),
            ),
      children: [
        if (nextEvent != null)
          ChoirRow(
            key: const Key('choir_next_event'),
            color: TC.primarySoft,
            icon: Ic.calendarDays,
            title: '${text.eventKind(nextEvent.kind)} · ${nextEvent.title}',
            subtitle: text.eventIn(store.now, nextEvent.startsAt),
            onTap: () => push(EventScreen(eventId: nextEvent.id)),
          ),
        if (conductor || leads)
          ChoirRow(
            key: const Key('choir_queue'),
            color: TC.sun,
            icon: Ic.headphones,
            title: conductor ? text.listeningQueue : text.leaderQueue,
            subtitle: text.queueCount(queue.length),
            onTap: queue.isEmpty
                ? null
                : () => push(ReviewScreen(submissionId: queue.first.id)),
          ),
        if (!conductor)
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Expanded(child: Text(text.caps(text.workspace), style: TT.caps)),
              TiltTag(text.memberTag, color: TC.primarySoft),
            ],
          ),
        if (conductor)
          Caption(text.caps(text.latestWork))
        else
          const SizedBox(height: 20),
        if (latest == null)
          Padding(
            padding: const EdgeInsets.only(bottom: 10),
            child: Text(
              conductor ? text.noAssignments : text.noAssignmentsSinger,
              style: TT.small,
            ),
          )
        else
          _LatestWork(
            assignment: latest,
            conductor: conductor,
            onTap: () => push(AssignmentScreen(assignmentId: latest.id)),
          ),
        const SizedBox(height: 20),
        if (conductor)
          ChoirRow(
            key: const Key('choir_warm_up'),
            icon: Ic.audioLines,
            title: text.rehearsalWarmUp,
            subtitle: text.rehearsalWarmUpSub,
            onTap: () => push(const RehearsalWarmUpScreen()),
          ),
        for (final a in others)
          ChoirRow(
            key: Key('assignment_${a.id}'),
            icon: Ic.calendarDays,
            title: a.title,
            subtitle: a.isClosed
                ? text.closedTag
                : a.dueAt == null
                ? text.noDue
                : text.dueLabel(store.now, a.dueAt!),
            onTap: () => push(AssignmentScreen(assignmentId: a.id)),
          ),
        if (!asTab)
          ChoirRow(
            key: const Key('choir_events'),
            icon: Ic.calendarDays,
            title: text.events,
            subtitle: text.eventsCount(
              store
                  .eventsOf(choirId)
                  .where((e) => e.isUpcoming(store.now))
                  .length,
            ),
            onTap: () => push(EventsScreen(choirId: choirId)),
          ),
        if (store.workRepo.supported(choirId) &&
            (conductor || store.workRepo.of(choirId).isNotEmpty))
          ChoirRow(
            key: const Key('choir_works'),
            icon: Ic.music2,
            title: text.works,
            subtitle: switch (conductor
                ? store.workRepo.suggestions(choirId).length
                : 0) {
              0 => text.worksCount(store.workRepo.of(choirId).length),
              final found => text.worksFound(found),
            },
            onTap: () => push(WorksScreen(choirId: choirId)),
          ),
        ChoirRow(
          key: const Key('choir_library'),
          icon: Ic.library,
          title: text.library,
          onTap: () => push(LibraryScreen(choirId: choirId)),
        ),
        ChoirRow(
          key: const Key('choir_more'),
          icon: Ic.layoutGrid,
          title: text.more,
          subtitle: text.moreSub,
          onTap: () => push(ChoirMoreScreen(choirId: choirId)),
        ),
        if (!conductor && latest != null) ...[
          const SizedBox(height: 11),
          for (final p in latest.pieces) _PieceCard(piece: p, text: text),
          if (!online) Text(text.deviceOnly, style: TT.small),
        ],
        if (conductor && !asTab) ...[
          if (!online)
            Builder(
              builder: (context) => ChoirRow(
                key: const Key('choir_share'),
                icon: Ic.share2,
                title: text.shareChoir,
                subtitle: text.shareChoirSub,
                onTap: () => shareChoirPackage(context, choir),
              ),
            ),
          Caption(text.caps(text.singers)),
          if (singers.isEmpty) Text(text.singersEmpty, style: TT.small),
          for (final s in singers)
            ChoirRow(
              icon: Ic.userRound,
              tint: TC.primarySoft,
              title: s.displayName,
              subtitle: s.part == null ? null : text.partName(s.part!),
            ),
        ],
        ChoirSyncLine(choirId: choirId),
        const SizedBox(height: 6),
        // An online choir is left from its own page, where the server knows.
        if (!online)
          TextLink(
            text.leaveChoir,
            onTap: () async {
              final store = ChoirScope.read(context).store;
              final nav = Navigator.of(context);
              final asTab = ChoirTabFrame.of(context);
              final ok = await confirmDialog(
                context,
                title: text.leaveTitle,
                message: text.leaveBody,
                cancel: text.cancel,
                confirm: text.delete,
              );
              if (!ok) return;
              if (!asTab) nav.pop();
              await store.forgetChoir(choir);
            },
          ),
      ],
    );
  }
}

/// What is not part of the choir's weekly work: range board, league and
/// festivals, one tap further than the rest.
class ChoirMoreScreen extends StatelessWidget {
  const ChoirMoreScreen({super.key, required this.choirId});
  final String choirId;

  @override
  Widget build(BuildContext context) {
    final text = CT.of(context);
    final choir = ChoirScope.of(context).store.choir(choirId);
    void push(Widget screen) => Navigator.of(
      context,
    ).push(MaterialPageRoute<void>(builder: (_) => screen));
    return ChoirPage(
      title: text.more,
      crumb: choir?.name ?? '',
      children: [
        ChoirRow(
          key: const Key('choir_range_board'),
          icon: Ic.moveVertical,
          title: text.rangeBoard,
          onTap: () => push(RangeBoardScreen(choirId: choirId)),
        ),
        ChoirRow(
          key: const Key('choir_league'),
          icon: Ic.trophy,
          title: text.league,
          onTap: () => push(
            LeagueScreen(choirId: choirId, evidence: _weekEvidence(context)),
          ),
        ),
        ChoirRow(
          key: const Key('choir_festivals'),
          icon: Ic.trophy,
          title: text.festivals,
          onTap: () => push(const FestivalsScreen()),
        ),
      ],
    );
  }
}

class _PieceCard extends StatelessWidget {
  const _PieceCard({required this.piece, required this.text});
  final AssignmentPiece piece;
  final CT text;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.only(bottom: 10),
    child: AppCard(
      padding: const EdgeInsets.all(20),
      radius: 20,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(text.caps(text.thisPiece), style: TT.caps),
          const SizedBox(height: 12),
          Row(
            children: [
              Expanded(
                child: Text(
                  piece.title,
                  style: TT.display.copyWith(fontSize: 28),
                ),
              ),
              Icon(Ic.music2, color: TC.primary, size: 20),
            ],
          ),
          const SizedBox(height: 12),
          Text(
            '${piece.voicing} · ${text.modeName(piece.mode)} · '
            '${text.sectionText(piece)}',
            style: TT.body.copyWith(color: TC.muted),
          ),
        ],
      ),
    ),
  );
}

class _LatestWork extends StatelessWidget {
  const _LatestWork({
    required this.assignment,
    required this.conductor,
    required this.onTap,
  });
  final Assignment assignment;
  final bool conductor;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final store = ChoirScope.of(context).store;
    final text = CT.of(context);
    final materials = MaterialLocalizations.of(context);
    final a = assignment;
    final due = a.dueAt;
    final sent = a.pieces.where((p) {
      final s = store.mySubmission(a.id, p.id);
      return s != null &&
          s.status != SubmissionStatus.draft &&
          s.status != SubmissionStatus.revisionRequested;
    }).length;
    final detail = conductor
        ? due == null
              ? text.noDue
              : text.endsOn(materials.formatShortMonthDay(due.toLocal()))
        : text.piecesDone(sent, a.pieces.length);
    return HeroCard(
      key: Key('assignment_${a.id}'),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(
            text.caps(conductor ? text.workSummary : text.latestWork),
            style: TextStyle(
              color: conductor ? TC.heroMuted : TC.sunInk,
              fontSize: 10,
              fontWeight: FontWeight.w700,
              letterSpacing: 1.5,
            ),
          ),
          const SizedBox(height: 12),
          Text(
            a.title,
            style: TT.display.copyWith(
              color: TC.onHero,
              fontSize: 30,
              height: 1.2,
            ),
          ),
          const SizedBox(height: 12),
          Row(
            children: [
              Expanded(
                child: Text(
                  detail,
                  style: TextStyle(
                    color: TC.heroMuted,
                    fontSize: 12,
                    height: 1.5,
                  ),
                ),
              ),
              Flexible(
                child: Align(
                  alignment: AlignmentDirectional.centerEnd,
                  child: TiltTag(
                    conductor
                        ? text.conductorWork
                        : due == null
                        ? text.noDue
                        : text.dueLabel(store.now, due),
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          BigButton(
            key: const Key('choir_open_work'),
            label: conductor ? text.seeSubmissions : text.openWork,
            icon: Ic.arrowUpRight,
            onPressed: onTap,
          ),
        ],
      ),
    );
  }
}

/// The week a singer would report, from the trainer's daily record on this
/// device; null without the trainer.
WeekEvidence? _weekEvidence(BuildContext context) {
  final trainer = TrainerScope.maybeRead(context)?.store;
  if (trainer == null) return null;
  return () => weekEvidence(trainer.now, {
    for (final e in trainer.days.entries)
      ?DateTime.tryParse(e.key): (
        questions: e.value.questions,
        correct: e.value.correct,
      ),
  });
}
