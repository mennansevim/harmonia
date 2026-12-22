import 'package:flutter/material.dart';

import '../../trainer/ui/kit.dart';
import '../domain/assignment.dart';
import '../domain/work.dart';
import '../online/online_section.dart';
import 'choir_scope.dart';
import 'choir_text.dart';
import 'works_screen.dart';
import 'works_text.dart';

/// Works found in the names of old assignments. The conductor renames,
/// merges, splits and confirms; nothing is joined on its own.
class WorkSuggestionsScreen extends StatefulWidget {
  const WorkSuggestionsScreen({super.key, required this.choirId});
  final String choirId;
  @override
  State<WorkSuggestionsScreen> createState() => _WorkSuggestionsScreenState();
}

class _WorkSuggestionsScreenState extends State<WorkSuggestionsScreen> {
  late var _groups = ChoirScope.read(
    context,
  ).store.workRepo.suggestions(widget.choirId);
  late final _on = {..._groups};
  var _busy = false;

  void _replace(List<WorkGroup> gone, List<WorkGroup> fresh) => setState(() {
    final at = _groups.indexOf(gone.first);
    _groups = [
      for (final (i, g) in _groups.indexed) ...[
        if (i == at) ...fresh,
        if (!gone.contains(g)) g,
      ],
    ];
    _on
      ..removeAll(gone)
      ..addAll(fresh);
  });

  Future<void> _edit(WorkGroup g) async {
    final change = await showTrainerSheet<(List<WorkGroup>, List<WorkGroup>)>(
      context,
      (_) => _GroupSheet(
        group: g,
        others: [
          for (final o in _groups)
            // Two works already kept stay two.
            if (o != g && (o.existing == null || g.existing == null)) o,
        ],
      ),
    );
    if (change != null && mounted) _replace(change.$1, change.$2);
  }

  Future<void> _save() async {
    final store = ChoirScope.read(context).store;
    final text = CT.of(context);
    final nav = Navigator.of(context);
    final messenger = ScaffoldMessenger.of(context);
    setState(() => _busy = true);
    final ok = await runOnline(
      context,
      () => store.workRepo.link(widget.choirId, [
        for (final g in _groups)
          if (_on.contains(g)) g,
      ]),
    );
    if (!mounted) return;
    if (!ok) {
      setState(() => _busy = false);
      return;
    }
    nav.pop();
    messenger.showSnackBar(
      SnackBar(
        content: Text(
          store.isOnline(widget.choirId)
              ? text.worksSaved
              : text.worksSavedDevice,
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final store = ChoirScope.of(context).store;
    final text = CT.of(context);
    final chosen = _groups.where(_on.contains).length;
    return ChoirPage(
      title: text.worksFound(_groups.length),
      crumb: '${store.choir(widget.choirId)?.name ?? ''} / ${text.works}',
      bottom: BigButton(
        key: const Key('works_link'),
        label: text.saveWorks(chosen),
        icon: Ic.check,
        busy: _busy,
        onPressed: chosen == 0 ? null : _save,
      ),
      children: [
        Text(text.suggestionsBody, style: TT.body),
        const SizedBox(height: 16),
        for (final (i, g) in _groups.indexed)
          ChoirRow(
            key: Key('group_$i'),
            icon: Ic.music2,
            leading: Checkbox(
              key: Key('group_on_$i'),
              value: _on.contains(g),
              onChanged: _busy
                  ? null
                  : (v) => setState(() {
                      if (v ?? false) {
                        _on.add(g);
                      } else {
                        _on.remove(g);
                      }
                    }),
            ),
            title: g.title,
            subtitle: [
              if (g.composer.isNotEmpty) g.composer,
              text.groupUse(g.pieces.length),
              if (g.existing != null) text.joinsWork,
            ].join(' · '),
            onTap: _busy ? null : () => _edit(g),
          ),
      ],
    );
  }
}

/// Pops what to take out of the list and what to put in its place.
class _GroupSheet extends StatefulWidget {
  const _GroupSheet({required this.group, required this.others});
  final WorkGroup group;
  final List<WorkGroup> others;
  @override
  State<_GroupSheet> createState() => _GroupSheetState();
}

class _GroupSheetState extends State<_GroupSheet> {
  late final _title = TextEditingController(text: widget.group.title);
  late final _composer = TextEditingController(text: widget.group.composer);
  late var _voicing = widget.group.voicing;

  @override
  void dispose() {
    _title.dispose();
    _composer.dispose();
    super.dispose();
  }

  WorkGroup get _edited => widget.group.withDetails(
    title: _title.text.trim().isEmpty ? widget.group.title : _title.text.trim(),
    composer: _composer.text.trim(),
    voicing: _voicing,
  );

  void _done(List<WorkGroup> gone, List<WorkGroup> fresh) =>
      Navigator.of(context).pop((gone, fresh));

  @override
  Widget build(BuildContext context) {
    final text = CT.of(context);
    final g = widget.group;
    String where((Assignment, AssignmentPiece) at) =>
        '${at.$1.title} · ${text.sectionText(at.$2)}';
    return Padding(
      padding: EdgeInsets.only(bottom: MediaQuery.viewInsetsOf(context).bottom),
      child: ConstrainedBox(
        constraints: BoxConstraints(
          maxHeight: MediaQuery.sizeOf(context).height * 0.75,
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Flexible(
              child: ListView(
                shrinkWrap: true,
                children: [
                  WorkFields(
                    title: _title,
                    composer: _composer,
                    voicing: _voicing,
                    onTitle: () {},
                    onVoicing: (v) => setState(() => _voicing = v),
                  ),
                  Caption(text.caps(text.groupPieces)),
                  for (final (i, at) in g.pieces.indexed)
                    ChoirRow(
                      icon: Ic.calendarDays,
                      title: at.$2.title,
                      subtitle: where(at),
                      trailing: g.pieces.length < 2
                          ? null
                          : TextButton(
                              key: Key('group_split_$i'),
                              onPressed: () {
                                final (rest, one) = _edited.split(i);
                                _done([g], [rest, one]);
                              },
                              child: Text(text.splitOff),
                            ),
                    ),
                  if (widget.others.isNotEmpty) ...[
                    Caption(text.caps(text.mergeWith)),
                    Wrap(
                      spacing: 7,
                      runSpacing: 7,
                      children: [
                        for (final (i, o) in widget.others.indexed)
                          OptionChip(
                            key: Key('group_merge_$i'),
                            label: o.title,
                            selected: false,
                            onTap: () => _done([g, o], [_edited.merged(o)]),
                          ),
                      ],
                    ),
                  ],
                ],
              ),
            ),
            const SizedBox(height: 12),
            BigButton(
              key: const Key('group_done'),
              label: text.linkDone,
              onPressed: () => _done([g], [_edited]),
            ),
          ],
        ),
      ),
    );
  }
}
