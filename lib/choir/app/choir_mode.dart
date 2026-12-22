import 'package:flutter/material.dart';

import '../../trainer/ui/kit.dart';
import '../domain/assignment.dart';
import '../domain/choir.dart';
import '../online/online_choir_controller.dart';
import '../online/online_choir_screen.dart';
import 'assignment_editor.dart';
import 'assignment_screen.dart';
import 'choir_exercises_tab.dart';
import 'choir_refresh.dart';
import 'choir_scope.dart';
import 'choir_screen.dart';
import 'choir_text.dart';
import 'events_screen.dart';
import 'review_screen.dart';

/// One destination of a bottom bar: the key the tests and the bar use, its
/// icon and label, and the page it shows.
class ShellTab {
  const ShellTab(this.key, this.icon, this.label, this.body);
  final String key;
  final IconData icon;
  final String label;
  final Widget body;
}

/// The choir the choir mode shows: [preferred] while it is still on this
/// device, else the first one. Null when there is no choir yet.
Choir? choirModeChoir(BuildContext context, String? preferred) {
  final store = ChoirScope.of(context).store;
  return store.choir(preferred ?? '') ?? store.choirs.firstOrNull;
}

/// The choir mode's bottom bar for [choir], by role (STRAT-03 Faz 1):
/// singers get Choir · Assignments · Exercises · Calendar; a section leader
/// also Listening; the conductor Choir · Assignments · Listening ·
/// Calendar · Members. The library is one tap away on the choir page for
/// everyone (KORO-EX-01: the singers' library tab became Exercises).
List<ShellTab> choirTabs(
  BuildContext context,
  Choir choir, {
  VoidCallback? onPickChoir,
}) {
  final store = ChoirScope.of(context).store;
  final text = CT.of(context);
  final conductor = store.isConductor(choir);
  final leads = store.meIn(choir.id)?.leadsPart ?? false;
  Widget framed(String tag, Widget page) => ChoirTabFrame(
    key: ValueKey('$tag-${choir.id}'),
    onPickChoir: onPickChoir,
    child: page,
  );
  final queue = store.reviewQueue(choir.id).length;
  return [
    ShellTab(
      'choir_tab_home',
      Ic.users,
      text.tabHome,
      framed('home', ChoirScreen(choirId: choir.id)),
    ),
    ShellTab(
      'choir_tab_work',
      Ic.clipboardList,
      text.tabWork,
      framed('work', ChoirWorkTab(choirId: choir.id)),
    ),
    if (conductor || leads)
      ShellTab(
        'choir_tab_listen',
        Ic.headphones,
        queue == 0 ? text.tabListen : '${text.tabListen} · $queue',
        framed('listen', ChoirListenTab(choirId: choir.id)),
      ),
    if (!conductor)
      ShellTab(
        'choir_tab_exercises',
        Ic.layoutGrid,
        text.tabExercises,
        framed('exercises', ChoirExercisesTab(choirId: choir.id)),
      ),
    ShellTab(
      'choir_tab_calendar',
      Ic.calendarDays,
      text.tabCalendar,
      framed('calendar', EventsScreen(choirId: choir.id)),
    ),
    if (conductor)
      ShellTab(
        'choir_tab_members',
        Ic.userRound,
        text.tabMembers,
        framed('members', ChoirMembersTab(choirId: choir.id)),
      ),
  ];
}

void _push(BuildContext context, Widget screen) =>
    Navigator.of(context).push(MaterialPageRoute<void>(builder: (_) => screen));

/// Every assignment of the choir I take part in: all of them for the
/// conductor, those with my part for a singer. Soonest due first.
class ChoirWorkTab extends StatelessWidget {
  const ChoirWorkTab({super.key, required this.choirId});
  final String choirId;

  @override
  Widget build(BuildContext context) {
    final store = ChoirScope.of(context).store;
    final text = CT.of(context);
    final choir = store.choir(choirId);
    if (choir == null) return const ChoirPage(title: '', children: []);
    final conductor = store.isConductor(choir);
    final me = store.meIn(choirId);
    final work = [
      for (final a in store.assignmentsOf(choirId))
        if (conductor || (me?.part != null && a.includes(me!.part!))) a,
    ];
    final closed = work.where((a) => a.isClosed);
    final open = work.where((a) => !a.isClosed);
    final stray = store.strayDrafts(choirId);
    Widget row(Assignment a) => ChoirRow(
      key: Key('work_${a.id}'),
      icon: Ic.calendarDays,
      title: a.title,
      subtitle: a.isClosed
          ? text.closedTag
          : a.dueAt == null
          ? text.noDue
          : text.dueLabel(store.now, a.dueAt!),
      onTap: () => _push(context, AssignmentScreen(assignmentId: a.id)),
    );
    return ChoirPage(
      title: text.tabWork,
      crumb: choir.name,
      bottom: conductor
          ? BigButton(
              key: const Key('work_new_assignment'),
              label: text.newAssignment,
              icon: Ic.plus,
              onPressed: () => _push(context, AssignmentEditor(choir: choir)),
            )
          : null,
      children: [
        ChoirSyncLine(choirId: choirId, onlyWhenFailed: true),
        if (open.isEmpty)
          Text(
            conductor ? text.noAssignments : text.noAssignmentsSinger,
            style: TT.small,
          ),
        for (final a in open) row(a),
        if (stray.isNotEmpty) ...[
          Caption(text.caps(text.strayDrafts)),
          Text(text.strayDraftsHint, style: TT.small),
          const SizedBox(height: 8),
          for (final s in stray)
            Row(
              key: Key('stray_${s.id}'),
              children: [
                Expanded(
                  child: FilePlayButton(
                    mediaId: s.recordingId!,
                    label: text.listen,
                  ),
                ),
                TextLink(
                  text.deleteTake,
                  key: Key('stray_delete_${s.id}'),
                  onTap: () async {
                    if (await confirmDialog(
                      context,
                      title: text.deleteTake,
                      message: text.strayDeleteBody,
                      cancel: text.cancel,
                      confirm: text.delete,
                    )) {
                      await store.removeDraft(s);
                    }
                  },
                ),
              ],
            ),
        ],
        if (closed.isNotEmpty) Caption(text.caps(text.closedWork)),
        for (final a in closed) row(a),
      ],
    );
  }
}

/// Takes waiting for my decision, oldest first: the conductor's queue, or a
/// section leader's part.
class ChoirListenTab extends StatelessWidget {
  const ChoirListenTab({super.key, required this.choirId});
  final String choirId;

  @override
  Widget build(BuildContext context) {
    final store = ChoirScope.of(context).store;
    final text = CT.of(context);
    final choir = store.choir(choirId);
    if (choir == null) return const ChoirPage(title: '', children: []);
    final queue = store.reviewQueue(choirId);
    String singer(String id) =>
        store.members
            .where((m) => m.choirId == choirId && m.userId == id)
            .firstOrNull
            ?.displayName ??
        '';
    String work(String id) =>
        store.assignments.where((a) => a.id == id).firstOrNull?.title ?? '';
    return ChoirPage(
      title: store.isConductor(choir) ? text.listeningQueue : text.leaderQueue,
      crumb: choir.name,
      subtitle: text.queueCount(queue.length),
      children: [
        ChoirSyncLine(choirId: choirId, onlyWhenFailed: true),
        if (queue.isEmpty) Text(text.queueEmpty, style: TT.small),
        for (final s in queue)
          ChoirRow(
            key: Key('listen_${s.id}'),
            icon: Ic.headphones,
            title: singer(s.memberId),
            subtitle: '${text.partName(s.part)} · ${work(s.assignmentId)}',
            onTap: () => _push(context, ReviewScreen(submissionId: s.id)),
          ),
      ],
    );
  }
}

/// The conductor's roster: the server's member page for an online choir
/// (requests, invite, parts, Drive), the singers and the share package for
/// one kept on this device.
class ChoirMembersTab extends StatelessWidget {
  const ChoirMembersTab({super.key, required this.choirId});
  final String choirId;

  @override
  Widget build(BuildContext context) {
    final store = ChoirScope.of(context).store;
    final text = CT.of(context);
    final choir = store.choir(choirId);
    if (choir == null) return const ChoirPage(title: '', children: []);
    if (store.isOnline(choirId) && OnlineChoirScope.maybeOf(context) != null) {
      return OnlineChoirScreen(choirId: choirId);
    }
    final singers = store.singersOf(choirId);
    return ChoirPage(
      title: text.tabMembers,
      crumb: choir.name,
      children: [
        Builder(
          builder: (context) => ChoirRow(
            key: const Key('members_share'),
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
            key: Key('members_${s.userId}'),
            icon: Ic.userRound,
            tint: TC.primarySoft,
            title: s.displayName,
            subtitle: s.part == null ? null : text.partName(s.part!),
          ),
      ],
    );
  }
}

/// Picks which choir the choir mode shows, or opens the full choir list to
/// add or join one.
Future<void> showChoirPicker(
  BuildContext context, {
  required String? selected,
  required ValueChanged<String> onPick,
  required VoidCallback onManage,
}) => showTrainerSheet<void>(context, (sheet) {
  final store = ChoirScope.of(sheet).store;
  final text = CT.of(sheet);
  return Column(
    mainAxisSize: MainAxisSize.min,
    crossAxisAlignment: CrossAxisAlignment.stretch,
    children: [
      Text(text.pickChoir, style: TT.h3),
      const SizedBox(height: 12),
      for (final c in store.choirs)
        ChoirRow(
          key: Key('pick_choir_${c.id}'),
          icon: c.id == selected ? Ic.check : Ic.users,
          title: c.name,
          subtitle: store.isConductor(c)
              ? text.conductorTag
              : store.meIn(c.id)?.part == null
              ? null
              : text.partName(store.meIn(c.id)!.part!),
          onTap: () {
            Navigator.of(sheet).pop();
            onPick(c.id);
          },
        ),
      TextLink(
        text.manageChoirs,
        onTap: () {
          Navigator.of(sheet).pop();
          onManage();
        },
      ),
    ],
  );
});
