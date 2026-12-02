import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import 'kit.dart';

/// Shared compact header for the daily route and the exercise catalogue.
/// Actions occupy their own row, leaving long titles and large text room.
class StudyPageHeader extends StatelessWidget {
  const StudyPageHeader({
    super.key,
    required this.title,
    required this.subtitle,
    this.leading,
    this.actions = const [],
  });

  final String title;
  final String subtitle;
  final Widget? leading;
  final List<Widget> actions;

  @override
  Widget build(BuildContext context) {
    final foreground = TC.contrastOn(TC.primary);
    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: foreground.computeLuminance() > 0.5
          ? SystemUiOverlayStyle.light
          : SystemUiOverlayStyle.dark,
      child: ColoredBox(
        color: TC.primary,
        child: SafeArea(
          bottom: false,
          child: Padding(
            padding: const EdgeInsets.fromLTRB(20, 4, 20, 24),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                LayoutBuilder(
                  builder: (context, constraints) {
                    final titleWidget = Semantics(
                      header: true,
                      child: Text(
                        title,
                        style: TT.h1.copyWith(color: foreground),
                      ),
                    );
                    if (constraints.maxWidth >= 320 &&
                        MediaQuery.textScalerOf(context).scale(16) <= 22) {
                      return Row(
                        children: [
                          ?leading,
                          Expanded(child: titleWidget),
                          ...actions,
                        ],
                      );
                    }
                    return Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        if (leading != null || actions.isNotEmpty)
                          Row(children: [?leading, const Spacer(), ...actions]),
                        titleWidget,
                      ],
                    );
                  },
                ),
                const SizedBox(height: 6),
                Text(subtitle, style: TT.body.copyWith(color: foreground)),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/// Secondary navigation uses a wrapping label rather than a fixed-width chip.
class StudyDetailLink extends StatelessWidget {
  const StudyDetailLink({
    super.key,
    required this.label,
    required this.icon,
    required this.onTap,
  });
  final String label;
  final IconData icon;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) => TextButton(
    onPressed: onTap,
    style: TextButton.styleFrom(
      minimumSize: const Size(48, 48),
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 12),
    ),
    child: Row(
      children: [
        Icon(icon, size: 20),
        const SizedBox(width: 12),
        Expanded(
          child: Text(label, style: TT.title.copyWith(color: TC.primary)),
        ),
        const SizedBox(width: 8),
        const Icon(Ic.chevronRight, size: 18),
      ],
    ),
  );
}

/// ENVATO-ADAPT-01: the light stage behind Today and Exercises, a soft
/// primary tint that fades into the canvas under the header.
LinearGradient softStageGradient() => LinearGradient(
  begin: Alignment.topCenter,
  end: Alignment.bottomCenter,
  colors: [TC.primarySoft, TC.canvas],
  stops: const [0, 0.42],
);

/// The compact light header of the Exercises tab (ENVATO-ADAPT-01): ink
/// title and subtitle on the soft stage, actions on the right.
class SoftPageHeader extends StatelessWidget {
  const SoftPageHeader({
    super.key,
    required this.title,
    required this.subtitle,
    this.leading,
    this.actions = const [],
  });

  final String title;
  final String subtitle;
  final Widget? leading;
  final List<Widget> actions;

  @override
  Widget build(BuildContext context) => AnnotatedRegion<SystemUiOverlayStyle>(
    value: TC.primarySoft.computeLuminance() > 0.5
        ? SystemUiOverlayStyle.dark
        : SystemUiOverlayStyle.light,
    child: SafeArea(
      bottom: false,
      child: Padding(
        padding: const EdgeInsets.fromLTRB(20, 12, 20, 8),
        child: LayoutBuilder(
          builder: (context, box) {
            final scale = MediaQuery.textScalerOf(context).scale(16) / 16;
            // The avatar stays beside the title down to small phones.
            final roomy = box.maxWidth >= 240 && scale <= 1.4;
            // A one-word title shrinks to its line instead of breaking
            // mid-word with large text.
            final titleText = Semantics(
              header: true,
              child: roomy
                  ? Text(title, style: TT.h1)
                  : FittedBox(
                      fit: BoxFit.scaleDown,
                      alignment: AlignmentDirectional.centerStart,
                      child: Text(title, style: TT.h1),
                    ),
            );
            final text = Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                titleText,
                const SizedBox(height: 4),
                Text(subtitle, style: TT.body.copyWith(color: TC.body)),
              ],
            );
            if (roomy) {
              return Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  if (leading != null) ...[leading!, const SizedBox(width: 10)],
                  Expanded(child: text),
                  ...actions,
                ],
              );
            }
            return Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                if (leading != null || actions.isNotEmpty)
                  Row(children: [?leading, const Spacer(), ...actions]),
                text,
              ],
            );
          },
        ),
      ),
    ),
  );
}
