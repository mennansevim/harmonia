import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../../app/ui/jelly.dart';
import 'kit.dart';

/// The blue stage the jelly exercises share: what to do in white, the scene
/// under it.
class JellyStage extends StatelessWidget {
  const JellyStage({
    super.key,
    required this.title,
    required this.scene,
    this.caps,
    this.text,
    this.titleKey,
    this.capsKey,
    this.textKey,
    this.titleRoom = const [],
    this.textRoom = const [],
    this.minScene = 200,
  });
  final String title;
  final String? caps, text;
  final Key? titleKey, capsKey, textKey;

  /// Other words [title] and [text] show in the same round: their room is
  /// held, so nothing below moves when the words change.
  final List<String> titleRoom, textRoom;
  final Widget scene;
  final double minScene;

  @override
  Widget build(BuildContext context) {
    final body = TT.body.copyWith(color: Colors.white);
    return Container(
      clipBehavior: Clip.antiAlias,
      decoration: BoxDecoration(
        color: JellyColors.field,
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
                      color: JellyColors.ice,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                Semantics(
                  liveRegion: true,
                  child: _Line(
                    title,
                    textKey: titleKey,
                    room: titleRoom,
                    style: TT.h2.copyWith(color: Colors.white, fontSize: 25),
                  ),
                ),
                if (text case final text? when text.isNotEmpty) ...[
                  const SizedBox(height: 5),
                  _Line(text, textKey: textKey, room: textRoom, style: body),
                ],
              ],
            ),
          ),
          Expanded(
            child: ConstrainedBox(
              constraints: BoxConstraints(minHeight: minScene),
              child: scene,
            ),
          ),
        ],
      ),
    );
  }
}

class _Line extends StatelessWidget {
  const _Line(
    this.text, {
    required this.style,
    required this.room,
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
            child: Text(other, textAlign: TextAlign.center, style: style),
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
              color: onPressed == null ? TC.muted : TC.primary,
            ),
          ),
        ),
      ),
    ),
  );
}
