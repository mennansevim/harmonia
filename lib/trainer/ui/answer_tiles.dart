import 'dart:math';

import 'package:flutter/material.dart';

import '../../app/ui/stage_tone.dart';
import '../../domain/perception/melodic_contour.dart';
import '../learn/contour_glyph.dart';
import 'kit.dart';
import 'motion.dart';

/// The widest single word of [texts] in [style], with the learner's text
/// size.
double wordWidth(
  BuildContext context,
  Iterable<String> texts,
  TextStyle style,
) {
  var widest = 0.0;
  for (final word in {for (final t in texts) ...t.split(' ')}) {
    final painter = TextPainter(
      text: TextSpan(text: word, style: style),
      textScaler: MediaQuery.textScalerOf(context),
      textDirection: Directionality.of(context),
    )..layout();
    widest = max(widest, painter.width);
    painter.dispose();
  }
  return widest;
}

/// One answer: its words, and what stands beside them if it helps.
typedef AnswerOption = ({String label, IconData? icon, ContourShape? shape});

/// How an answer stands: it can be tapped, it cannot (yet), the learner's
/// choice before it is confirmed, then what it was.
enum AnswerState { open, closed, selected, correct, wrong }

/// The answers as tiles in as many columns as their words allow: short
/// degree names stand five in a row, long scale names two.
class AnswerTiles extends StatelessWidget {
  const AnswerTiles({
    super.key,
    required this.options,
    required this.icons,
    required this.compact,
    required this.stateOf,
    required this.onTap,
    required this.keyOf,
    this.maxColumns = 5,
    this.spoken,
    this.motion = false,
  });
  final List<AnswerOption> options;

  /// Shows the options' icons; a melody shape is always drawn.
  final bool icons;

  /// Lower tiles, for a short phone.
  final bool compact;
  final AnswerState Function(int) stateOf;
  final void Function(int) onTap;
  final Key Function(int) keyOf;
  final int maxColumns;

  /// What a screen reader says for each, where it is not the label.
  final List<String>? spoken;

  /// A wrong answer shakes, a right one bounces. Moves no layout.
  final bool motion;

  static const _gap = 8.0;

  /// The most columns in which no word breaks, no answer needs more than
  /// two lines and no row holds a single leftover.
  int _columns(BuildContext context, double width) {
    final n = options.length;
    final style = DefaultTextStyle.of(context).style.merge(TT.title);
    final words = [for (final o in options) _AnswerTile.words(o)];
    for (var c = min(maxColumns, n); c > 1; c--) {
      if (c > 2 && n % c == 1) continue;
      final room =
          (width - (c - 1) * _gap) / c -
          2 * _AnswerTile.side -
          (_AnswerTile.glyph(context, options.first, icons)) -
          1;
      if (wordWidth(context, words, style) > room) continue;
      final fits = words.every((label) {
        final painter = TextPainter(
          text: TextSpan(text: label, style: style),
          textScaler: MediaQuery.textScalerOf(context),
          textDirection: Directionality.of(context),
          maxLines: 2,
        )..layout(maxWidth: room);
        final ok = !painter.didExceedMaxLines;
        painter.dispose();
        return ok;
      });
      if (!fits) continue;
      // The same number of rows with fewer columns fills them better.
      final rows = (n / c).ceil();
      var best = c;
      while (best > 2 &&
          (n / (best - 1)).ceil() == rows &&
          (best == 3 || n % (best - 1) != 1)) {
        best--;
      }
      return best;
    }
    return 1;
  }

  @override
  Widget build(BuildContext context) {
    final columns = _columns(context, MediaQuery.sizeOf(context).width - 32);
    final rows = (options.length / columns).ceil();
    return Column(
      children: [
        for (var r = 0; r < rows; r++) ...[
          if (r > 0) const SizedBox(height: _gap),
          IntrinsicHeight(
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                for (var k = 0; k < columns; k++) ...[
                  if (k > 0) const SizedBox(width: _gap),
                  Expanded(
                    child: r * columns + k < options.length
                        ? _tile(r * columns + k, rows)
                        : const SizedBox.shrink(),
                  ),
                ],
              ],
            ),
          ),
        ],
      ],
    );
  }

  Widget _tile(int i, int rows) {
    final state = stateOf(i);
    final tile = _AnswerTile(
      key: keyOf(i),
      option: options[i],
      spoken: spoken?[i],
      icon: icons,
      height: rows > 2
          ? 48
          : compact
          ? 52
          : 60,
      state: state,
      onTap: () => onTap(i),
    );
    if (!motion) return tile;
    return Shake(
      trigger: state == AnswerState.wrong ? i : null,
      child: Bump(
        trigger: state == AnswerState.correct ? i : null,
        child: tile,
      ),
    );
  }
}

class _AnswerTile extends StatelessWidget {
  const _AnswerTile({
    super.key,
    required this.option,
    required this.icon,
    required this.height,
    required this.state,
    required this.onTap,
    this.spoken,
  });
  final AnswerOption option;
  final String? spoken;

  /// Shows the option's icon; a melody shape is always drawn.
  final bool icon;
  final double height;
  final AnswerState state;
  final VoidCallback onTap;

  static const side = 8.0, _glyphSize = 22.0;

  /// The label as the tile shows it: "♭3 · Me" without the dot, which
  /// would hang at the end of a line.
  static String words(AnswerOption option) =>
      option.label.replaceAll(' · ', ' ');

  /// Width the drawing takes beside the words.
  static double glyph(BuildContext context, AnswerOption option, bool icon) {
    final size = MediaQuery.textScalerOf(context).scale(_glyphSize);
    return option.shape != null
        ? size * 1.35 + 8
        : icon
        ? size + 8
        : 0;
  }

  @override
  Widget build(BuildContext context) {
    final (fill, ink, edge) = switch (state) {
      AnswerState.correct => (TC.greenSoft, TC.green, TC.green),
      AnswerState.wrong => (TC.coralSoft, TC.coralDeep, TC.coralDeep),
      AnswerState.open => (TC.card, TC.ink, StageTheme.of(context).ink),
      AnswerState.selected => (
        StageTheme.of(context).soft,
        TC.ink,
        StageTheme.of(context).ink,
      ),
      AnswerState.closed => (TC.card, TC.muted, TC.line),
    };
    final size = MediaQuery.textScalerOf(context).scale(_glyphSize);
    final judged = state == AnswerState.correct || state == AnswerState.wrong;
    final live = state == AnswerState.open || state == AnswerState.selected;
    final shape = RoundedRectangleBorder(
      borderRadius: BorderRadius.circular(18),
      side: BorderSide(
        color: edge,
        width: state == AnswerState.selected
            ? 2.5
            : live
            ? 1.5
            : 1,
      ),
    );
    return Semantics(
      button: true,
      enabled: live,
      selected: judged || state == AnswerState.selected,
      label: spoken ?? option.label,
      excludeSemantics: true,
      // A screen reader activates the node itself: excludeSemantics drops
      // the inner tap (dogfood 2026-12-07).
      onTap: live ? onTap : null,
      child: Material(
        color: fill,
        shape: shape,
        child: InkWell(
          customBorder: shape,
          onTap: live
              ? () {
                  tapHaptic(context);
                  onTap();
                }
              : null,
          child: ConstrainedBox(
            constraints: BoxConstraints(minHeight: height),
            child: Stack(
              alignment: Alignment.center,
              clipBehavior: Clip.none,
              children: [
                Padding(
                  padding: const EdgeInsets.symmetric(
                    horizontal: side,
                    vertical: 6,
                  ),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      if (option.shape case final shape?) ...[
                        ContourGlyph(shape, color: ink, size: size),
                        const SizedBox(width: 8),
                      ] else if (icon) ...[
                        Icon(option.icon, color: ink, size: size),
                        const SizedBox(width: 8),
                      ],
                      Flexible(
                        child: Text(
                          words(option),
                          textAlign: TextAlign.center,
                          style: TT.title.copyWith(color: ink),
                        ),
                      ),
                    ],
                  ),
                ),
                // On the tile's corner: it takes no room and covers no
                // word, so nothing moves when the answer comes.
                if (judged)
                  Positioned(
                    top: -5,
                    right: -4,
                    child: Container(
                      width: 20,
                      height: 20,
                      decoration: BoxDecoration(
                        color: ink,
                        shape: BoxShape.circle,
                      ),
                      child: Icon(
                        state == AnswerState.correct ? Ic.check : Ic.x,
                        color: TC.contrastOn(ink),
                        size: 14,
                      ),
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
