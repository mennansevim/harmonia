import 'package:flutter/material.dart';

import '../../app/theme/resonia_theme.dart';
import '../app/scope.dart';
import 'kit.dart';
import 'mascot_characters.dart';
import 'mascot_clip.dart';
import 'motion.dart';

/// THE one place that decides which picture the helper character shows.
///
/// A screen asks for a [MascotState] (what is happening: "listening",
/// "your turn", "correct"), never for a file or a pose. To change the art,
/// edit [mascotCatalog] below, nothing else. The pictures come from the
/// character the learner picked in Settings ([currentMascot], see
/// `mascot_characters.dart`); the default bird's are:
///
///  * still picture: `assets/mascot/<name>.png`, one per [MascotPose]
///  * optional clip: `assets/mascot/anim/<file>.webp`, one per [MascotClip]
///
/// Example: [MascotState.listening] is
/// `still: MascotPose.dinle` (`assets/mascot/dinle.png`) and
/// `clip: MascotClip.listen` (`assets/mascot/anim/04_listen.webp`).
/// Point it at another pose or drop the clip (`clip: null`) and every screen
/// follows.
///
/// Fallback order, so a missing picture never interrupts a lesson:
///  1. the clip, only where the screen plays clips and motion is allowed;
///  2. the still picture of the state (also what reduced motion shows);
///  3. the old code-drawn bird (see `Mascot`'s `errorBuilder`).
///
/// The product logo and launch splash are the brand mark, not this helper;
/// they do not use this file and stay when the helper is switched off.
///
/// The helper is decoration plus encouragement. It never carries the only
/// copy of a fact: every state it stands for also has text or an icon.
enum MascotState {
  /// First greeting (onboarding ready page): the bird waves hello.
  welcome,

  /// Reading page, lesson briefing and home agenda.
  reading,

  /// A lesson is about to start / being studied.
  lessonStart,

  /// Briefing of a dress-rehearsal exam (before anything is measured).
  examStart,

  /// A sound is playing; the learner listens.
  listening,

  /// The reference ended; the learner sings.
  yourTurn,

  /// A measured, correct answer. Only after a valid measurement.
  correct,

  /// A clear miss: try again.
  tryAgain,

  /// A finished, measured result (trophy).
  celebrate,

  /// Finished, but nothing was measured (progress, never a trophy).
  progress,

  /// The choir area.
  choir,

  /// Breathing guide in progress.
  breath,

  /// Breathing guide finished.
  breathDone,

  /// A short note of encouragement.
  encourage,

  /// Nothing found / quiet empty page.
  quiet,
}

/// How a [MascotState] looks.
@immutable
class MascotSpec {
  const MascotSpec(this.still, {this.clip, this.motion = MascotMotion.sway});

  /// Always present: the picture shown when there is no clip, when clips are
  /// not played here, and under reduced motion.
  final MascotPose still;

  /// Optional one-shot animation for places that play clips.
  final MascotClip? clip;

  /// Transform flourish of the still picture (finite, replays on tap).
  final MascotMotion motion;
}

/// State → art. The only mapping to edit when the character changes.
const Map<MascotState, MascotSpec> mascotCatalog = {
  MascotState.welcome: MascotSpec(MascotPose.sarki, clip: MascotClip.hello),
  MascotState.reading: MascotSpec(MascotPose.kitap),
  MascotState.lessonStart: MascotSpec(MascotPose.studyo),
  MascotState.examStart: MascotSpec(MascotPose.kupa),
  MascotState.listening: MascotSpec(MascotPose.dinle, clip: MascotClip.listen),
  MascotState.yourTurn: MascotSpec(MascotPose.sarki, clip: MascotClip.yourTurn),
  MascotState.correct: MascotSpec(MascotPose.dinle, clip: MascotClip.goodPitch),
  MascotState.tryAgain: MascotSpec(MascotPose.dinle, clip: MascotClip.offPitch),
  MascotState.celebrate: MascotSpec(
    MascotPose.kupa,
    clip: MascotClip.celebrate,
    motion: MascotMotion.bounce,
  ),
  MascotState.progress: MascotSpec(
    MascotPose.buyume,
    motion: MascotMotion.bounce,
  ),
  MascotState.choir: MascotSpec(MascotPose.sef, motion: MascotMotion.bounce),
  MascotState.breath: MascotSpec(
    MascotPose.nefes,
    motion: MascotMotion.heartbeat,
  ),
  MascotState.breathDone: MascotSpec(
    MascotPose.kupa,
    motion: MascotMotion.bounce,
  ),
  MascotState.encourage: MascotSpec(MascotPose.kalp),
  MascotState.quiet: MascotSpec(MascotPose.dinle),
};

/// Whether the learner wants the helper character. True where there is no
/// trainer in the tree (choir-only tests) and for saves without the setting,
/// so existing installs keep the look they have.
///
/// Registers a rebuild dependency: an open screen follows the Settings switch
/// at once.
bool mascotEnabled(BuildContext context) {
  final scope = context.dependOnInheritedWidgetOfExactType<TrainerScope>();
  return scope?.store.showMascot ?? true;
}

/// The helper character for a [MascotState], or nothing at all when the
/// learner switched it off (no box, no semantics, no ticker, no tap area).
///
/// Space the helper takes next to other things (gaps, offsets) belongs to
/// the caller and must go with it: use [mascotEnabled] and
/// `if (show) ...[gap, MascotView(...)]`, so "off" leaves no hole.
///
/// [playClip] asks for the state's clip where the screen supports it. The
/// clip only plays when motion is allowed; with reduced motion the still
/// picture of the state is shown. "Reduce motion" and "show the helper" are
/// separate choices.
class MascotView extends StatelessWidget {
  const MascotView(
    this.state, {
    super.key,
    this.size = 56,
    this.badge = false,
    this.playClip = false,
    this.still = false,
    this.phase,
  });

  final MascotState state;
  final double size;

  /// Sits in the soft round glow the hero cards use.
  final bool badge;

  /// Play the state's clip (if it has one) instead of the still picture.
  final bool playClip;

  /// Never move: the plain picture of the state (guide corner, lists).
  final bool still;

  /// 0..1 breathing phase, driven by the caller (typing bubble).
  final double? phase;

  Widget _art(BuildContext context, double s) {
    final spec = mascotCatalog[state]!;
    final character = currentMascot(context);
    final clip = spec.clip;
    final reduced = ResoniaMotion.reduced(context);
    if (playClip && clip != null && character.clip(clip) != null && !reduced) {
      return MascotClipView(clip: clip, size: s, character: character);
    }
    final p = phase;
    if (p != null) {
      return Mascot(size: s, pose: spec.still, phase: reduced ? 0 : p);
    }
    if (still || reduced) return Mascot(size: s, pose: spec.still);
    return LiveMascot(size: s, pose: spec.still, motion: spec.motion);
  }

  @override
  Widget build(BuildContext context) {
    if (!mascotEnabled(context)) return const SizedBox.shrink();
    if (!badge) return ExcludeSemantics(child: _art(context, size));
    return ExcludeSemantics(
      child: SizedBox.square(
        dimension: size,
        child: Stack(
          alignment: Alignment.center,
          children: [
            DecoratedBox(
              decoration: BoxDecoration(
                color: TC.mascotGlow,
                shape: BoxShape.circle,
              ),
              child: SizedBox.square(dimension: size * 0.92),
            ),
            _art(context, size * 0.96),
          ],
        ),
      ),
    );
  }
}

/// DESIGN-41: the headset bird as a small round avatar beside a greeting.
/// The caller checks [mascotEnabled] and drops the avatar's gap with it.
class MascotAvatar extends StatelessWidget {
  const MascotAvatar({super.key, this.size = 44});
  final double size;
  @override
  Widget build(BuildContext context) => ExcludeSemantics(
    child: Container(
      width: size,
      height: size,
      decoration: BoxDecoration(color: TC.navPill, shape: BoxShape.circle),
      clipBehavior: Clip.antiAlias,
      child: OverflowBox(
        maxWidth: size * 1.3,
        maxHeight: size * 1.3,
        alignment: const Alignment(0, -0.2),
        child: MascotView(MascotState.welcome, size: size * 1.3),
      ),
    ),
  );
}
