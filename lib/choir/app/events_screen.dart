import 'package:flutter/material.dart';

import '../../trainer/ui/kit.dart';
import '../domain/choir.dart';
import '../domain/event.dart';
import '../online/online_section.dart';
import 'choir_refresh.dart';
import 'choir_scope.dart';
import 'choir_text.dart';
import 'rehearsal_warm_up_screen.dart';

String _when(BuildContext context, DateTime at) {
  final m = MaterialLocalizations.of(context);
  final local = at.toLocal();
  return '${m.formatMediumDate(local)} · '
      '${m.formatTimeOfDay(TimeOfDay.fromDateTime(local))}';
}

/// The choir's calendar: rehearsals and concerts. The conductor adds them;
/// every member sees them and answers for themself.
class EventsScreen extends StatefulWidget {
  const EventsScreen({super.key, required this.choirId});
  final String choirId;
  @override
  State<EventsScreen> createState() => _EventsScreenState();
}

class _EventsScreenState extends State<EventsScreen> {
  @override
  void initState() {
    super.initState();
    // Opened on its own, outside the choir mode's tabs.
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      ChoirScope.read(context).store.sync.refresh(widget.choirId);
    });
  }

  void _push(Widget screen) => Navigator.of(
    context,
  ).push(MaterialPageRoute<void>(builder: (_) => screen));

  @override
  Widget build(BuildContext context) {
    final store = ChoirScope.of(context).store;
    final text = CT.of(context);
    final choir = store.choir(widget.choirId);
    if (choir == null) return const ChoirPage(title: '', children: []);
    final conductor = store.isConductor(choir);
    final all = store.eventsOf(choir.id);
    final upcoming = [
      for (final e in all)
        if (e.isUpcoming(store.now)) e,
    ];
    final past = [
      for (final e in all.reversed)
        if (!e.isUpcoming(store.now)) e,
    ].take(10);

    Widget row(ChoirEvent e) {
      final mine = store.myRsvp(e);
      return ChoirRow(
        key: Key('event_${e.id}'),
        icon: e.kind == EventKind.concert ? Ic.music2 : Ic.calendarDays,
        title: e.title,
        subtitle: [
          _when(context, e.startsAt),
          if (e.place.isNotEmpty) e.place,
        ].join(' · '),
        trailing: conductor || mine == null
            ? null
            : TiltTag(
                text.rsvp(mine.answer),
                color: mine.answer == RsvpAnswer.coming
                    ? TC.sun
                    : TC.primarySoft,
              ),
        onTap: () => _push(EventScreen(eventId: e.id)),
      );
    }

    return ChoirPage(
      title: text.events,
      crumb: choir.name,
      bottom: conductor
          ? BigButton(
              key: const Key('event_new'),
              label: text.newEvent,
              icon: Ic.plus,
              onPressed: () => _push(EventEditor(choir: choir)),
            )
          : null,
      children: [
        ChoirSyncLine(choirId: choir.id, onlyWhenFailed: true),
        if (all.isEmpty)
          Text(
            conductor ? text.noEventsConductor : text.noEvents,
            key: const Key('events_empty'),
            style: TT.small,
          ),
        if (upcoming.isNotEmpty) Caption(text.caps(text.upcoming)),
        for (final e in upcoming) row(e),
        if (past.isNotEmpty) Caption(text.caps(text.pastEvents)),
        for (final e in past) row(e),
      ],
    );
  }
}

/// One rehearsal or concert. A singer answers "are you coming?"; the
/// conductor sees who answered what.
class EventScreen extends StatefulWidget {
  const EventScreen({super.key, required this.eventId});
  final String eventId;
  @override
  State<EventScreen> createState() => _EventScreenState();
}

class _EventScreenState extends State<EventScreen> {
  final _note = TextEditingController();
  var _noteLoaded = false;
  var _busy = false;

  @override
  void dispose() {
    _note.dispose();
    super.dispose();
  }

  Future<void> _answer(ChoirEvent e, RsvpAnswer? answer) async {
    if (_busy) return;
    final store = ChoirScope.read(context).store;
    setState(() => _busy = true);
    await runOnline(
      context,
      () =>
          store.answerEvent(e, answer, note: answer == null ? '' : _note.text),
    );
    if (!mounted) return;
    if (answer == null) _note.clear();
    setState(() => _busy = false);
  }

  Future<void> _delete(ChoirEvent e) async {
    final text = CT.of(context);
    final store = ChoirScope.read(context).store;
    final nav = Navigator.of(context);
    final ok = await confirmDialog(
      context,
      title: text.deleteEvent,
      message: text.deleteEventBody,
      cancel: text.cancel,
      confirm: text.delete,
    );
    if (!ok || !mounted) return;
    if (await runOnline(context, () => store.removeEvent(e))) nav.pop();
  }

  @override
  Widget build(BuildContext context) {
    final store = ChoirScope.of(context).store;
    final text = CT.of(context);
    final e = store.event(widget.eventId);
    final choir = e == null ? null : store.choir(e.choirId);
    if (e == null || choir == null) {
      return const ChoirPage(title: '', children: []);
    }
    final conductor = store.isConductor(choir);
    final mine = store.myRsvp(e);
    if (!_noteLoaded) {
      _noteLoaded = true;
      _note.text = mine?.note ?? '';
    }
    return ChoirPage(
      title: e.title,
      crumb: choir.name,
      bottom: conductor
          ? BigButton(
              key: const Key('event_edit'),
              label: text.editEvent,
              icon: Ic.notebookPen,
              onPressed: () => Navigator.of(context).push(
                MaterialPageRoute<void>(
                  builder: (_) => EventEditor(choir: choir, event: e),
                ),
              ),
            )
          : null,
      children: [
        HeroCard(
          key: const Key('event_card'),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Expanded(
                    child: Text(
                      text.caps(text.eventKind(e.kind)),
                      style: TextStyle(
                        color: TC.heroMuted,
                        fontSize: 10,
                        fontWeight: FontWeight.w700,
                        letterSpacing: 1.5,
                      ),
                    ),
                  ),
                  TiltTag(text.eventIn(store.now, e.startsAt)),
                ],
              ),
              const SizedBox(height: 12),
              Text(
                _when(context, e.startsAt),
                style: TT.display.copyWith(color: TC.onHero, fontSize: 26),
              ),
              if (e.place.isNotEmpty) ...[
                const SizedBox(height: 8),
                Text(
                  e.place,
                  style: TextStyle(
                    color: TC.heroMuted,
                    fontSize: 13,
                    height: 1.5,
                  ),
                ),
              ],
              if (e.note.isNotEmpty) ...[
                const SizedBox(height: 12),
                Text(
                  e.note,
                  style: TextStyle(color: TC.onHero, fontSize: 13, height: 1.5),
                ),
              ],
            ],
          ),
        ),
        if (conductor && e.kind == EventKind.rehearsal)
          ChoirRow(
            key: const Key('event_warm_up'),
            icon: Ic.audioLines,
            title: text.rehearsalWarmUp,
            subtitle: text.rehearsalWarmUpSub,
            onTap: () => Navigator.of(context).push(
              MaterialPageRoute<void>(
                builder: (_) => const RehearsalWarmUpScreen(),
              ),
            ),
          ),
        if (conductor)
          _Answers(event: e, choir: choir)
        else ...[
          Caption(text.caps(text.areYouComing)),
          Wrap(
            spacing: 7,
            runSpacing: 7,
            children: [
              for (final a in RsvpAnswer.values)
                OptionChip(
                  key: Key('rsvp_${a.name}'),
                  label: text.rsvp(a),
                  selected: mine?.answer == a,
                  // Tapping the chosen answer again takes it back.
                  onTap: () => _answer(e, mine?.answer == a ? null : a),
                ),
            ],
          ),
          if (mine != null && mine.answer != RsvpAnswer.coming) ...[
            const SizedBox(height: 12),
            TextField(
              key: const Key('rsvp_note'),
              controller: _note,
              maxLength: EventRsvp.maxNote,
              maxLines: 2,
              decoration: choirField(text.rsvpNoteHint),
            ),
            Align(
              alignment: AlignmentDirectional.centerEnd,
              child: TextButton(
                key: const Key('rsvp_note_save'),
                onPressed: _busy ? null : () => _answer(e, mine.answer),
                child: Text(text.rsvpNoteSave),
              ),
            ),
          ],
          const SizedBox(height: 10),
          Text(
            store.isOnline(e.choirId) ? text.rsvpSeenBy : text.rsvpLocalOnly,
            key: const Key('rsvp_scope'),
            style: TT.small,
          ),
        ],
        if (conductor) ...[
          const SizedBox(height: 6),
          TextLink(
            text.deleteEvent,
            key: const Key('event_delete'),
            onTap: () => _delete(e),
          ),
        ],
      ],
    );
  }
}

/// Conductor's view: who is coming, by answer. Singers who have not
/// answered are listed as such, never as absent.
class _Answers extends StatelessWidget {
  const _Answers({required this.event, required this.choir});
  final ChoirEvent event;
  final Choir choir;

  @override
  Widget build(BuildContext context) {
    final store = ChoirScope.of(context).store;
    final text = CT.of(context);
    final singers = store.singersOf(choir.id);
    final byMember = {for (final r in store.rsvpsOf(event)) r.memberId: r};
    List<ChoirMember> of(RsvpAnswer? a) => [
      for (final m in singers)
        if (byMember[m.userId]?.answer == a) m,
    ];
    final none = of(null);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Caption(text.caps(text.answers)),
        Text(
          text.rsvpSummary(
            of(RsvpAnswer.coming).length,
            of(RsvpAnswer.maybe).length,
            of(RsvpAnswer.notComing).length,
            none.length,
          ),
          key: const Key('rsvp_summary'),
          style: TT.body.copyWith(color: TC.ink),
        ),
        const SizedBox(height: 10),
        for (final a in RsvpAnswer.values)
          for (final m in of(a))
            ChoirRow(
              icon: Ic.userRound,
              title: m.displayName,
              subtitle: [
                if (m.part != null) text.partName(m.part!),
                if (byMember[m.userId]!.note.isNotEmpty)
                  byMember[m.userId]!.note,
              ].join(' · '),
              trailing: TiltTag(
                text.rsvp(a),
                color: a == RsvpAnswer.coming ? TC.sun : TC.primarySoft,
              ),
            ),
        for (final m in none)
          ChoirRow(
            icon: Ic.userRound,
            title: m.displayName,
            subtitle: [
              if (m.part != null) text.partName(m.part!),
              text.noAnswer,
            ].join(' · '),
          ),
        if (!store.isOnline(choir.id)) Text(text.deviceOnly, style: TT.small),
      ],
    );
  }
}

/// Adds or changes a rehearsal or concert.
class EventEditor extends StatefulWidget {
  const EventEditor({super.key, required this.choir, this.event});
  final Choir choir;
  final ChoirEvent? event;
  @override
  State<EventEditor> createState() => _EventEditorState();
}

class _EventEditorState extends State<EventEditor> {
  late final _title = TextEditingController(text: widget.event?.title ?? '');
  late final _place = TextEditingController(text: widget.event?.place ?? '');
  late final _note = TextEditingController(text: widget.event?.note ?? '');
  late var _kind = widget.event?.kind ?? EventKind.rehearsal;
  late DateTime? _at = widget.event?.startsAt.toLocal();
  var _busy = false;

  @override
  void dispose() {
    _title.dispose();
    _place.dispose();
    _note.dispose();
    super.dispose();
  }

  Future<void> _pickWhen() async {
    final store = ChoirScope.read(context).store;
    final nav = context;
    final now = store.now;
    final initial = _at ?? now.add(const Duration(days: 7));
    final day = await showDatePicker(
      context: context,
      firstDate: initial.isBefore(now) ? initial : now,
      lastDate: now.add(const Duration(days: 730)),
      initialDate: initial,
    );
    if (day == null || !nav.mounted) return;
    final time = await showTimePicker(
      context: nav,
      initialTime: _at == null
          ? const TimeOfDay(hour: 19, minute: 0)
          : TimeOfDay.fromDateTime(_at!),
    );
    if (time == null || !mounted) return;
    setState(() {
      _at = DateTime(day.year, day.month, day.day, time.hour, time.minute);
    });
  }

  Future<void> _save() async {
    final store = ChoirScope.read(context).store;
    final text = CT.of(context);
    final at = _at;
    if (_title.text.trim().isEmpty || at == null) {
      toast(context, text.needTitleWhen);
      return;
    }
    final nav = Navigator.of(context);
    setState(() => _busy = true);
    final event = ChoirEvent(
      id: widget.event?.id ?? store.newHex(),
      choirId: widget.choir.id,
      kind: _kind,
      title: _title.text.trim(),
      startsAt: at.toUtc(),
      createdAt: widget.event?.createdAt ?? store.now.toUtc(),
      place: _place.text.trim(),
      note: _note.text.trim(),
    );
    final ok = await runOnline(context, () => store.saveEvent(event));
    if (!mounted) return;
    setState(() => _busy = false);
    if (ok) nav.pop();
  }

  @override
  Widget build(BuildContext context) {
    final text = CT.of(context);
    final at = _at;
    return ChoirPage(
      title: widget.event == null ? text.newEvent : text.editEvent,
      crumb: widget.choir.name,
      bottom: BigButton(
        key: const Key('event_save'),
        label: text.saveEvent,
        icon: Ic.check,
        busy: _busy,
        onPressed: _save,
      ),
      children: [
        Wrap(
          spacing: 7,
          children: [
            for (final k in EventKind.values)
              OptionChip(
                key: Key('event_kind_${k.name}'),
                label: text.eventKind(k),
                selected: _kind == k,
                onTap: () => setState(() => _kind = k),
              ),
          ],
        ),
        Caption(text.caps(text.eventTitle)),
        TextField(
          key: const Key('event_title'),
          controller: _title,
          maxLength: ChoirEvent.maxTitle,
          decoration: choirField(text.eventTitleHint),
        ),
        Caption(text.caps(text.eventWhen)),
        ChoirRow(
          key: const Key('event_when'),
          icon: Ic.calendarDays,
          title: at == null ? text.chooseWhen : _when(context, at),
          onTap: _pickWhen,
        ),
        Caption(text.caps(text.eventPlace)),
        TextField(
          key: const Key('event_place'),
          controller: _place,
          maxLength: ChoirEvent.maxPlace,
          decoration: choirField(text.eventPlaceHint),
        ),
        Caption(text.caps(text.eventNote)),
        TextField(
          key: const Key('event_note'),
          controller: _note,
          maxLines: 4,
          maxLength: ChoirEvent.maxNote,
          decoration: choirField(text.eventNoteHint),
        ),
      ],
    );
  }
}
