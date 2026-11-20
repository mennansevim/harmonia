import 'package:flutter/material.dart';

import '../trainer/ui/clap_bird.dart';
import '../trainer/ui/mascot_clip.dart';
import '../trainer/ui/mascot_motion.dart';

/// Dev-only gallery of the mascot reactions, Masko clips and clap rhythms
/// (so transparency is visible). Run: flutter run -t lib/dev/mascot_preview.dart
void main() => runApp(const MaterialApp(home: _Gallery()));

class _Gallery extends StatelessWidget {
  const _Gallery();

  static const _names = {
    MascotReaction.offPitch: '01 Yanlış ses (kulaklık)',
    MascotReaction.peacefulListening: '02 Doğru ses (huzurlu)',
    MascotReaction.yourTurn: '03 Sıra sende',
    MascotReaction.listenFirst: '04 Önce dinle',
    MascotReaction.singing: '28 Şarkı söylüyor',
  };

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(title: const Text('Mascot motions')),
    body: GridView.count(
      crossAxisCount: 2,
      padding: const EdgeInsets.all(16),
      children: [
        for (final m in MascotReaction.values) _Cell(m, _names[m]!),
        for (final c in MascotClip.values) _AiCell('Masko ${c.name}', c),
        const _ClapCell('Clap: 4 x 90 bpm', [667, 667, 667]),
        const _ClapCell('Clap: 8ths 120 bpm', [
          250,
          250,
          250,
          250,
          250,
          250,
          250,
        ]),
        const _ClapCell('Clap: syncopated', [500, 250, 250, 750, 250, 500]),
        const _ClapCell('Clap: 16ths 120 bpm', [
          125,
          125,
          125,
          125,
          125,
          125,
          125,
        ]),
      ],
    ),
  );
}

class _Cell extends StatefulWidget {
  const _Cell(this.m, this.label);
  final MascotReaction m;
  final String label;
  @override
  State<_Cell> createState() => _CellState();
}

class _CellState extends State<_Cell> {
  int _run = 0;
  @override
  Widget build(BuildContext context) => InkWell(
    onTap: () => setState(() => _run++),
    child: Column(
      children: [
        Expanded(
          child: DecoratedBox(
            decoration: const BoxDecoration(color: Color(0xFFEFEFEF)),
            child: Center(
              child: AnimatedMascot(
                key: ValueKey(_run),
                motion: widget.m,
                size: 150,
              ),
            ),
          ),
        ),
        Text(widget.label, style: const TextStyle(fontSize: 12)),
      ],
    ),
  );
}

/// An AI-generated, chroma-keyed animated clip (transparent). Tap replays.
class _AiCell extends StatefulWidget {
  const _AiCell(this.label, this.clip);
  final String label;
  final MascotClip clip;
  @override
  State<_AiCell> createState() => _AiCellState();
}

class _AiCellState extends State<_AiCell> {
  int _run = 0;
  @override
  Widget build(BuildContext context) => InkWell(
    onTap: () => setState(() => _run++),
    child: Column(
      children: [
        Expanded(
          child: DecoratedBox(
            decoration: const BoxDecoration(color: Color(0xFFEFEFEF)),
            child: Center(
              child: MascotClipView(
                key: ValueKey(_run),
                clip: widget.clip,
                size: 160,
              ),
            ),
          ),
        ),
        Text(widget.label, style: const TextStyle(fontSize: 12)),
      ],
    ),
  );
}

/// [ClapBird] clapping a rhythm given as waits between claps. Tap replays.
class _ClapCell extends StatefulWidget {
  const _ClapCell(this.label, this.gapsMs);
  final String label;
  final List<int> gapsMs;
  @override
  State<_ClapCell> createState() => _ClapCellState();
}

class _ClapCellState extends State<_ClapCell> {
  int _run = 0;
  @override
  Widget build(BuildContext context) => InkWell(
    onTap: () => setState(() => _run++),
    child: Column(
      children: [
        Expanded(
          child: DecoratedBox(
            decoration: const BoxDecoration(color: Color(0xFFEFEFEF)),
            child: Center(
              child: ClapBird.fromGaps(
                widget.gapsMs,
                key: ValueKey(_run),
                size: 160,
              ),
            ),
          ),
        ),
        Text(widget.label, style: const TextStyle(fontSize: 12)),
      ],
    ),
  );
}
