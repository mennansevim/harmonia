import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../../app/theme/resonia_theme.dart';
import '../../../app/ui/pressable.dart';
import '../../../domain/lang.dart';
import '../../../trainer/ui/app_icons.dart';

enum ChunkyTone { primary, success, neutral, record }

/// A's signature control: a raised button that sinks when pressed. Keeps a
/// 52 pt minimum height, a light haptic on press and full semantics.
class ChunkyButton extends StatefulWidget {
  const ChunkyButton({
    super.key,
    required this.label,
    required this.onPressed,
    this.icon,
    this.tone = ChunkyTone.primary,
    this.expand = true,
  });

  final String label;
  final VoidCallback? onPressed;
  final IconData? icon;
  final ChunkyTone tone;
  final bool expand;

  @override
  State<ChunkyButton> createState() => _ChunkyButtonState();
}

class _ChunkyButtonState extends State<ChunkyButton> {
  static const _depth = 4.0;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final palette = context.palette;
    final enabled = widget.onPressed != null;
    final (fill, shadow, ink, border) = switch (widget.tone) {
      ChunkyTone.primary => (
        scheme.primary,
        palette.primaryDeep,
        scheme.onPrimary,
        null,
      ),
      ChunkyTone.success => (
        palette.mint,
        Color.lerp(palette.mint, Colors.black, .28)!,
        Colors.white,
        null,
      ),
      ChunkyTone.record => (
        palette.coral,
        Color.lerp(palette.coral, Colors.black, .28)!,
        Colors.white,
        null,
      ),
      ChunkyTone.neutral => (
        scheme.surfaceContainerLowest,
        palette.line,
        scheme.primary,
        palette.line,
      ),
    };
    final disabledFill = scheme.onSurface.withValues(alpha: 0.08);
    // Sinking is a transform (see [Pressable]); the box never changes size,
    // so nothing around the button moves while it is held. A disabled
    // button rests flat, already sunk onto where its shadow would be.
    Widget body(bool pressed) {
      final depth = enabled && !pressed ? _depth : 0.0;
      return Transform.translate(
        offset: Offset(0, enabled ? 0 : _depth),
        child: AnimatedContainer(
          duration: ResoniaMotion.of(context, ResoniaMotion.press),
          curve: ResoniaMotion.curve,
          constraints: const BoxConstraints(minHeight: 52, minWidth: 52),
          padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 12),
          decoration: BoxDecoration(
            color: enabled ? fill : disabledFill,
            borderRadius: BorderRadius.circular(ResoniaRadius.button),
            border: border == null || !enabled
                ? null
                : Border.all(color: border, width: 2),
            boxShadow: depth == 0
                ? null
                : [BoxShadow(color: shadow, offset: Offset(0, depth))],
          ),
          child: Row(
            mainAxisSize: widget.expand ? MainAxisSize.max : MainAxisSize.min,
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              if (widget.icon != null) ...[
                Icon(
                  widget.icon,
                  size: 22,
                  color: enabled
                      ? ink
                      : scheme.onSurface.withValues(alpha: .38),
                ),
                const SizedBox(width: ResoniaSpacing.sm),
              ],
              Flexible(
                child: Text(
                  widget.label,
                  textAlign: TextAlign.center,
                  style: Theme.of(context).textTheme.titleMedium?.copyWith(
                    color: enabled
                        ? ink
                        : scheme.onSurface.withValues(alpha: .38),
                    letterSpacing: 0.2,
                  ),
                ),
              ),
            ],
          ),
        ),
      );
    }

    return Semantics(
      button: true,
      enabled: enabled,
      label: widget.label,
      excludeSemantics: true,
      onTap: widget.onPressed,
      child: Pressable(
        onTap: widget.onPressed,
        feel: PressFeel.sink,
        sinkDepth: _depth,
        builder: (context, pressed) => FocusableActionDetector(
          enabled: enabled,
          actions: {
            ActivateIntent: CallbackAction<ActivateIntent>(
              onInvoke: (_) {
                widget.onPressed?.call();
                return null;
              },
            ),
          },
          child: body(pressed),
        ),
      ),
    );
  }
}

enum OptionState { idle, selected, correct, wrong, dimmed }

/// Answer tile (A): large, chunky and colour plus icon for state, so the
/// result never depends on colour alone.
class AnswerOption extends StatelessWidget {
  const AnswerOption({
    super.key,
    required this.title,
    this.subtitle,
    required this.onTap,
    this.state = OptionState.idle,
  });

  final String title;
  final String? subtitle;
  final VoidCallback? onTap;
  final OptionState state;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final palette = context.palette;
    final results = context.resultColors;
    final text = Theme.of(context).textTheme;
    final (border, fill, ink, icon) = switch (state) {
      OptionState.idle => (
        palette.line,
        scheme.surfaceContainerLowest,
        scheme.onSurface,
        null,
      ),
      OptionState.selected => (
        scheme.primary,
        Color.alphaBlend(
          scheme.primary.withValues(alpha: .08),
          scheme.surfaceContainerLowest,
        ),
        scheme.primary,
        null,
      ),
      OptionState.correct => (
        palette.mint,
        palette.mintSoft,
        results.correct,
        Ic.circleCheckFilled,
      ),
      OptionState.wrong => (
        palette.coral,
        palette.coralSoft,
        results.incorrect,
        Ic.circleXFilled,
      ),
      OptionState.dimmed => (
        palette.line,
        scheme.surfaceContainerLowest,
        scheme.onSurface.withValues(alpha: .5),
        null,
      ),
    };
    final enabled = onTap != null;
    return Semantics(
      button: true,
      enabled: enabled,
      selected: state == OptionState.selected,
      child: Material(
        type: MaterialType.transparency,
        child: Ink(
          decoration: BoxDecoration(
            color: fill,
            borderRadius: BorderRadius.circular(ResoniaRadius.button),
            border: Border.all(color: border, width: 2),
            boxShadow: [BoxShadow(color: border, offset: const Offset(0, 3))],
          ),
          child: InkWell(
            borderRadius: BorderRadius.circular(ResoniaRadius.button),
            onTap: enabled
                ? () {
                    if (ResoniaHapticsScope.enabled(context)) {
                      HapticFeedback.selectionClick();
                    }
                    onTap!();
                  }
                : null,
            child: Container(
              constraints: const BoxConstraints(minHeight: 64),
              padding: const EdgeInsets.symmetric(
                horizontal: ResoniaSpacing.md,
                vertical: ResoniaSpacing.sm + 2,
              ),
              child: Row(
                children: [
                  Expanded(
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          title,
                          style: text.titleMedium?.copyWith(color: ink),
                        ),
                        if (subtitle != null)
                          Text(
                            subtitle!,
                            style: text.bodySmall?.copyWith(
                              color: state == OptionState.idle
                                  ? palette.muted
                                  : ink,
                            ),
                          ),
                      ],
                    ),
                  ),
                  if (icon != null) Icon(icon, color: ink, size: 24),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// A's answer panel: slides up under the question with what happened and
/// the next action. Announced to screen readers as a live region.
class FeedbackPanel extends StatelessWidget {
  const FeedbackPanel({
    super.key,
    required this.correct,
    required this.title,
    this.detail,
    required this.actionLabel,
    required this.onAction,
    this.actionKey,
    this.textKey,
  });

  final bool correct;
  final String title;
  final String? detail;
  final String actionLabel;
  final VoidCallback onAction;
  final Key? actionKey;
  final Key? textKey;

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    final results = context.resultColors;
    final text = Theme.of(context).textTheme;
    final ink = correct ? results.correct : results.incorrect;
    final reduced = ResoniaMotion.reduced(context);
    final panel = Container(
      width: double.infinity,
      padding: const EdgeInsets.fromLTRB(
        ResoniaSpacing.md,
        ResoniaSpacing.md,
        ResoniaSpacing.md,
        ResoniaSpacing.md,
      ),
      decoration: BoxDecoration(
        color: correct ? palette.mintSoft : palette.coralSoft,
        borderRadius: BorderRadius.circular(ResoniaRadius.card),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Semantics(
            liveRegion: true,
            child: Row(
              children: [
                Icon(
                  correct ? Ic.circleCheckFilled : Ic.infoFilled,
                  color: ink,
                ),
                const SizedBox(width: ResoniaSpacing.sm),
                Expanded(
                  child: Text(
                    title,
                    key: textKey,
                    style: text.titleMedium?.copyWith(color: ink),
                  ),
                ),
              ],
            ),
          ),
          if (detail != null) ...[
            const SizedBox(height: ResoniaSpacing.xs),
            Text(detail!, style: text.bodyMedium),
          ],
          const SizedBox(height: ResoniaSpacing.md),
          ChunkyButton(
            key: actionKey,
            label: actionLabel,
            tone: correct ? ChunkyTone.success : ChunkyTone.primary,
            onPressed: onAction,
          ),
        ],
      ),
    );
    if (reduced) return panel;
    return TweenAnimationBuilder<double>(
      tween: Tween(begin: 0, end: 1),
      duration: ResoniaMotion.medium,
      curve: ResoniaMotion.emphasized,
      builder: (context, t, child) => Opacity(
        opacity: t,
        child: Transform.translate(
          offset: Offset(0, 24 * (1 - t)),
          child: child,
        ),
      ),
      child: panel,
    );
  }
}

/// C's data label: small tracked text with tabular digits. Case is kept as
/// written: Dart's toUpperCase is not Turkish-aware (i → I, not İ).
class DataLabel extends StatelessWidget {
  const DataLabel(this.text, {super.key, this.color});
  final String text;
  final Color? color;
  @override
  Widget build(BuildContext context) =>
      Text(text, style: resoniaDataLabel(context).copyWith(color: color));
}

enum PillTone { success, primary, warning, neutral }

class StatusPill extends StatelessWidget {
  const StatusPill(this.label, {super.key, this.tone = PillTone.neutral});
  final String label;
  final PillTone tone;
  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final palette = context.palette;
    final results = context.resultColors;
    final (bg, fg) = switch (tone) {
      PillTone.success => (palette.mintSoft, results.correct),
      PillTone.primary => (
        scheme.primary.withValues(alpha: .12),
        scheme.primary,
      ),
      PillTone.warning => (palette.sun.withValues(alpha: .28), palette.onSun),
      PillTone.neutral => (scheme.surfaceContainerHigh, palette.muted),
    };
    return DecoratedBox(
      decoration: BoxDecoration(
        color: bg,
        borderRadius: BorderRadius.circular(999),
      ),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
        child: Text(
          label,
          style: Theme.of(context).textTheme.labelMedium?.copyWith(
            color: fg,
            fontWeight: FontWeight.w800,
          ),
        ),
      ),
    );
  }
}

/// Rounded progress bar (A) with an animated fill.
class LessonProgressBar extends StatelessWidget {
  const LessonProgressBar({
    super.key,
    required this.value,
    this.semanticsLabel,
  });
  final double value;
  final String? semanticsLabel;
  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    return Semantics(
      label: semanticsLabel,
      value: percent(value),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(8),
        child: SizedBox(
          height: 12,
          child: Stack(
            fit: StackFit.expand,
            children: [
              ColoredBox(color: palette.line),
              TweenAnimationBuilder<double>(
                tween: Tween(end: value.clamp(0, 1)),
                duration: ResoniaMotion.reduced(context)
                    ? Duration.zero
                    : ResoniaMotion.slow,
                curve: ResoniaMotion.emphasized,
                builder: (context, v, _) => FractionallySizedBox(
                  alignment: AlignmentDirectional.centerStart,
                  widthFactor: v,
                  child: DecoratedBox(
                    decoration: BoxDecoration(
                      color: palette.mint,
                      borderRadius: BorderRadius.circular(8),
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// Small stat tile (C) for result summaries.
class StatTile extends StatelessWidget {
  const StatTile({
    super.key,
    required this.label,
    required this.value,
    this.valueColor,
  });
  final String label;
  final String value;
  final Color? valueColor;
  @override
  Widget build(BuildContext context) => Card(
    child: Padding(
      padding: const EdgeInsets.symmetric(
        horizontal: ResoniaSpacing.sm + 4,
        vertical: ResoniaSpacing.sm + 2,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          DataLabel(label),
          const SizedBox(height: 2),
          Text(
            value,
            style: Theme.of(context).textTheme.titleLarge?.copyWith(
              color: valueColor,
              fontFeatures: const [FontFeature.tabularFigures()],
            ),
          ),
        ],
      ),
    ),
  );
}

/// Lesson mode chrome (Duolingo/Simply pattern): close, progress, counter.
/// No title bar; the question is the screen's only heading. [bottom] sits
/// in the thumb zone at the bottom of tall screens and scrolls with the
/// content on short ones or with large text.
class LessonScaffold extends StatelessWidget {
  const LessonScaffold({
    super.key,
    required this.progress,
    required this.top,
    this.bottom = const [],
    this.counter,
    this.closeLabel,
  });

  /// Null for diagnostic sessions: never imply a measured score/progress.
  final double? progress;
  final List<Widget> top;
  final List<Widget> bottom;
  final String? counter;
  final String? closeLabel;

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    return Scaffold(
      body: SafeArea(
        child: Column(
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(
                ResoniaSpacing.xs,
                ResoniaSpacing.xs,
                ResoniaSpacing.lg,
                0,
              ),
              child: Row(
                children: [
                  IconButton(
                    key: const Key('lesson_close'),
                    tooltip:
                        closeLabel ?? tr('Çalışmayı kapat', 'Close exercise'),
                    icon: Icon(Ic.x, color: palette.muted),
                    onPressed: () => Navigator.of(context).maybePop(),
                  ),
                  const SizedBox(width: ResoniaSpacing.xs),
                  if (progress case final value?)
                    Expanded(
                      child: LessonProgressBar(
                        value: value,
                        semanticsLabel: tr('Tur ilerlemesi', 'Round progress'),
                      ),
                    ),
                  if (progress == null) const Spacer(),
                  if (counter != null) ...[
                    const SizedBox(width: ResoniaSpacing.md),
                    Text(counter!, style: resoniaDataLabel(context)),
                  ],
                ],
              ),
            ),
            Expanded(
              child: LayoutBuilder(
                builder: (context, box) => SingleChildScrollView(
                  padding: const EdgeInsets.fromLTRB(
                    ResoniaSpacing.lg,
                    ResoniaSpacing.sm,
                    ResoniaSpacing.lg,
                    ResoniaSpacing.lg,
                  ),
                  child: ConstrainedBox(
                    constraints: BoxConstraints(
                      minHeight:
                          (box.maxHeight -
                                  ResoniaSpacing.sm -
                                  ResoniaSpacing.lg)
                              .clamp(0, double.infinity),
                    ),
                    // Diagnostic/results content can grow as help opens.
                    // Keep it naturally scrollable rather than forcing an
                    // intrinsic-height spacer beside variable-height content.
                    // With no bottom actions there is no spacer to size.
                    child: progress == null || bottom.isEmpty
                        ? Column(
                            mainAxisSize: MainAxisSize.min,
                            crossAxisAlignment: CrossAxisAlignment.stretch,
                            children: [
                              ...top,
                              if (bottom.isNotEmpty) ...[
                                const SizedBox(height: ResoniaSpacing.md),
                                ...bottom,
                              ],
                            ],
                          )
                        : IntrinsicHeight(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.stretch,
                              children: [
                                ...top,
                                if (bottom.isNotEmpty) ...[
                                  const Spacer(),
                                  const SizedBox(height: ResoniaSpacing.md),
                                  ...bottom,
                                ],
                              ],
                            ),
                          ),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// One option in a [LevelPicker].
class LevelChoice {
  const LevelChoice({required this.id, required this.title, this.subtitle});
  final String id;
  final String title;
  final String? subtitle;
}

/// Compact level selector: a pill that opens a sheet. Replaces rows of
/// chips competing with the question. Disabled mid-round.
class LevelPicker extends StatelessWidget {
  const LevelPicker({
    super.key,
    required this.keyPrefix,
    required this.choices,
    required this.selectedId,
    required this.onSelected,
  });

  final String keyPrefix;
  final List<LevelChoice> choices;
  final String selectedId;

  /// Null while the level cannot change (round in progress).
  final ValueChanged<String>? onSelected;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final palette = context.palette;
    final text = Theme.of(context).textTheme;
    final current = choices.firstWhere(
      (c) => c.id == selectedId,
      orElse: () => choices.first,
    );
    final enabled = onSelected != null && choices.length > 1;
    Future<void> pick() async {
      final picked = await showModalBottomSheet<String>(
        context: context,
        builder: (sheet) => SafeArea(
          child: Padding(
            padding: const EdgeInsets.fromLTRB(
              ResoniaSpacing.lg,
              0,
              ResoniaSpacing.lg,
              ResoniaSpacing.lg,
            ),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Text(
                  tr('Seviye seç', 'Choose a level'),
                  style: text.titleLarge,
                ),
                const SizedBox(height: ResoniaSpacing.md),
                // A long ladder is taller than the sheet.
                Flexible(
                  child: SingleChildScrollView(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        for (final c in choices) ...[
                          AnswerOption(
                            key: Key('${keyPrefix}_level_${c.id}'),
                            title: c.title,
                            subtitle: c.subtitle,
                            state: c.id == selectedId
                                ? OptionState.selected
                                : OptionState.idle,
                            onTap: () => Navigator.of(sheet).pop(c.id),
                          ),
                          const SizedBox(height: ResoniaSpacing.sm),
                        ],
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      );
      if (picked != null && picked != selectedId) {
        onSelected!(picked);
      }
    }

    return Semantics(
      button: true,
      enabled: enabled,
      label: tr('Seviye: ${current.title}', 'Level: ${current.title}'),
      hint: enabled ? tr('Değiştirmek için dokun', 'Tap to change') : null,
      excludeSemantics: true,
      // A screen reader activates the node itself: excludeSemantics drops
      // the inner tap (dogfood 2026-12-07).
      onTap: enabled ? pick : null,
      child: InkWell(
        key: Key('${keyPrefix}_level_picker'),
        borderRadius: BorderRadius.circular(999),
        onTap: enabled ? pick : null,
        child: ConstrainedBox(
          constraints: const BoxConstraints(minHeight: 48),
          child: Padding(
            padding: const EdgeInsets.symmetric(vertical: 4),
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
              decoration: BoxDecoration(
                color: scheme.surfaceContainerLowest,
                borderRadius: BorderRadius.circular(999),
                border: Border.all(color: palette.line, width: 1.5),
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Flexible(
                    child: Text(
                      current.title,
                      overflow: TextOverflow.ellipsis,
                      style: text.labelLarge,
                    ),
                  ),
                  if (enabled) ...[
                    const SizedBox(width: 4),
                    Icon(Ic.chevronDown, size: 20, color: palette.muted),
                  ],
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// Two columns of equal-height tiles (one on very narrow screens). Built
/// from rows rather than a LayoutBuilder so it can live in scroll views
/// that size to their content.
class EqualHeightGrid extends StatelessWidget {
  const EqualHeightGrid({
    super.key,
    required this.children,
    this.narrowBreakpoint = 340,
  });
  final List<Widget> children;
  final double narrowBreakpoint;

  @override
  Widget build(BuildContext context) {
    final cols = MediaQuery.sizeOf(context).width < narrowBreakpoint ? 1 : 2;
    final rows = <Widget>[];
    for (var i = 0; i < children.length; i += cols) {
      final cells = children.sublist(i, (i + cols).clamp(0, children.length));
      rows.add(
        IntrinsicHeight(
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              for (var j = 0; j < cols; j++) ...[
                if (j > 0) const SizedBox(width: ResoniaSpacing.sm),
                Expanded(child: j < cells.length ? cells[j] : const SizedBox()),
              ],
            ],
          ),
        ),
      );
    }
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        for (final (i, r) in rows.indexed) ...[
          if (i > 0) const SizedBox(height: ResoniaSpacing.sm + 2),
          r,
        ],
      ],
    );
  }
}
