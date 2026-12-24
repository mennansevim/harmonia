import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../../app/theme/resonia_theme.dart';
import '../../app/ui/stage_tone.dart';
import 'answer_tiles.dart' show wordWidth;
import 'kit.dart';

/// The stage the exercises share: what to do in white, the scene under it.
/// Its colour is the page's [StageTheme].
class JellyStage extends StatelessWidget {
  const JellyStage({
    super.key,
    required this.title,
    required this.scene,
    this.caps,
    this.text,
    this.details,
    this.band,
    this.titleKey,
    this.titleLabel,
    this.capsKey,
    this.textKey,
    this.titleRoom = const [],
    this.textRoom = const [],
    this.minScene = 200,
    this.fill = true,
    this.titleSize = 25,
    this.titleLive = true,
  });
  final String title;
  final String? caps, text;
  final Key? titleKey, capsKey, textKey;

  /// Read by a screen reader instead of [title].
  final String? titleLabel;

  /// Other words [title] and [text] show in the same round: their room is
  /// held, so nothing below moves when the words change.
  final List<String> titleRoom, textRoom;

  /// More under [text], for a screen that says more than one line.
  final Widget? details;
  final Widget scene;

  /// Buttons on the dark band the objects stand on, under the [scene].
  final Widget? band;
  final double minScene;

  /// The headline's size, and whether a screen reader says it when it
  /// changes (off where [details] already announces the state).
  final double titleSize;
  final bool titleLive;

  /// Whether the scene takes the free height; otherwise it is [minScene].
  final bool fill;

  @override
  Widget build(BuildContext context) {
    final body = TT.body.copyWith(color: Colors.white);
    return Container(
      clipBehavior: Clip.antiAlias,
      decoration: BoxDecoration(
        color: StageTheme.of(context).field,
        borderRadius: BorderRadius.circular(28),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(18, 18, 18, 4),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                if (caps case final caps?)
                  Text(
                    caps,
                    key: capsKey,
                    textAlign: TextAlign.center,
                    style: TT.small.copyWith(
                      color: Colors.white,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                Semantics(
                  liveRegion: titleLive,
                  label: titleLabel,
                  excludeSemantics: titleLabel != null,
                  child: HeldText(
                    title,
                    textKey: titleKey,
                    room: titleRoom,
                    style: TT.h2.copyWith(
                      color: Colors.white,
                      fontSize: titleSize,
                    ),
                  ),
                ),
                if (text case final text?
                    when text.isNotEmpty || textRoom.isNotEmpty) ...[
                  const SizedBox(height: 5),
                  HeldText(text, textKey: textKey, room: textRoom, style: body),
                ],
                ?details,
              ],
            ),
          ),
          if (fill)
            Expanded(
              child: ConstrainedBox(
                constraints: BoxConstraints(minHeight: minScene),
                child: scene,
              ),
            )
          else
            SizedBox(height: minScene, child: scene),
          if (band case final band?)
            ColoredBox(
              color: StageTheme.of(context).deep,
              child: Padding(
                padding: const EdgeInsets.fromLTRB(12, 2, 12, 12),
                child: band,
              ),
            ),
        ],
      ),
    );
  }
}

/// Centred words that keep the room of the other words ([room]) shown in
/// their place, so nothing around them moves when they change.
class HeldText extends StatelessWidget {
  const HeldText(
    this.text, {
    super.key,
    required this.style,
    this.room = const [],
    this.textKey,
  });
  final String text;
  final TextStyle style;
  final List<String> room;
  final Key? textKey;

  @override
  Widget build(BuildContext context) {
    final line = Text(
      text,
      key: textKey,
      textAlign: TextAlign.center,
      style: style,
    );
    if (room.isEmpty) return line;
    return Stack(
      alignment: Alignment.topCenter,
      children: [
        for (final other in room)
          Visibility(
            visible: false,
            maintainSize: true,
            maintainAnimation: true,
            maintainState: true,
            // Bare RichText: a search for the words finds the shown line.
            child: RichText(
              textAlign: TextAlign.center,
              textScaler: MediaQuery.textScalerOf(context),
              text: TextSpan(
                text: other,
                style: DefaultTextStyle.of(context).style.merge(style),
              ),
            ),
          ),
        line,
      ],
    );
  }
}

/// A page whose [stage] fills what [below] leaves free; a small screen or
/// large text scrolls instead.
class StagePage extends StatelessWidget {
  const StagePage({
    super.key,
    required this.stage,
    this.below = const [],
    this.controller,
  });
  final Widget stage;
  final List<Widget> below;
  final ScrollController? controller;

  @override
  Widget build(BuildContext context) => LayoutBuilder(
    builder: (context, box) => SingleChildScrollView(
      controller: controller,
      padding: const EdgeInsets.fromLTRB(16, 2, 16, 12),
      child: ConstrainedBox(
        constraints: BoxConstraints(minHeight: math.max(0, box.maxHeight - 14)),
        child: IntrinsicHeight(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Expanded(child: stage),
              ...below,
            ],
          ),
        ),
      ),
    ),
  );
}

/// A page whose [stage] keeps one height through every state: what comes and
/// goes ([below]) takes the [room] under it and scrolls when it is longer.
class HeldStagePage extends StatelessWidget {
  const HeldStagePage({
    super.key,
    required this.stage,
    required this.below,
    this.room = 150,
  });
  final Widget stage;
  final List<Widget> below;
  final double room;

  @override
  Widget build(BuildContext context) => LayoutBuilder(
    builder: (context, box) => SingleChildScrollView(
      padding: const EdgeInsets.fromLTRB(16, 2, 16, 12),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          ConstrainedBox(
            constraints: BoxConstraints(
              minHeight: math.max(0, box.maxHeight - 14 - room),
            ),
            child: IntrinsicHeight(child: stage),
          ),
          ...below,
        ],
      ),
    ),
  );
}

/// Brings what is under the stage into view while a sound plays: on a small
/// screen or with large text the answers start below the fold.
void showUnderStage(BuildContext context, ScrollController page) {
  if (page.hasClients) _slide(context, page, page.position.maxScrollExtent);
}

/// Back to the stage, where the result stands.
void showStage(BuildContext context, ScrollController page) {
  if (page.hasClients) _slide(context, page, 0);
}

void _slide(BuildContext context, ScrollController page, double end) {
  if ((end - page.offset).abs() < 1) return;
  if (ResoniaMotion.reduced(context)) {
    page.jumpTo(end);
  } else {
    page.animateTo(
      end,
      duration: ResoniaMotion.medium,
      curve: Curves.easeOutCubic,
    );
  }
}

/// The square button beside the main one: hear it (again).
class ListenAgainButton extends StatelessWidget {
  const ListenAgainButton({
    super.key,
    required this.label,
    required this.onPressed,
  });

  /// Read by a screen reader and shown as the tooltip.
  final String label;
  final VoidCallback? onPressed;

  @override
  Widget build(BuildContext context) => Tooltip(
    message: label,
    excludeFromSemantics: true,
    child: Semantics(
      container: true,
      button: true,
      enabled: onPressed != null,
      label: label,
      onTap: onPressed,
      excludeSemantics: true,
      child: Material(
        color: TC.card,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(18),
          side: BorderSide(color: TC.line),
        ),
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: onPressed == null
              ? null
              : () {
                  tapHaptic(context);
                  onPressed!();
                },
          child: SizedBox.square(
            dimension: 56,
            child: Icon(
              Ic.volume2,
              size: 22,
              color: onPressed == null
                  ? TC.muted
                  : StageTheme.maybeOf(context)?.ink ?? TC.primary,
            ),
          ),
        ),
      ),
    ),
  );
}

/// A small listen button on the stage's dark band. A pale pill, not a white
/// card: it must not read as an answer.
class BandPill extends StatelessWidget {
  const BandPill({
    super.key,
    required this.label,
    required this.onTap,
    this.playing = false,
    this.bare = false,
    this.icon,
    this.child,
  });

  /// Read by a screen reader, and shown when there is no [child].
  final String label;
  final bool playing;

  /// Many in a row: only the words, outlined while playing.
  final bool bare;
  final VoidCallback? onTap;

  /// Null: the play mark.
  final IconData? icon;
  final Widget? child;

  @override
  Widget build(BuildContext context) {
    // Dimmed by its fill, not its words: they still have to be read.
    const ink = Colors.white;
    return Semantics(
      button: true,
      enabled: onTap != null,
      label: label,
      excludeSemantics: true,
      // A screen reader activates the node itself: excludeSemantics drops
      // the inner tap (dogfood 2026-12-07).
      onTap: onTap,
      child: Material(
        color: Colors.white.withValues(
          alpha: onTap == null && !playing ? 0.06 : 0.16,
        ),
        shape: StadiumBorder(
          side: bare && playing
              ? const BorderSide(color: ink, width: 2)
              : BorderSide.none,
        ),
        child: InkWell(
          customBorder: const StadiumBorder(),
          onTap: onTap,
          child: ConstrainedBox(
            constraints: const BoxConstraints(minHeight: 48),
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 8),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  if (!bare) ...[
                    Icon(
                      playing ? Ic.audioLines : icon ?? Ic.play,
                      size: MediaQuery.textScalerOf(context).scale(14),
                      color: ink,
                    ),
                    const SizedBox(width: 6),
                  ],
                  Flexible(
                    child:
                        child ??
                        Text(
                          label,
                          textAlign: TextAlign.center,
                          style: TT.small.copyWith(
                            color: ink,
                            fontWeight: FontWeight.w600,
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

/// A short phone keeps more of its height for the scene and the answers.
bool compactStage(BuildContext context) =>
    MediaQuery.sizeOf(context).height < 720;

/// Text large enough that a page has to scroll.
bool largeText(BuildContext context) =>
    MediaQuery.textScalerOf(context).scale(16) > 21;

/// The other [words] a stage holds room for; none once the text is so large
/// that the room would push the scene off the screen.
List<String> heldWords(BuildContext context, List<String> words) =>
    largeText(context) ? const [] : words;

/// The headline's size on a full-width stage that can show any of [titles]:
/// smaller only where the longest word would break.
double stageTitleSize(
  BuildContext context,
  Iterable<String> titles, {
  double most = 25,
}) {
  final size = math.min(most, compactStage(context) ? 21.0 : 25.0);
  final style = DefaultTextStyle.of(
    context,
  ).style.merge(TT.h2).copyWith(fontSize: size);
  final widest = wordWidth(context, titles, style);
  final room = MediaQuery.sizeOf(context).width - 2 * 16 - 2 * 18 - 1;
  return widest <= room ? size : size * room / widest;
}
