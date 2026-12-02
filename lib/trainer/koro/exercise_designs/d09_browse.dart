import 'package:flutter/material.dart';

import '../../../domain/lang.dart';
import '../../ui/kit.dart';
import '../exercise_catalog.dart';
import 'design_common.dart';

/// 09 · Göz at — original reading of the Music App kit's Browse screen: a
/// large title, a soft search field, a shelf of tall rounded "playlist"
/// cards with "see all", and a square grid for practice.
class ExerciseDesignBrowse extends StatefulWidget {
  const ExerciseDesignBrowse({super.key});
  @override
  State<ExerciseDesignBrowse> createState() => _State();
}

class _State extends State<ExerciseDesignBrowse> {
  var _query = '';
  var _all = false;

  @override
  Widget build(BuildContext context) {
    final deck = ExerciseDeck.of(context);
    final shown = deck.shown(ExerciseArea.all, _query);
    final lessons = shown.where((e) => e.skill != null).toList();
    final practice = shown.where((e) => e.skill == null).toList();
    return ColoredBox(
      color: TC.card,
      child: SafeArea(
        bottom: false,
        child: ListView(
          padding: const EdgeInsets.fromLTRB(22, 20, 22, 0),
          children: [
            Text(tr('Göz at', 'Browse'), style: TT.h1.copyWith(fontSize: 34)),
            const SizedBox(height: 18),
            DesignSearch(
              onChanged: (q) => setState(() => _query = q),
              fill: TC.canvas,
              radius: 20,
              border: false,
            ),
            if (shown.isEmpty) const DesignEmpty(),
            if (lessons.isNotEmpty) ...[
              DesignSection(
                tr('Ders yolları', 'Lesson paths'),
                top: 26,
                trailing: TextButton(
                  key: const Key('d9_see_all'),
                  onPressed: () => setState(() => _all = !_all),
                  style: TextButton.styleFrom(foregroundColor: TC.coralDeep),
                  child: Text(
                    _all
                        ? tr('Daralt', 'Collapse')
                        : tr('Tümünü gör', 'See all'),
                  ),
                ),
              ),
              if (_all)
                DesignGrid(
                  children: [for (final e in lessons) _Cover(e, height: 180)],
                )
              else
                SizedBox(
                  height: 230,
                  child: ListView.separated(
                    scrollDirection: Axis.horizontal,
                    clipBehavior: Clip.none,
                    itemCount: lessons.length,
                    separatorBuilder: (_, _) => const SizedBox(width: 14),
                    itemBuilder: (_, i) =>
                        SizedBox(width: 168, child: _Cover(lessons[i])),
                  ),
                ),
            ],
            if (practice.isNotEmpty) ...[
              DesignSection(tr('Pratik', 'Practice'), top: 26),
              DesignGrid(
                gap: 14,
                children: [for (final e in practice) _Square(e)],
              ),
            ],
            if (_query.isEmpty) ...[
              DesignSection(tr('Sınav ve ölçüm', 'Exam and measuring')),
              ReviewRow(due: deck.due),
              ExamAndRange(deck: deck),
            ],
            DesignFooter(showNote: practice.any((e) => e.unfinished)),
          ],
        ),
      ),
    );
  }
}

class _Cover extends StatelessWidget {
  const _Cover(this.e, {this.height = 230});
  final ExerciseEntry e;
  final double height;
  @override
  Widget build(BuildContext context) {
    final (fill, ink) = skillTone(e.skill!);
    return Tappable(
      key: e.key,
      onTap: e.onTap,
      color: fill,
      radius: 32,
      label: '${e.title} · ${e.subtitle}',
      child: SizedBox(
        height: height,
        child: ExcludeSemantics(
          child: Stack(
            children: [
              Positioned(
                right: -18,
                top: -18,
                child: Icon(
                  e.icon,
                  size: 120,
                  color: ink.withValues(alpha: 0.16),
                ),
              ),
              Padding(
                padding: const EdgeInsets.all(18),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Icon(e.icon, color: ink, size: 28),
                    const Spacer(),
                    Text(e.title, style: TT.h3),
                    const SizedBox(height: 2),
                    Text(
                      e.subtitle,
                      style: TT.small.copyWith(color: ink),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                    const SizedBox(height: 10),
                    ProgressBar(
                      value: e.progress ?? 0,
                      color: ink,
                      track: TC.card,
                      height: 4,
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _Square extends StatelessWidget {
  const _Square(this.e);
  final ExerciseEntry e;
  @override
  Widget build(BuildContext context) => Tappable(
    key: e.key,
    onTap: e.onTap,
    color: TC.canvas,
    radius: 28,
    child: Padding(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              EntryIcon(e, size: 40, radius: 14),
              const Spacer(),
              Icon(Ic.circlePlay, color: TC.primary, size: 26),
            ],
          ),
          const SizedBox(height: 16),
          Text(e.title, style: TT.title.copyWith(height: 1.25)),
          Text(e.subtitle, style: TT.small, maxLines: 2),
          if (e.tag != null) ...[const SizedBox(height: 8), StatusTag(e.tag!)],
        ],
      ),
    ),
  );
}
