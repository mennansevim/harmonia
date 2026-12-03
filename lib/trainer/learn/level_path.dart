import 'package:flutter/material.dart';

import '../../domain/lang.dart';
import '../domain/learning_package.dart';
import '../ui/kit.dart';

/// Where a level stands for the learner.
enum LevelState { passed, current, locked }

LevelState levelStateOf(PackageCursor cursor, PackageLevel level) {
  if (!cursor.finished && cursor.level == level) return LevelState.current;
  return cursor.isUnlocked(level) ? LevelState.passed : LevelState.locked;
}

String levelStateWord(LevelState s) => switch (s) {
  LevelState.passed => tr('Geçildi', 'Passed'),
  LevelState.current => tr('Şu an', 'Now'),
  LevelState.locked => tr('Kilitli', 'Locked'),
};

/// The package as a road: one stop per level (ticked, current or locked),
/// the current level's steps as segments, and, once a check was passed, a
/// short line saying what it opened. The whole thing opens the level list.
class LevelPath extends StatelessWidget {
  const LevelPath({
    super.key,
    required this.cursor,
    required this.ledger,
    required this.onTap,
  });
  final PackageCursor cursor;
  final PackageLedger ledger;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final levels = cursor.package.levels;
    final current = levels.indexOf(cursor.level);
    final opened = !cursor.finished && current > 0;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        InkWell(
          key: const Key('pkg_path'),
          borderRadius: BorderRadius.circular(12),
          onTap: onTap,
          child: Semantics(
            button: true,
            label: [
              for (final l in levels)
                tr(
                  'Seviye ${l.number}: ${levelStateWord(levelStateOf(cursor, l))}',
                  'Level ${l.number}: ${levelStateWord(levelStateOf(cursor, l))}',
                ),
            ].join(', '),
            excludeSemantics: true,
            child: Padding(
              padding: const EdgeInsets.symmetric(vertical: 4),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  for (final (i, l) in levels.indexed)
                    Expanded(
                      child: _Stop(
                        level: l,
                        state: levelStateOf(cursor, l),
                        // The road is green up to a level that is open.
                        before: i == 0 ? null : cursor.isUnlocked(l),
                        after: i == levels.length - 1
                            ? null
                            : cursor.isUnlocked(levels[i + 1]),
                      ),
                    ),
                ],
              ),
            ),
          ),
        ),
        if (!cursor.finished) ...[
          const SizedBox(height: 10),
          _Steps(cursor: cursor, ledger: ledger),
        ],
        if (opened) ...[
          const SizedBox(height: 10),
          Container(
            key: const Key('pkg_opened'),
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 7),
            decoration: BoxDecoration(
              color: TC.greenSoft,
              borderRadius: BorderRadius.circular(12),
            ),
            child: Row(
              children: [
                Icon(Ic.lockOpen, size: 16, color: TC.green),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    tr(
                      'Seviye ${levels[current - 1].number} kontrolü geçildi · Seviye ${cursor.level.number} açıldı',
                      'Level ${levels[current - 1].number} check passed · Level ${cursor.level.number} unlocked',
                    ),
                    style: TT.small.copyWith(
                      color: TC.ink,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ],
    );
  }
}

class _Stop extends StatelessWidget {
  const _Stop({
    required this.level,
    required this.state,
    required this.before,
    required this.after,
  });
  final PackageLevel level;
  final LevelState state;

  /// The road on each side: null = none, true = walked or open.
  final bool? before;
  final bool? after;

  @override
  Widget build(BuildContext context) {
    final (fill, edge, ink) = switch (state) {
      LevelState.passed => (TC.green, TC.green, TC.contrastOn(TC.green)),
      LevelState.current => (TC.primary, TC.primary, TC.contrastOn(TC.primary)),
      LevelState.locked => (TC.card, TC.line, TC.muted),
    };
    Widget road(bool? open) => Expanded(
      child: open == null
          ? const SizedBox.shrink()
          : Container(height: 3, color: open ? TC.green : TC.line),
    );
    return Column(
      children: [
        Row(
          children: [
            road(before),
            Container(
              width: 34,
              height: 34,
              alignment: Alignment.center,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: fill,
                border: Border.all(color: edge, width: 1.5),
              ),
              child: switch (state) {
                LevelState.passed => Icon(Ic.check, size: 18, color: ink),
                LevelState.locked => Icon(Ic.lock, size: 16, color: ink),
                LevelState.current => Text(
                  '${level.number}',
                  textScaler: TextScaler.noScaling,
                  style: TT.title.copyWith(color: ink, fontSize: 16),
                ),
              },
            ),
            road(after),
          ],
        ),
        const SizedBox(height: 4),
        Text(
          tr('Seviye ${level.number}', 'Level ${level.number}'),
          textAlign: TextAlign.center,
          style: TT.small.copyWith(
            color: state == LevelState.locked ? TC.muted : TC.ink,
            fontWeight: FontWeight.w800,
          ),
        ),
        Text(
          levelStateWord(state),
          textAlign: TextAlign.center,
          style: TT.small.copyWith(fontSize: 11.5),
        ),
      ],
    );
  }
}

/// The current level's steps in order, the check last (with a flag).
class _Steps extends StatelessWidget {
  const _Steps({required this.cursor, required this.ledger});
  final PackageCursor cursor;
  final PackageLedger ledger;

  @override
  Widget build(BuildContext context) {
    final practice = cursor.level.practice;
    final done = practice.where((s) => ledger.passed(s.id)).length;
    final words = tr(
      '$done/${practice.length} çalışma geçildi · sonunda kontrol',
      '$done/${practice.length} steps passed · then the check',
    );
    return Semantics(
      label: words,
      excludeSemantics: true,
      child: Column(
        key: const Key('pkg_steps_bar'),
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              for (final s in practice)
                Expanded(
                  child: Container(
                    height: 6,
                    margin: const EdgeInsets.only(right: 4),
                    decoration: BoxDecoration(
                      color: ledger.passed(s.id)
                          ? TC.green
                          : cursor.step == s
                          ? TC.primary
                          : TC.line,
                      borderRadius: BorderRadius.circular(3),
                    ),
                  ),
                ),
              Icon(
                Ic.flag,
                size: 16,
                color: cursor.step?.isCheck == true ? TC.primary : TC.muted,
              ),
            ],
          ),
          const SizedBox(height: 4),
          Text(words, style: TT.small.copyWith(fontSize: 11.5)),
        ],
      ),
    );
  }
}
