import 'dart:async';

import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';

/// Keeps the phone's screen on while [on] is true and this widget is shown:
/// a warm-up is followed from a music stand, not touched. Off again when
/// the app leaves the front and when the screen closes. Where the platform
/// has no such switch nothing happens.
class ScreenAwake extends StatefulWidget {
  const ScreenAwake({super.key, required this.on, required this.child});
  final bool on;
  final Widget child;

  static const channel = MethodChannel('vocalart/keep_awake');

  @override
  State<ScreenAwake> createState() => _ScreenAwakeState();
}

class _ScreenAwakeState extends State<ScreenAwake> with WidgetsBindingObserver {
  var _front = true;
  var _sent = false;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    _sync();
  }

  @override
  void didUpdateWidget(ScreenAwake old) {
    super.didUpdateWidget(old);
    _sync();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    _front = state == AppLifecycleState.resumed;
    _sync();
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    if (_sent) unawaited(_send(false));
    super.dispose();
  }

  void _sync() {
    final want = widget.on && _front;
    if (want == _sent) return;
    _sent = want;
    unawaited(_send(want));
  }

  static Future<void> _send(bool on) async {
    try {
      await ScreenAwake.channel.invokeMethod<void>('set', on);
    } on MissingPluginException {
      // No switch here: the phone's own screen timeout stands.
    } on PlatformException {
      // As above.
    }
  }

  @override
  Widget build(BuildContext context) => widget.child;
}
