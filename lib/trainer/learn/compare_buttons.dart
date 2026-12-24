import 'dart:math';

import 'package:flutter/material.dart';

import '../../application/listen_choice_controller.dart' show CompareSide;
import '../../domain/lang.dart';
import '../../app/ui/stage_tone.dart';
import '../ui/kit.dart';

/// After a wrong answer: the learner's answer and the right one, side by
/// side, each playable. Never counted as a listen and never scored.
class CompareButtons extends StatelessWidget {
  const CompareButtons({
    super.key,
    required this.playing,
    required this.onPlay,
    this.written = false,
    this.sides = CompareSide.values,
    this.chosenName,
    this.correctName,
    this.width,
  });

  /// The side sounding now; null when neither does.
  final CompareSide? playing;
  final ValueChanged<CompareSide> onPlay;

  /// The learner wrote the answer (dictation) instead of picking it.
  final bool written;

  /// A timeout has no answer to play: only [CompareSide.correct].
  final List<CompareSide> sides;

  /// The answers in words, for screen readers.
  final String? chosenName, correctName;

  /// The room the row gets, where the caller knows it: with large text the
  /// two then stand under each other instead of breaking a word.
  final double? width;

  static String _label(CompareSide side, bool written) => switch (side) {
    CompareSide.chosen =>
      written
          ? tr('Senin yazdığın', 'What you wrote')
          : tr('Senin seçtiğin', 'Your answer'),
    CompareSide.correct => tr('Doğrusu', 'Correct'),
  };

  static const _gap = 10.0;
  static const _pad = 8.0;
  static const _icon = 18.0;
  static const _iconGap = 6.0;
  static TextStyle get _style =>
      TT.small.copyWith(fontWeight: FontWeight.w700, color: TC.ink);

  /// The row's height in [width] with the learner's text size, so a page
  /// can hold its room before the answer.
  static double heightFor(BuildContext context, double width) {
    final stacked = _stacks(context, width);
    final room =
        (stacked ? width : (width - _gap) / 2) - 2 * _pad - _icon - _iconGap;
    final text = [
      for (final side in CompareSide.values)
        (TextPainter(
          text: TextSpan(
            text: _label(side, false),
            style: DefaultTextStyle.of(context).style.merge(_style),
          ),
          textAlign: TextAlign.center,
          textScaler: MediaQuery.textScalerOf(context),
          textDirection: Directionality.of(context),
        )..layout(maxWidth: max(0, room))).height,
    ].reduce(max);
    final one = max(48.0, text + 2 * _pad);
    return stacked ? 2 * one + _gap : one;
  }

  static bool _stacks(BuildContext context, double width) {
    final room = (width - _gap) / 2 - 2 * _pad - _icon - _iconGap;
    for (final written in [false, true]) {
      for (final side in CompareSide.values) {
        for (final word in _label(side, written).split(' ')) {
          final painter = TextPainter(
            text: TextSpan(
              text: word,
              style: DefaultTextStyle.of(context).style.merge(_style),
            ),
            textScaler: MediaQuery.textScalerOf(context),
            textDirection: Directionality.of(context),
          )..layout();
          final wide = painter.width > room;
          painter.dispose();
          if (wide) return true;
        }
      }
    }
    return false;
  }

  @override
  Widget build(BuildContext context) {
    if (width case final width? when _stacks(context, width)) {
      return Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          for (final side in sides) ...[
            if (side != sides.first) const SizedBox(height: _gap),
            _button(context, side),
          ],
        ],
      );
    }
    return _row(context);
  }

  Widget _row(BuildContext context) => IntrinsicHeight(
    child: Row(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        for (final side in sides) ...[
          if (side != sides.first) const SizedBox(width: _gap),
          Expanded(child: _button(context, side)),
        ],
      ],
    ),
  );

  Widget _button(BuildContext context, CompareSide side) {
    final label = _label(side, written);
    final name = side == CompareSide.chosen ? chosenName : correctName;
    void tap() {
      tapHaptic(context);
      onPlay(side);
    }

    return Semantics(
      key: Key('compare_${side.name}'),
      button: true,
      label: name == null ? label : '$label: $name',
      excludeSemantics: true,
      // A screen reader activates the node itself: excludeSemantics drops
      // the inner tap.
      onTap: tap,
      child: Material(
        color: StageTheme.maybeOf(context)?.soft ?? TC.primarySoft,
        borderRadius: BorderRadius.circular(14),
        child: InkWell(
          borderRadius: BorderRadius.circular(14),
          onTap: tap,
          child: ConstrainedBox(
            constraints: const BoxConstraints(minHeight: 48),
            child: Padding(
              padding: const EdgeInsets.all(_pad),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(
                    playing == side ? Ic.audioLines : Ic.play,
                    size: _icon,
                    color: side == CompareSide.chosen ? TC.coralDeep : TC.green,
                  ),
                  const SizedBox(width: _iconGap),
                  Flexible(
                    child: Text(
                      label,
                      textAlign: TextAlign.center,
                      style: _style,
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
