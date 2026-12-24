import 'package:flutter/material.dart';

import '../../app/ui/stage_tone.dart';
import '../../domain/lang.dart';
import 'kit.dart';

/// Shared exercise shell header (training screens redesign, 2026-11-22):
/// back, category over the exercise name, an info button that opens the
/// screen's notes, then the level progress and one row of status chips.
///
/// The draft/status chips stay visible here; the info sheet only holds the
/// longer explanation behind them.
class ExerciseHeader extends StatelessWidget {
  const ExerciseHeader({
    super.key,
    required this.title,
    this.category,
    this.progress,
    this.progressColor,
    this.counter,
    this.chips = const [],
    this.trailingChip,
    this.trailing,
    this.onInfo,
    this.onBack,
    this.backKey,
    this.backLabel,
  });

  final String title;
  final String? category;

  /// Level progress (0–1); null hides the bar.
  final double? progress;
  final Color? progressColor;

  /// At the end of the bar: which question of how many ("3/8").
  final String? counter;
  final List<Widget> chips;

  /// Right-aligned item in the chip row (e.g. the pattern picker).
  final Widget? trailingChip;

  /// Small item at the end of the title row, before the info button (e.g.
  /// a countdown).
  final Widget? trailing;
  final VoidCallback? onInfo;
  final VoidCallback? onBack;

  /// For a page whose back button says more than "Back".
  final Key? backKey;
  final String? backLabel;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.fromLTRB(12, 4, 12, 8),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Row(
          children: [
            BackSquare(key: backKey, label: backLabel, onTap: onBack),
            const SizedBox(width: 6),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisSize: MainAxisSize.min,
                children: [
                  if (category != null)
                    Text(
                      category!,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: TT.small.copyWith(
                        fontSize: 12,
                        fontWeight: FontWeight.w600,
                        color: TC.muted,
                      ),
                    ),
                  Text(
                    title,
                    key: const Key('exercise_header_title'),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TT.h3,
                  ),
                ],
              ),
            ),
            ?trailing,
            if (onInfo != null) _InfoButton(onTap: onInfo!),
          ],
        ),
        if (progress != null) ...[
          const SizedBox(height: 10),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 8),
            child: Row(
              children: [
                Expanded(
                  child: ProgressBar(
                    value: progress!,
                    color:
                        progressColor ??
                        StageTheme.maybeOf(context)?.ink ??
                        TC.primary,
                    height: 6,
                    track: TC.line,
                  ),
                ),
                if (counter case final counter?) ...[
                  const SizedBox(width: 10),
                  Text(
                    counter,
                    style: TT.small.copyWith(
                      fontSize: 12,
                      fontWeight: FontWeight.w700,
                      color: TC.body,
                    ),
                  ),
                ],
              ],
            ),
          ),
        ],
        if (chips.isNotEmpty || trailingChip != null) ...[
          const SizedBox(height: 10),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 8),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.center,
              children: [
                Expanded(
                  child: Wrap(spacing: 6, runSpacing: 6, children: chips),
                ),
                if (trailingChip != null) ...[
                  const SizedBox(width: 8),
                  Flexible(child: trailingChip!),
                ],
              ],
            ),
          ),
        ],
      ],
    ),
  );
}

/// Status chip for the header row, in a pair that passes 4.5:1 contrast
/// (draft = warn ink on warnSoft).
class ExerciseChip extends StatelessWidget {
  const ExerciseChip(this.text, {super.key, this.warn = false});
  final String text;
  final bool warn;
  @override
  Widget build(BuildContext context) => Container(
    padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
    decoration: BoxDecoration(
      color: warn
          ? TC.warnSoft
          : StageTheme.maybeOf(context)?.soft ?? TC.primarySoft,
      borderRadius: BorderRadius.circular(20),
    ),
    child: Text(
      text,
      style: TextStyle(
        color: warn
            ? TC.warn
            : StageTheme.maybeOf(context)?.ink ?? TC.primaryDeep,
        fontSize: 12,
        fontWeight: FontWeight.w700,
      ),
    ),
  );
}

class _InfoButton extends StatelessWidget {
  const _InfoButton({required this.onTap});
  final VoidCallback onTap;
  @override
  Widget build(BuildContext context) => SizedBox.square(
    dimension: 48,
    child: Stack(
      alignment: Alignment.center,
      children: [
        Container(
          width: 42,
          height: 42,
          decoration: BoxDecoration(
            color: TC.card,
            shape: BoxShape.circle,
            border: Border.fromBorderSide(BorderSide(color: TC.line)),
          ),
        ),
        IconButton(
          key: const Key('exercise_info'),
          tooltip: tr('Bilgi ve notlar', 'Info and notes'),
          constraints: const BoxConstraints.tightFor(width: 48, height: 48),
          padding: EdgeInsets.zero,
          onPressed: onTap,
          icon: Icon(
            Ic.info,
            color: StageTheme.maybeOf(context)?.ink ?? TC.primary,
            size: 20,
          ),
        ),
      ],
    ),
  );
}

/// Bottom sheet with the screen's longer notes (draft status, how it is
/// measured). Each paragraph is plain text; nothing here is hidden status.
/// [footer] is a setting of this screen.
Future<void> showExerciseInfoSheet(
  BuildContext context, {
  required String title,
  required List<String> paragraphs,
  Widget? footer,
}) => showModalBottomSheet<void>(
  context: context,
  backgroundColor: TC.card,
  showDragHandle: true,
  shape: const RoundedRectangleBorder(
    borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
  ),
  builder: (context) => SafeArea(
    child: SingleChildScrollView(
      child: Padding(
        key: const Key('exercise_info_sheet'),
        padding: const EdgeInsets.fromLTRB(20, 0, 20, 20),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(title, style: TT.h3),
            for (final p in paragraphs) ...[
              const SizedBox(height: 10),
              Text(p, style: TT.body.copyWith(color: TC.ink)),
            ],
            if (footer != null) ...[const SizedBox(height: 14), footer],
          ],
        ),
      ),
    ),
  ),
);
