import 'package:flutter/material.dart';

import '../../app/ui/jelly.dart';
import '../prepare/voice_scene.dart';
import 'jelly_stage.dart';
import 'kit.dart';
import 'mascot_catalog.dart';
import 'motion.dart';

/// The stage every round ends on (TEMA-01 T6): what came out in white, the
/// mascot on the floor and the marks on the dark band under it. What was
/// measured, and by which rule, stays in words on the page below.
class ResultStage extends StatelessWidget {
  const ResultStage({
    super.key,
    required this.title,
    this.titleKey,
    this.titleLabel,
    this.titleSize = 25,
    this.caps,
    this.text,
    this.textKey,
    this.mascot = MascotState.progress,
    this.playClip = false,
    this.measured = true,
    this.scene,
    this.band,
  });
  final String title;
  final Key? titleKey, textKey;

  /// Read by a screen reader instead of [title] (a score is only "7/8").
  final String? titleLabel;
  final double titleSize;
  final String? caps, text;
  final MascotState mascot;
  final bool playClip;

  /// False: nothing was measured, so a jelly without a mascot stays hollow.
  final bool measured;

  /// Another object in the mascot's place.
  final Widget? scene;
  final Widget? band;

  @override
  Widget build(BuildContext context) {
    final compact = compactStage(context);
    final floor = band == null ? 40.0 : 14.0;
    return JellyStage(
      fill: false,
      caps: caps,
      title: title,
      titleKey: titleKey,
      titleLabel: titleLabel,
      // A score is short; a sentence shrinks until its longest word fits.
      titleSize: titleSize > 25
          ? titleSize
          : stageTitleSize(context, [title], most: titleSize),
      text: text,
      textKey: textKey,
      minScene: (compact ? 104 : 142) + floor,
      scene:
          scene ??
          (mascotEnabled(context)
              ? StandingScene(
                  floor: floor,
                  child: PopIn(
                    child: MascotView(
                      mascot,
                      size: compact ? 92 : 124,
                      playClip: playClip,
                    ),
                  ),
                )
              : VoiceScene(
                  floor: floor,
                  mood: measured ? VoiceMood.rest : VoiceMood.unmeasured,
                )),
      band: band,
    );
  }
}

/// How one question, beat or station ended. Never told by colour alone, and
/// never in red: on a stage a miss is only dim.
enum StageMark {
  right(Ic.check, JellyColors.caught),
  again(Ic.repeat, JellyColors.shifted),
  missed(Ic.x, null),
  timeout(Ic.clock, null),
  skipped(Ic.minus, null),
  closed(Ic.lock, null),
  open(null, null);

  const StageMark(this.icon, this.fill);
  final IconData? icon;
  final Color? fill;
}

/// One [StageMark] as a small disc; [current] is ringed.
class StageMarkDot extends StatelessWidget {
  const StageMarkDot(
    this.mark, {
    super.key,
    this.size = 28,
    this.current = false,
  });
  final StageMark mark;
  final double size;
  final bool current;

  @override
  Widget build(BuildContext context) => Container(
    width: size,
    height: size,
    decoration: BoxDecoration(
      color: mark.fill ?? Colors.white.withValues(alpha: 0.16),
      shape: BoxShape.circle,
      border: current ? Border.all(color: Colors.white, width: 2.5) : null,
    ),
    child: mark.icon == null
        ? null
        : Icon(
            mark.icon,
            size: size * 0.57,
            color: mark.fill == null ? Colors.white : JellyColors.face,
          ),
  );
}

/// The marks of a round in order, on the stage's band. [label] says them.
class StageMarks extends StatelessWidget {
  const StageMarks(this.marks, {super.key, required this.label, this.current});
  final List<StageMark> marks;
  final String label;

  /// The one that comes next.
  final int? current;

  @override
  Widget build(BuildContext context) => Semantics(
    label: label,
    child: ExcludeSemantics(
      child: Wrap(
        alignment: WrapAlignment.center,
        spacing: 6,
        runSpacing: 6,
        children: [
          for (final (i, m) in marks.indexed)
            StageMarkDot(m, current: i == current),
        ],
      ),
    ),
  );
}

/// A counted [mark] on the band: the disc, how many, and the word for it.
class StageCount extends StatelessWidget {
  const StageCount({
    super.key,
    required this.mark,
    required this.count,
    required this.label,
    this.countKey,
  });
  final StageMark mark;
  final int count;
  final String label;
  final Key? countKey;

  @override
  Widget build(BuildContext context) => Column(
    children: [
      Row(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          StageMarkDot(mark, size: 22),
          const SizedBox(width: 7),
          Flexible(
            child: Text(
              '$count',
              key: countKey,
              style: TT.h2.copyWith(
                color: Colors.white,
                height: 1.1,
                fontFeatures: const [FontFeature.tabularFigures()],
              ),
            ),
          ),
        ],
      ),
      const SizedBox(height: 2),
      FittedBox(
        fit: BoxFit.scaleDown,
        child: Text(
          label,
          maxLines: 1,
          style: TT.small.copyWith(
            color: Colors.white,
            fontWeight: FontWeight.w700,
          ),
        ),
      ),
    ],
  );
}

/// The two rows under a staged page: one main button, then the ways out.
class StageActions extends StatelessWidget {
  const StageActions(this.children, {super.key});
  final List<Widget> children;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.fromLTRB(20, 6, 20, 12),
    child: Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: children,
    ),
  );
}

/// The page around a [ResultStage]: the stage, then plain words and cards.
class ResultBody extends StatelessWidget {
  const ResultBody({super.key, required this.stage, this.below = const []});
  final Widget stage;
  final List<Widget> below;

  @override
  Widget build(BuildContext context) => SingleChildScrollView(
    padding: const EdgeInsets.fromLTRB(16, 2, 16, 16),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [stage, ...below],
    ),
  );
}

/// The rule a round is held against, centred in small type under the stage.
class ResultRule extends StatelessWidget {
  const ResultRule(this.text, {super.key, this.textKey, this.warn = false});
  final String text;
  final Key? textKey;

  /// The result was not kept.
  final bool warn;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.fromLTRB(8, 10, 8, 0),
    child: Text(
      text,
      key: textKey,
      textAlign: TextAlign.center,
      style: warn ? TT.small.copyWith(color: TC.red) : TT.small,
    ),
  );
}
