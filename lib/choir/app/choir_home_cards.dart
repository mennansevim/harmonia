import 'package:flutter/material.dart';

import '../../trainer/ui/kit.dart';
import '../data/choir_store.dart';
import '../domain/assignment.dart';
import '../domain/choir.dart';
import '../domain/event.dart';
import '../domain/submission.dart';
import '../online/online_section.dart';
import 'choir_arc.dart';
import 'choir_scope.dart';
import 'choir_text.dart';
import 'events_screen.dart';
import 'home_text.dart';
import 'rehearsal_warm_up_screen.dart';

// The blocks of the choir's home page (KORO-GIRIS-01).

/// True while the singer still owes [piece] a take: none, a draft, or one
/// the conductor asked to redo.
bool owesTake(ChoirStore store, Assignment a, AssignmentPiece piece) =>
    switch (store.mySubmission(a.id, piece.id)?.status) {
      null ||
      SubmissionStatus.draft ||
      SubmissionStatus.revisionRequested => true,
      _ => false,
    };

/// The assignment a singer should see first out of [mine] (soonest due
/// first): one still to send whose date has not passed, then one still to
/// send that is late, then the next one coming up, then the latest.
Assignment? nextWork(ChoirStore store, List<Assignment> mine) {
  final open = [
    for (final a in mine)
      if (!a.isClosed) a,
  ];
  bool owes(Assignment a) => a.pieces.any((p) => owesTake(store, a, p));
  bool late(Assignment a) => a.isLate(store.now);
  return open.where((a) => owes(a) && !late(a)).firstOrNull ??
      open.where(owes).lastOrNull ??
      open.where((a) => !late(a)).firstOrNull ??
      open.lastOrNull;
}

/// The choir's name as the page title, with who I am in it. In the choir
/// mode the name opens the choir picker.
class ChoirHomeHeader extends StatelessWidget {
  const ChoirHomeHeader({super.key, required this.name, required this.role});
  final String name;
  final String role;

  @override
  Widget build(BuildContext context) {
    final pick = ChoirTabFrame.pickerOf(context);
    final text = CT.of(context);
    final title = Text(
      name,
      maxLines: 3,
      overflow: TextOverflow.ellipsis,
      style: TT.h1,
    );
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const SizedBox(height: 4),
        if (pick == null)
          Semantics(header: true, child: title)
        else
          Semantics(
            header: true,
            button: true,
            hint: text.switchChoir,
            child: InkWell(
              key: const Key('choir_picker'),
              borderRadius: BorderRadius.circular(12),
              onTap: pick,
              child: ConstrainedBox(
                constraints: const BoxConstraints(minHeight: 48),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Flexible(child: title),
                    const SizedBox(width: 6),
                    Icon(Ic.chevronDown, size: 22, color: TC.muted),
                  ],
                ),
              ),
            ),
          ),
        Text(role, style: TT.body.copyWith(color: TC.muted)),
      ],
    );
  }
}

/// The next rehearsal or concert: when, what, where. A singer of an online
/// choir answers right here; the conductor sees the choir with its answers
/// and starts the warm-up. The first line opens the event's page.
class NextEventCard extends StatefulWidget {
  const NextEventCard({super.key, required this.event, required this.choir});
  final ChoirEvent event;
  final Choir choir;
  @override
  State<NextEventCard> createState() => _NextEventCardState();
}

class _NextEventCardState extends State<NextEventCard> {
  var _busy = false;

  Future<void> _answer(RsvpAnswer answer, EventRsvp? mine) async {
    if (_busy) return;
    final store = ChoirScope.read(context).store;
    final back = mine?.answer == answer;
    setState(() => _busy = true);
    await runOnline(
      context,
      () => store.answerEvent(
        widget.event,
        // Tapping the chosen answer again takes it back.
        back ? null : answer,
        // The note is written on the event's page; a new answer keeps it.
        note: back ? '' : mine?.note ?? '',
      ),
    );
    if (mounted) setState(() => _busy = false);
  }

  @override
  Widget build(BuildContext context) {
    final store = ChoirScope.of(context).store;
    final text = CT.of(context);
    final e = widget.event;
    final m = MaterialLocalizations.of(context);
    final local = e.startsAt.toLocal();
    final conductor = store.isConductor(widget.choir);
    final online = store.isOnline(e.choirId);
    final mine = store.myRsvp(e);
    void push(Widget screen) => Navigator.of(
      context,
    ).push(MaterialPageRoute<void>(builder: (_) => screen));
    return AppCard(
      padding: const EdgeInsets.fromLTRB(16, 6, 16, 16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          MergeSemantics(
            child: Semantics(
              button: true,
              child: InkWell(
                key: const Key('choir_next_event'),
                borderRadius: BorderRadius.circular(12),
                onTap: () {
                  tapHaptic(context);
                  push(EventScreen(eventId: e.id));
                },
                child: Padding(
                  padding: const EdgeInsets.symmetric(vertical: 10),
                  child: Row(
                    children: [
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              text.eventHeadline(
                                store.now,
                                e,
                                m.formatMediumDate(local),
                                m.formatTimeOfDay(
                                  TimeOfDay.fromDateTime(local),
                                ),
                              ),
                              style: TT.display,
                            ),
                            const SizedBox(height: 4),
                            Text(
                              '${text.eventKind(e.kind)} · ${e.title}',
                              style: TT.body,
                            ),
                            if (e.place.isNotEmpty) ...[
                              const SizedBox(height: 2),
                              Text(e.place, style: TT.small),
                            ],
                          ],
                        ),
                      ),
                      const SizedBox(width: 8),
                      Icon(Ic.chevronRight, size: 20, color: TC.muted),
                    ],
                  ),
                ),
              ),
            ),
          ),
          if (conductor) ...[
            if (online) _Turnout(event: e),
            if (e.kind == EventKind.rehearsal) ...[
              const SizedBox(height: 12),
              SoftButton(
                key: const Key('choir_warm_up'),
                label: text.rehearsalWarmUp,
                onPressed: () => push(const RehearsalWarmUpScreen()),
              ),
            ],
          ] else if (online) ...[
            const SizedBox(height: 6),
            Wrap(
              spacing: 7,
              runSpacing: 7,
              children: [
                for (final a in RsvpAnswer.values)
                  OptionChip(
                    key: Key('home_rsvp_${a.name}'),
                    label: text.rsvp(a),
                    selected: mine?.answer == a,
                    onTap: () => _answer(a, mine),
                  ),
              ],
            ),
            // Stays after the answer too, so nothing below moves.
            const SizedBox(height: 8),
            Text(text.rsvpSeenBy, style: TT.small),
          ],
        ],
      ),
    );
  }
}

/// Who is coming, as the choir stands. Someone who has not answered is
/// shown as such, never as absent.
class _Turnout extends StatelessWidget {
  const _Turnout({required this.event});
  final ChoirEvent event;

  /// Below this the numbers say it better than a row of three discs.
  static const _enough = 6;

  @override
  Widget build(BuildContext context) {
    final store = ChoirScope.of(context).store;
    final text = CT.of(context);
    final singers = store.singersOf(event.choirId);
    if (singers.isEmpty) return const SizedBox.shrink();
    final answers = {
      for (final r in store.rsvpsOf(event)) r.memberId: r.answer,
    };
    SeatLook look(RsvpAnswer? a) => switch (a) {
      RsvpAnswer.coming => SeatLook.full,
      RsvpAnswer.maybe => SeatLook.half,
      RsvpAnswer.notComing => SeatLook.out,
      null => SeatLook.quiet,
    };
    final arc = singers.length >= _enough;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (arc) ...[
          const SizedBox(height: 4),
          ChoirArc(
            seats: ChoirArc.arrange([
              for (final s in singers) (s.part, look(answers[s.userId])),
            ]),
          ),
          const SizedBox(height: 10),
        ],
        Wrap(
          key: const Key('home_turnout'),
          alignment: arc ? WrapAlignment.center : WrapAlignment.start,
          spacing: 14,
          runSpacing: 6,
          children: [
            for (final a in [...RsvpAnswer.values, null])
              Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  SeatMark(look(a)),
                  const SizedBox(width: 6),
                  Flexible(
                    child: Text(
                      text.turnout(
                        a,
                        singers.where((s) => answers[s.userId] == a).length,
                      ),
                      style: TT.small.copyWith(color: TC.body),
                    ),
                  ),
                ],
              ),
          ],
        ),
      ],
    );
  }
}

/// The singer's next assignment: its pieces with where each take stands,
/// and the way in. The page's one hero.
class NextWorkCard extends StatelessWidget {
  const NextWorkCard({
    super.key,
    required this.assignment,
    required this.onOpen,
  });
  final Assignment assignment;
  final VoidCallback onOpen;

  static const _shown = 4;

  @override
  Widget build(BuildContext context) {
    final store = ChoirScope.of(context).store;
    final text = CT.of(context);
    final a = assignment;
    final due = a.dueAt;
    final done = !a.pieces.any((p) => owesTake(store, a, p));
    return HeroCard(
      key: Key('assignment_${a.id}'),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Wrap(
            alignment: WrapAlignment.spaceBetween,
            crossAxisAlignment: WrapCrossAlignment.center,
            spacing: 12,
            runSpacing: 8,
            children: [
              Text(a.title, style: TT.display.copyWith(color: TC.onHero)),
              if (done || due != null)
                TiltTag(
                  done ? text.allSent : text.dueLabel(store.now, due!),
                  color: TC.card,
                ),
            ],
          ),
          const SizedBox(height: 14),
          for (final p in a.pieces.take(_shown)) _PieceLine(a: a, piece: p),
          if (a.pieces.length > _shown)
            Padding(
              padding: const EdgeInsets.only(left: 32, bottom: 10),
              child: Text(
                text.morePieces(a.pieces.length - _shown),
                style: TT.small.copyWith(color: TC.heroMuted),
              ),
            ),
          const SizedBox(height: 6),
          if (done)
            OutlinedButton(
              key: const Key('choir_open_work'),
              onPressed: onOpen,
              child: Text(text.seeWork),
            )
          else
            BigButton(
              key: const Key('choir_open_work'),
              label: text.openWork,
              onPressed: onOpen,
            ),
        ],
      ),
    );
  }
}

class _PieceLine extends StatelessWidget {
  const _PieceLine({required this.a, required this.piece});
  final Assignment a;
  final AssignmentPiece piece;

  @override
  Widget build(BuildContext context) {
    final store = ChoirScope.of(context).store;
    final text = CT.of(context);
    final status = store.mySubmission(a.id, piece.id)?.status;
    final (icon, ink) = switch (status) {
      null || SubmissionStatus.draft => (Ic.circle, TC.heroMuted),
      SubmissionStatus.revisionRequested => (Ic.rotateCcw, TC.primary),
      _ => (Ic.circleCheck, TC.green),
    };
    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, size: 20, color: ink),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(piece.title, style: TT.title.copyWith(color: TC.onHero)),
                Text(
                  [
                    if (status != null) text.statusName(status),
                    text.modeName(piece.mode),
                    text.sectionText(piece),
                  ].join(' · '),
                  style: TT.small.copyWith(color: TC.heroMuted),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

/// How many of the takes an assignment asks for have come in: (in, asked).
/// Only for an online choir, where the roster is complete; null otherwise.
(int, int)? takesIn(ChoirStore store, Assignment a) {
  if (!store.isOnline(a.choirId)) return null;
  var asked = 0, missing = 0;
  for (final p in a.pieces) {
    for (final row in assignmentProgress(
      assignment: a,
      pieceId: p.id,
      members: store.members,
      submissions: store.submissions,
    )) {
      asked += row.singers;
      missing += row.notSent;
    }
  }
  return asked == 0 ? null : (asked - missing, asked);
}

/// One open or closed assignment in a list.
class WorkRow extends StatelessWidget {
  const WorkRow({
    super.key,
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
    final a = assignment;
    final takes = conductor ? takesIn(store, a) : null;
    return GroupRow(
      leading: HomeIcon(Ic.clipboardList),
      title: a.title,
      subtitleMaxLines: null,
      subtitle: [
        a.isClosed
            ? text.closedTag
            : a.dueAt == null
            ? text.noDue
            : text.dueLabel(store.now, a.dueAt!),
        if (takes != null) text.takesIn(takes.$1, takes.$2),
      ].join(' · '),
      onTap: onTap,
    );
  }
}

/// A section title on the home page: a sentence-case line, no eyebrow.
class HomeSection extends StatelessWidget {
  const HomeSection(this.title, {super.key});
  final String title;
  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.only(bottom: 10),
    child: Semantics(header: true, child: Text(title, style: TT.section)),
  );
}

/// The tinted icon square of a grouped row.
class HomeIcon extends StatelessWidget {
  const HomeIcon(this.icon, {super.key});
  final IconData icon;
  @override
  Widget build(BuildContext context) => Container(
    width: 36,
    height: 36,
    decoration: BoxDecoration(
      color: TC.primarySoft,
      borderRadius: BorderRadius.circular(10),
    ),
    child: Icon(icon, color: TC.primary, size: 18),
  );
}

/// The one thing to do next, for a conductor: takes to hear, or singers to
/// invite.
class HomeTaskCard extends StatelessWidget {
  const HomeTaskCard({
    super.key,
    required this.title,
    required this.body,
    required this.button,
    this.picture,
  });
  final String title;
  final String body;
  final Widget button;
  final Widget? picture;

  @override
  Widget build(BuildContext context) => HeroCard(
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (picture != null) ...[picture!, const SizedBox(height: 12)],
        Text(title, style: TT.display.copyWith(color: TC.onHero)),
        const SizedBox(height: 4),
        Text(body, style: TT.body.copyWith(color: TC.heroMuted)),
        const SizedBox(height: 16),
        button,
      ],
    ),
  );
}
