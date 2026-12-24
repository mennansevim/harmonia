import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter/scheduler.dart';

import '../../app/theme/resonia_theme.dart';
import '../../app/ui/jelly.dart';

class _Spring {
  double at = 0, speed = 0;
}

/// What the note scenes (lanterns, balloons, beads) move by: springs towards
/// [goals] and the clock of the sound that is playing.
///
/// Display only: it follows a sound that has already started and never times
/// or judges anything. The ticker stops once all has come to rest.
mixin NoteMotion<T extends StatefulWidget>
    on State<T>, SingleTickerProviderStateMixin<T> {
  /// An object answers a moment after its note is asked for, close to the
  /// output latency.
  static const _lead = 0.06, _calm = 3.0;

  /// Where every spring should come to rest.
  List<double> get goals;

  /// How many objects there are.
  int get objects;

  /// Seconds into the sound at which each object sounds; null = never.
  List<double?> get onsets;

  /// Seconds at which all of them sound once more, after their own turns.
  double? get together => null;

  /// Changes with every sound that starts; null while nothing plays.
  int? get sound;

  late final Ticker _ticker = createTicker(_tick);
  final frame = ValueNotifier<int>(0);
  double _base = 0, _changedAt = 0;
  double? _soundAt;
  List<_Spring> _springs = const [];

  /// Seconds the scene has been moving.
  double now = 0;
  bool reduced = false;

  /// Seconds since something last changed.
  double get sinceChange => now - _changedAt;

  /// How far each spring is now, in the units of [goals].
  @visibleForTesting
  List<double> get lifts => [for (final s in _springs) s.at];

  double lift(int i) => _springs[i].at;

  @override
  void initState() {
    super.initState();
    _match();
    if (sound != null) _soundAt = 0;
    _ticker.start();
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    reduced = ResoniaMotion.reduced(context);
  }

  @override
  void dispose() {
    _ticker.dispose();
    frame.dispose();
    super.dispose();
  }

  void _match() {
    if (_springs.length != goals.length) {
      _springs = [for (final _ in goals) _Spring()];
    }
  }

  /// To call from didUpdateWidget: [newSound] restarts the sound's clock,
  /// [changed] only wakes the scene.
  void follow({required bool newSound, required bool changed}) {
    _match();
    if (newSound) _soundAt = sound == null ? null : now;
    if (!newSound && !changed) return;
    _changedAt = now;
    if (!_ticker.isActive) {
      _base = now;
      _ticker.start();
    }
  }

  void _tick(Duration elapsed) {
    final before = now;
    now = _base + elapsed.inMicroseconds / 1e6;
    final dt = math.min(0.5, now - before);
    final steps = math.max(1, (dt / 0.008).ceil()), h = dt / steps;
    final goals = this.goals;
    for (final (i, s) in _springs.indexed) {
      if (reduced) {
        s
          ..at = goals[i]
          ..speed = 0;
        continue;
      }
      for (var q = 0; q < steps; q++) {
        s.speed += ((goals[i] - s.at) * 130 - s.speed * 15) * h;
        s.at += s.speed * h;
      }
    }
    frame.value++;
    if (atRest) _ticker.stop();
  }

  /// Nothing moves any more; a sound still playing has lit its last object.
  bool get atRest {
    final last = onsets.fold(together ?? 0.0, (m, o) => math.max(m, o ?? 0));
    final sound = _soundAt, goals = this.goals;
    return now > _changedAt + _calm &&
        (sound == null || now > sound + last + 1.5) &&
        [
          for (final (i, s) in _springs.indexed)
            (s.at - goals[i]).abs() < 0.004 && s.speed.abs() < 0.02,
        ].every((still) => still);
  }

  /// The objects sounding now and for how long; the last ones stay lit
  /// until the sound ends.
  (Set<int>, double) get lit {
    final sound = _soundAt;
    if (sound == null) return (const {}, 0);
    double since(double onset) => now - sound - onset - _lead;
    if (together case final all? when since(all) >= 0) {
      return ({for (var i = 0; i < objects; i++) i}, since(all));
    }
    double? latest;
    for (final o in onsets) {
      if (o != null && since(o) >= 0 && o >= (latest ?? o)) latest = o;
    }
    if (latest == null) return (const {}, 0);
    return (
      {
        for (final (i, o) in onsets.indexed)
          if (o == latest) i,
      },
      since(latest),
    );
  }

  /// Now and then the eyes of object [i] close for a moment.
  bool blinks(int i) => !reduced && !atRest && (now * 0.7 + i * 1.7) % 4 < 0.09;
}

/// What the note scenes draw alike.
abstract final class NoteInk {
  /// Rings leaving a sounding object.
  static void waves(Canvas c, Offset at, double r, double since) {
    // Three waves a note, then only the open mouth says it still sounds.
    for (var q = 0; q < 3; q++) {
      final u = (since - q * 0.22) / 0.6;
      if (u <= 0 || u >= 1) continue;
      c.drawCircle(
        at,
        r + 4 + u * 20,
        JellyInk.line(Colors.white.withValues(alpha: (1 - u) * 0.55), 2.5),
      );
    }
  }

  /// Two eyes and a mouth; [k] is the size against a 31 point body.
  static void face(
    Canvas c,
    Offset at,
    double k, {
    bool sings = false,
    bool happy = false,
    bool shut = false,
  }) {
    final pen = JellyInk.line(JellyColors.face, 2.6 * k);
    for (final q in const [-1, 1]) {
      final eye = at + Offset(q * 10 * k, -1);
      if (happy || shut) {
        c.drawArc(
          Rect.fromCircle(center: eye + Offset(0, 2 * k), radius: 3.6 * k),
          math.pi,
          math.pi,
          false,
          pen,
        );
      } else {
        JellyInk.disc(c, eye.dx, eye.dy, 3.2 * k, JellyColors.face);
      }
    }
    if (sings) {
      c.drawOval(
        Rect.fromCenter(
          center: at + Offset(0, 10 * k),
          width: 8 * k,
          height: 10 * k,
        ),
        JellyInk.fill(JellyColors.face),
      );
    } else {
      c.drawArc(
        Rect.fromCircle(center: at + Offset(0, 6 * k), radius: 5 * k),
        0.2,
        math.pi - 0.4,
        false,
        pen,
      );
    }
  }
}
