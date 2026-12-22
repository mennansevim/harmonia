import 'package:flutter/material.dart';

import '../../trainer/ui/kit.dart';
import 'choir_arc.dart';

/// The choir module's front door, one composition for every state before a
/// choir (KORO-GIRIS-01): the choir with a place left in it, one sentence,
/// one action; whatever else is possible sits quietly under it.
class ChoirEntryView extends StatelessWidget {
  const ChoirEntryView({
    super.key,
    required this.title,
    required this.body,
    required this.primary,
    this.asked = false,
    this.more = const [],
  });
  final String title;
  final String body;

  /// I asked for the place and wait for the conductor.
  final bool asked;
  final Widget primary;
  final List<Widget> more;

  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    children: [
      const SizedBox(height: 12),
      // Large text needs the room more than the drawing does.
      if (MediaQuery.textScalerOf(context).scale(10) <= 14)
        ChoirArc.place(mine: asked ? SeatLook.asked : SeatLook.open),
      const SizedBox(height: 20),
      Semantics(
        header: true,
        child: Text(title, textAlign: TextAlign.center, style: TT.h1),
      ),
      const SizedBox(height: 8),
      Text(
        body,
        textAlign: TextAlign.center,
        style: TT.body.copyWith(color: TC.muted),
      ),
      const SizedBox(height: 24),
      primary,
      ...more,
    ],
  );
}

/// The conductor's way in, under the singer's.
class ConductorEntry extends StatelessWidget {
  const ConductorEntry({
    super.key,
    required this.question,
    required this.action,
    this.note,
  });
  final String question;
  final Widget action;
  final String? note;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.only(top: 28),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text(question, textAlign: TextAlign.center, style: TT.title),
        const SizedBox(height: 10),
        action,
        if (note != null) ...[
          const SizedBox(height: 10),
          Text(note!, textAlign: TextAlign.center, style: TT.small),
        ],
      ],
    ),
  );
}
