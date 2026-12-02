import 'dart:async';
import 'dart:math' as math;

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../app/theme/resonia_theme.dart';
import '../../application/single_tone_session.dart';
import '../../domain/audio/pitch_deviation.dart';
import '../../domain/audio/live_pitch_tracker.dart';
import '../../domain/audio/recording_pitch_analyzer.dart';
import '../../domain/audio/yin_pitch_frame_analyzer.dart';
import '../../domain/lang.dart';
import '../sing/trainer_pitch_sing_session.dart';
import '../ui/audio_reactive_orb.dart';
import '../ui/kit.dart';
import '../ui/mascot_catalog.dart';

/// The optional, unscored "sing it back" card of a pitch lesson.
///
/// Everything this widget adds is display only: the orb follows the live
/// input level, the meter follows a live pitch estimate, and the small
/// celebration marks a *measured* attempt in the target octave. None of it
/// is a score, none of it is written to progress, and the outcome shown
/// still comes only from the session's whole-recording analysis.
class PitchSingCard extends StatefulWidget {
  const PitchSingCard({
    super.key,
    required this.targetLabel,
    required this.color,
    required this.session,
    required this.status,
    required this.statusSemantics,
    required this.action,
    this.result,
    this.source,
    this.octaveShift = 0,
    this.onListenBack,
  });

  /// Plays the learner's last take; null hides the button (no take, or an
  /// attempt is running).
  final VoidCallback? onListenBack;

  final String targetLabel;
  final Color color;
  final TrainerPitchSingSession? session;

  /// Whole octaves the target sits away from the lesson note because of the
  /// learner's measured range; non-zero shows a short note on the card.
  final int octaveShift;

  /// Current phase/outcome line (owned by the lesson flow).
  final String status;
  final String statusSemantics;

  /// Calibrate / start / stop button.
  final Widget action;

  /// Neutral not-counted box or the diagnostic scale, after an attempt.
  final Widget? result;
  final String? source;

  @override
  State<PitchSingCard> createState() => _PitchSingCardState();
}

/// Says the target was moved into the learner's measured range, so the
/// sung note never sits in another octave without the learner knowing.
String singOctaveNote(int shift) {
  final n = shift.abs();
  final count = n == 1 ? tr('bir', 'one') : '$n';
  return shift < 0
      ? tr(
          'Aralığına göre $count oktav aşağıda söylüyorsun.',
          n == 1
              ? 'Moved down $count octave to fit your range.'
              : 'Moved down $count octaves to fit your range.',
        )
      : tr(
          'Aralığına göre $count oktav yukarıda söylüyorsun.',
          n == 1
              ? 'Moved up $count octave to fit your range.'
              : 'Moved up $count octaves to fit your range.',
        );
}

/// True for an attempt that was measured in the target octave. A wrong
/// octave or an unmeasured attempt never celebrates.
bool singMeasuredInOctave(TrainerPitchSingSession? session) {
  final outcome = session?.diagnosticOutcome;
  if (session == null ||
      session.phase != SingleToneSessionPhase.finished ||
      outcome == null ||
      outcome.needsRetry) {
    return false;
  }
  return outcome.deviation?.octaveOffset == 0;
}

class _PitchSingCardState extends State<PitchSingCard> {
  final _level = ValueNotifier<double>(-60);
  final _live = ValueNotifier<PitchDeviation?>(null);
  StreamSubscription<double>? _levelSub;
  StreamSubscription<List<double>>? _samplesSub;
  late final LivePitchTracker _tracker = LivePitchTracker(onPitch: _onPitch);
  SingleToneSessionPhase? _seen;
  TrainerPitchSingSession? _seenSession;
  int _silentHops = 0;
  int _cheer = 0;

  bool get _reduced => ResoniaMotion.reduced(context);

  @override
  void initState() {
    super.initState();
    _sync(initial: true);
  }

  @override
  void didUpdateWidget(PitchSingCard old) {
    super.didUpdateWidget(old);
    _sync();
  }

  @override
  void dispose() {
    _stopLive();
    unawaited(_tracker.close());
    _level.dispose();
    _live.dispose();
    super.dispose();
  }

  /// Follows the session phase: live streams only while the learner sings,
  /// and one celebration per newly measured in-octave attempt.
  void _sync({bool initial = false}) {
    final session = widget.session;
    if (!identical(session, _seenSession)) {
      _seenSession = session;
      _seen = null;
      _cheer = 0;
    }
    final phase = session?.phase;
    if (phase == _seen) return;
    _seen = phase;
    if (phase == SingleToneSessionPhase.responding ||
        phase == SingleToneSessionPhase.calibrating) {
      _startLive(session!);
    } else {
      _stopLive();
    }
    if (!initial && singMeasuredInOctave(session)) {
      _cheer++;
      unawaited(HapticFeedback.lightImpact());
    }
  }

  void _startLive(TrainerPitchSingSession session) {
    _stopLive();
    _levelSub = session.liveInputLevelDb?.listen((db) => _level.value = db);
    // Pitch only while singing; calibration is a quiet room by design.
    if (session.phase != SingleToneSessionPhase.responding) return;
    final live = session.liveSampleSource;
    if (live == null) return;
    _tracker.reset();
    _samplesSub = live.liveSamples.listen(
      (chunk) => _tracker.add(chunk, live.liveSampleRateHz),
    );
  }

  void _stopLive() {
    unawaited(_levelSub?.cancel());
    unawaited(_samplesSub?.cancel());
    _levelSub = null;
    _samplesSub = null;
    _level.value = -60;
    _live.value = null;
    _silentHops = 0;
  }

  void _onPitch(double? hz) {
    final session = widget.session;
    if (session == null) return;
    if (hz == null) {
      // Short gaps keep the last reading so the marker does not flicker.
      if (++_silentHops > 8) _live.value = null;
      return;
    }
    _silentHops = 0;
    final next = PitchDeviation(
      detectedHz: hz,
      targetHz: session.target.frequencyHz,
    );
    final prev = _live.value;
    if (prev == null || prev.octaveOffset != next.octaveOffset || _reduced) {
      _live.value = next;
      return;
    }
    // Gentle smoothing for the display; the reading itself is unchanged.
    final cents =
        prev.absoluteCents + (next.absoluteCents - prev.absoluteCents) * 0.35;
    _live.value = PitchDeviation(
      detectedHz: session.target.frequencyHz * _centsToRatio(cents),
      targetHz: session.target.frequencyHz,
    );
  }

  @override
  Widget build(BuildContext context) {
    final session = widget.session;
    final phase = session?.phase;
    final celebrate = singMeasuredInOctave(session);
    final ms = _reduced ? 0 : 260;
    return AppCard(
      key: const Key('sing_card'),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Icon(Ic.mic, color: widget.color),
              const SizedBox(width: 10),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      tr('İsteğe bağlı ses kontrolü', 'Optional voice check'),
                      style: TT.title,
                    ),
                    const SizedBox(height: 2),
                    Text(
                      tr(
                        'İstersen dene, istersen atla.',
                        'Try it if you like, or skip it.',
                      ),
                      key: const Key('sing_optional_hint'),
                      style: TT.small,
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 8),
              Tag(tr('PUANSIZ', 'UNSCORED'), color: TC.muted),
            ],
          ),
          const SizedBox(height: 14),
          _Hero(
            phase: phase,
            celebrate: celebrate,
            cheer: _cheer,
            level: _level,
            color: widget.color,
            targetLabel: widget.targetLabel,
            reduced: _reduced,
          ),
          if (widget.octaveShift != 0) ...[
            const SizedBox(height: 10),
            Text(
              singOctaveNote(widget.octaveShift),
              key: const Key('sing_octave_note'),
              textAlign: TextAlign.center,
              style: TT.small,
            ),
          ],
          if (session != null) ...[
            const SizedBox(height: 14),
            SingStepper(phase: session.phase, color: widget.color),
          ],
          if (phase == SingleToneSessionPhase.responding) ...[
            const SizedBox(height: 12),
            ValueListenableBuilder<PitchDeviation?>(
              valueListenable: _live,
              builder: (context, live, _) => SingLiveMeter(
                reading: live,
                color: widget.color,
                targetLabel: widget.targetLabel,
                reduced: _reduced,
              ),
            ),
          ],
          const SizedBox(height: 10),
          AnimatedSwitcher(
            duration: Duration(milliseconds: ms),
            child: Text(
              widget.status,
              key: const Key('sing_diagnostic_status'),
              style: TT.small.copyWith(color: TC.body),
              semanticsLabel: widget.statusSemantics,
            ),
          ),
          if (celebrate) ...[
            const SizedBox(height: 12),
            SingCelebration(
              shot: _cheer,
              deviation: session!.diagnosticOutcome!.deviation!,
              targetLabel: widget.targetLabel,
              reduced: _reduced,
            ),
          ],
          if (widget.result != null) ...[
            const SizedBox(height: 12),
            widget.result!,
          ],
          if (widget.onListenBack != null) ...[
            const SizedBox(height: 10),
            OutlinedButton.icon(
              key: const Key('sing_listen_back'),
              onPressed: widget.onListenBack,
              icon: const Icon(Ic.volume2),
              label: Text(tr('Kaydını dinle', 'Listen to your take')),
            ),
            const SizedBox(height: 4),
            Text(
              tr(
                'Son denemen yalnız bu cihazda geçici olarak durur; yeni '
                    'denemede ve dersten çıkınca silinir.',
                'Your last take is kept only temporarily on this device; it is '
                    'deleted on the next attempt and when you leave the lesson.',
              ),
              key: const Key('sing_listen_back_note'),
              style: TT.small,
            ),
          ],
          if (widget.source != null) ...[
            const SizedBox(height: 6),
            Text(
              widget.source!,
              key: const Key('sing_diagnostic_source'),
              style: TT.small,
            ),
          ],
          const SizedBox(height: 12),
          widget.action,
        ],
      ),
    );
  }
}

double _centsToRatio(double cents) => math.pow(2, cents / 1200).toDouble();

/// The big visual in the middle of the card: the live orb while the
/// microphone or reference runs, a still glyph at rest, and a lime tick
/// that pops in after a measured in-octave attempt. Only finite animations
/// run at rest, so the card never keeps the frame clock busy.
class _Hero extends StatelessWidget {
  const _Hero({
    required this.phase,
    required this.celebrate,
    required this.cheer,
    required this.level,
    required this.color,
    required this.targetLabel,
    required this.reduced,
  });

  final SingleToneSessionPhase? phase;
  final bool celebrate;
  final int cheer;
  final ValueListenable<double> level;
  final Color color;
  final String targetLabel;
  final bool reduced;

  static const _live = {
    SingleToneSessionPhase.calibrating,
    SingleToneSessionPhase.preparing,
    SingleToneSessionPhase.referencePlaying,
    SingleToneSessionPhase.waiting,
    SingleToneSessionPhase.responding,
    SingleToneSessionPhase.assessing,
    SingleToneSessionPhase.analyzing,
  };

  IconData get _icon => switch (phase) {
    SingleToneSessionPhase.referencePlaying => Ic.volume2,
    SingleToneSessionPhase.waiting => Ic.hourglass,
    SingleToneSessionPhase.assessing ||
    SingleToneSessionPhase.analyzing => Ic.audioLines,
    _ => Ic.mic,
  };

  @override
  Widget build(BuildContext context) {
    final Widget visual;
    final mascotOn = mascotEnabled(context);
    if (phase == SingleToneSessionPhase.referencePlaying && mascotOn) {
      // The bird listens to the reference with the learner; the microphone
      // is not recording yet, so there is no level to react to.
      visual = const MascotView(
        MascotState.listening,
        key: Key('sing_listen_clip'),
        size: 132,
        playClip: true,
      );
    } else if (_live.contains(phase)) {
      final hearing =
          phase == SingleToneSessionPhase.responding ||
          phase == SingleToneSessionPhase.calibrating;
      visual = ValueListenableBuilder<double>(
        key: const Key('sing_orb'),
        valueListenable: level,
        builder: (context, db, _) => AudioReactiveOrb(
          phase: hearing ? OrbPhase.listening : OrbPhase.idle,
          levelDb: db,
          size: 132,
          rings: 4,
          style: OrbStyle.dots,
          icon: _icon,
        ),
      );
    } else if (celebrate && !mascotOn) {
      // No helper: the tick alone says the note was matched.
      visual = _Disc(
        key: Key('sing_done_badge'),
        fill: TC.sun,
        ring: TC.limeShadow,
        icon: Ic.check,
        iconColor: TC.onSun,
      );
    } else if (celebrate) {
      visual = TweenAnimationBuilder<double>(
        key: ValueKey('sing_done_$cheer'),
        tween: Tween(begin: reduced ? 1 : 0.85, end: 1),
        duration: reduced ? Duration.zero : ResoniaMotion.celebrate,
        curve: Curves.easeOutBack,
        builder: (context, t, child) => Transform.scale(scale: t, child: child),
        // Measured in the target octave only (singMeasuredInOctave): the
        // calm good-note clip, with the tick on its corner.
        child: SizedBox.square(
          key: Key('sing_done_badge'),
          dimension: 132,
          child: Stack(
            children: [
              MascotView(MascotState.correct, size: 132, playClip: true),
              Positioned(
                right: 4,
                bottom: 4,
                child: SizedBox.square(
                  dimension: 40,
                  child: FittedBox(
                    child: _Disc(
                      fill: TC.sun,
                      ring: TC.limeShadow,
                      icon: Ic.check,
                      iconColor: TC.onSun,
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      );
    } else {
      visual = _Disc(
        fill: soft(color),
        ring: color.withValues(alpha: 0.35),
        icon: Ic.mic,
        iconColor: color,
      );
    }
    return ExcludeSemantics(
      child: SizedBox(
        height: 132,
        child: Row(
          children: [
            SizedBox.square(dimension: 132, child: Center(child: visual)),
            const SizedBox(width: 14),
            Expanded(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(tr('Hedef nota', 'Target note'), style: TT.small),
                  Text(
                    targetLabel,
                    key: const Key('sing_target'),
                    style: TT.display.copyWith(color: TC.ink),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _Disc extends StatelessWidget {
  const _Disc({
    super.key,
    required this.fill,
    required this.ring,
    required this.icon,
    required this.iconColor,
  });
  final Color fill, ring;
  final IconData icon;
  final Color iconColor;
  @override
  Widget build(BuildContext context) => Container(
    width: 84,
    height: 84,
    decoration: BoxDecoration(
      color: fill,
      shape: BoxShape.circle,
      border: Border.all(color: ring, width: 3),
    ),
    child: Icon(icon, color: iconColor, size: 34),
  );
}

/// Dinle → Bekle → Söyle → Kontrol with an icon per step; the current one
/// is filled in the lesson colour, finished ones carry a tick.
class SingStepper extends StatelessWidget {
  const SingStepper({super.key, required this.phase, required this.color});
  final SingleToneSessionPhase phase;
  final Color color;

  int get _at => switch (phase) {
    SingleToneSessionPhase.referencePlaying => 0,
    SingleToneSessionPhase.waiting => 1,
    SingleToneSessionPhase.responding => 2,
    SingleToneSessionPhase.assessing || SingleToneSessionPhase.analyzing => 3,
    SingleToneSessionPhase.finished => 4,
    _ => -1,
  };

  @override
  Widget build(BuildContext context) {
    final reduced = ResoniaMotion.reduced(context);
    final steps = [
      (tr('Dinle', 'Listen'), Ic.ear),
      (tr('Bekle', 'Wait'), Ic.hourglass),
      (tr('Söyle', 'Sing'), Ic.mic),
      (tr('Kontrol', 'Check'), Ic.audioLines),
    ];
    final at = _at;
    return ExcludeSemantics(
      child: Row(
        children: [
          for (var i = 0; i < steps.length; i++) ...[
            Expanded(
              child: Column(
                children: [
                  AnimatedContainer(
                    key: Key('sing_step_$i${i == at ? '_current' : ''}'),
                    duration: reduced ? Duration.zero : ResoniaMotion.enter,
                    curve: Curves.easeOutBack,
                    width: i == at ? 40 : 30,
                    height: i == at ? 40 : 30,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      color: i < at
                          ? TC.ink
                          : i == at
                          ? color
                          : TC.canvas,
                      border: Border.all(
                        color: i <= at ? Colors.transparent : TC.line,
                      ),
                      boxShadow: i == at
                          ? [
                              BoxShadow(
                                color: color.withValues(alpha: 0.35),
                                blurRadius: 10,
                              ),
                            ]
                          : null,
                    ),
                    child: Icon(
                      i < at ? Ic.check : steps[i].$2,
                      size: i == at ? 20 : 15,
                      color: i <= at ? Colors.white : TC.faint,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    steps[i].$1,
                    style: TT.small.copyWith(
                      color: i == at ? color : TC.muted,
                      fontWeight: i == at ? FontWeight.w800 : FontWeight.w500,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ],
      ),
    );
  }
}

/// Live, display-only pitch hint while singing: a marker on a Pes–Tiz line
/// with the target in the middle. It glows more as it nears the centre,
/// continuously and without a pass/fail threshold. A wrong octave shows no
/// marker at all, so it can never look close to the target.
class SingLiveMeter extends StatelessWidget {
  const SingLiveMeter({
    super.key,
    required this.reading,
    required this.color,
    required this.targetLabel,
    required this.reduced,
  });

  final PitchDeviation? reading;
  final Color color;
  final String targetLabel;
  final bool reduced;

  @override
  Widget build(BuildContext context) {
    final r = reading;
    final inOctave = r != null && r.octaveOffset == 0;
    final cents = inOctave ? r.absoluteCents.clamp(-100.0, 100.0) : 0.0;
    final near = inOctave ? 1 - cents.abs() / 100 : 0.0;
    final String hint;
    if (r == null) {
      hint = tr('Sesini bekliyorum…', 'Waiting for your voice…');
    } else if (!inOctave) {
      hint = tr(
        r.octaveOffset > 0
            ? 'Bir oktav tiz duyuluyor · hedef perde değil'
            : 'Bir oktav pes duyuluyor · hedef perde değil',
        r.octaveOffset > 0
            ? 'Sounds an octave high · not the target pitch'
            : 'Sounds an octave low · not the target pitch',
      );
    } else if (r.absoluteCents > 0) {
      hint = tr('Hedefin üstündesin ↓', 'Above the target ↓');
    } else {
      hint = tr('Hedefin altındasın ↑', 'Below the target ↑');
    }
    return Container(
      key: const Key('sing_live_meter'),
      padding: const EdgeInsets.fromLTRB(12, 10, 12, 10),
      decoration: BoxDecoration(
        color: TC.canvas,
        borderRadius: BorderRadius.circular(12),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          SizedBox(
            height: 30,
            child: LayoutBuilder(
              builder: (context, c) {
                final mid = c.maxWidth / 2;
                final x = mid + cents / 100 * (mid - 12);
                return Stack(
                  clipBehavior: Clip.none,
                  children: [
                    Positioned(
                      left: 0,
                      right: 0,
                      top: 13,
                      child: Container(
                        height: 4,
                        decoration: BoxDecoration(
                          gradient: LinearGradient(
                            colors: [
                              TC.line,
                              color.withValues(alpha: 0.45),
                              TC.line,
                            ],
                          ),
                          borderRadius: BorderRadius.circular(4),
                        ),
                      ),
                    ),
                    Positioned(
                      left: mid - 1,
                      top: 3,
                      child: Container(width: 2, height: 24, color: TC.ink),
                    ),
                    if (inOctave)
                      AnimatedPositioned(
                        key: const Key('sing_live_marker'),
                        duration: Duration(milliseconds: reduced ? 0 : 90),
                        left: x - 12,
                        top: 3,
                        child: Container(
                          width: 24,
                          height: 24,
                          decoration: BoxDecoration(
                            shape: BoxShape.circle,
                            color: Color.lerp(TC.faint, color, near),
                            border: Border.all(color: Colors.white, width: 2),
                            boxShadow: [
                              BoxShadow(
                                color: color.withValues(alpha: 0.5 * near),
                                blurRadius: 4 + 12 * near,
                                spreadRadius: 2 * near,
                              ),
                            ],
                          ),
                        ),
                      ),
                  ],
                );
              },
            ),
          ),
          const SizedBox(height: 4),
          Row(
            children: [
              Text(tr('Pes', 'Low'), style: TT.small),
              Expanded(
                child: Text(
                  targetLabel,
                  textAlign: TextAlign.center,
                  style: TT.small.copyWith(
                    color: TC.ink,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
              Text(tr('Tiz', 'High'), style: TT.small),
            ],
          ),
          const SizedBox(height: 6),
          Text(
            hint,
            key: const Key('sing_live_hint'),
            style: TT.title.copyWith(color: TC.ink),
          ),
          Text(
            tr('Canlı tahmin · puan değil', 'Live estimate · not a score'),
            style: TT.small,
          ),
        ],
      ),
    );
  }
}

/// What to change next time after a measured in-octave attempt: the
/// direction and, within a semitone, the measured distance in cents
/// ("Do4'ün 18 sent altında"). Display only: no tolerance band, no verdict.
/// Beyond a semitone it is another note, so no number is given.
String singFeedbackText(PitchDeviation deviation, String targetLabel) {
  final cents = deviation.absoluteCents.round();
  if (cents.abs() > 100) {
    return tr(
      'Başka bir notaya kaydın; hedefi tekrar dinleyip dene.',
      'You drifted to another note; listen again and retry.',
    );
  }
  if (cents == 0) {
    return tr(
      'Hedef perdenin üstüne denk geldin ($targetLabel).',
      'You landed on the target pitch ($targetLabel).',
    );
  }
  final n = cents.abs();
  return cents > 0
      ? tr(
          '$targetLabel notasının $n sent üstündeydin; bir dahakine azıcık '
              'alçalt.',
          '$n cents above $targetLabel; come down a touch next time.',
        )
      : tr(
          '$targetLabel notasının $n sent altındaydın; bir dahakine azıcık '
              'yükselt.',
          '$n cents below $targetLabel; go up a touch next time.',
        );
}

/// A small lime banner after a measured attempt in the target octave: it
/// celebrates that the voice was measured, and says which way to move next
/// time. It is not an accuracy verdict and never appears for a wrong octave
/// or an attempt that did not count.
class SingCelebration extends StatelessWidget {
  const SingCelebration({
    super.key,
    required this.shot,
    required this.deviation,
    required this.targetLabel,
    required this.reduced,
  });

  final int shot;
  final PitchDeviation deviation;
  final String targetLabel;
  final bool reduced;

  @override
  Widget build(BuildContext context) {
    final next = singFeedbackText(deviation, targetLabel);
    final text = tr(
      'Sesin ölçüldü, güzel deneme! $next',
      'Your voice was measured, nice try! $next',
    );
    return TweenAnimationBuilder<double>(
      key: ValueKey('sing_celebration_$shot'),
      tween: Tween(begin: reduced ? 1 : 0, end: 1),
      duration: reduced ? Duration.zero : ResoniaMotion.celebrate,
      curve: Curves.easeOutCubic,
      builder: (context, t, child) => Opacity(
        opacity: t,
        child: Transform.translate(
          offset: Offset(0, 10 * (1 - t)),
          child: child,
        ),
      ),
      child: Semantics(
        liveRegion: true,
        label: text,
        child: ExcludeSemantics(
          child: Container(
            key: const Key('sing_celebration'),
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: TC.limeSoft,
              borderRadius: BorderRadius.circular(12),
              border: Border.all(color: TC.limeShadow),
            ),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Icon(Ic.partyPopper, color: TC.limeDeep, size: 22),
                const SizedBox(width: 10),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        tr(
                          'Sesin ölçüldü, güzel deneme!',
                          'Your voice was measured, nice try!',
                        ),
                        style: TT.title.copyWith(color: TC.limeDeep),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        next,
                        key: const Key('sing_feedback'),
                        style: TT.small.copyWith(color: TC.ink),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/// One pitched frame of a finished attempt, in cents from the target.
/// [clamped] marks a frame beyond the chart's ±[singTraceLimitCents] (an
/// octave error lands there, far from the target line, never near it).
class SingTracePoint {
  const SingTracePoint(this.seconds, this.cents, {this.clamped = false});
  final double seconds;
  final double cents;
  final bool clamped;
}

/// Chart half-height in cents: wide enough that ±100 cents reads clearly
/// and any octave error sits at the edge.
const singTraceLimitCents = 600.0;

/// The pitched frames of [evidence] against [targetHz], in time order.
/// Only frames the analyzer marked pitched with a frequency count; silence,
/// clipped and unreliable frames are left out, never drawn as zero.
/// Display only: not a score, stability measure or voiced ratio.
List<SingTracePoint> singTracePoints(
  RecordingPitchEvidence evidence,
  double targetHz,
) => [
  for (final f in evidence.frames)
    if (f.estimate.status == PitchFrameStatus.pitched &&
        f.estimate.frequencyHz != null &&
        f.estimate.frequencyHz! > 0)
      () {
        final cents =
            1200 * math.log(f.estimate.frequencyHz! / targetHz) / math.ln2;
        final t = (f.startSample + f.sampleCount / 2) / evidence.sampleRateHz;
        return SingTracePoint(
          t,
          cents.clamp(-singTraceLimitCents, singTraceLimitCents),
          clamped: cents.abs() > singTraceLimitCents,
        );
      }(),
];

/// After a measured attempt: the sung pitch over time against a centre
/// target line. No tolerance band, no verdict; a wrong octave sits at the
/// chart edge as hollow dots. Nothing here is stored or scored.
class SingTraceChart extends StatelessWidget {
  const SingTraceChart({super.key, required this.points, required this.color});
  final List<SingTracePoint> points;
  final Color color;

  @override
  Widget build(BuildContext context) => Semantics(
    label: tr(
      'Algılanan perde izi: ${points.length} nokta, ortadaki çizgi hedef '
          'nota. Puan değildir.',
      'Detected pitch trace: ${points.length} points, the middle line is the '
          'target note. Not a score.',
    ),
    excludeSemantics: true,
    child: Container(
      key: const Key('sing_trace'),
      padding: const EdgeInsets.fromLTRB(12, 10, 12, 10),
      decoration: BoxDecoration(
        color: TC.canvas,
        borderRadius: BorderRadius.circular(12),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            tr('Algılanan perde', 'Detected pitch'),
            style: TT.small.copyWith(color: TC.body),
          ),
          const SizedBox(height: 8),
          SizedBox(
            height: 88,
            width: double.infinity,
            child: CustomPaint(
              painter: _SingTracePainter(
                points: points,
                color: color,
                line: TC.line,
                target: TC.muted,
              ),
            ),
          ),
          const SizedBox(height: 6),
          Text(
            tr(
              'Ortadaki çizgi hedef nota. Kenardaki boş noktalar yarım '
                  'oktavdan uzak.',
              'The middle line is the target note. Hollow dots at the edge '
                  'are more than half an octave away.',
            ),
            style: TT.small,
          ),
        ],
      ),
    ),
  );
}

class _SingTracePainter extends CustomPainter {
  _SingTracePainter({
    required this.points,
    required this.color,
    required this.line,
    required this.target,
  });
  final List<SingTracePoint> points;
  final Color color, line, target;

  @override
  void paint(Canvas canvas, Size size) {
    final mid = size.height / 2;
    canvas.drawRect(
      Rect.fromLTWH(0, 0, size.width, size.height),
      Paint()
        ..color = line
        ..style = PaintingStyle.stroke,
    );
    canvas.drawLine(
      Offset(0, mid),
      Offset(size.width, mid),
      Paint()
        ..color = target
        ..strokeWidth = 2,
    );
    if (points.isEmpty) return;
    final t0 = points.first.seconds;
    final span = math.max(points.last.seconds - t0, 1e-6);
    Offset at(SingTracePoint p) => Offset(
      4 + (p.seconds - t0) / span * (size.width - 8),
      mid - p.cents / singTraceLimitCents * (mid - 4),
    );
    final fill = Paint()..color = color;
    final hollow = Paint()
      ..color = color
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.5;
    for (final p in points) {
      canvas.drawCircle(at(p), 2.5, p.clamped ? hollow : fill);
    }
  }

  @override
  bool shouldRepaint(_SingTracePainter old) =>
      old.points != points || old.color != color;
}
