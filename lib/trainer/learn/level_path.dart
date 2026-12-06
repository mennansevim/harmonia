import 'package:flutter/material.dart';

import '../../domain/lang.dart';
import '../domain/learning_package.dart';
import '../ui/kit.dart';

/// Where a level stands for the learner.
/// [open]: below the current level but its check never passed (an older
/// save that skipped ahead); it stays playable and is never called passed.
enum LevelState { passed, open, current, locked }

/// A level's place on the one ladder: above the current level locked;
/// below it passed only when its own check was passed in the ledger.
LevelState levelStateOf(
  PackageCursor cursor,
  PackageLevel level,
  PackageLedger Function(String) ledgerOf,
) {
  final all = programmeLevels;
  final i = all.indexWhere((l) => l.id == level.id);
  final c = all.indexWhere((l) => l.id == cursor.level.id);
  if (!cursor.finished && i == c) return LevelState.current;
  if (i > c) return LevelState.locked;
  return ledgerOf(packageOfLevel(level).id).checkPassed(level.check.id)
      ? LevelState.passed
      : LevelState.open;
}

String levelStateWord(LevelState s) => switch (s) {
  LevelState.passed => tr('Geçildi', 'Passed'),
  LevelState.open => tr('Açık', 'Open'),
  LevelState.current => tr('Şu an', 'Now'),
  LevelState.locked => tr('Kilitli', 'Locked'),
};

/// The ladder as a road: a window of at most five stops around the current
/// level (ticked, current, locked, and the next level still being made),
/// the current level's steps as segments, and, once a check was passed, a
/// short line saying what it opened. The whole thing opens the level list.
class LevelPath extends StatelessWidget {
  const LevelPath({
    super.key,
    required this.cursor,
    required this.ledgerOf,
    required this.onTap,
  });
  final PackageCursor cursor;
  final PackageLedger Function(String) ledgerOf;
  final VoidCallback onTap;

  static const _window = 5;

  @override
  Widget build(BuildContext context) {
    final levels = programmeLevels;
    final stops = <_StopData>[
      for (final l in levels)
        (number: l.number, state: levelStateOf(cursor, l, ledgerOf)),
      if (!programmeComplete) (number: comingLevelNumber, state: null),
    ];
    final current = levels.indexWhere((l) => l.id == cursor.level.id);
    final start = (current - 2).clamp(0, (stops.length - _window).clamp(0, 99));
    final shown = stops.sublist(
      start,
      (start + _window).clamp(0, stops.length),
    );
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
              for (final s in shown)
                tr(
                  'Seviye ${s.number}: ${_word(s.state)}',
                  'Level ${s.number}: ${_word(s.state)}',
                ),
            ].join(', '),
            excludeSemantics: true,
            child: Padding(
              padding: const EdgeInsets.symmetric(vertical: 4),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  for (final (i, s) in shown.indexed)
                    Expanded(
                      child: _Stop(
                        data: s,
                        // The road is green up to a level that is open.
                        before: i == 0 && start == 0 ? null : _open(s.state),
                        after: i == shown.length - 1
                            ? (start + i == stops.length - 1 ? null : false)
                            : _open(shown[i + 1].state),
                      ),
                    ),
                ],
              ),
            ),
          ),
        ),
        if (!cursor.finished) ...[
          const SizedBox(height: 10),
          _Steps(cursor: cursor, ledger: ledgerOf(cursor.package.id)),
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

  static bool _open(LevelState? s) =>
      s == LevelState.passed || s == LevelState.open || s == LevelState.current;

  static String _word(LevelState? s) =>
      s == null ? tr('Hazırlanıyor', 'Coming') : levelStateWord(s);
}

/// One stop: a level number and its state; state null = not built yet.
typedef _StopData = ({int number, LevelState? state});

class _Stop extends StatelessWidget {
  const _Stop({required this.data, required this.before, required this.after});
  final _StopData data;

  /// The road on each side: null = none, true = walked or open.
  final bool? before;
  final bool? after;

  @override
  Widget build(BuildContext context) {
    final state = data.state;
    final (fill, edge, ink) = switch (state) {
      LevelState.passed => (TC.green, TC.green, TC.contrastOn(TC.green)),
      LevelState.current => (TC.primary, TC.primary, TC.contrastOn(TC.primary)),
      LevelState.open => (TC.card, TC.primary, TC.primary),
      LevelState.locked || null => (TC.card, TC.line, TC.muted),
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
                LevelState.current || LevelState.open || null => Text(
                  '${data.number}',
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
          tr('Seviye ${data.number}', 'Level ${data.number}'),
          textAlign: TextAlign.center,
          style: TT.small.copyWith(
            color: state == LevelState.locked || state == null
                ? TC.muted
                : TC.ink,
            fontWeight: FontWeight.w800,
          ),
        ),
        Text(
          LevelPath._word(state),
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
    final practice = cursor.level.required;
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

/// How far a step is toward finished, 0–100, under the two-day rule: a
/// practice step is half done after one clean day and done after a clean
/// second day; a check is done once passed. Deterministic, from the ledger
/// alone; a tried but not clean round counts nothing.
int stepPercent(PackageStep s, PackageLedger ledger) => s.isCheck
    ? (ledger.checkPassed(s.id) ? 100 : 0)
    : ledger.cleanDays(s.id).length.clamp(0, 2) * 50;

/// A level's share done: the mean of its required steps and its check.
int levelPercent(PackageLevel level, PackageLedger ledger) {
  final steps = [...level.required, level.check];
  if (steps.isEmpty) return 0;
  final sum = steps.fold(0, (n, s) => n + stepPercent(s, ledger));
  return (sum / steps.length).round();
}
