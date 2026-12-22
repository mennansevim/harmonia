import 'dart:io';

import 'package:flutter/material.dart';

import '../online/choir_backend.dart';
import '../online/online_section.dart';
import '../../trainer/ui/kit.dart';
import '../domain/assignment.dart';
import '../domain/assignment_edit.dart';
import '../domain/choir.dart';
import '../midi/midi_section.dart';
import '../midi/smf_reader.dart';
import '../data/choir_store.dart';
import '../domain/submission.dart' show Submission;
import '../domain/work.dart';
import 'choir_scope.dart';
import 'choir_text.dart';
import 'works_screen.dart';
import 'works_text.dart';

/// Runs a change to a published assignment; says why when it is refused.
/// True when it was made.
Future<bool> changeAssignment(
  BuildContext context,
  Future<void> Function() change,
) async {
  final text = CT.of(context);
  AssignmentEditProblem? refused;
  final ok = await runOnline(context, () async {
    try {
      await change();
    } on AssignmentEditRefused catch (e) {
      refused = e.problems.first;
    }
  });
  if (refused != null && context.mounted) {
    toast(context, text.editProblem(refused!));
  }
  return ok && refused == null;
}

/// Conductor: what to sing, by whom, by when. With [assignment] it changes
/// that one; what sent takes rest on stays as it was
/// ([assignmentEditProblems]).
class AssignmentEditor extends StatefulWidget {
  const AssignmentEditor({super.key, required this.choir, this.assignment});
  final Choir choir;
  final Assignment? assignment;
  @override
  State<AssignmentEditor> createState() => _AssignmentEditorState();
}

class _AssignmentEditorState extends State<AssignmentEditor> {
  Assignment? get _old => widget.assignment;
  late final _title = TextEditingController(text: _old?.title ?? '');
  late final _note = TextEditingController(text: _old?.note ?? '');
  late final _parts = <ChoirPart>{...?_old?.parts};
  late final _pieces = <AssignmentPiece>[...?_old?.pieces];
  late DateTime? _due = _old?.dueAt?.toLocal();
  var _busy = false;

  @override
  void initState() {
    super.initState();
    if (_old == null) _parts.addAll(ChoirPart.values);
  }

  @override
  void dispose() {
    _title.dispose();
    _note.dispose();
    super.dispose();
  }

  /// Takes already sent for this assignment.
  List<Submission> _sent(ChoirStore store) =>
      _old == null ? const [] : store.submissionsOf(_old!.id);

  Future<void> _pickDue() async {
    final store = ChoirScope.read(context).store;
    final nav = context;
    final first = store.now;
    final day = await showDatePicker(
      context: context,
      firstDate: first,
      lastDate: first.add(const Duration(days: 365)),
      initialDate: _due != null && _due!.isAfter(first)
          ? _due!
          : first.add(const Duration(days: 7)),
    );
    if (day == null || !nav.mounted) return;
    final time = await showTimePicker(
      context: nav,
      initialTime: const TimeOfDay(hour: 23, minute: 59),
    );
    if (time == null || !mounted) return;
    setState(() {
      _due = DateTime(day.year, day.month, day.day, time.hour, time.minute);
    });
  }

  Future<void> _addPiece() async {
    final piece = await Navigator.of(context).push<AssignmentPiece>(
      MaterialPageRoute(builder: (_) => PieceEditor(choir: widget.choir)),
    );
    if (piece != null && mounted) setState(() => _pieces.add(piece));
  }

  Future<void> _editPiece(int i, {required bool locked}) async {
    final piece = await Navigator.of(context).push<AssignmentPiece>(
      MaterialPageRoute(
        builder: (_) =>
            PieceEditor(choir: widget.choir, piece: _pieces[i], locked: locked),
      ),
    );
    if (piece != null && mounted) setState(() => _pieces[i] = piece);
  }

  Future<void> _publish(BuildContext button) async {
    final scope = ChoirScope.read(context);
    final store = scope.store;
    final text = CT.of(context);
    if (_title.text.trim().isEmpty || _parts.isEmpty || _pieces.isEmpty) {
      toast(context, text.needTitlePartPiece);
      return;
    }
    final due = _due?.toUtc();
    if (due != null && due != _old?.dueAt && !due.isAfter(store.now)) {
      toast(context, text.dueInPast);
      return;
    }
    setState(() => _busy = true);
    final nav = Navigator.of(context);
    final origin = shareOrigin(button);
    if (_old case final old?) {
      final ok = await changeAssignment(
        context,
        () => store.updateAssignment(
          old.revised(
            title: _title.text.trim(),
            parts: _parts.toList(),
            pieces: _pieces,
            note: _note.text.trim(),
            dueAt: due,
          ),
        ),
      );
      if (!ok) {
        if (mounted) setState(() => _busy = false);
        return;
      }
      await _share(scope, origin);
      nav.pop();
      return;
    }
    final assignment = Assignment(
      id: store.newHex(),
      choirId: widget.choir.id,
      title: _title.text.trim(),
      parts: _parts.toList(),
      pieces: _pieces,
      createdAt: store.now.toUtc(),
      note: _note.text.trim(),
      dueAt: due,
      maxRecordingSeconds: Assignment.maxAllowedRecordingSeconds,
    );
    try {
      await store.publish(assignment);
    } on ChoirBackendException catch (e) {
      if (mounted) {
        setState(() => _busy = false);
        toast(context, text.backendProblem(e.problem));
      }
      return;
    }
    await _share(scope, origin);
    nav.pop();
  }

  /// A device choir's singers get changes with the package.
  Future<void> _share(ChoirScope scope, Rect? origin) async {
    if (scope.store.isOnline(widget.choir.id)) return;
    final path = await scope.bundles.exportChoir(widget.choir);
    await scope.files.share(path, origin: origin);
  }

  @override
  Widget build(BuildContext context) {
    final text = CT.of(context);
    final materials = MaterialLocalizations.of(context);
    final due = _due;
    final sent = _sent(ChoirScope.of(context).store);
    bool hasTakes(AssignmentPiece p) => sent.any((s) => s.pieceId == p.id);
    return ChoirPage(
      title: _old == null ? text.newAssignment : text.editAssignment,
      crumb: text.crumbConductorOf(widget.choir.name),
      bottom: Builder(
        builder: (button) => BigButton(
          key: const Key('assignment_publish'),
          label: _old == null ? text.createWork : text.saveChanges,
          icon: Ic.check,
          busy: _busy,
          onPressed: () => _publish(button),
        ),
      ),
      children: [
        Text(text.caps(text.assignmentTitle), style: TT.caps),
        const SizedBox(height: 8),
        TextField(
          key: const Key('assignment_title'),
          controller: _title,
          decoration: choirField(text.assignmentTitle),
        ),
        Caption(text.caps(text.parts)),
        PartChips(
          selected: _parts,
          onTap: (p) {
            if (_parts.contains(p) && sent.any((s) => s.part == p)) {
              toast(context, text.editProblem(AssignmentEditProblem.removed));
              return;
            }
            setState(() {
              if (!_parts.remove(p)) _parts.add(p);
            });
          },
        ),
        Caption(text.caps(text.dueDate)),
        ChoirRow(
          key: const Key('assignment_due'),
          icon: Ic.calendarDays,
          title: due == null
              ? text.chooseDue
              : '${materials.formatMediumDate(due)} · '
                    '${materials.formatTimeOfDay(TimeOfDay.fromDateTime(due))}',
          onTap: _pickDue,
        ),
        if (due != null)
          TextLink(
            text.noDueChosen,
            key: const Key('assignment_no_due'),
            onTap: () => setState(() => _due = null),
          ),
        Caption(text.caps(text.pieces)),
        Text(text.piecesHint, style: TT.small),
        const SizedBox(height: 8),
        for (final (i, p) in _pieces.indexed)
          ChoirRow(
            key: Key('edit_piece_${p.id}'),
            icon: Ic.music2,
            title: p.title,
            subtitle:
                '${text.modeName(p.mode)} · ${text.sectionText(p)} · '
                '${p.withAccompaniment ? text.accompanied : text.unaccompanied}'
                '${hasTakes(p) ? ' · ${text.hasTakesTag}' : ''}',
            onTap: () => _editPiece(i, locked: hasTakes(p)),
            trailing: hasTakes(p)
                ? null
                : IconButton(
                    key: Key('remove_piece_${p.id}'),
                    tooltip: text.delete,
                    icon: Icon(Ic.x, color: TC.muted),
                    onPressed: () => setState(() => _pieces.removeAt(i)),
                  ),
          ),
        OutlinedButton.icon(
          key: const Key('assignment_add_piece'),
          onPressed: _addPiece,
          icon: const Icon(Ic.plus, size: 18),
          label: Text(text.addPiece),
        ),
        Caption(text.caps(text.workNote)),
        TextField(
          key: const Key('assignment_note'),
          controller: _note,
          maxLines: 4,
          decoration: choirField(text.workNoteHint),
        ),
      ],
    );
  }
}

/// One piece of an assignment, with its MIDI when there is one: a new file
/// or one the choir already has. With [piece] it changes that one; [locked]
/// (it has sent takes) leaves only the title and the voicing open.
class PieceEditor extends StatefulWidget {
  const PieceEditor({
    super.key,
    required this.choir,
    this.piece,
    this.locked = false,
  });
  final Choir choir;
  final AssignmentPiece? piece;
  final bool locked;
  @override
  State<PieceEditor> createState() => _PieceEditorState();
}

class _PieceEditorState extends State<PieceEditor> {
  AssignmentPiece? get _old => widget.piece;
  late final _title = TextEditingController(text: _old?.title ?? '');
  late final _from = TextEditingController(
    text: _old?.fromMeasure?.toString() ?? '',
  );
  late final _to = TextEditingController(
    text: _old?.toMeasure?.toString() ?? '',
  );
  late final _section = TextEditingController(text: _old?.sectionNote ?? '');
  late var _mode = _old?.mode ?? PieceMode.solfege;
  late var _voicing = _old?.voicing ?? 'SATB';
  late var _accompanied =
      _old?.midiReferenceId == null || _old!.withAccompaniment;
  PickedFile? _picked;

  /// A file the choir already has; its parts and rights come with it.
  ReferenceAsset? _reused;

  /// The work this is a passage of.
  late Work? _work = ChoirScope.read(context).store.workRepo.work(_old?.workId);
  MidiFile? _midi;
  Map<int, ChoirPart> _map = {};
  RightsDeclaration? _rights;
  var _busy = false;

  @override
  void initState() {
    super.initState();
    final ref = _old?.midiReferenceId;
    if (ref == null || widget.locked) return;
    _reused = ChoirScope.read(context).store.reference(ref);
    WidgetsBinding.instance.addPostFrameCallback((_) async {
      final reused = _reused;
      if (reused == null || !mounted) return;
      try {
        await _open(reused);
      } catch (_) {
        // Offline: the measures are checked when the piece is saved.
      }
    });
  }

  Future<void> _open(ReferenceAsset ref) async {
    final path = await ChoirScope.read(context).store.ensureMedia(ref.id);
    final midi = readSmf(await File(path).readAsBytes());
    if (mounted && _reused?.id == ref.id) setState(() => _midi = midi);
  }

  Future<void> _reuse() async {
    final store = ChoirScope.read(context).store;
    final text = CT.of(context);
    final materials = MaterialLocalizations.of(context);
    final ref = await showTrainerSheet<ReferenceAsset>(
      context,
      (sheet) => Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(text.reuseMidiTitle, style: TT.h3),
          const SizedBox(height: 12),
          ConstrainedBox(
            constraints: BoxConstraints(
              maxHeight: MediaQuery.sizeOf(sheet).height * 0.6,
            ),
            child: ListView(
              shrinkWrap: true,
              children: [
                for (final r in store.midiOf(widget.choir.id))
                  ChoirRow(
                    key: Key('reuse_${r.id}'),
                    icon: Ic.fileMusic,
                    title: store.worksOf(r).firstOrNull ?? r.fileName,
                    subtitle:
                        '${r.fileName} · '
                        '${materials.formatMediumDate(r.uploadedAt.toLocal())}',
                    onTap: () => Navigator.of(sheet).pop(r),
                  ),
              ],
            ),
          ),
        ],
      ),
    );
    if (ref != null && mounted) await _useReference(ref);
  }

  /// Takes a file the choir already has.
  Future<void> _useReference(ReferenceAsset ref) async {
    final store = ChoirScope.read(context).store;
    final text = CT.of(context);
    setState(() {
      _busy = true;
      _reused = ref;
      _picked = null;
      _midi = null;
      _rights = null;
    });
    var ok = await runOnline(context, () async {
      try {
        await _open(ref);
      } on FormatException {
        if (mounted) toast(context, text.midiBad);
      }
    });
    ok = ok && _midi != null;
    if (!mounted) return;
    setState(() {
      _busy = false;
      if (!ok) {
        _reused = null;
      } else if (_title.text.trim().isEmpty) {
        _title.text =
            store.worksOf(ref).firstOrNull ??
            ref.fileName.replaceAll(RegExp(r'\.[^.]*$'), '');
      }
    });
  }

  Future<void> _pickWork() async {
    final store = ChoirScope.read(context).store;
    final work = await pickWork(context, widget.choir);
    if (work == null || !mounted) return;
    final before = _work;
    setState(() {
      _work = work;
      _title.text = work.title;
      _voicing = work.voicing;
      // The other work's file does not belong to this one.
      if (_reused?.id case final id?
          when (before?.midiIds.contains(id) ?? false) &&
              !work.midiIds.contains(id)) {
        _reused = null;
        _midi = null;
      }
    });
    // Its newest file comes along, unless the conductor chose one.
    final midi = store.workRepo.midiOf(work);
    if (_picked == null && _reused == null && midi.isNotEmpty) {
      await _useReference(midi.first);
    }
  }

  @override
  void dispose() {
    _title.dispose();
    _from.dispose();
    _to.dispose();
    _section.dispose();
    super.dispose();
  }

  Future<void> _pickMidi() async {
    final scope = ChoirScope.read(context);
    final text = CT.of(context);
    final picked = await scope.files.pick();
    if (picked == null || !mounted) return;
    try {
      final midi = readSmf(await File(picked.path).readAsBytes());
      if (!mounted) return;
      setState(() {
        _picked = picked;
        _reused = null;
        _rights = null;
        _midi = midi;
        _map = suggestTrackParts(midi);
        if (_title.text.trim().isEmpty) {
          _title.text = picked.name.replaceAll(RegExp(r'\.[^.]*$'), '');
        }
      });
    } on FormatException {
      if (mounted) toast(context, text.midiBad);
    }
  }

  Future<void> _save() async {
    final scope = ChoirScope.read(context);
    final store = scope.store;
    final text = CT.of(context);
    final from = int.tryParse(_from.text.trim());
    final to = int.tryParse(_to.text.trim());
    final hasRange = from != null && to != null;
    final old = _old;
    if (old != null && widget.locked) {
      Navigator.of(context).pop(
        AssignmentPiece(
          id: old.id,
          title: _title.text.trim(),
          mode: old.mode,
          fromMeasure: old.fromMeasure,
          toMeasure: old.toMeasure,
          sectionNote: old.sectionNote,
          withAccompaniment: old.withAccompaniment,
          midiReferenceId: old.midiReferenceId,
          voicing: _voicing,
          workId: old.workId,
        ),
      );
      return;
    }
    if (hasRange && _midi == null) {
      if (_reused case final reused?) {
        setState(() => _busy = true);
        final ok = await runOnline(context, () => _open(reused));
        if (!mounted) return;
        setState(() => _busy = false);
        if (!ok) return;
      }
    }
    final midi = _midi;
    if (midi != null && hasRange) {
      try {
        MidiSection.of(midi, from: from, to: to);
      } on RangeError {
        toast(context, text.rangeBad);
        return;
      }
    }
    if (hasRange && to < from) {
      toast(context, text.rangeBad);
      return;
    }
    setState(() => _busy = true);
    final nav = Navigator.of(context);
    final picked = _picked;
    final work = _work;
    ReferenceAsset? ref;
    try {
      ref = picked == null
          ? _reused
          : await store.addMidi(
              choir: widget.choir,
              sourcePath: picked.path,
              fileName: picked.name,
              rights: _rights!,
              trackParts: _map,
              work: work?.folder ?? _title.text.trim(),
            );
      if (picked != null) {
        // Uploaded: a second try after a refusal below must not repeat it.
        _picked = null;
        _reused = ref;
      }
      final linked = store.workRepo.work(work?.id);
      if (ref != null && linked != null && !linked.midiIds.contains(ref.id)) {
        await store.workRepo.addMidi(linked, ref.id);
      }
    } on ChoirBackendException catch (e) {
      if (mounted) {
        setState(() => _busy = false);
        toast(context, text.backendProblem(e.problem));
      }
      return;
    }
    AssignmentPiece piece(String id) => AssignmentPiece(
      id: id,
      title: _title.text.trim(),
      mode: _mode,
      fromMeasure: hasRange ? from : null,
      toMeasure: hasRange ? to : null,
      sectionNote: _section.text.trim(),
      withAccompaniment: _accompanied && ref != null,
      midiReferenceId: ref?.id,
      voicing: _voicing,
      workId: work?.id,
    );
    // Other measures or another file make it another piece: "ready" marks,
    // practice steps and unsent takes of the old one must not count for it.
    final fresh = piece(store.newHex());
    nav.pop(old != null && samePassage(old, fresh) ? piece(old.id) : fresh);
  }

  @override
  Widget build(BuildContext context) {
    final text = CT.of(context);
    final midi = _midi;
    final locked = widget.locked;
    final reusable = ChoirScope.of(
      context,
    ).store.midiOf(widget.choir.id).isNotEmpty;
    final rightsOk =
        _picked == null ||
        (_rights != null && _rights != RightsDeclaration.unknown);
    return ChoirPage(
      title: _old == null ? text.addPiece : text.editPiece,
      crumb: _old == null ? text.crumbNewPiece : text.editAssignment,
      bottom: BigButton(
        key: const Key('piece_save'),
        label: _old == null ? text.savePiece : text.savePieceChanges,
        icon: _old == null ? Ic.plus : Ic.check,
        busy: _busy,
        onPressed: _title.text.trim().isNotEmpty && rightsOk ? _save : null,
      ),
      children: [
        if (locked)
          Text(text.pieceLocked, key: const Key('piece_locked'), style: TT.body)
        else ...[
          if (ChoirScope.of(context).store.workRepo.supported(widget.choir.id))
            ChoirRow(
              key: const Key('piece_pick_work'),
              icon: Ic.music2,
              title: _work?.title ?? text.chooseWork,
              subtitle: switch (_work) {
                null => text.chooseWorkSub,
                final w => [
                  if (w.composer.isNotEmpty) w.composer,
                  w.voicing,
                ].join(' · '),
              },
              onTap: _busy ? null : _pickWork,
              trailing: _work == null
                  ? null
                  : IconButton(
                      key: const Key('piece_clear_work'),
                      tooltip: text.clearWork,
                      icon: Icon(Ic.x, color: TC.muted),
                      onPressed: () => setState(() => _work = null),
                    ),
            ),
          Container(
            padding: const EdgeInsets.all(20),
            decoration: BoxDecoration(
              color: TC.primarySoft,
              borderRadius: BorderRadius.circular(20),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Row(
                  children: [
                    Icon(Ic.fileMusic, color: TC.primary, size: 27),
                    const SizedBox(width: 14),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(text.startFromMidi, style: TT.title),
                          const SizedBox(height: 3),
                          Text(
                            midi == null
                                ? text.midiHint
                                : text.midiSummary(
                                    midi.measureStarts().length,
                                    midi.tracks
                                        .where((t) => t.notes.isNotEmpty)
                                        .length,
                                  ),
                            style: TT.small.copyWith(fontSize: 11, height: 1.5),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                OutlinedButton.icon(
                  key: const Key('piece_pick_midi'),
                  onPressed: _pickMidi,
                  icon: const Icon(Ic.upload, size: 18),
                  label: Text(
                    _picked?.name ?? _reused?.fileName ?? text.chooseMidi,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
                if (reusable)
                  TextLink(
                    text.reuseMidi,
                    key: const Key('piece_reuse_midi'),
                    onTap: () {
                      if (!_busy) _reuse();
                    },
                  ),
              ],
            ),
          ),
        ],
        Caption(text.caps(text.pieceTitle)),
        TextField(
          key: const Key('piece_title'),
          controller: _title,
          onChanged: (_) => setState(() {}),
          decoration: choirField(text.pieceTitle),
        ),
        Caption(text.caps(text.voicingTitle)),
        Wrap(
          spacing: 7,
          runSpacing: 7,
          children: [
            for (final v in {...workVoicings, _voicing})
              OptionChip(
                key: Key('voicing_$v'),
                label: v,
                selected: _voicing == v,
                onTap: () => setState(() => _voicing = v),
              ),
          ],
        ),
        if (!locked) ...[
          Caption(text.caps(text.howSung)),
          Wrap(
            spacing: 7,
            runSpacing: 7,
            children: [
              for (final m in PieceMode.values)
                OptionChip(
                  key: Key('piece_mode_${m.name}'),
                  label: text.modeName(m),
                  selected: _mode == m,
                  onTap: () => setState(() => _mode = m),
                ),
            ],
          ),
          const SizedBox(height: 6),
          Text(text.modeHint(_mode), style: TT.small),
          Caption(text.caps(text.rangeHeading)),
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(text.caps(text.rangeStart), style: TT.caps),
                    const SizedBox(height: 8),
                    TextField(
                      key: const Key('piece_from'),
                      controller: _from,
                      keyboardType: TextInputType.number,
                      decoration: choirField(text.measureFrom),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(text.caps(text.rangeEnd), style: TT.caps),
                    const SizedBox(height: 8),
                    TextField(
                      key: const Key('piece_to'),
                      controller: _to,
                      keyboardType: TextInputType.number,
                      decoration: choirField(text.measureTo),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 6),
          Text(text.wholeWork, style: TT.small),
          const SizedBox(height: 10),
          TextField(
            controller: _section,
            decoration: choirField(text.sectionNote),
          ),
        ],
        if (!locked && (midi != null || _reused != null)) ...[
          const SizedBox(height: 8),
          SwitchListTile(
            key: const Key('piece_accompanied'),
            contentPadding: EdgeInsets.zero,
            value: _accompanied,
            onChanged: (v) => setState(() => _accompanied = v),
            title: Text(text.withAccompaniment, style: TT.title),
            subtitle: Text(text.accompanimentHint, style: TT.small),
          ),
          Caption(text.caps(text.partMap)),
          if (_reused case final ref?)
            Text(
              '${text.reusedMap}: '
              '${ref.trackParts.values.toSet().map(text.partName).join(', ')}',
              key: const Key('piece_reused_map'),
              style: TT.small,
            ),
        ],
        if (midi != null && _picked != null) ...[
          for (final track in midi.tracks)
            if (track.notes.isNotEmpty)
              Padding(
                padding: const EdgeInsets.only(bottom: 8),
                child: Row(
                  children: [
                    Expanded(
                      child: Text(
                        track.name ?? '${track.index + 1}',
                        style: TT.body,
                      ),
                    ),
                    DropdownButton<ChoirPart?>(
                      key: Key('track_${track.index}'),
                      value: _map[track.index],
                      underline: const SizedBox.shrink(),
                      items: [
                        DropdownMenuItem(child: Text(text.accompanimentTrack)),
                        for (final p in ChoirPart.values)
                          DropdownMenuItem(
                            value: p,
                            child: Text(text.partName(p)),
                          ),
                      ],
                      onChanged: (p) => setState(() {
                        if (p == null) {
                          _map.remove(track.index);
                        } else {
                          _map[track.index] = p;
                        }
                      }),
                    ),
                  ],
                ),
              ),
          Caption(text.caps(text.rightsTitle)),
          for (final r in RightsDeclaration.values)
            ChoiceTile(
              key: Key('rights_${r.name}'),
              label: text.rightsName(r),
              selected: _rights == r,
              multi: false,
              onTap: () => setState(() => _rights = r),
            ),
          if (_rights == RightsDeclaration.unknown)
            Text(text.rightsBlocked, style: TT.small),
        ],
      ],
    );
  }
}
