import 'dart:math' as math;

import 'package:flutter/rendering.dart';
import 'package:flutter/widgets.dart';

/// A question page in three parts: [header] and [footer] at their natural
/// height, [middle] given what is left of the screen. The middle shrinks
/// (down to [minMiddle]) before anything scrolls, so on a short phone the
/// disc gets smaller instead of pushing the answers below the fold; only
/// when even that does not fit (very large text, landscape) does the page
/// scroll. Wrap the middle in a `FittedBox(fit: BoxFit.scaleDown)` so its
/// content scales into the room it gets.
///
/// Unlike `FitOrScroll` (an IntrinsicHeight fill) the middle may hold a
/// LayoutBuilder, and never keeps its full size at the cost of the answers.
class ShrinkOrScroll extends StatelessWidget {
  const ShrinkOrScroll({
    super.key,
    required this.header,
    required this.middle,
    required this.footer,
    this.minMiddle = 120,
    this.padding = EdgeInsets.zero,
  });

  final Widget header;
  final Widget middle;
  final Widget footer;
  final double minMiddle;
  final EdgeInsets padding;

  @override
  Widget build(BuildContext context) => LayoutBuilder(
    builder: (context, box) => SingleChildScrollView(
      padding: padding,
      child: _ShrinkMiddle(
        viewport: math.max(0, box.maxHeight - padding.vertical),
        minMiddle: minMiddle,
        children: [header, middle, footer],
      ),
    ),
  );
}

class _ShrinkMiddle extends MultiChildRenderObjectWidget {
  const _ShrinkMiddle({
    required this.viewport,
    required this.minMiddle,
    required super.children,
  });
  final double viewport;
  final double minMiddle;

  @override
  RenderObject createRenderObject(BuildContext context) =>
      _RenderShrinkMiddle(viewport, minMiddle);

  @override
  void updateRenderObject(
    BuildContext context,
    _RenderShrinkMiddle renderObject,
  ) => renderObject
    ..viewport = viewport
    ..minMiddle = minMiddle;
}

class _Slot extends ContainerBoxParentData<RenderBox> {}

class _RenderShrinkMiddle extends RenderBox
    with
        ContainerRenderObjectMixin<RenderBox, _Slot>,
        RenderBoxContainerDefaultsMixin<RenderBox, _Slot> {
  _RenderShrinkMiddle(this._viewport, this._minMiddle);

  double _viewport;
  set viewport(double v) {
    if (v == _viewport) return;
    _viewport = v;
    markNeedsLayout();
  }

  double _minMiddle;
  set minMiddle(double v) {
    if (v == _minMiddle) return;
    _minMiddle = v;
    markNeedsLayout();
  }

  @override
  void setupParentData(RenderBox child) {
    if (child.parentData is! _Slot) child.parentData = _Slot();
  }

  @override
  void performLayout() {
    final width = constraints.maxWidth;
    final header = firstChild!;
    final middle = childAfter(header)!;
    final footer = childAfter(middle)!;
    final along = BoxConstraints(minWidth: width, maxWidth: width);
    header.layout(along, parentUsesSize: true);
    footer.layout(along, parentUsesSize: true);
    final room = math.max(
      _minMiddle,
      _viewport - header.size.height - footer.size.height,
    );
    middle.layout(
      BoxConstraints.tightFor(width: width, height: room),
      parentUsesSize: true,
    );
    (header.parentData! as _Slot).offset = Offset.zero;
    (middle.parentData! as _Slot).offset = Offset(0, header.size.height);
    (footer.parentData! as _Slot).offset = Offset(0, header.size.height + room);
    size = constraints.constrain(
      Size(width, header.size.height + room + footer.size.height),
    );
  }

  @override
  void paint(PaintingContext context, Offset offset) =>
      defaultPaint(context, offset);

  @override
  bool hitTestChildren(BoxHitTestResult result, {required Offset position}) =>
      defaultHitTestChildren(result, position: position);
}

/// Keeps [child]'s room while it is hidden, so nothing around it moves when
/// it shows. Unlike `Visibility.maintain`, a hidden child can be neither
/// tapped nor read by a screen reader.
class HeldRoom extends StatelessWidget {
  const HeldRoom({super.key, required this.visible, required this.child});
  final bool visible;
  final Widget child;

  @override
  Widget build(BuildContext context) => Visibility(
    visible: visible,
    maintainSize: true,
    maintainAnimation: true,
    maintainState: true,
    child: child,
  );
}
