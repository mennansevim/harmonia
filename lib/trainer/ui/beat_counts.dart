import 'package:flutter/material.dart';

import '../../domain/lang.dart';
import 'kit.dart';

/// Shape next to a count, so the three groups differ by more than colour.
enum BeatMark { dot, diamond, ring }

class BeatMarkIcon extends StatelessWidget {
  const BeatMarkIcon({super.key, required this.mark, required this.colour});
  final BeatMark mark;
  final Color colour;
  @override
  Widget build(BuildContext context) => switch (mark) {
    BeatMark.dot => Container(
      width: 11,
      height: 11,
      decoration: BoxDecoration(color: colour, shape: BoxShape.circle),
    ),
    BeatMark.diamond => Transform.rotate(
      angle: 0.785398,
      child: Container(
        width: 9,
        height: 9,
        decoration: BoxDecoration(
          color: colour,
          borderRadius: BorderRadius.circular(2),
        ),
      ),
    ),
    BeatMark.ring => Container(
      width: 11,
      height: 11,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        border: Border.all(color: colour, width: 2.4),
      ),
    ),
  };
}

/// How a judged rhythm went, in three numbers: on time, off a bit, missed
/// or extra.
class BeatCounts extends StatelessWidget {
  const BeatCounts({
    super.key,
    required this.onTime,
    required this.shifted,
    required this.missedOrExtra,
  });
  final int onTime, shifted, missedOrExtra;

  @override
  Widget build(BuildContext context) => Row(
    children: [
      for (final (n, label, colour, mark) in [
        (onTime, tr('zamanında', 'on time'), TC.teal, BeatMark.dot),
        (shifted, tr('kaymış', 'off a bit'), TC.amber, BeatMark.diamond),
        (
          missedOrExtra,
          tr('eksik/fazla', 'missed/extra'),
          TC.coral,
          BeatMark.ring,
        ),
      ])
        Expanded(
          child: Column(
            children: [
              Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  BeatMarkIcon(mark: mark, colour: colour),
                  const SizedBox(width: 6),
                  Text('$n', style: TT.h2),
                ],
              ),
              Text(
                label,
                textAlign: TextAlign.center,
                style: TT.small.copyWith(fontSize: 11.5),
              ),
            ],
          ),
        ),
    ],
  );
}

/// A tempo a beginner can read, from quarter notes per minute.
String tempoWord(double quarterBpm) => quarterBpm <= 84
    ? tr('yavaş tempo', 'slow tempo')
    : quarterBpm <= 112
    ? tr('orta tempo', 'medium tempo')
    : tr('hızlı tempo', 'fast tempo');
