import 'dart:async';

import 'package:flutter/material.dart';

import '../../trainer/ui/kit.dart';
import '../online/online_choir_controller.dart';
import 'choir_scope.dart';
import 'choir_text.dart';

/// Around the choir mode's pages: reads an online choir again when it is
/// opened, when the tab changes and when the app comes back to the front.
/// [ChoirSync] decides whether a read is due.
class ChoirAutoRefresh extends StatefulWidget {
  const ChoirAutoRefresh({
    super.key,
    required this.choirId,
    required this.tab,
    required this.child,
  });

  /// Null outside the choir mode: nothing is read.
  final String? choirId;
  final String tab;
  final Widget child;
  @override
  State<ChoirAutoRefresh> createState() => _ChoirAutoRefreshState();
}

class _ChoirAutoRefreshState extends State<ChoirAutoRefresh>
    with WidgetsBindingObserver {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    // Signing in finishes after the first frame; hear about it.
    OnlineChoirScope.maybeOf(context);
    _refresh();
  }

  @override
  void didUpdateWidget(ChoirAutoRefresh old) {
    super.didUpdateWidget(old);
    if (old.choirId != widget.choirId || old.tab != widget.tab) _refresh();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed) _refresh();
  }

  void _refresh() {
    // After the frame: a refresh may redraw the pages being built now.
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final id = widget.choirId;
      if (!mounted || id == null) return;
      // Read, not watched: the store's own changes must not ask again.
      final store = context.getInheritedWidgetOfExactType<ChoirScope>()?.store;
      if (store != null) unawaited(store.sync.refresh(id));
    });
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => widget.child;
}

/// A screen that records or plays: the choir is not read again under it.
mixin ChoirRefreshHold<T extends StatefulWidget> on State<T> {
  late final VoidCallback _release;

  @override
  void initState() {
    super.initState();
    _release = ChoirScope.read(context).store.sync.hold();
  }

  @override
  void dispose() {
    _release();
    super.dispose();
  }
}

/// "Last updated 14:32" with a way to update now. With [onlyWhenFailed] it
/// shows only while the last read failed. Nothing for a device choir.
class ChoirSyncLine extends StatefulWidget {
  const ChoirSyncLine({
    super.key,
    required this.choirId,
    this.onlyWhenFailed = false,
  });
  final String choirId;
  final bool onlyWhenFailed;
  @override
  State<ChoirSyncLine> createState() => _ChoirSyncLineState();
}

class _ChoirSyncLineState extends State<ChoirSyncLine> {
  var _busy = false;

  Future<void> _update() async {
    setState(() => _busy = true);
    await ChoirScope.read(
      context,
    ).store.sync.refresh(widget.choirId, force: true);
    if (mounted) setState(() => _busy = false);
  }

  @override
  Widget build(BuildContext context) {
    final store = ChoirScope.of(context).store;
    final text = CT.of(context);
    final failed = store.sync.failed(widget.choirId);
    if (!store.isOnline(widget.choirId) || (widget.onlyWhenFailed && !failed)) {
      return const SizedBox.shrink();
    }
    final at = store.sync.lastAt(widget.choirId)?.toLocal();
    final m = MaterialLocalizations.of(context);
    final now = store.now;
    final today =
        at != null &&
        at.year == now.year &&
        at.month == now.month &&
        at.day == now.day;
    final time = at == null
        ? null
        : [
            if (!today) m.formatMediumDate(at),
            m.formatTimeOfDay(TimeOfDay.fromDateTime(at)),
          ].join(' · ');
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 6),
      child: Wrap(
        crossAxisAlignment: WrapCrossAlignment.center,
        spacing: 10,
        children: [
          Text(
            failed ? text.syncFailed(time) : text.syncedAt(time),
            key: const Key('choir_sync_line'),
            style: TT.small,
          ),
          TextButton(
            key: const Key('choir_sync_now'),
            onPressed: _busy ? null : _update,
            child: Text(_busy ? text.syncing : text.syncNow),
          ),
        ],
      ),
    );
  }
}
