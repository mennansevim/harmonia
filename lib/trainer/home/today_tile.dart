import 'package:flutter/material.dart';

import '../ui/kit.dart';

/// One small optional thing under today's steps: an icon, two or three
/// words and at most one short line. Everything here can be left alone; the
/// day's plan never waits for a tile.
class TodayTile extends StatelessWidget {
  const TodayTile({
    super.key,
    this.tapKey,
    required this.icon,
    required this.label,
    this.detail,
    this.detailKey,
    this.semantics,
    required this.onTap,
  });

  /// The key of the tap area, when a flow looks for the action itself.
  final Key? tapKey;
  final IconData icon;
  final String label;
  final String? detail;
  final Key? detailKey;

  /// Read in place of the short words, when they need the context a sighted
  /// learner gets from the icon and the row.
  final String? semantics;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) => Semantics(
    button: true,
    label: semantics ?? (detail == null ? label : '$label. $detail'),
    excludeSemantics: true,
    onTap: onTap,
    child: Material(
      color: TC.card,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(18),
        side: BorderSide(color: TC.line),
      ),
      child: InkWell(
        key: tapKey,
        customBorder: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(18),
        ),
        onTap: () {
          tapHaptic(context);
          onTap();
        },
        child: Container(
          constraints: const BoxConstraints(minHeight: 84),
          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 12),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(icon, size: 22, color: TC.primary),
              const SizedBox(height: 6),
              Text(
                label,
                textAlign: TextAlign.center,
                style: TT.small.copyWith(
                  color: TC.ink,
                  fontWeight: FontWeight.w700,
                  height: 1.25,
                ),
              ),
              if (detail != null) ...[
                const SizedBox(height: 2),
                Text(
                  detail!,
                  key: detailKey,
                  textAlign: TextAlign.center,
                  style: TT.small.copyWith(fontSize: 12, height: 1.25),
                ),
              ],
            ],
          ),
        ),
      ),
    ),
  );
}

/// The tiles in one row of equal cards; with large text one under another,
/// so no word is broken.
class TodayTileRow extends StatelessWidget {
  const TodayTileRow({super.key, required this.tiles});
  final List<Widget> tiles;

  @override
  Widget build(BuildContext context) {
    final big = MediaQuery.textScalerOf(context).scale(16) > 21;
    if (big) {
      return Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          for (final (i, t) in tiles.indexed) ...[
            if (i > 0) const SizedBox(height: 10),
            t,
          ],
        ],
      );
    }
    return IntrinsicHeight(
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          for (final (i, t) in tiles.indexed) ...[
            if (i > 0) const SizedBox(width: 10),
            Expanded(child: t),
          ],
        ],
      ),
    );
  }
}
