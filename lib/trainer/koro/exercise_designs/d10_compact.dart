import 'package:flutter/material.dart';

import '../../../domain/lang.dart';
import '../../ui/kit.dart';
import '../exercise_catalog.dart';
import 'design_common.dart';

/// 10 · Kompakt liste — a dense grouped list, one inset group per area, for
/// learners who know what they want: the whole library fits on about two
/// screens. Draws on the kits' list rows (Click Learning "Recommended",
/// Music Education playlist) with the app's own [RowGroup]/[GroupRow].
class ExerciseDesignCompact extends StatelessWidget {
  const ExerciseDesignCompact({super.key});

  @override
  Widget build(BuildContext context) {
    final deck = ExerciseDeck.of(context);
    final cont = deck.cont;
    return ColoredBox(
      color: TC.canvas,
      child: SafeArea(
        bottom: false,
        child: ListView(
          padding: const EdgeInsets.fromLTRB(16, 12, 16, 0),
          children: [
            Text(tr('Egzersizler', 'Exercises'), style: TT.h1),
            const SizedBox(height: 4),
            Text(
              tr(
                '${deck.entries.length} egzersiz · ${deck.lessonsDone} ders bitti',
                '${deck.entries.length} exercises · ${deck.lessonsDone} lessons done',
              ),
              style: TT.small,
            ),
            const SizedBox(height: 14),
            RowGroup(
              children: [
                GroupRow(
                  key: const Key('lib_continue_go'),
                  leading: ToneIcon(Ic.bookOpen, size: 32),
                  title: cont.title,
                  subtitle: cont.detail,
                  onTap: () => cont.open(context),
                ),
                if (deck.due > 0)
                  GroupRow(
                    key: const Key('lib_review'),
                    leading: ToneIcon(Ic.repeat, tone: 1, size: 32),
                    title: tr('Tekrar', 'Review'),
                    subtitle: tr(
                      '${deck.due} kart hazır',
                      '${deck.due} cards ready',
                    ),
                    onTap: () => openReview(context),
                  ),
              ],
            ),
            for (final area in ExerciseDeck.areas) ...[
              _Head(area.label, deck.inArea(area).length),
              RowGroup(
                children: [
                  for (final e in deck.inArea(area))
                    GroupRow(
                      key: e.key,
                      leading: EntryIcon(e, size: 32),
                      title: e.title,
                      subtitle: e.subtitle,
                      subtitleMaxLines: 1,
                      trailing: e.tag != null
                          ? StatusTag(e.tag!)
                          : e.progress != null
                          ? Text(
                              '%${(e.progress! * 100).round()}',
                              style: TT.small.copyWith(
                                color: TC.primary,
                                fontWeight: FontWeight.w700,
                              ),
                            )
                          : null,
                      onTap: e.onTap,
                    ),
                  if (area == ExerciseArea.voice)
                    GroupRow(
                      key: const Key('koro_range'),
                      leading: ToneIcon(Ic.ruler, tone: 2, size: 32),
                      title: tr('Ses aralığını ölç', 'Measure your range'),
                      subtitle:
                          deck.rangeText ??
                          tr(
                            'Deneysel · mikrofon gerekli',
                            'Experimental · microphone needed',
                          ),
                      onTap: () => openRangeTest(context),
                    ),
                ],
              ),
            ],
            _Head(ExerciseArea.exam.label, 1),
            RowGroup(
              children: [
                GroupRow(
                  key: const Key('lib_mock_exam'),
                  leading: ToneIcon(Ic.graduationCap, size: 32),
                  title: tr('Konservatuvar denemesi', 'Conservatory mock exam'),
                  subtitle: tr(
                    'Deneme sınavı · puansız',
                    'Mock exam · unscored',
                  ),
                  onTap: () => openMockExam(context),
                ),
              ],
            ),
            DesignFooter(showNote: deck.unfinishedCount > 0),
          ],
        ),
      ),
    );
  }
}

class _Head extends StatelessWidget {
  const _Head(this.text, this.count);
  final String text;
  final int count;
  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.fromLTRB(4, 20, 4, 8),
    child: Row(
      children: [
        Expanded(
          child: Semantics(
            header: true,
            child: Text(trCaps(text), style: TT.caps),
          ),
        ),
        Text('$count', style: TT.caps),
      ],
    ),
  );
}
