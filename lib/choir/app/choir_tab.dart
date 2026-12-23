import 'package:flutter/material.dart';

import '../../trainer/ui/kit.dart';
import '../data/choir_bundle.dart';
import '../domain/choir.dart';
import '../online/online_choir_controller.dart';
import '../online/online_section.dart';
import 'choir_entry.dart';
import 'choir_scope.dart';
import 'choir_screen.dart';
import 'choir_text.dart';
import 'home_text.dart';

/// Picks a `.resonia` file and routes it: join, update, take or feedback.
Future<void> openBundleFlow(BuildContext context) async {
  final scope = ChoirScope.read(context);
  final text = CT.of(context);
  final picked = await scope.files.pick();
  if (picked == null || !context.mounted) return;
  try {
    final result = await scope.bundles.open(picked.path);
    if (!context.mounted) return;
    if (result.outcome == BundleOutcome.needsJoin) {
      await showTrainerSheet<void>(
        context,
        (sheet) => _JoinSheet(preview: result.preview!),
      );
    } else {
      toast(context, text.bundleOutcome(result.outcome));
    }
  } on BundleRejected catch (e) {
    if (context.mounted) toast(context, text.bundleProblem(e.problem));
  }
}

class _JoinSheet extends StatefulWidget {
  const _JoinSheet({required this.preview});
  final JoinPreview preview;
  @override
  State<_JoinSheet> createState() => _JoinSheetState();
}

class _JoinSheetState extends State<_JoinSheet> {
  final _name = TextEditingController();
  ChoirPart? _part;
  var _busy = false;

  @override
  void initState() {
    super.initState();
    _name.text = ChoirScope.read(context).store.myName ?? '';
  }

  @override
  void dispose() {
    _name.dispose();
    super.dispose();
  }

  Future<void> _join() async {
    final scope = ChoirScope.read(context);
    final text = CT.of(context);
    setState(() => _busy = true);
    try {
      await scope.bundles.join(
        widget.preview,
        displayName: _name.text,
        part: _part!,
      );
      if (mounted) Navigator.pop(context);
    } on BundleRejected catch (e) {
      if (!mounted) return;
      setState(() => _busy = false);
      toast(context, text.bundleProblem(e.problem));
    }
  }

  @override
  Widget build(BuildContext context) {
    final text = CT.of(context);
    final ready = _name.text.trim().isNotEmpty && _part != null;
    return Padding(
      padding: EdgeInsets.only(bottom: MediaQuery.viewInsetsOf(context).bottom),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(text.joinTitle, style: TT.h3),
          const SizedBox(height: 4),
          Text(widget.preview.choir.name, style: TT.body),
          const SizedBox(height: 14),
          TextField(
            key: const Key('join_name'),
            controller: _name,
            textCapitalization: TextCapitalization.words,
            onChanged: (_) => setState(() {}),
            decoration: choirField(text.yourName),
          ),
          const SizedBox(height: 14),
          Text(text.whichPart, style: TT.title),
          const SizedBox(height: 8),
          PartChips(
            selected: {?_part},
            onTap: (p) => setState(() => _part = p),
          ),
          const SizedBox(height: 16),
          BigButton(
            key: const Key('join_confirm'),
            label: text.join,
            busy: _busy,
            onPressed: ready ? _join : null,
          ),
        ],
      ),
    );
  }
}

class _CreateSheet extends StatefulWidget {
  const _CreateSheet();
  @override
  State<_CreateSheet> createState() => _CreateSheetState();
}

class _CreateSheetState extends State<_CreateSheet> {
  final _choir = TextEditingController();
  final _name = TextEditingController();

  @override
  void initState() {
    super.initState();
    _name.text = ChoirScope.read(context).store.myName ?? '';
  }

  @override
  void dispose() {
    _choir.dispose();
    _name.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final text = CT.of(context);
    final ready = _choir.text.trim().isNotEmpty && _name.text.trim().isNotEmpty;
    return Padding(
      padding: EdgeInsets.only(bottom: MediaQuery.viewInsetsOf(context).bottom),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(text.createChoir, style: TT.h3),
          const SizedBox(height: 14),
          TextField(
            key: const Key('create_choir_name'),
            controller: _choir,
            textCapitalization: TextCapitalization.words,
            onChanged: (_) => setState(() {}),
            decoration: choirField(text.choirName),
          ),
          const SizedBox(height: 10),
          TextField(
            key: const Key('create_my_name'),
            controller: _name,
            textCapitalization: TextCapitalization.words,
            onChanged: (_) => setState(() {}),
            decoration: choirField(text.yourName),
          ),
          const SizedBox(height: 16),
          BigButton(
            key: const Key('create_confirm'),
            label: text.create,
            onPressed: ready
                ? () async {
                    final store = ChoirScope.read(context).store;
                    final nav = Navigator.of(context);
                    await store.createChoir(_choir.text, _name.text);
                    nav.pop();
                  }
                : null,
          ),
        ],
      ),
    );
  }
}

/// The Koro tab before a choir is open: the way in, or the person's choirs.
class ChoirTab extends StatelessWidget {
  const ChoirTab({super.key, this.asTab = true, this.onOpen});
  final bool asTab;

  /// Shows an online choir in the choir mode's own tabs; given by the shell.
  final ValueChanged<String>? onOpen;

  @override
  Widget build(BuildContext context) {
    final store = ChoirScope.of(context).store;
    final text = CT.of(context);
    void create() =>
        showTrainerSheet<void>(context, (_) => const _CreateSheet());
    void openFile() => openBundleFlow(context);
    final online = OnlineChoirScope.maybeOf(context) != null;
    // Mirrored online choirs open from the online section.
    final here = [
      for (final c in store.choirs)
        if (!online || !store.isOnline(c.id)) c,
    ];
    final body = ListView(
      padding: const EdgeInsets.fromLTRB(24, 14, 24, 28),
      children: [
        if (store.loadError != null)
          Padding(
            padding: const EdgeInsets.only(bottom: 12),
            child: AppCard(
              border: TC.peach,
              child: Text(text.loadErrorBody, style: TT.body),
            ),
          ),
        if (online)
          // Server build (ADR-041): the online choir leads; choirs kept on
          // this device from packages stay reachable below it.
          OnlineChoirSection(
            onOpen: onOpen,
            autoOpen: asTab && onOpen != null,
            deviceChoirs: [
              if (here.isNotEmpty) ...[
                Caption(text.caps(text.deviceChoirs)),
                for (final choir in here) _DeviceChoirRow(choir: choir),
              ],
              TextLink(text.openPackage, onTap: openFile),
            ],
          )
        else if (here.isEmpty)
          // STRAT-03 Faz 1: two ways in, nothing else to choose.
          ChoirEntryView(
            title: text.entryTitle,
            body: text.entryFileBody,
            primary: BigButton(
              key: const Key('choir_open_package'),
              label: text.openInviteFile,
              icon: Ic.fileInput,
              onPressed: openFile,
            ),
            more: [
              ConductorEntry(
                question: text.entryConductor,
                action: OutlinedButton.icon(
                  key: const Key('choir_create'),
                  onPressed: create,
                  icon: const Icon(Ic.plus, size: 18),
                  label: Text(text.setUpChoir),
                ),
              ),
            ],
          )
        else ...[
          Semantics(header: true, child: Text(text.myChoirs, style: TT.h1)),
          const SizedBox(height: 16),
          for (final choir in here) _DeviceChoirRow(choir: choir),
          Caption(text.caps(text.joinAnother)),
          OutlinedButton.icon(
            key: const Key('choir_open_package'),
            onPressed: openFile,
            icon: const Icon(Ic.fileInput, size: 18),
            label: Text(text.openInvite),
          ),
          TextLink(text.createChoir, onTap: create),
        ],
      ],
    );
    if (asTab) return SafeArea(bottom: false, child: body);
    return Scaffold(
      backgroundColor: TC.canvas,
      appBar: AppBar(backgroundColor: TC.canvas),
      body: body,
    );
  }
}

/// A choir kept on this device: its name, my place in it, one tap to open.
class _DeviceChoirRow extends StatelessWidget {
  const _DeviceChoirRow({required this.choir});
  final Choir choir;

  @override
  Widget build(BuildContext context) {
    final store = ChoirScope.of(context).store;
    final text = CT.of(context);
    final part = store.meIn(choir.id)?.part;
    return ChoirRow(
      key: Key('choir_${choir.id}'),
      icon: Ic.users,
      title: choir.name,
      subtitle: store.isConductor(choir)
          ? '${text.conductorTag} · '
                '${text.queueCount(store.reviewQueue(choir.id).length)}'
          : part == null
          ? text.noPart
          : text.partName(part),
      onTap: () => Navigator.of(context).push(
        MaterialPageRoute<void>(builder: (_) => ChoirScreen(choirId: choir.id)),
      ),
    );
  }
}
