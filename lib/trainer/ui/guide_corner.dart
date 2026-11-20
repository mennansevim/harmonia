import 'package:flutter/material.dart';

import '../../app/theme/resonia_theme.dart';
import '../../domain/lang.dart';
import 'kit.dart';
import 'mascot_catalog.dart';
import 'motion.dart';

/// One thing the guide bird wants to tell the learner. [id] is stable for
/// the fact it reports (e.g. "review-2026-11-12"), so the same fact is
/// announced once and not again on every rebuild.
@immutable
class GuideNotice {
  const GuideNotice(this.id, this.message);
  final String id;
  final String message;
}

/// The guide bird in the corner of the home shell. It is not on screen
/// until [notice] carries something new: then it hops up from behind the
/// bottom bar, says it silently in a bubble, and leaves again. A tap on
/// the bubble or the bird sends it away at once.
///
/// It only speaks: it never scores, measures or decides anything.
class GuideCorner extends StatefulWidget {
  const GuideCorner({super.key, this.notice});

  /// The current notice, or null when there is nothing to say.
  final GuideNotice? notice;

  /// How long a line stays up before the bird leaves.
  static const stay = Duration(seconds: 7);

  @override
  State<GuideCorner> createState() => _GuideCornerState();
}

class _GuideCornerState extends State<GuideCorner>
    with TickerProviderStateMixin {
  static const _size = 64.0;

  late final AnimationController _out = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 380),
  )..addStatusListener(_outChanged);
  // A controller, not a Timer: it stops with the widget and never leaves
  // a pending timer behind.
  late final AnimationController _stay = AnimationController(
    vsync: this,
    duration: GuideCorner.stay,
  )..addStatusListener(_stayChanged);

  final _announced = <String>{};
  GuideNotice? _shown;

  @override
  void initState() {
    super.initState();
    // Create both now: a bird that never spoke must not build them in
    // dispose().
    _out;
    _stay;
    _consider();
  }

  @override
  void didUpdateWidget(GuideCorner old) {
    super.didUpdateWidget(old);
    if (old.notice?.id != widget.notice?.id) _consider();
  }

  void _consider() {
    final notice = widget.notice;
    if (notice == null || !_announced.add(notice.id)) return;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) _say(notice);
    });
  }

  void _say(GuideNotice notice) {
    // Silent (user decision 2026-11-20): the bird never whistles.
    setState(() => _shown = notice);
    if (ResoniaMotion.reduced(context)) {
      _out.value = 1;
    } else {
      _out.forward();
    }
    _stay.forward(from: 0);
  }

  void _dismiss() {
    _stay.stop();
    if (_shown == null) return;
    if (ResoniaMotion.reduced(context)) {
      _out.value = 0;
    } else {
      _out.reverse();
    }
  }

  void _outChanged(AnimationStatus status) {
    if (status == AnimationStatus.dismissed && mounted && _shown != null) {
      setState(() => _shown = null);
    }
  }

  void _stayChanged(AnimationStatus status) {
    if (status == AnimationStatus.completed && mounted) _dismiss();
  }

  @override
  void dispose() {
    _out.dispose();
    _stay.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final shown = _shown;
    // Nothing to say: nothing on screen, and nothing in the way of a tap.
    if (shown == null) return const SizedBox.shrink();
    final rise = CurvedAnimation(parent: _out, curve: Motion.spring);
    // Without the helper only the line remains; the bubble itself dismisses.
    final bird = mascotEnabled(context);
    return Padding(
      padding: const EdgeInsets.only(left: 16, right: 10),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.end,
        crossAxisAlignment: CrossAxisAlignment.end,
        children: [
          Flexible(
            child: Padding(
              padding: const EdgeInsets.only(bottom: 18, right: 8),
              child: FadeTransition(
                opacity: _out,
                child: ScaleTransition(
                  scale: rise,
                  alignment: Alignment.bottomRight,
                  child: _Bubble(message: shown.message, onTap: _dismiss),
                ),
              ),
            ),
          ),
          if (bird)
            Semantics(
              button: true,
              label: tr('Ses rehberini kapat', 'Dismiss the voice guide'),
              child: GestureDetector(
                key: const Key('guide_corner'),
                behavior: HitTestBehavior.opaque,
                onTap: _dismiss,
                child: SizedBox.square(
                  dimension: _size,
                  child: AnimatedBuilder(
                    animation: rise,
                    builder: (context, _) => Transform.translate(
                      // Comes up from behind the bottom bar and goes back.
                      offset: Offset(0, (_size + 8) * (1 - rise.value) - 10),
                      child: const MascotView(
                        MascotState.encourage,
                        size: _size,
                        still: true,
                      ),
                    ),
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }
}

class _Bubble extends StatelessWidget {
  const _Bubble({required this.message, required this.onTap});
  final String message;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) => Semantics(
    liveRegion: true,
    label: message,
    excludeSemantics: true,
    child: GestureDetector(
      key: const Key('guide_corner_bubble'),
      onTap: onTap,
      child: Container(
        constraints: const BoxConstraints(maxWidth: 300),
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
        decoration: BoxDecoration(
          color: TC.card,
          borderRadius: const BorderRadius.only(
            topLeft: Radius.circular(16),
            topRight: Radius.circular(16),
            bottomLeft: Radius.circular(16),
            bottomRight: Radius.circular(4),
          ),
          border: Border.all(color: TC.line),
          boxShadow: [BoxShadow(color: TC.cardShadow, offset: Offset(0, 3))],
        ),
        child: Text(message, style: TT.body.copyWith(color: TC.ink)),
      ),
    ),
  );
}
