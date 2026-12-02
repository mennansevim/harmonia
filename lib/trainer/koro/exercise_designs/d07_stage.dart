import 'package:flutter/material.dart';

import '../../../domain/lang.dart';
import '../../ui/kit.dart';
import '../exercise_catalog.dart';
import 'design_common.dart';

/// 07 · Mavi sahne — original reading of the Geniuses kit's All Course
/// screen: a blue stage with coral circles, dots and crosses, a large white
/// title, then a white sheet with four patterned category squares.
class ExerciseDesignStage extends StatefulWidget {
  const ExerciseDesignStage({super.key});
  @override
  State<ExerciseDesignStage> createState() => _State();
}

class _State extends State<ExerciseDesignStage> {
  var _area = ExerciseArea.all;

  @override
  Widget build(BuildContext context) {
    final deck = ExerciseDeck.of(context);
    final shown = deck.shown(_area);
    final stage = TC.primary;
    final onStage = TC.contrastOn(stage);
    return ColoredBox(
      color: stage,
      child: ListView(
        padding: EdgeInsets.zero,
        children: [
          SizedBox(
            height: 250 + MediaQuery.paddingOf(context).top,
            child: Stack(
              children: [
                Positioned.fill(
                  child: CustomPaint(
                    painter: _StagePainter(blob: TC.coral, mark: onStage),
                  ),
                ),
                Positioned(
                  left: 24,
                  right: 24,
                  bottom: 46,
                  child: Text(
                    tr('Tüm\negzersizler', 'All\nexercises'),
                    style: TT.h1.copyWith(
                      color: onStage,
                      fontSize: 40,
                      height: 1.1,
                    ),
                  ),
                ),
              ],
            ),
          ),
          Container(
            padding: const EdgeInsets.fromLTRB(20, 24, 20, 0),
            decoration: BoxDecoration(
              color: TC.canvas,
              borderRadius: const BorderRadius.vertical(
                top: Radius.circular(36),
              ),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                DesignSection(tr('Kategori', 'Category'), top: 0),
                LayoutBuilder(
                  builder: (context, box) {
                    final narrow = designColumns(context, box.maxWidth) == 1;
                    final squares = [
                      for (final (i, a) in const [
                        ExerciseArea.ear,
                        ExerciseArea.rhythm,
                        ExerciseArea.voice,
                        ExerciseArea.all,
                      ].indexed)
                        _Square(
                          area: a,
                          index: i,
                          selected: a == _area,
                          onTap: () => setState(
                            () => _area = a == _area ? ExerciseArea.all : a,
                          ),
                        ),
                    ];
                    return narrow
                        ? Wrap(spacing: 10, runSpacing: 10, children: squares)
                        : Row(
                            children: [
                              for (final (i, s) in squares.indexed) ...[
                                if (i > 0) const SizedBox(width: 10),
                                Expanded(child: s),
                              ],
                            ],
                          );
                  },
                ),
                DesignSection(
                  _area == ExerciseArea.all
                      ? tr('Hepsi', 'Everything')
                      : _area.label,
                  trailing: Text(
                    tr('${shown.length} egzersiz', '${shown.length} exercises'),
                    style: TT.small,
                  ),
                ),
                for (final e in shown) _Item(e),
                if (_area == ExerciseArea.all) ...[
                  ReviewRow(due: deck.due),
                  const SizedBox(height: 6),
                  ExamAndRange(deck: deck),
                ],
                DesignFooter(showNote: shown.any((e) => e.unfinished)),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _StagePainter extends CustomPainter {
  _StagePainter({required this.blob, required this.mark});
  final Color blob;
  final Color mark;
  @override
  void paint(Canvas canvas, Size size) {
    final fill = Paint()..color = blob;
    canvas.drawCircle(Offset(size.width * 0.06, size.height * 0.08), 110, fill);
    canvas.drawCircle(Offset(size.width * 0.98, size.height * 1.02), 92, fill);
    for (final (x, y) in const [
      (0.46, 0.22),
      (0.17, 0.5),
      (0.5, 0.6),
      (0.07, 0.86),
    ]) {
      canvas.drawCircle(Offset(size.width * x, size.height * y), 7, fill);
    }
    final line = Paint()
      ..color = mark.withValues(alpha: 0.9)
      ..strokeWidth = 2;
    for (final (x, y) in const [(0.8, 0.22), (0.45, 0.42), (0.68, 0.86)]) {
      final c = Offset(size.width * x, size.height * y);
      canvas.drawLine(c - const Offset(8, 8), c + const Offset(8, 8), line);
      canvas.drawLine(c + const Offset(-8, 8), c + const Offset(8, -8), line);
    }
  }

  @override
  bool shouldRepaint(_StagePainter old) => old.blob != blob || old.mark != mark;
}

class _Square extends StatelessWidget {
  const _Square({
    required this.area,
    required this.index,
    required this.selected,
    required this.onTap,
  });
  final ExerciseArea area;
  final int index;
  final bool selected;
  final VoidCallback onTap;
  @override
  Widget build(BuildContext context) {
    final face = [TC.primary, TC.coral, TC.teal, TC.amber][index];
    final ink = TC.contrastOn(face);
    return Semantics(
      selected: selected,
      child: Tappable(
        key: Key('cat_${area.name}'),
        onTap: onTap,
        radius: 16,
        color: face,
        border: selected ? TC.ink : null,
        label: area.label,
        child: SizedBox(
          width: 76,
          child: AspectRatio(
            aspectRatio: 1,
            child: Stack(
              children: [
                Positioned.fill(
                  child: CustomPaint(painter: _Pattern(TC.ink, index)),
                ),
                Center(
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(areaIcon(area), color: ink, size: 22),
                      const SizedBox(height: 4),
                      ExcludeSemantics(
                        child: Text(
                          area == ExerciseArea.all
                              ? tr('Hepsi', 'All')
                              : area.label,
                          style: TextStyle(
                            color: ink,
                            fontSize: 12,
                            fontWeight: FontWeight.w800,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
                if (selected)
                  Positioned(
                    right: 6,
                    top: 6,
                    child: Icon(Ic.circleCheckFilled, color: ink, size: 16),
                  ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/// Quiet geometric marks behind a category square.
class _Pattern extends CustomPainter {
  _Pattern(this.ink, this.seed);
  final Color ink;
  final int seed;
  @override
  void paint(Canvas canvas, Size size) {
    final p = Paint()..color = ink.withValues(alpha: 0.22);
    canvas.drawCircle(
      Offset(size.width * (seed.isEven ? 0.05 : 0.95), size.height * 0.75),
      size.width * 0.3,
      p,
    );
    final stripe = Paint()
      ..color = TC.card.withValues(alpha: 0.4)
      ..strokeWidth = 2;
    for (var i = 0; i < 4; i++) {
      final d = i * 7.0;
      canvas.drawLine(Offset(d, 0), Offset(0, d), stripe);
    }
  }

  @override
  bool shouldRepaint(_Pattern old) => old.ink != ink || old.seed != seed;
}

class _Item extends StatelessWidget {
  const _Item(this.e);
  final ExerciseEntry e;
  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.only(bottom: 10),
    child: Tappable(
      key: e.key,
      onTap: e.onTap,
      color: TC.card,
      radius: 20,
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: Row(
          children: [
            EntryIcon(e, size: 52, radius: 16),
            const SizedBox(width: 14),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(e.title, style: TT.title),
                  Text(e.subtitle, style: TT.small),
                  if (e.tag != null) ...[
                    const SizedBox(height: 6),
                    StatusTag(e.tag!),
                  ],
                ],
              ),
            ),
            Icon(Ic.chevronRight, color: TC.muted, size: 18),
          ],
        ),
      ),
    ),
  );
}
