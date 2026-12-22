import 'package:flutter/material.dart';

import '../../trainer/ui/kit.dart';
import '../domain/assignment.dart';
import '../domain/choir.dart';
import '../domain/resource.dart';
import '../domain/work.dart';
import '../online/online_section.dart';
import 'assignment_screen.dart';
import 'choir_scope.dart';
import 'choir_text.dart';
import 'library_screen.dart';
import 'practice_screen.dart';
import 'work_suggestions_screen.dart';
import 'works_text.dart';

const workVoicings = ['SATB', 'SSAA', 'TTBB'];

/// The choir's repertoire. Everyone reads it, the conductor keeps it.
class WorksScreen extends StatelessWidget {
  const WorksScreen({super.key, required this.choirId});
  final String choirId;

  @override
  Widget build(BuildContext context) {
    final store = ChoirScope.of(context).store;
    final text = CT.of(context);
    final choir = store.choir(choirId);
    if (choir == null) return const ChoirPage(title: '', children: []);
    final conductor = store.isConductor(choir);
    final works = store.workRepo.of(choirId);
    final found = conductor ? store.workRepo.suggestions(choirId).length : 0;
    void push(Widget screen) => Navigator.of(
      context,
    ).push(MaterialPageRoute<void>(builder: (_) => screen));
    return ChoirPage(
      title: text.works,
      crumb: choir.name,
      bottom: conductor
          ? BigButton(
              key: const Key('work_new'),
              label: text.newWork,
              icon: Ic.plus,
              onPressed: () => push(WorkEditor(choir: choir)),
            )
          : null,
      children: [
        if (found > 0)
          ChoirRow(
            key: const Key('works_found'),
            color: TC.sun,
            icon: Ic.library,
            title: text.worksFound(found),
            subtitle: text.worksFoundSub,
            onTap: () => push(WorkSuggestionsScreen(choirId: choirId)),
          ),
        if (works.isEmpty) Text(text.worksEmpty, style: TT.body),
        for (final w in works)
          ChoirRow(
            key: Key('work_${w.id}'),
            icon: Ic.music2,
            title: w.title,
            subtitle: [
              if (w.composer.isNotEmpty) w.composer,
              w.voicing,
              text.workUse(_visible(context, w).length),
            ].join(' · '),
            onTap: () => push(WorkScreen(workId: w.id)),
          ),
      ],
    );
  }
}

/// The assignments of [w] the person sees elsewhere too: all for the
/// conductor, those of their own part for a singer.
List<Assignment> _visible(BuildContext context, Work w) {
  final store = ChoirScope.of(context).store;
  final choir = store.choir(w.choirId);
  final part = store.meIn(w.choirId)?.part;
  return [
    for (final a in store.workRepo.assignmentsWith(w))
      if (choir != null && store.isConductor(choir) ||
          part != null && a.includes(part))
        a,
  ];
}

/// One work: its MIDI, scores, recordings and assignments in one place.
class WorkScreen extends StatelessWidget {
  const WorkScreen({super.key, required this.workId});
  final String workId;

  @override
  Widget build(BuildContext context) {
    final store = ChoirScope.of(context).store;
    final text = CT.of(context);
    final materials = MaterialLocalizations.of(context);
    final w = store.workRepo.work(workId);
    final choir = w == null ? null : store.choir(w.choirId);
    if (w == null || choir == null) {
      return ChoirPage(
        title: text.works,
        children: [Text(text.workGone, style: TT.body)],
      );
    }
    final conductor = store.isConductor(choir);
    final midi = store.workRepo.midiOf(w);
    final files = store.workRepo.resourcesOf(w);
    final given = _visible(context, w);
    void push(Widget screen) => Navigator.of(
      context,
    ).push(MaterialPageRoute<void>(builder: (_) => screen));
    final subtitle = [
      if (w.composer.isNotEmpty) w.composer,
      w.voicing,
    ].join(' · ');

    return ChoirPage(
      title: w.title,
      crumb: '${choir.name} / ${text.works}',
      subtitle: subtitle,
      children: [
        Text(text.caps(text.workMidi), style: TT.caps),
        const SizedBox(height: 8),
        if (midi.isEmpty) Text(text.workMidiEmpty, style: TT.small),
        for (final r in midi)
          ChoirRow(
            key: Key('work_midi_${r.id}'),
            icon: Ic.play,
            title: r.fileName,
            subtitle:
                '${text.workMidiHint} · '
                '${materials.formatMediumDate(r.uploadedAt.toLocal())}',
            onTap: () => push(
              PracticeScreen(
                piece: AssignmentPiece(
                  id: w.id,
                  title: w.title,
                  mode: PieceMode.lyrics,
                  midiReferenceId: r.id,
                  voicing: w.voicing,
                  workId: w.id,
                ),
                part: store.meIn(w.choirId)?.part,
                crumb: '${choir.name} / ${text.works}',
                subtitle: subtitle,
              ),
            ),
          ),
        if (conductor &&
            store.midiOf(w.choirId).any((r) => !w.midiIds.contains(r.id)))
          TextLink(
            text.linkWorkMidi,
            key: const Key('work_link_midi'),
            onTap: () => _linkMidi(context, w),
          ),
        Caption(text.caps(text.workFiles)),
        if (files.isEmpty) Text(text.workFilesEmpty, style: TT.small),
        for (final r in files) ResourceItem(item: r),
        if (conductor) ...[
          Wrap(
            children: [
              TextLink(
                text.addWorkFile,
                key: const Key('work_add_file'),
                onTap: () => showTrainerSheet<void>(
                  context,
                  (_) => AddResourceSheet(choirId: w.choirId, work: w),
                ),
              ),
              if (store.resourcesOf(w.choirId).isNotEmpty)
                TextLink(
                  text.linkWorkFiles,
                  key: const Key('work_link_files'),
                  onTap: () => _linkFiles(context, w),
                ),
            ],
          ),
        ],
        Caption(text.caps(text.workAssignments)),
        if (given.isEmpty) Text(text.workAssignmentsEmpty, style: TT.small),
        for (final a in given)
          ChoirRow(
            key: Key('work_assignment_${a.id}'),
            icon: Ic.calendarDays,
            title: a.title,
            subtitle: {
              for (final p in a.pieces)
                if (p.workId == w.id) text.sectionText(p),
            }.join(' · '),
            onTap: () => push(AssignmentScreen(assignmentId: a.id)),
          ),
        if (conductor) ...[
          const SizedBox(height: 16),
          ChoirRow(
            key: const Key('work_edit'),
            icon: Ic.notebookPen,
            title: text.editWork,
            onTap: () => push(WorkEditor(choir: choir, work: w)),
          ),
          if (store.workRepo.canRemove(w))
            TextLink(
              text.deleteWork,
              key: const Key('work_delete'),
              onTap: () => _delete(context, w),
            ),
        ],
      ],
    );
  }

  Future<void> _delete(BuildContext context, Work w) async {
    final text = CT.of(context);
    final store = ChoirScope.read(context).store;
    final nav = Navigator.of(context);
    if (!await confirmDialog(
          context,
          title: text.deleteWork,
          message: text.deleteWorkBody,
          cancel: text.cancel,
          confirm: text.delete,
        ) ||
        !context.mounted) {
      return;
    }
    if (await runOnline(context, () => store.workRepo.remove(w))) nav.pop();
  }

  Future<void> _linkMidi(BuildContext context, Work w) async {
    final store = ChoirScope.read(context).store;
    final picked = await _pickLinks<ReferenceAsset>(
      context,
      title: CT.of(context).linkWorkMidi,
      items: store.midiOf(w.choirId),
      id: (r) => r.id,
      label: (r) => r.fileName,
      chosen: {...w.midiIds},
    );
    if (picked == null || !context.mounted) return;
    await runOnline(
      context,
      () => store.workRepo.update(
        w,
        (now) => now.revised(midiIds: _apply(now.midiIds, w.midiIds, picked)),
      ),
    );
  }

  Future<void> _linkFiles(BuildContext context, Work w) async {
    final store = ChoirScope.read(context).store;
    final picked = await _pickLinks<ChoirResource>(
      context,
      title: CT.of(context).linkWorkFiles,
      items: store.resourcesOf(w.choirId),
      id: (r) => r.id,
      label: (r) => r.title,
      chosen: {...w.resourceIds},
    );
    if (picked == null || !context.mounted) return;
    await runOnline(
      context,
      () => store.workRepo.update(
        w,
        (now) => now.revised(
          resourceIds: _apply(now.resourceIds, w.resourceIds, picked),
        ),
      ),
    );
  }

  /// What was ticked and unticked here, put on the list as it is [now].
  static List<String> _apply(
    List<String> now,
    List<String> shown,
    Set<String> picked,
  ) => [
    for (final id in now)
      if (picked.contains(id) || !shown.contains(id)) id,
    for (final id in picked)
      if (!now.contains(id) && !shown.contains(id)) id,
  ];
}

/// Ticks any number of [items]; null when the sheet was put away.
Future<Set<String>?> _pickLinks<T>(
  BuildContext context, {
  required String title,
  required List<T> items,
  required String Function(T) id,
  required String Function(T) label,
  required Set<String> chosen,
}) => showTrainerSheet<Set<String>>(
  context,
  (sheet) => StatefulBuilder(
    builder: (sheet, setState) => Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text(title, style: TT.h3),
        const SizedBox(height: 12),
        ConstrainedBox(
          constraints: BoxConstraints(
            maxHeight: MediaQuery.sizeOf(sheet).height * 0.5,
          ),
          child: ListView(
            shrinkWrap: true,
            children: [
              for (final item in items)
                ChoiceTile(
                  key: Key('link_${id(item)}'),
                  label: label(item),
                  selected: chosen.contains(id(item)),
                  onTap: () => setState(() {
                    if (!chosen.remove(id(item))) chosen.add(id(item));
                  }),
                ),
            ],
          ),
        ),
        const SizedBox(height: 12),
        BigButton(
          key: const Key('link_done'),
          label: CT.of(sheet).linkDone,
          onPressed: () => Navigator.of(sheet).pop(chosen),
        ),
      ],
    ),
  ),
);

/// Name, composer and scoring of a work. Pops the work once it is stored.
class WorkEditor extends StatefulWidget {
  const WorkEditor({super.key, required this.choir, this.work});
  final Choir choir;
  final Work? work;
  @override
  State<WorkEditor> createState() => _WorkEditorState();
}

class _WorkEditorState extends State<WorkEditor> {
  late final _title = TextEditingController(text: widget.work?.title ?? '');
  late final _composer = TextEditingController(
    text: widget.work?.composer ?? '',
  );
  late var _voicing = widget.work?.voicing ?? workVoicings.first;
  var _busy = false;

  @override
  void dispose() {
    _title.dispose();
    _composer.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    final store = ChoirScope.read(context).store;
    final nav = Navigator.of(context);
    final title = _title.text.trim(), composer = _composer.text.trim();
    setState(() => _busy = true);
    Work? saved;
    final ok = await runOnline(context, () async {
      if (widget.work case final old?) {
        await store.workRepo.update(
          old,
          (now) =>
              now.revised(title: title, composer: composer, voicing: _voicing),
        );
        saved = store.workRepo.work(old.id);
      } else {
        saved = await store.workRepo.create(
          choirId: widget.choir.id,
          title: title,
          composer: composer,
          voicing: _voicing,
        );
      }
    });
    if (!mounted) return;
    setState(() => _busy = false);
    if (ok) nav.pop(saved);
  }

  @override
  Widget build(BuildContext context) {
    final text = CT.of(context);
    final work = widget.work;
    final online = ChoirScope.of(context).store.isOnline(widget.choir.id);
    return ChoirPage(
      title: work == null ? text.newWork : text.editWork,
      crumb: '${widget.choir.name} / ${text.works}',
      bottom: BigButton(
        key: const Key('work_save'),
        label: text.save,
        icon: Ic.check,
        busy: _busy,
        onPressed: _title.text.trim().isEmpty ? null : _save,
      ),
      children: [
        WorkFields(
          title: _title,
          composer: _composer,
          voicing: _voicing,
          onTitle: () => setState(() {}),
          onVoicing: (v) => setState(() => _voicing = v),
        ),
        if (work != null && online) ...[
          const SizedBox(height: 12),
          Text(text.workFolderNote(work.folder), style: TT.small),
        ],
      ],
    );
  }
}

/// The three things a work is known by.
class WorkFields extends StatelessWidget {
  const WorkFields({
    super.key,
    required this.title,
    required this.composer,
    required this.voicing,
    required this.onTitle,
    required this.onVoicing,
  });
  final TextEditingController title;
  final TextEditingController composer;
  final String voicing;
  final VoidCallback onTitle;
  final ValueChanged<String> onVoicing;

  @override
  Widget build(BuildContext context) {
    final text = CT.of(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        TextField(
          key: const Key('work_title'),
          controller: title,
          maxLength: Work.maxTitle,
          onChanged: (_) => onTitle(),
          decoration: choirField(text.workTitleField).copyWith(counterText: ''),
        ),
        const SizedBox(height: 10),
        TextField(
          key: const Key('work_composer'),
          controller: composer,
          maxLength: Work.maxTitle,
          decoration: choirField(text.composer).copyWith(counterText: ''),
        ),
        Caption(text.caps(text.voicingTitle)),
        Wrap(
          spacing: 7,
          runSpacing: 7,
          children: [
            for (final v in {...workVoicings, voicing})
              OptionChip(
                key: Key('work_voicing_$v'),
                label: v,
                selected: voicing == v,
                onTap: () => onVoicing(v),
              ),
          ],
        ),
      ],
    );
  }
}

/// A sheet with the choir's works, or a new one made on the way.
Future<Work?> pickWork(BuildContext context, Choir choir) async {
  final store = ChoirScope.read(context).store;
  final text = CT.of(context);
  final picked = await showTrainerSheet<(Work?,)>(
    context,
    (sheet) => Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text(text.chooseWork, style: TT.h3),
        const SizedBox(height: 12),
        ConstrainedBox(
          constraints: BoxConstraints(
            maxHeight: MediaQuery.sizeOf(sheet).height * 0.5,
          ),
          child: ListView(
            shrinkWrap: true,
            children: [
              for (final w in store.workRepo.of(choir.id))
                ChoirRow(
                  key: Key('pick_work_${w.id}'),
                  icon: Ic.music2,
                  title: w.title,
                  subtitle: [
                    if (w.composer.isNotEmpty) w.composer,
                    w.voicing,
                  ].join(' · '),
                  onTap: () => Navigator.of(sheet).pop((w,)),
                ),
            ],
          ),
        ),
        OutlinedButton.icon(
          key: const Key('pick_work_new'),
          onPressed: () => Navigator.of(sheet).pop((null,)),
          icon: const Icon(Ic.plus, size: 18),
          label: Text(text.newWork),
        ),
      ],
    ),
  );
  if (picked == null || !context.mounted) return null;
  return picked.$1 ??
      await Navigator.of(
        context,
      ).push<Work>(MaterialPageRoute(builder: (_) => WorkEditor(choir: choir)));
}
