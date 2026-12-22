import 'package:flutter/material.dart';

import '../../domain/lang.dart';
import '../../trainer/prepare/pattern_contour.dart';
import '../../trainer/prepare/sung_pattern.dart';
import '../../trainer/ui/kit.dart';
import '../domain/choir_warm_ups.dart';

/// What is sung now, large, over the pattern's shape. [note] is the step
/// being played or sung back; null between keys.
class SungPatternView extends StatelessWidget {
  const SungPatternView({
    super.key,
    required this.pattern,
    required this.note,
    this.height = 130,
  });
  final SungPattern pattern;
  final int? note;
  final double height;

  @override
  Widget build(BuildContext context) {
    final p = pattern;
    final i = note;
    final word = i == null || p.syllables.isEmpty
        ? p.syllable
        : p.isSilent(i)
        ? '(${p.syllables[i]})'
        : p.syllables[i];
    return AppCard(
      padding: const EdgeInsets.fromLTRB(16, 14, 16, 14),
      child: Column(
        children: [
          SizedBox(
            height: 52,
            child: FittedBox(
              fit: BoxFit.scaleDown,
              child: Text(
                word,
                key: const Key('sung_word'),
                style: TT.display.copyWith(
                  fontSize: 44,
                  height: 1.05,
                  color: i == null
                      ? TC.ink
                      : p.isSilent(i)
                      ? TC.muted
                      : TC.primary,
                ),
              ),
            ),
          ),
          const SizedBox(height: 8),
          SizedBox(
            height: height,
            width: double.infinity,
            child: CustomPaint(
              painter: PatternContourPainter(
                steps: p.steps,
                current: i,
                silentStep: p.silentStep,
                line: TC.line,
                dot: 7,
                idle: TC.faint,
                lit: TC.primary,
                glow: TC.primarySoft,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

/// Which number stays silent ([silentNumber] only).
class SilentNumberChoice extends StatelessWidget {
  const SilentNumberChoice({
    super.key,
    required this.selected,
    required this.onChanged,
  });

  /// As semitones above the starting note.
  final int? selected;
  final ValueChanged<int> onChanged;

  @override
  Widget build(BuildContext context) => Wrap(
    spacing: 8,
    runSpacing: 8,
    crossAxisAlignment: WrapCrossAlignment.center,
    children: [
      Text(tr('Sessiz sayı', 'Silent number'), style: TT.small),
      for (final MapEntry(key: number, value: step) in silentChoices.entries)
        OptionChip(
          key: Key('silent_$number'),
          label: '$number',
          selected: selected == step,
          onTap: () => onChanged(step),
        ),
    ],
  );
}
