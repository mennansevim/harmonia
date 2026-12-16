import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../../app/theme/resonia_theme.dart';
import 'kit.dart';

/// One row of an [ArcPicker]: its label and the icon in the small box.
typedef ArcPickerItem = ({Key key, String label, IconData icon});

/// A vertical wheel whose rows sit on an arc (ONBOARD-ARC-01). The row in
/// the middle is the choice: large and dark, its icon tinted; the others
/// shrink, fade and lean right toward a dotted arc that carries a pill at the
/// middle. Drag to scroll (it snaps to a row) or tap a row to pick it.
class ArcPicker extends StatefulWidget {
  const ArcPicker({
    super.key,
    required this.items,
    required this.selected,
    required this.onChanged,
    this.itemExtent = 64,
    this.visible = 5,
  });

  final List<ArcPickerItem> items;

  /// Index of the chosen row.
  final int selected;
  final ValueChanged<int> onChanged;

  /// Height of one row.
  final double itemExtent;

  /// Rows shown at once; the outermost ones are faint.
  final int visible;

  @override
  State<ArcPicker> createState() => _ArcPickerState();
}

class _ArcPickerState extends State<ArcPicker> {
  late final FixedExtentScrollController _wheel = FixedExtentScrollController(
    initialItem: widget.selected,
  );

  /// Radius of the arc the rows follow, in rows.
  static const _radiusRows = 4.2;

  @override
  void didUpdateWidget(ArcPicker old) {
    super.didUpdateWidget(old);
    // A choice made elsewhere (a tap, a resumed run) moves the wheel.
    if (_wheel.hasClients &&
        widget.selected != _wheel.selectedItem &&
        !_wheel.position.isScrollingNotifier.value) {
      _go(widget.selected);
    }
  }

  @override
  void dispose() {
    _wheel.dispose();
    super.dispose();
  }

  void _go(int index) {
    if (ResoniaMotion.reduced(context)) {
      _wheel.jumpToItem(index);
    } else {
      _wheel.animateToItem(
        index,
        duration: ResoniaMotion.medium,
        curve: Curves.easeOutCubic,
      );
    }
  }

  /// Where the wheel is now, in rows (fractional while it moves).
  double get _at => _wheel.hasClients && _wheel.position.hasContentDimensions
      ? _wheel.offset / widget.itemExtent
      : widget.selected.toDouble();

  /// How far right a row leans at [d] rows from the middle.
  double _lean(double d) {
    final r = _radiusRows * widget.itemExtent;
    final y = (d * widget.itemExtent).clamp(-r, r);
    return r - math.sqrt(r * r - y * y);
  }

  /// Space right of the middle row for the rows two away to lean into.
  double get _leanRoom => math.min(_lean(2) - _lean(0), 40);

  @override
  Widget build(BuildContext context) {
    final height = widget.itemExtent * widget.visible;
    return SizedBox(
      height: height,
      child: Stack(
        children: [
          Positioned.fill(
            child: IgnorePointer(
              child: CustomPaint(
                painter: _ArcPainter(
                  radius: _radiusRows * widget.itemExtent,
                  color: TC.primary,
                ),
              ),
            ),
          ),
          Padding(
            // Room for the arc and its pill on the right; the rows keep
            // [_leanRoom] of it inside the wheel so a leaning row is not
            // clipped by the wheel's edge.
            padding: EdgeInsets.only(right: 56 - _leanRoom),
            child: ListWheelScrollView.useDelegate(
              controller: _wheel,
              itemExtent: widget.itemExtent,
              // Nearly flat: the arc is drawn by the lean, not by 3D.
              diameterRatio: 100,
              perspective: 0.0001,
              physics: const FixedExtentScrollPhysics(),
              onSelectedItemChanged: widget.onChanged,
              childDelegate: ListWheelChildBuilderDelegate(
                childCount: widget.items.length,
                builder: (context, i) => AnimatedBuilder(
                  animation: _wheel,
                  builder: (context, _) => _row(i, i - _at),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _row(int i, double d) {
    final item = widget.items[i];
    final near = (1 - d.abs()).clamp(0.0, 1.0);
    final fade = (1 - d.abs() * 0.32).clamp(0.08, 1.0);
    final chosen = i == widget.selected;
    // Text keeps readable contrast (WCAG 4.5:1); only the box fades.
    final ink = Color.lerp(TC.body, TC.ink, near)!;
    void pick() {
      if (i != widget.selected) widget.onChanged(i);
      _go(i);
    }

    return Semantics(
      button: true,
      selected: chosen,
      inMutuallyExclusiveGroup: true,
      label: item.label,
      excludeSemantics: true,
      // A screen reader activates the node itself: excludeSemantics drops
      // the inner tap (dogfood 2026-12-07).
      onTap: pick,
      child: GestureDetector(
        key: item.key,
        behavior: HitTestBehavior.opaque,
        onTap: pick,
        child: Transform.translate(
          // Rows away from the middle lean right, onto the arc.
          offset: Offset(_lean(d) - _lean(0), 0),
          child: Padding(
            padding: EdgeInsets.only(right: _leanRoom),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.end,
              children: [
                // A narrow wheel shrinks a long label instead of overflowing.
                Flexible(
                  child: FittedBox(
                    fit: BoxFit.scaleDown,
                    alignment: Alignment.centerRight,
                    child: Text(
                      item.label,
                      maxLines: 1,
                      style: TT.display.copyWith(
                        fontSize: 17 + 7 * near,
                        fontWeight: FontWeight.lerp(
                          FontWeight.w500,
                          FontWeight.w800,
                          near,
                        ),
                        color: ink,
                        height: 1.1,
                      ),
                    ),
                  ),
                ),
                const SizedBox(width: 14),
                Opacity(
                  opacity: fade,
                  child: Container(
                    width: 46,
                    height: 46,
                    decoration: BoxDecoration(
                      color: Color.lerp(TC.card, TC.primarySoft, near),
                      borderRadius: BorderRadius.circular(14),
                      border: Border.all(
                        color: Color.lerp(TC.line, TC.primary, near * 0.5)!,
                      ),
                    ),
                    child: Icon(
                      item.icon,
                      size: 21,
                      color: Color.lerp(TC.faint, TC.primary, near),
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

/// The dotted arc right of the rows, with the pill marking the middle.
class _ArcPainter extends CustomPainter {
  _ArcPainter({required this.radius, required this.color});
  final double radius;
  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    final mid = size.height / 2;
    final x0 = size.width - 22;
    final dot = Paint()..color = color.withValues(alpha: 0.45);
    for (var y = 4.0; y < size.height - 4; y += 7) {
      final dy = (y - mid).clamp(-radius, radius);
      final lean = radius - math.sqrt(radius * radius - dy * dy);
      final t = (dy.abs() / mid).clamp(0.0, 1.0);
      dot.color = color.withValues(alpha: 0.5 * (1 - t * 0.8));
      canvas.drawCircle(Offset(x0 + lean, y), 1.3, dot);
    }
    final pill = RRect.fromRectAndRadius(
      Rect.fromCenter(center: Offset(x0, mid), width: 26, height: 10),
      const Radius.circular(5),
    );
    canvas.drawRRect(pill, Paint()..color = color);
  }

  @override
  bool shouldRepaint(_ArcPainter old) =>
      old.radius != radius || old.color != color;
}
