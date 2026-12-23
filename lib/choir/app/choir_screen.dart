import 'package:flutter/material.dart';

import '../../trainer/app/scope.dart';
import '../../trainer/ui/kit.dart';
import '../domain/league.dart';
import '../domain/assignment.dart';
import '../domain/choir.dart';
import '../domain/event.dart';
import '../online/online_choir_controller.dart';
import '../online/online_choir_screen.dart';
import 'assignment_editor.dart';
import 'assignment_screen.dart';
import 'choir_arc.dart';
import 'choir_home_cards.dart';
import 'choir_refresh.dart';
import 'choir_scope.dart';
import 'choir_tab.dart';
import 'choir_text.dart';
import 'events_screen.dart';
import 'festivals_screen.dart';
import 'home_text.dart';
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

/// One choir. The page answers two questions: when do we meet, and what is
/// mine to do until then (KORO-GIRIS-01). One main action: the assignment
/// for a singer; for the conductor the first of singers to invite, takes to
/// hear, an assignment to give. As a tab of the choir mode it leaves out
/// what the other tabs hold (all assignments, the calendar, members);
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

    final upcoming = [
      for (final e in store.eventsOf(choirId))
        if (e.isUpcoming(store.now)) e,
    ];
    final nextEvent = upcoming.firstOrNull;
    final asTab = ChoirTabFrame.of(context);
    void openWork(Assignment a) => push(AssignmentScreen(assignmentId: a.id));
    void hearNext() => push(ReviewScreen(submissionId: queue.first.id));

    final gap = const SizedBox(height: 22);
    final List<Widget> blocks;
    if (conductor) {
      final open = [
        for (final a in work)
          if (!a.isClosed) a,
      ];
      final listed = asTab
          ? open.take(3).toList()
          : [
              ...open,
              for (final a in work)
                if (a.isClosed) a,
            ];
      final invite = singers.isEmpty;
      void newWork() => push(AssignmentEditor(choir: choir));
      blocks = [
        if (queue.isNotEmpty)
          HomeTaskCard(
            title: text.queueCount(queue.length),
            body: text.listeningQueue,
            button: BigButton(
              key: const Key('choir_queue'),
              label: text.startListening,
              icon: Ic.headphones,
              onPressed: hearNext,
            ),
          ),
        if (nextEvent != null)
          NextEventCard(event: nextEvent, choir: choir)
        else if (!invite)
          ChoirRow(
            key: const Key('choir_add_event'),
            icon: Ic.calendarDays,
            title: text.addEvent,
            subtitle: text.addEventSub,
            onTap: () => push(EventEditor(choir: choir)),
          ),
        if (queue.isEmpty && invite) ...[
          if (nextEvent != null) const SizedBox(height: 10),
          HomeTaskCard(
            picture: ChoirArc.empty(),
            title: text.inviteSingers,
            body: text.inviteSingersBody,
            button: Builder(
              builder: (context) => BigButton(
                key: const Key('choir_invite'),
                label: online ? text.inviteTitle : text.shareChoir,
                icon: online ? Ic.qrCode : Ic.share2,
                onPressed: online
                    ? () => push(OnlineChoirScreen(choirId: choirId))
                    : () => shareChoirPackage(context, choir),
              ),
            ),
          ),
        ],
        gap,
        HomeSection(text.tabWork),
        if (open.isEmpty)
          Padding(
            padding: const EdgeInsets.only(bottom: 12),
            child: Text(text.noAssignments, style: TT.small),
          ),
        if (listed.isNotEmpty) ...[
          RowGroup(
            children: [
              for (final a in listed)
                WorkRow(
                  key: Key('assignment_${a.id}'),
                  assignment: a,
                  conductor: true,
                  onTap: () => openWork(a),
                ),
            ],
          ),
          const SizedBox(height: 12),
        ],
        if (queue.isEmpty && !invite)
          BigButton(
            key: const Key('choir_new_assignment'),
            label: text.newAssignment,
            icon: Ic.plus,
            onPressed: newWork,
          )
        else
          SoftButton(
            key: const Key('choir_new_assignment'),
            label: text.newAssignment,
            onPressed: newWork,
          ),
      ];
    } else {
      final next = nextWork(store, mine);
      final others = asTab
          ? const <Assignment>[]
          : [
              for (final a in mine)
                if (!a.isClosed && a != next) a,
              for (final a in mine)
                if (a.isClosed) a,
            ];
      final quiet = next == null && nextEvent == null;
      blocks = [
        if (nextEvent != null) NextEventCard(event: nextEvent, choir: choir),
        if (leads && queue.isNotEmpty) ...[
          const SizedBox(height: 5),
          ChoirRow(
            key: const Key('choir_queue'),
            icon: Ic.headphones,
            title: text.leaderQueue,
            subtitle: text.queueCount(queue.length),
            onTap: hearNext,
          ),
        ],
        if (quiet) ...[
          ChoirArc.place(
            mine: me?.part == null ? SeatLook.asked : SeatLook.full,
            part: me?.part,
            height: 148,
          ),
          const SizedBox(height: 14),
        ],
        if (next != null) ...[
          const SizedBox(height: 7),
          NextWorkCard(assignment: next, onOpen: () => openWork(next)),
        ] else
          Padding(
            padding: const EdgeInsets.only(top: 6),
            child: Text(
              me?.part == null
                  ? text.noPartYet
                  : online
                  ? text.noWorkOnline
                  : text.noAssignmentsSinger,
              key: const Key('choir_no_work'),
              textAlign: quiet ? TextAlign.center : null,
              style: TT.body,
            ),
          ),
        if (others.isNotEmpty) ...[
          const SizedBox(height: 10),
          RowGroup(
            children: [
              for (final a in others)
                WorkRow(
                  key: Key('assignment_${a.id}'),
                  assignment: a,
                  conductor: false,
                  onTap: () => openWork(a),
                ),
            ],
          ),
        ],
      ];
    }

    final warmUpInCard = nextEvent?.kind == EventKind.rehearsal;
    return ChoirPage(
      title: choir.name,
      header: ChoirHomeHeader(
        name: choir.name,
        role: conductor
            ? text.conductorLine(singers.length)
            : me?.part == null
            ? text.noPartShort
            : [
                text.partName(me!.part!),
                if (leads) text.sectionLeader,
              ].join(' · '),
      ),
      bottom: conductor || online
          ? null
          : OutlinedButton.icon(
              key: const Key('choir_open_file'),
              onPressed: () => openBundleFlow(context),
              icon: const Icon(Ic.fileInput, size: 18),
              label: Text(text.openWorkFile),
            ),
      children: [
        // A failed read is said first: everything below may be old.
        ChoirSyncLine(choirId: choirId, onlyWhenFailed: true),
        ...blocks,
        gap,
        RowGroup(
          children: [
            if (conductor && !warmUpInCard)
              GroupRow(
                key: const Key('choir_warm_up'),
                leading: const HomeIcon(Ic.audioLines),
                title: text.rehearsalWarmUp,
                subtitle: text.rehearsalWarmUpSub,
                subtitleMaxLines: null,
                onTap: () => push(const RehearsalWarmUpScreen()),
              ),
            if (!asTab)
              GroupRow(
                key: const Key('choir_events'),
                leading: const HomeIcon(Ic.calendarDays),
                title: text.events,
                subtitle: text.eventsCount(upcoming.length),
                onTap: () => push(EventsScreen(choirId: choirId)),
              ),
            if (store.workRepo.supported(choirId) &&
                (conductor || store.workRepo.of(choirId).isNotEmpty))
              GroupRow(
                key: const Key('choir_works'),
                leading: const HomeIcon(Ic.music2),
                title: text.works,
                subtitle: switch (conductor
                    ? store.workRepo.suggestions(choirId).length
                    : 0) {
                  0 => text.worksCount(store.workRepo.of(choirId).length),
                  final found => text.worksFound(found),
                },
                onTap: () => push(WorksScreen(choirId: choirId)),
              ),
            GroupRow(
              key: const Key('choir_library'),
              leading: const HomeIcon(Ic.library),
              title: text.library,
              onTap: () => push(LibraryScreen(choirId: choirId)),
            ),
            if (conductor && !asTab && !online && singers.isNotEmpty)
              Builder(
                builder: (context) => GroupRow(
                  key: const Key('choir_share'),
                  leading: const HomeIcon(Ic.share2),
                  title: text.shareChoir,
                  subtitle: text.shareChoirSub,
                  onTap: () => shareChoirPackage(context, choir),
                ),
              ),
            // The conductor has a Members tab; for a singer this is the way
            // to the roster and to leaving the choir.
            if (online &&
                (!conductor || !asTab) &&
                OnlineChoirScope.maybeOf(context) != null)
              GroupRow(
                key: const Key('choir_members'),
                leading: const HomeIcon(Ic.userRound),
                title: text.tabMembers,
                onTap: () => push(OnlineChoirScreen(choirId: choirId)),
              ),
            GroupRow(
              key: const Key('choir_more'),
              leading: const HomeIcon(Ic.layoutGrid),
              title: text.more,
              subtitle: text.moreSub,
              subtitleMaxLines: null,
              onTap: () => push(ChoirMoreScreen(choirId: choirId)),
            ),
          ],
        ),
        if (conductor && !asTab && singers.isNotEmpty) ...[
          gap,
          HomeSection(text.singers),
          RowGroup(
            children: [
              for (final s in singers)
                GroupRow(
                  title: s.displayName,
                  subtitle: s.part == null
                      ? text.noPart
                      : text.partName(s.part!),
                ),
            ],
          ),
        ],
        const SizedBox(height: 10),
        if (!conductor && !online) Text(text.deviceOnly, style: TT.small),
        if (!store.sync.failed(choirId)) ChoirSyncLine(choirId: choirId),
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
