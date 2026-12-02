import 'package:flutter/material.dart';

import '../../../domain/lang.dart';
import '../../ui/kit.dart';
import '../exercise_catalog.dart';
import 'design_common.dart';

/// 01 · Vitrin — original reading of the Music Education UI kit's Home
/// screen: greeting, search, a 2×2 block of category buttons, lesson paths
/// as a horizontal shelf of large cards, practice as rows underneath.
class ExerciseDesignShowcase extends StatefulWidget {
  const ExerciseDesignShowcase({super.key});
  @override
  State<ExerciseDesignShowcase> createState() => _State();
}

class _State extends State<ExerciseDesignShowcase> {
  var _area = ExerciseArea.all;
  var _query = '';

  @override
  Widget build(BuildContext context) {
    final deck = ExerciseDeck.of(context);
    final shown = deck.shown(_area, _query);
    final lessons = shown.where((e) => e.skill != null).toList();
    final practice = shown.where((e) => e.skill == null).toList();
    return ColoredBox(
      color: TC.canvas,
      child: SafeArea(
        bottom: false,
        child: ListView(
          padding: const EdgeInsets.fromLTRB(20, 12, 20, 0),
          children: [
            Text(tr('Merhaba', 'Hello'), style: TT.h2),
            const SizedBox(height: 4),
            Text(
              tr(
                'Bugün hangi becerine kulak verelim?',
                'Which skill shall we tune into today?',
              ),
              style: TT.body.copyWith(color: TC.muted),
            ),
            const SizedBox(height: 18),
            DesignSearch(onChanged: (q) => setState(() => _query = q)),
            const SizedBox(height: 16),
            DesignGrid(
              gap: 10,
              children: [
                for (final a in const [
                  ExerciseArea.all,
                  ExerciseArea.ear,
                  ExerciseArea.rhythm,
                  ExerciseArea.voice,
                ])
                  AreaPill(
                    area: a,
                    icon: areaIcon(a),
                    selected: a == _area,
                    onTap: () => setState(() => _area = a),
                  ),
              ],
            ),
            if (shown.isEmpty) const DesignEmpty(),
            if (lessons.isNotEmpty) ...[
              DesignSection(tr('Ders yolları', 'Lesson paths')),
              SizedBox(
                height: 238,
                child: ListView.separated(
                  scrollDirection: Axis.horizontal,
                  clipBehavior: Clip.none,
                  itemCount: lessons.length,
                  separatorBuilder: (_, _) => const SizedBox(width: 12),
                  itemBuilder: (_, i) => _ShelfCard(lessons[i]),
                ),
              ),
            ],
            if (practice.isNotEmpty) ...[
              DesignSection(tr('Pratik', 'Practice')),
              for (final e in practice) _Row(e),
            ],
            if (_area == ExerciseArea.all && _query.isEmpty) ...[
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

class _ShelfCard extends StatelessWidget {
  const _ShelfCard(this.e);
  final ExerciseEntry e;
  @override
  Widget build(BuildContext context) {
    final (fill, ink) = skillTone(e.skill!);
    return SizedBox(
      width: 196,
      child: Tappable(
        key: e.key,
        onTap: e.onTap,
        color: TC.card,
        border: TC.line,
        label: e.title,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Container(
              height: 118,
              margin: const EdgeInsets.all(8),
              decoration: BoxDecoration(
                color: fill,
                borderRadius: BorderRadius.circular(12),
              ),
              alignment: Alignment.center,
              child: Icon(e.icon, size: 48, color: ink),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(14, 4, 14, 0),
              child: Text(
                e.title,
                style: TT.title,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
              ),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(14, 0, 14, 10),
              child: Text(
                e.subtitle,
                style: TT.small,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
              ),
            ),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 14),
              child: ProgressBar(
                value: e.progress ?? 0,
                color: ink,
                track: TC.line,
                height: 4,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _Row extends StatelessWidget {
  const _Row(this.e);
  final ExerciseEntry e;
  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.only(bottom: 10),
    child: Tappable(
      key: e.key,
      onTap: e.onTap,
      color: TC.card,
      border: TC.line,
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: Row(
          children: [
            EntryIcon(e, size: 44),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(e.title, style: TT.title),
                  Text(e.subtitle, style: TT.small),
                ],
              ),
            ),
            if (e.tag != null) ...[const SizedBox(width: 8), StatusTag(e.tag!)],
          ],
        ),
      ),
    ),
  );
}
