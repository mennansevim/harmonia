import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../../domain/lang.dart';
import '../content/did_you_know.dart';
import '../ui/kit.dart';

/// Launch screen: the badge, a short loading bar and one "Did you know?"
/// fact. Ends by itself after [duration]; a tap skips it.
class LaunchSplash extends StatefulWidget {
  const LaunchSplash({
    super.key,
    required this.onDone,
    this.duration = const Duration(milliseconds: 2800),
    this.random,
  });

  final VoidCallback onDone;
  final Duration duration;
  final math.Random? random;

  @override
  State<LaunchSplash> createState() => _LaunchSplashState();
}

class _LaunchSplashState extends State<LaunchSplash>
    with SingleTickerProviderStateMixin {
  late final DidYouKnow _fact = pickDidYouKnow(widget.random ?? math.Random());
  late final AnimationController _bar =
      AnimationController(vsync: this, duration: widget.duration)
        ..addStatusListener((status) {
          if (status == AnimationStatus.completed) _finish();
        })
        ..forward();
  bool _finished = false;

  void _finish() {
    if (_finished) return;
    _finished = true;
    widget.onDone();
  }

  @override
  void dispose() {
    _bar.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => Scaffold(
    // Same cream as the native launch screen: no flash between the two.
    backgroundColor: TC.canvas,
    body: GestureDetector(
      key: const Key('launch_splash'),
      behavior: HitTestBehavior.opaque,
      onTap: _finish,
      child: SafeArea(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 32),
          child: Column(
            children: [
              const Spacer(flex: 3),
              const TrainerBadge(color: TC.primary, icon: Ic.music2, size: 84),
              const SizedBox(height: 28),
              SizedBox(
                width: 160,
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(4),
                  child: AnimatedBuilder(
                    animation: _bar,
                    builder: (context, _) => LinearProgressIndicator(
                      value: _bar.value,
                      minHeight: 5,
                      backgroundColor: TC.primarySoft,
                      color: TC.primary,
                      semanticsLabel: tr('Yükleniyor', 'Loading'),
                    ),
                  ),
                ),
              ),
              const Spacer(flex: 2),
              const Icon(Ic.sparkles, color: TC.primary, size: 26),
              const SizedBox(height: 10),
              Text(
                tr('Biliyor muydunuz?', 'Did you know?'),
                style: TT.h3,
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 8),
              Text(
                _fact.text,
                key: const Key('launch_fact'),
                textAlign: TextAlign.center,
                style: TT.body.copyWith(fontSize: 15),
              ),
              const Spacer(flex: 3),
            ],
          ),
        ),
      ),
    ),
  );
}
