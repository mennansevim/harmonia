import 'package:flutter/material.dart';

import '../../domain/lang.dart';
import '../../trainer/ui/kit.dart';
import '../domain/choir_warm_ups.dart';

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
