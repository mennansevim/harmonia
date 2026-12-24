import 'package:flutter/material.dart';

import '../../app/ui/stage_tone.dart';
import 'kit.dart';

export '../../app/ui/stage_tone.dart' show StageTone;

/// The page every staged exercise shares: [header], the [body] with its
/// stage, then what is pinned under it. [tone] colours all of it.
class ExercisePage extends StatelessWidget {
  const ExercisePage({
    super.key,
    required this.tone,
    required this.header,
    required this.body,
    this.pinned = const [],
  });
  final StageTone tone;
  final Widget header, body;
  final List<Widget> pinned;

  @override
  Widget build(BuildContext context) => StageTheme(
    colors: tone.of(dark: TC.isDark),
    child: Scaffold(
      backgroundColor: TC.canvas,
      body: SafeArea(
        child: Column(
          children: [
            header,
            Expanded(child: body),
            ...pinned,
          ],
        ),
      ),
    ),
  );
}
