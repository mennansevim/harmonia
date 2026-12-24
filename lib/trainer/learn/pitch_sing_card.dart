import 'dart:async';
import 'dart:math' as math;

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../app/theme/resonia_theme.dart';
import '../../app/ui/stage_tone.dart';
import '../../application/single_tone_session.dart';
import '../../domain/audio/pitch_deviation.dart';
import '../../domain/audio/live_pitch_tracker.dart';
import '../../domain/audio/recording_pitch_analyzer.dart';
import '../../domain/audio/yin_pitch_frame_analyzer.dart';
import '../../domain/lang.dart';
import '../sing/dot_sphere.dart';
import '../sing/trainer_pitch_sing_session.dart';
import '../ui/jelly_stage.dart';
import '../ui/kit.dart';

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
  }) : stageTitle = null,
       statusRoom = const [];

  /// The card as a whole page (TEMA-01 T5): the ring stands on the page's
  /// stage, [status] is the headline and the screen pins [action] under it.
  const PitchSingCard.staged({
    super.key,
    required String this.stageTitle,
    required this.statusRoom,
    required this.targetLabel,
    required this.color,
    required this.session,
    required this.status,
    required this.action,
    this.result,
    this.source,
    this.octaveShift = 0,
    this.onListenBack,
  }) : statusSemantics = status;

  /// Over the headline of a staged card; null for the lesson's card.
  final String? stageTitle;

  /// The other states' words, whose room the headline keeps.
  final List<String> statusRoom;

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

  /// What tapping the ring does: calibrate, start or stop.
  final SingRingAction action;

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
    final results = _results(context, celebrate);
    if (widget.stageTitle != null) {
      return _staged(context, phase, celebrate, results);
    }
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
          const SizedBox(height: 18),
          // Narrower than the ring on a small phone.
          FittedBox(
            fit: BoxFit.scaleDown,
            child: SingRing(
              phase: phase,
              action: widget.action,
              status: widget.status,
              statusSemantics: widget.statusSemantics,
              targetLabel: widget.targetLabel,
              color: widget.color,
              level: _level,
              celebrate: celebrate,
              reduced: _reduced,
            ),
          ),
          if (widget.octaveShift != 0) ...[
            const SizedBox(height: 12),
            Text(
              singOctaveNote(widget.octaveShift),
              key: const Key('sing_octave_note'),
              textAlign: TextAlign.center,
              style: TT.small,
            ),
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
          ...results,
        ],
      ),
    );
  }

  /// What an attempt left behind: only a measured one celebrates.
  List<Widget> _results(BuildContext context, bool celebrate) => [
    if (celebrate) ...[
      const SizedBox(height: 12),
      SingCelebration(
        shot: _cheer,
        deviation: widget.session!.diagnosticOutcome!.deviation!,
        targetLabel: widget.targetLabel,
        reduced: _reduced,
      ),
    ],
    if (widget.result != null) ...[const SizedBox(height: 12), widget.result!],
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
  ];

  Widget _staged(
    BuildContext context,
    SingleToneSessionPhase? phase,
    bool celebrate,
    List<Widget> results,
  ) => HeldStagePage(
    stage: SingerNight(
      // Dark from the pause before the singer's turn until it ends.
      on:
          phase == SingleToneSessionPhase.waiting ||
          phase == SingleToneSessionPhase.responding,
      child: JellyStage(
        key: const Key('sing_card'),
        caps: widget.stageTitle,
        title: widget.status,
        titleKey: const Key('sing_diagnostic_status'),
        titleRoom: heldWords(context, widget.statusRoom),
        titleSize: stageTitleSize(context, [
          widget.status,
          ...widget.statusRoom,
        ], most: compactStage(context) ? 19 : 21),
        minScene: compactStage(context) ? 158 : 214,
        scene: DotSphere(
          key: const Key('sing_orb'),
          turn: switch (phase) {
            SingleToneSessionPhase.referencePlaying => DotTurn.listen,
            SingleToneSessionPhase.waiting => DotTurn.ready,
            SingleToneSessionPhase.responding => DotTurn.sing,
            _ => DotTurn.rest,
          },
          gather:
              widget.session?.referenceDuration ??
              const Duration(milliseconds: 1800),
          level: _level,
          center: _SingTarget(
            phase: phase,
            label: widget.targetLabel,
            celebrate: celebrate,
            reduced: _reduced,
          ),
        ),
        band: Padding(
          padding: const EdgeInsets.only(top: 8),
          child: ValueListenableBuilder<PitchDeviation?>(
            valueListenable: _live,
            builder: (context, live, _) => SingLiveMeter(
              reading: live,
              color: widget.color,
              targetLabel: widget.targetLabel,
              reduced: _reduced,
              staged: true,
              on: phase == SingleToneSessionPhase.responding,
            ),
          ),
        ),
      ),
    ),
    below: [
      const SizedBox(height: 12),
      if (widget.octaveShift != 0) ...[
        Text(
          singOctaveNote(widget.octaveShift),
          key: const Key('sing_octave_note'),
          textAlign: TextAlign.center,
          style: TT.body,
        ),
        const SizedBox(height: 8),
      ],
      if (results.isEmpty)
        Text(
          tr(
            'İsteğe bağlı ses kontrolü. İstersen dene, istersen atla.',
            'Optional voice check. Try it if you like, or skip it.',
          ),
          key: const Key('sing_optional_hint'),
          textAlign: TextAlign.center,
          style: TT.small,
        )
      else
        AppCard(
          padding: const EdgeInsets.fromLTRB(16, 4, 16, 16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: results,
          ),
        ),
    ],
  );
}

double _centsToRatio(double cents) => math.pow(2, cents / 1200).toDouble();

/// The phase's icon, or the tick of an attempt measured in the octave.
class _SingMark extends StatelessWidget {
  const _SingMark({
    required this.phase,
    required this.celebrate,
    required this.reduced,
    required this.size,
    required this.color,
    this.tick,
  });
  final SingleToneSessionPhase? phase;
  final bool celebrate, reduced;
  final double size;
  final Color color;

  /// The tick on the filled disc; by default whatever reads on [color].
  final Color? tick;

  IconData get _icon => switch (phase) {
    SingleToneSessionPhase.calibrating => Ic.settings2,
    SingleToneSessionPhase.referencePlaying => Ic.ear,
    SingleToneSessionPhase.waiting => Ic.hourglass,
    SingleToneSessionPhase.responding => Ic.mic,
    SingleToneSessionPhase.assessing ||
    SingleToneSessionPhase.analyzing => Ic.audioLines,
    _ => Ic.music,
  };

  @override
  Widget build(BuildContext context) => celebrate
      ? TweenAnimationBuilder<double>(
          key: const Key('sing_done_badge'),
          tween: Tween(begin: reduced ? 1 : 0.6, end: 1),
          duration: reduced ? Duration.zero : ResoniaMotion.celebrate,
          curve: Curves.easeOutBack,
          builder: (context, t, child) =>
              Transform.scale(scale: t, child: child),
          child: Container(
            width: size + 8,
            height: size + 8,
            decoration: BoxDecoration(color: color, shape: BoxShape.circle),
            child: Icon(
              Ic.check,
              color: tick ?? TC.contrastOn(color),
              size: size - 6,
            ),
          ),
        )
      : Icon(_icon, color: color, size: size);
}

/// The note to sing, in the middle of the stage's dots.
class _SingTarget extends StatelessWidget {
  const _SingTarget({
    required this.phase,
    required this.label,
    required this.celebrate,
    required this.reduced,
  });
  final SingleToneSessionPhase? phase;
  final String label;
  final bool celebrate, reduced;

  @override
  Widget build(BuildContext context) => Column(
    mainAxisSize: MainAxisSize.min,
    children: [
      ExcludeSemantics(
        child: SizedBox(
          height: 36,
          child: Center(
            child: _SingMark(
              phase: phase,
              celebrate: celebrate,
              reduced: reduced,
              size: 28,
              color: Colors.white,
              tick: StageTheme.of(context).field,
            ),
          ),
        ),
      ),
      const SizedBox(height: 2),
      Text(
        label,
        key: const Key('sing_target'),
        style: TT.display.copyWith(color: Colors.white, fontSize: 32),
      ),
    ],
  );
}

/// The one control of the sing card, after the reference ring design: a
/// white disc inside a thin track whose arc walks
/// Dinle → Bekle → Söyle → Kontrol. The current message sits in the
/// middle, the tap action in a small pill under it, and tapping anywhere on
/// the ring runs that action. The glow follows the live input level only
/// while the microphone listens; nothing here is a score.
class SingRing extends StatelessWidget {
  const SingRing({
    super.key,
    required this.phase,
    required this.action,
    required this.status,
    required this.statusSemantics,
    required this.targetLabel,
    required this.color,
    required this.level,
    required this.celebrate,
    required this.reduced,
  });

  final SingleToneSessionPhase? phase;

  final SingRingAction action;
  final String status;
  final String statusSemantics;
  final String targetLabel;
  final Color color;
  final ValueListenable<double> level;
  final bool celebrate;
  final bool reduced;

  static const double size = 260;
  static const _steps = 4;

  /// Index of the current step (0 Dinle … 3 Kontrol, 4 finished); -1 at rest.
  int get _at => switch (phase) {
    SingleToneSessionPhase.referencePlaying => 0,
    SingleToneSessionPhase.waiting => 1,
    SingleToneSessionPhase.responding => 2,
    SingleToneSessionPhase.assessing || SingleToneSessionPhase.analyzing => 3,
    SingleToneSessionPhase.finished => 4,
    _ => -1,
  };

  bool get _hearing =>
      phase == SingleToneSessionPhase.responding ||
      phase == SingleToneSessionPhase.calibrating;

  @override
  Widget build(BuildContext context) {
    final at = _at;
    final progress = at < 0 ? 0.0 : at / _steps;
    final ms = reduced ? Duration.zero : ResoniaMotion.enter;
    final ring = TweenAnimationBuilder<double>(
      tween: Tween(end: progress),
      duration: ms,
      curve: Curves.easeOutCubic,
      builder: (context, p, _) => CustomPaint(
        size: const Size.square(size),
        painter: _RingPainter(progress: p, track: TC.line, ink: color),
      ),
    );
    return Center(
      child: SizedBox.square(
        dimension: size,
        child: Stack(
          alignment: Alignment.center,
          children: [
            // Soft glow behind the disc; breathes with the input level only
            // while the microphone listens.
            ValueListenableBuilder<double>(
              key: const Key('sing_orb'),
              valueListenable: level,
              builder: (context, db, _) {
                final lift = _hearing
                    ? ((db + 60) / 60).clamp(0.0, 1.0).toDouble()
                    : 0.0;
                return Container(
                  width: size - 52,
                  height: size - 52,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: TC.card,
                    boxShadow: [
                      BoxShadow(
                        color: color.withValues(alpha: 0.10 + 0.30 * lift),
                        blurRadius: 18 + 22 * lift,
                        offset: const Offset(0, 6),
                      ),
                    ],
                  ),
                );
              },
            ),
            ring,
            for (var i = 0; i < _steps; i++) _tick(context, i, at),
            _disc(context, action),
          ],
        ),
      ),
    );
  }

  /// A small step mark on the track, like the minute ticks of the
  /// reference; the current one is larger and in the lesson colour.
  Widget _tick(BuildContext context, int i, int at) {
    final angle = -math.pi / 2 + 2 * math.pi * i / _steps;
    const r = size / 2 - 12;
    final current = i == at;
    final done = i < at;
    final d = current ? 12.0 : 7.0;
    return Positioned(
      left: size / 2 + r * math.cos(angle) - d / 2,
      top: size / 2 + r * math.sin(angle) - d / 2,
      child: AnimatedContainer(
        key: Key('sing_step_$i${current ? '_current' : ''}'),
        duration: reduced ? Duration.zero : ResoniaMotion.enter,
        width: d,
        height: d,
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          color: current || done ? color : TC.card,
          border: Border.all(
            color: current || done ? TC.card : TC.line,
            width: 2,
          ),
        ),
      ),
    );
  }

  Widget _disc(BuildContext context, SingRingAction action) {
    const inner = size - 52;
    final enabled = action.onPressed != null;
    final pillFill = action.primary ? color : TC.canvas;
    final pillInk = action.primary ? TC.contrastOn(color) : TC.ink;
    return Semantics(
      button: true,
      enabled: enabled,
      label: action.label,
      child: Material(
        key: action.key,
        color: TC.card,
        shape: const CircleBorder(),
        elevation: 0,
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: action.onPressed,
          customBorder: const CircleBorder(),
          child: SizedBox.square(
            dimension: inner,
            child: Padding(
              padding: const EdgeInsets.fromLTRB(22, 22, 22, 18),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  ExcludeSemantics(
                    child: _SingMark(
                      phase: phase,
                      celebrate: celebrate,
                      reduced: reduced,
                      size: 26,
                      color: color,
                    ),
                  ),
                  const SizedBox(height: 6),
                  ExcludeSemantics(
                    child: Text(
                      targetLabel,
                      key: const Key('sing_target'),
                      style: TT.title.copyWith(color: TC.ink),
                    ),
                  ),
                  const SizedBox(height: 4),
                  Flexible(
                    child: AnimatedSwitcher(
                      duration: reduced
                          ? Duration.zero
                          : const Duration(milliseconds: 260),
                      child: Semantics(
                        key: ValueKey(status),
                        liveRegion: true,
                        label: statusSemantics,
                        child: ExcludeSemantics(
                          child: Text(
                            status,
                            key: const Key('sing_diagnostic_status'),
                            textAlign: TextAlign.center,
                            maxLines: 4,
                            overflow: TextOverflow.ellipsis,
                            style: TT.small.copyWith(
                              color: TC.body,
                              height: 1.25,
                            ),
                          ),
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(height: 10),
                  ExcludeSemantics(
                    child: AnimatedOpacity(
                      opacity: enabled ? 1 : 0.4,
                      duration: reduced
                          ? Duration.zero
                          : const Duration(milliseconds: 200),
                      child: Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 14,
                          vertical: 7,
                        ),
                        decoration: BoxDecoration(
                          color: pillFill,
                          borderRadius: BorderRadius.circular(99),
                          border: action.primary
                              ? null
                              : Border.all(color: TC.line),
                        ),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Icon(action.icon, size: 16, color: pillInk),
                            const SizedBox(width: 6),
                            Flexible(
                              child: Text(
                                action.label,
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: TT.small.copyWith(
                                  color: pillInk,
                                  fontWeight: FontWeight.w800,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// What tapping the sing ring does right now: measure the room, start an
/// attempt or stop the running one.
class SingRingAction {
  const SingRingAction({
    required this.key,
    required this.label,
    required this.icon,
    required this.onPressed,
    this.primary = false,
  });

  /// The one tap action for a session state, shared by the lesson step
  /// and the mock exam station so both read the same.
  factory SingRingAction.forState({
    required bool active,
    required bool calibrated,
    required bool tried,
    bool blocked = false,
    required VoidCallback onCancel,
    required VoidCallback onCalibrate,
    required VoidCallback onStart,
  }) {
    if (blocked) {
      return SingRingAction(
        key: const Key('sing_cleanup_failed'),
        label: tr('Çalışmayı yeniden aç', 'Reopen exercise'),
        icon: Ic.micOff,
        onPressed: null,
      );
    }
    if (active) {
      return SingRingAction(
        key: const Key('sing_cancel'),
        label: tr('Durdur', 'Stop'),
        icon: Ic.circleStop,
        onPressed: onCancel,
      );
    }
    if (!calibrated) {
      return SingRingAction(
        key: const Key('sing_calibrate'),
        label: tr('Ortamı ölç', 'Measure the room'),
        icon: Ic.settings2,
        onPressed: onCalibrate,
        primary: true,
      );
    }
    return SingRingAction(
      key: const Key('sing_start'),
      label: tried
          ? tr('Tekrar dene', 'Try again')
          : tr('Dinle ve söyle', 'Listen and sing'),
      icon: Ic.mic,
      onPressed: onStart,
      primary: true,
    );
  }

  final Key key;
  final String label;
  final IconData icon;
  final VoidCallback? onPressed;
  final bool primary;
}

class _RingPainter extends CustomPainter {
  _RingPainter({
    required this.progress,
    required this.track,
    required this.ink,
  });

  final double progress;
  final Color track, ink;

  @override
  void paint(Canvas canvas, Size size) {
    const stroke = 5.0;
    final c = size.center(Offset.zero);
    final r = size.width / 2 - 12;
    canvas.drawCircle(
      c,
      r,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1.5
        ..color = track,
    );
    if (progress <= 0) return;
    final sweep = 2 * math.pi * progress.clamp(0.0, 1.0);
    final rect = Rect.fromCircle(center: c, radius: r);
    canvas.drawArc(
      rect,
      -math.pi / 2,
      sweep,
      false,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = stroke
        ..strokeCap = StrokeCap.round
        ..color = ink,
    );
  }

  @override
  bool shouldRepaint(_RingPainter old) =>
      old.progress != progress || old.track != track || old.ink != ink;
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
    this.staged = false,
    this.on = true,
  });

  /// On the stage's dark band, in white and with no box of its own.
  final bool staged;

  /// The microphone takes the answer now; off keeps an empty scale.
  final bool on;

  static String _wrongOctave(int offset) => offset > 0
      ? tr(
          'Bir oktav tiz duyuluyor · hedef perde değil',
          'Sounds an octave high · not the target pitch',
        )
      : tr(
          'Bir oktav pes duyuluyor · hedef perde değil',
          'Sounds an octave low · not the target pitch',
        );

  final PitchDeviation? reading;
  final Color color;
  final String targetLabel;
  final bool reduced;

  @override
  Widget build(BuildContext context) {
    final r = on ? reading : null;
    final live = tr('Canlı tahmin · puan değil', 'Live estimate · not a score');
    final ink = staged ? Colors.white : TC.ink;
    final mark = staged ? Colors.white : color;
    final small = staged ? TT.small.copyWith(color: ink) : TT.small;
    final inOctave = r != null && r.octaveOffset == 0;
    final cents = inOctave ? r.absoluteCents.clamp(-100.0, 100.0) : 0.0;
    final near = inOctave ? 1 - cents.abs() / 100 : 0.0;
    final String hint;
    if (!on) {
      hint = '';
    } else if (r == null) {
      hint = tr('Sesini bekliyorum…', 'Waiting for your voice…');
    } else if (!inOctave) {
      hint = _wrongOctave(r.octaveOffset);
    } else if (r.absoluteCents > 0) {
      hint = tr('Hedefin üstündesin ↓', 'Above the target ↓');
    } else {
      hint = tr('Hedefin altındasın ↑', 'Below the target ↑');
    }
    return Container(
      key: on ? const Key('sing_live_meter') : null,
      padding: staged
          ? EdgeInsets.zero
          : const EdgeInsets.fromLTRB(12, 10, 12, 10),
      decoration: staged
          ? null
          : BoxDecoration(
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
                              staged ? ink.withValues(alpha: 0.2) : TC.line,
                              mark.withValues(alpha: 0.45),
                              staged ? ink.withValues(alpha: 0.2) : TC.line,
                            ],
                          ),
                          borderRadius: BorderRadius.circular(4),
                        ),
                      ),
                    ),
                    Positioned(
                      left: mid - 1,
                      top: 3,
                      child: Container(width: 2, height: 24, color: ink),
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
                            color: Color.lerp(
                              staged ? StageTheme.of(context).lift : TC.faint,
                              mark,
                              near,
                            ),
                            border: Border.all(color: Colors.white, width: 2),
                            boxShadow: [
                              BoxShadow(
                                color: mark.withValues(alpha: 0.5 * near),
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
              Text(tr('Pes', 'Low'), style: small),
              Expanded(
                child: Text(
                  targetLabel,
                  textAlign: TextAlign.center,
                  style: small.copyWith(
                    color: ink,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
              Text(tr('Tiz', 'High'), style: small),
            ],
          ),
          const SizedBox(height: 6),
          if (staged)
            HeldText(
              hint,
              textKey: on ? const Key('sing_live_hint') : null,
              room: [_wrongOctave(1)],
              style: TT.title.copyWith(color: ink),
            )
          else
            Text(
              hint,
              key: const Key('sing_live_hint'),
              style: TT.title.copyWith(color: ink),
            ),
          if (staged)
            HeldText(on ? live : '', room: [live], style: small)
          else
            Text(live, style: small),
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

/// A small banner after a measured attempt in the target octave: it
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
    final stage = StageTheme.of(context);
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
              color: stage.soft,
              borderRadius: BorderRadius.circular(12),
              border: Border.all(color: stage.ink.withValues(alpha: 0.4)),
            ),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Icon(Ic.partyPopper, color: stage.ink, size: 22),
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
                        style: TT.title.copyWith(color: stage.ink),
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
