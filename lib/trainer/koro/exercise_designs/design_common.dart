import 'package:flutter/material.dart';

import '../../../domain/lang.dart';
import '../../app/scope.dart';
import '../../domain/curriculum.dart';
import '../../domain/trainers.dart';
import '../../state/trainer_store.dart';
import '../../ui/kit.dart';
import '../exercise_catalog.dart';

/// Shared data and small parts for the ten Exercises-page design studies
/// (DESIGN-EX10). Every study reads the same [ExerciseDeck] built from the
/// real catalog and store; no study invents a count, price, rating, rank or
/// duration the app does not measure.
class ExerciseDeck {
  ExerciseDeck._({
    required this.store,
    required this.entries,
    required this.rangeText,
    required this.cont,
    required this.due,
  });

  factory ExerciseDeck.of(BuildContext context) {
    final store = TrainerScope.of(context).store;
    return ExerciseDeck._(
      store: store,
      entries: exerciseEntries(context),
      rangeText: rangeLabel(store),
      cont: ContinueInfo.of(store),
      due: store.dueReview.length,
    );
  }

  final TrainerStore store;
  final List<ExerciseEntry> entries;
  final String? rangeText;
  final ContinueInfo cont;
  final int due;

  /// The tab's area order: ear, rhythm, voice (the exam has cards only).
  static const areas = [
    ExerciseArea.ear,
    ExerciseArea.rhythm,
    ExerciseArea.voice,
  ];

  List<ExerciseEntry> inArea(ExerciseArea area) => [
    for (final e in entries)
      if (area == ExerciseArea.all || e.category == area) e,
  ];

  List<ExerciseEntry> get lessons => [
    for (final e in entries)
      if (e.skill != null) e,
  ];

  List<ExerciseEntry> get practice => [
    for (final e in entries)
      if (e.skill == null) e,
  ];

  /// Entries in area order, filtered by [area] and a search [query].
  List<ExerciseEntry> shown(ExerciseArea area, [String query = '']) {
    final q = query.trim().toLowerCase();
    return [
      for (final a in areas)
        for (final e in entries)
          if (e.category == a &&
              (area == ExerciseArea.all || area == a) &&
              (q.isEmpty ||
                  e.title.toLowerCase().contains(q) ||
                  e.subtitle.toLowerCase().contains(q)))
            e,
    ];
  }

  int get lessonsDone => [
    for (final k in TrainerKind.values) store.completedCount(k),
  ].fold(0, (a, b) => a + b);

  int get lessonsTotal => [
    for (final k in TrainerKind.values) trainerPaths[k]!.lessonCount,
  ].fold(0, (a, b) => a + b);

  int get unfinishedCount => entries.where((e) => e.unfinished).length;
}

/// The honest status of an entry: its tag (DENEYSEL, TASLAK, DİNLEME).
class StatusTag extends StatelessWidget {
  const StatusTag(this.text, {super.key, this.color});
  final String text;
  final Color? color;
  @override
  Widget build(BuildContext context) => Tag(text, color: color ?? TC.koro);
}

/// The 2/3/4-part echo waits for the recorded piano chords (AGENTS.md):
/// named in every study, never a button.
class SoonChords extends StatelessWidget {
  const SoonChords({super.key, this.onDark = false});
  final bool onDark;
  @override
  Widget build(BuildContext context) {
    final fg = onDark ? TC.onHero : TC.body;
    return Opacity(
      key: const Key('lib_soon_chords'),
      opacity: 0.7,
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 6),
        child: Row(
          children: [
            Icon(Ic.piano, size: 18, color: TC.muted),
            const SizedBox(width: 8),
            Expanded(
              child: Text(
                tr('2 / 3 / 4 sesli tekrar', '2 / 3 / 4-part echo'),
                style: TT.small.copyWith(color: fg),
              ),
            ),
            const SizedBox(width: 8),
            Tag(tr('YAKINDA', 'COMING SOON'), color: TC.muted),
          ],
        ),
      ),
    );
  }
}

class DraftNote extends StatelessWidget {
  const DraftNote({super.key});
  @override
  Widget build(BuildContext context) => Padding(
    key: const Key('lib_draft_note'),
    padding: const EdgeInsets.only(top: 16),
    child: Text(draftNoteText, style: TT.small),
  );
}

/// A pressable surface with a button role, haptic and ink.
class Tappable extends StatelessWidget {
  const Tappable({
    super.key,
    required this.onTap,
    required this.child,
    this.radius = 18,
    this.color,
    this.border,
    this.label,
  });
  final VoidCallback? onTap;
  final Widget child;
  final double radius;
  final Color? color;
  final Color? border;
  final String? label;
  @override
  Widget build(BuildContext context) => Semantics(
    button: onTap != null,
    label: label,
    child: Material(
      color: color ?? Colors.transparent,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(radius),
        side: border == null ? BorderSide.none : BorderSide(color: border!),
      ),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap == null
            ? null
            : () {
                tapHaptic(context);
                onTap!();
              },
        child: child,
      ),
    ),
  );
}

/// The heading of a block, with an optional quiet count or action.
class DesignSection extends StatelessWidget {
  const DesignSection(
    this.text, {
    super.key,
    this.trailing,
    this.top = 22,
    this.color,
  });
  final String text;
  final Widget? trailing;
  final double top;
  final Color? color;
  @override
  Widget build(BuildContext context) => Padding(
    padding: EdgeInsets.only(top: top, bottom: 10),
    child: Row(
      children: [
        Expanded(
          child: Semantics(
            header: true,
            child: Text(text, style: TT.section.copyWith(color: color)),
          ),
        ),
        ?trailing,
      ],
    ),
  );
}

/// Filter pill used by several studies; keys stay `cat_<area>`.
class AreaPill extends StatelessWidget {
  const AreaPill({
    super.key,
    required this.area,
    required this.selected,
    required this.onTap,
    this.icon,
    this.fill,
    this.ink,
  });
  final ExerciseArea area;
  final bool selected;
  final VoidCallback onTap;
  final IconData? icon;
  final Color? fill;
  final Color? ink;
  @override
  Widget build(BuildContext context) {
    final on = fill ?? TC.primary;
    final fg = selected ? TC.contrastOn(on) : (ink ?? TC.body);
    return Semantics(
      selected: selected,
      child: Tappable(
        key: Key('cat_${area.name}'),
        onTap: onTap,
        radius: 14,
        color: selected ? on : TC.card,
        border: selected ? null : TC.line,
        label: area.label,
        child: ConstrainedBox(
          constraints: const BoxConstraints(minHeight: 44),
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                if (icon != null) ...[
                  Icon(icon, size: 18, color: fg),
                  const SizedBox(width: 8),
                ],
                Flexible(
                  child: ExcludeSemantics(
                    child: Text(
                      area.label,
                      style: TextStyle(
                        color: fg,
                        fontSize: 13,
                        fontWeight: FontWeight.w600,
                      ),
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

IconData areaIcon(ExerciseArea area) => switch (area) {
  ExerciseArea.all => Ic.layoutGrid,
  ExerciseArea.ear => Ic.ear,
  ExerciseArea.rhythm => Ic.timer,
  ExerciseArea.voice => Ic.mic,
  ExerciseArea.exam => Ic.graduationCap,
};

/// A fill and an ink for an area, from existing tokens only.
(Color, Color) areaTone(ExerciseArea area) => switch (area) {
  ExerciseArea.all => (TC.primarySoft, TC.primary),
  ExerciseArea.ear => (TC.primarySoft, TC.primary),
  ExerciseArea.rhythm => (TC.coralSoft, TC.coralDeep),
  ExerciseArea.voice => (TC.greenSoft, TC.green),
  ExerciseArea.exam => (TC.warnSoft, TC.warn),
};

/// A rounded icon square for an entry, in its skill or area tone.
class EntryIcon extends StatelessWidget {
  const EntryIcon(this.e, {super.key, this.size = 44, this.radius});
  final ExerciseEntry e;
  final double size;
  final double? radius;
  @override
  Widget build(BuildContext context) {
    final (fill, ink) = e.skill != null
        ? skillTone(e.skill!)
        : areaTone(e.category);
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        color: fill,
        borderRadius: BorderRadius.circular(radius ?? size * 0.3),
      ),
      child: Icon(e.icon, color: ink, size: size * 0.5),
    );
  }
}

/// One column under 330 dp or with large text, else two.
int designColumns(BuildContext context, double width) {
  final scale = MediaQuery.textScalerOf(context).scale(16) / 16;
  return width < 330 || scale > 1.4 ? 1 : 2;
}

/// A two-column grid whose rows are as tall as their tallest tile.
class DesignGrid extends StatelessWidget {
  const DesignGrid({super.key, required this.children, this.gap = 10});
  final List<Widget> children;
  final double gap;
  @override
  Widget build(BuildContext context) => LayoutBuilder(
    builder: (context, box) {
      final cols = designColumns(context, box.maxWidth);
      if (cols == 1) {
        return Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            for (final c in children)
              Padding(
                padding: EdgeInsets.only(bottom: gap),
                child: c,
              ),
          ],
        );
      }
      return Column(
        children: [
          for (var i = 0; i < children.length; i += 2)
            Padding(
              padding: EdgeInsets.only(bottom: gap),
              child: i + 1 < children.length
                  ? IntrinsicHeight(
                      child: Row(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          Expanded(child: children[i]),
                          SizedBox(width: gap),
                          Expanded(child: children[i + 1]),
                        ],
                      ),
                    )
                  : SizedBox(width: double.infinity, child: children[i]),
            ),
        ],
      );
    },
  );
}

/// The mock exam and the range test as one quiet row of two cards; used by
/// studies that keep them out of their main layout.
class ExamAndRange extends StatelessWidget {
  const ExamAndRange({super.key, required this.deck});
  final ExerciseDeck deck;
  @override
  Widget build(BuildContext context) => DesignGrid(
    children: [
      _SmallCard(
        key: const Key('lib_mock_exam'),
        icon: Ic.graduationCap,
        eyebrow: tr('Deneme sınavı · puansız', 'Mock exam · unscored'),
        title: tr('Konservatuvar denemesi', 'Conservatory mock exam'),
        onTap: () => openMockExam(context),
      ),
      _SmallCard(
        key: const Key('koro_range'),
        icon: Ic.ruler,
        eyebrow: tr('Deneysel', 'Experimental'),
        title: tr('Ses aralığını ölç', 'Measure your range'),
        detail: deck.rangeText == null
            ? tr('Mikrofon gerekli', 'Microphone needed')
            : tr(
                'Son ölçüm: ${deck.rangeText} · taslak',
                'Last measured: ${deck.rangeText} · draft',
              ),
        onTap: () => openRangeTest(context),
      ),
    ],
  );
}

class _SmallCard extends StatelessWidget {
  const _SmallCard({
    super.key,
    required this.icon,
    required this.eyebrow,
    required this.title,
    required this.onTap,
    this.detail,
  });
  final IconData icon;
  final String eyebrow;
  final String title;
  final String? detail;
  final VoidCallback onTap;
  @override
  Widget build(BuildContext context) => Tappable(
    onTap: onTap,
    color: TC.card,
    border: TC.line,
    child: Padding(
      padding: const EdgeInsets.all(14),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, color: TC.primary, size: 22),
          const SizedBox(height: 10),
          Text(trCaps(eyebrow), style: TT.caps.copyWith(color: TC.primary)),
          const SizedBox(height: 4),
          Text(title, style: TT.title.copyWith(height: 1.3)),
          if (detail != null) ...[
            const SizedBox(height: 2),
            Text(detail!, style: TT.small),
          ],
        ],
      ),
    ),
  );
}

/// The due review cards as one row; nothing when none are due.
class ReviewRow extends StatelessWidget {
  const ReviewRow({super.key, required this.due});
  final int due;
  @override
  Widget build(BuildContext context) {
    if (due == 0) return const SizedBox.shrink();
    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: Tappable(
        key: const Key('lib_review'),
        onTap: () => openReview(context),
        color: TC.streak,
        border: TC.sun,
        child: Padding(
          padding: const EdgeInsets.all(14),
          child: Row(
            children: [
              Icon(Ic.repeat, color: TC.onStreak),
              const SizedBox(width: 12),
              Expanded(
                child: Text(
                  tr('Tekrar · $due kart hazır', 'Review · $due cards ready'),
                  style: TT.title.copyWith(color: TC.onStreak),
                ),
              ),
              Icon(Ic.chevronRight, color: TC.onStreak, size: 18),
            ],
          ),
        ),
      ),
    );
  }
}

/// The closing block every study ends with: chords placeholder and, when
/// unfinished work is listed, the draft note.
class DesignFooter extends StatelessWidget {
  const DesignFooter({super.key, required this.showNote});
  final bool showNote;
  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    children: [
      const SizedBox(height: 8),
      const SoonChords(),
      if (showNote) const DraftNote(),
      const SizedBox(height: 32),
    ],
  );
}

/// An empty search or filter result.
class DesignEmpty extends StatelessWidget {
  const DesignEmpty({super.key});
  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.symmetric(vertical: 32),
    child: Column(
      children: [
        Icon(Ic.search, color: TC.muted, size: 28),
        const SizedBox(height: 8),
        Text(
          tr('Egzersiz bulunamadı', 'No exercise found'),
          style: TT.title.copyWith(color: TC.body),
        ),
      ],
    ),
  );
}

/// A search field that filters titles and subtitles.
class DesignSearch extends StatelessWidget {
  const DesignSearch({
    super.key,
    required this.onChanged,
    this.fill,
    this.radius = 14,
    this.border = true,
  });
  final ValueChanged<String> onChanged;
  final Color? fill;
  final double radius;
  final bool border;
  @override
  Widget build(BuildContext context) => TextField(
    key: const Key('design_search'),
    onChanged: onChanged,
    style: TT.body.copyWith(color: TC.ink),
    decoration: InputDecoration(
      hintText: tr('Egzersiz ara', 'Search exercises'),
      hintStyle: TT.body.copyWith(color: TC.muted),
      prefixIcon: Icon(Ic.search, color: TC.muted, size: 20),
      filled: true,
      fillColor: fill ?? TC.card,
      contentPadding: const EdgeInsets.symmetric(vertical: 14),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(radius),
        borderSide: border ? BorderSide(color: TC.line) : BorderSide.none,
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(radius),
        borderSide: BorderSide(color: TC.primary, width: 1.5),
      ),
    ),
  );
}
