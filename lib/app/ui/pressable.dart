import 'package:flutter/widgets.dart';

import '../theme/resonia_theme.dart';

/// How a [Pressable] answers a finger.
enum PressFeel {
  /// Shrinks slightly while held (a pill button).
  squeeze,

  /// Moves down onto its hard shadow while held (a raised card or button).
  sink,

  /// No transform of its own: [Pressable.builder] moves only the part that
  /// should move, e.g. with a [PressSink] around a node's disc.
  none,
}

/// The app's one press behaviour (UX-PRESS-01), shared by both UI trees:
/// it tracks the finger, gives instant visual feedback with
/// [ResoniaMotion.press], plays the gated [pressHaptic] and then calls
/// [onTap]. Visual feedback is a transform only, so the layout never moves
/// under the finger; reduced motion snaps instead of animating.
///
/// [builder] gets `pressed` for anything the press changes besides the
/// transform, such as a shadow that disappears as a card sinks. Semantics
/// stay with the caller, who knows the control's label and role.
class Pressable extends StatefulWidget {
  const Pressable({
    super.key,
    required this.onTap,
    required this.builder,
    this.feel = PressFeel.squeeze,
    this.sinkDepth = 0,
    this.excludeFromSemantics = false,
  });

  /// Null disables the control: no feedback, no haptic.
  final VoidCallback? onTap;
  final Widget Function(BuildContext context, bool pressed) builder;
  final PressFeel feel;

  /// How far a [PressFeel.sink] control moves down, in logical pixels.
  final double sinkDepth;
  final bool excludeFromSemantics;

  @override
  State<Pressable> createState() => _PressableState();
}

class _PressableState extends State<Pressable> {
  bool _down = false;

  void _set(bool down) {
    if (_down != down) setState(() => _down = down);
  }

  @override
  void didUpdateWidget(Pressable old) {
    super.didUpdateWidget(old);
    // Disabled mid-press (e.g. it turned busy): don't stay pushed in.
    if (widget.onTap == null) _down = false;
  }

  @override
  Widget build(BuildContext context) {
    final enabled = widget.onTap != null;
    final pressed = enabled && _down;
    final content = widget.builder(context, pressed);
    final Widget moved = switch (widget.feel) {
      PressFeel.squeeze => AnimatedScale(
        scale: pressed ? ResoniaMotion.pressScale : 1,
        duration: ResoniaMotion.of(context, ResoniaMotion.press),
        curve: ResoniaMotion.curve,
        child: content,
      ),
      PressFeel.sink => PressSink(
        pressed: pressed,
        depth: widget.sinkDepth,
        child: content,
      ),
      PressFeel.none => content,
    };
    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      excludeFromSemantics: widget.excludeFromSemantics,
      onTapDown: enabled ? (_) => _set(true) : null,
      onTapUp: enabled ? (_) => _set(false) : null,
      onTapCancel: () => _set(false),
      onTap: enabled
          ? () {
              pressHaptic(context);
              widget.onTap!();
            }
          : null,
      child: moved,
    );
  }
}

/// Moves [child] down by [depth] while [pressed], with the press timing.
/// A transform only: the layout box stays where it is.
class PressSink extends StatelessWidget {
  const PressSink({
    super.key,
    required this.pressed,
    required this.depth,
    required this.child,
  });

  final bool pressed;
  final double depth;
  final Widget child;

  @override
  Widget build(BuildContext context) => TweenAnimationBuilder<double>(
    tween: Tween(end: pressed ? depth : 0),
    duration: ResoniaMotion.of(context, ResoniaMotion.press),
    curve: ResoniaMotion.curve,
    child: child,
    builder: (context, dy, child) =>
        Transform.translate(offset: Offset(0, dy), child: child),
  );
}
