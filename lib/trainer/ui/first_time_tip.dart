import 'package:flutter/material.dart';

import '../../domain/lang.dart';
import '../app/scope.dart';
import '../../app/ui/stage_tone.dart';
import 'kit.dart';

/// A "Biliyor musunuz?" box with an exercise's how-to, shown the first time
/// the exercise opens and never again (user decision 2026-11-22: the same
/// explanation at every start was noise). The choice is made once per
/// visit, so the box does not vanish under the learner on a rebuild.
///
/// Only static how-to text belongs here; privacy and scoring rules stay on
/// screen every time.
class FirstTimeTip extends StatefulWidget {
  const FirstTimeTip({
    super.key,
    required this.id,
    this.text,
    this.child,
    this.padding = EdgeInsets.zero,
  }) : assert(text != null || child != null);

  /// Stable id, stored as `tip:<id>`.
  final String id;
  final String? text;
  final Widget? child;

  /// Space around the box when it shows; none when it does not.
  final EdgeInsetsGeometry padding;

  /// Whether the box [id] would still show for this store.
  static bool pending(BuildContext context, String id) =>
      !TrainerScope.read(context).store.tipSeen('tip:$id');

  @override
  State<FirstTimeTip> createState() => _FirstTimeTipState();
}

class _FirstTimeTipState extends State<FirstTimeTip> {
  bool? _show;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_show != null) return;
    final store = TrainerScope.read(context).store;
    final id = 'tip:${widget.id}';
    _show = !store.tipSeen(id);
    // Saving notifies listeners: never during this build.
    if (_show!) {
      WidgetsBinding.instance.addPostFrameCallback(
        (_) => store.markTipSeen(id),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    if (_show != true) return const SizedBox.shrink();
    return Padding(
      padding: widget.padding,
      child: Container(
        key: Key('tip_${widget.id}'),
        width: double.infinity,
        padding: const EdgeInsets.fromLTRB(14, 12, 14, 14),
        decoration: BoxDecoration(
          color: TC.card,
          borderRadius: BorderRadius.circular(18),
          border: Border.all(color: TC.line),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisSize: MainAxisSize.min,
          children: [
            Row(
              children: [
                Icon(
                  Ic.sparkles,
                  size: 18,
                  color: StageTheme.maybeOf(context)?.ink ?? TC.eyebrow,
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    tr('Biliyor musunuz?', 'Did you know?'),
                    style: TT.section.copyWith(fontSize: 15),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 8),
            if (widget.text case final text?)
              Text(text, style: TT.body.copyWith(color: TC.body, height: 1.4)),
            ?widget.child,
          ],
        ),
      ),
    );
  }
}
