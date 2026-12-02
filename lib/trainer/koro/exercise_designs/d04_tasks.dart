import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../../../domain/lang.dart';
import '../../app/scope.dart';
import '../../domain/curriculum.dart';
import '../../domain/trainers.dart';
import '../../ui/kit.dart';
import '../exercise_catalog.dart';
import 'design_common.dart';

/// 04 · Görevler — original reading of the Tech Education & Learning kit:
/// an "upcoming task" strip with a progress ring, a soft progress card whose
/// bar is split per skill path, then course cards with a coloured head.
class ExerciseDesignTasks extends StatefulWidget {
  const ExerciseDesignTasks({super.key});
  @override
  State<ExerciseDesignTasks> createState() => _State();
}

class _State extends State<ExerciseDesignTasks> {
  var _area = ExerciseArea.all;

  @override
  Widget build(BuildContext context) {
    final deck = ExerciseDeck.of(context);
    final cont = deck.cont;
    final shown = deck.shown(_area);
    return ColoredBox(
      color: TC.canvas,
      child: SafeArea(
        bottom: false,
        child: ListView(
          padding: const EdgeInsets.fromLTRB(20, 12, 20, 0),
          children: [
            Text(tr('Sıradaki görev', 'Upcoming task'), style: TT.h2),
            const SizedBox(height: 12),
            Tappable(
              key: const Key('lib_continue_go'),
              onTap: () => cont.open(context),
              color: TC.coralSoft,
              child: Padding(
                padding: const EdgeInsets.all(14),
                child: Row(
                  children: [
                    IconDisc(
                      trainerIcon(cont.kind),
                      size: 44,
                      color: TC.coralDeep,
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(cont.title, style: TT.title),
                          Text(cont.detail, style: TT.small),
                        ],
                      ),
                    ),
                    const SizedBox(width: 8),
                    _Ring(value: cont.fraction, color: TC.coralDeep),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 14),
            _ProgressCard(deck: deck),
            const SizedBox(height: 6),
            DesignSection(
              tr('Çalışmalarım', 'My work'),
              trailing: Text(
                tr('${shown.length} egzersiz', '${shown.length} exercises'),
                style: TT.small,
              ),
            ),
            SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              child: Row(
                children: [
                  for (final a in const [
                    ExerciseArea.all,
                    ExerciseArea.ear,
                    ExerciseArea.rhythm,
                    ExerciseArea.voice,
                  ])
                    Padding(
                      padding: const EdgeInsets.only(right: 8),
                      child: AreaPill(
                        area: a,
                        selected: a == _area,
                        fill: TC.ink,
                        onTap: () => setState(() => _area = a),
                      ),
                    ),
                ],
              ),
            ),
            const SizedBox(height: 12),
            for (final e in shown) _Course(e),
            if (_area == ExerciseArea.all) ...[
              ReviewRow(due: deck.due),
              DesignSection(tr('Sınav ve ölçüm', 'Exam and measuring')),
              ExamAndRange(deck: deck),
            ],
            DesignFooter(showNote: shown.any((e) => e.unfinished)),
          ],
        ),
      ),
    );
  }
}

class _ProgressCard extends StatelessWidget {
  const _ProgressCard({required this.deck});
  final ExerciseDeck deck;
  @override
  Widget build(BuildContext context) {
    final store = TrainerScope.of(context).store;
    final total = deck.lessonsTotal;
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: TC.primarySoft,
        borderRadius: BorderRadius.circular(20),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            trCaps(tr('Öğrenme durumu', 'Learning progress')),
            style: TT.caps.copyWith(color: TC.primary),
          ),
          const SizedBox(height: 8),
          Text.rich(
            TextSpan(
              children: [
                TextSpan(text: '${deck.lessonsDone}', style: TT.h1),
                TextSpan(
                  text: ' / $total ${tr('ders', 'lessons')}',
                  style: TT.body.copyWith(color: TC.muted),
                ),
              ],
            ),
          ),
          const SizedBox(height: 12),
          // One segment per path, as long as its lesson count; the filled
          // part is the share of that path's lessons done.
          ClipRRect(
            borderRadius: BorderRadius.circular(6),
            child: SizedBox(
              height: 12,
              child: Row(
                children: [
                  for (final k in TrainerKind.values)
                    Expanded(
                      flex: math.max(1, trainerPaths[k]!.lessonCount),
                      child: Padding(
                        padding: const EdgeInsets.only(right: 3),
                        child: ProgressBar(
                          value: trainerPaths[k]!.lessonCount == 0
                              ? 0
                              : store.completedCount(k) /
                                    trainerPaths[k]!.lessonCount,
                          color: skillTone(k).$2,
                          track: TC.card,
                          height: 12,
                        ),
                      ),
                    ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 10),
          Wrap(
            spacing: 12,
            runSpacing: 4,
            children: [
              for (final k in TrainerKind.values)
                Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Container(
                      width: 8,
                      height: 8,
                      decoration: BoxDecoration(
                        color: skillTone(k).$2,
                        shape: BoxShape.circle,
                      ),
                    ),
                    const SizedBox(width: 4),
                    Text(k.shortTitle, style: TT.small),
                  ],
                ),
            ],
          ),
        ],
      ),
    );
  }
}

class _Ring extends StatelessWidget {
  const _Ring({required this.value, required this.color});
  final double value;
  final Color color;
  @override
  Widget build(BuildContext context) => SizedBox(
    width: 46,
    height: 46,
    child: Stack(
      alignment: Alignment.center,
      children: [
        CircularProgressIndicator(
          value: value,
          strokeWidth: 5,
          color: color,
          backgroundColor: TC.card,
        ),
        Text(
          '%${(value * 100).round()}',
          style: TT.small.copyWith(color: TC.ink, fontSize: 11),
        ),
      ],
    ),
  );
}

class _Course extends StatelessWidget {
  const _Course(this.e);
  final ExerciseEntry e;
  @override
  Widget build(BuildContext context) {
    final (fill, ink) = e.skill != null
        ? skillTone(e.skill!)
        : areaTone(e.category);
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Tappable(
        key: e.key,
        onTap: e.onTap,
        color: TC.card,
        border: TC.line,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Container(
              color: fill,
              padding: const EdgeInsets.fromLTRB(14, 10, 14, 10),
              child: Row(
                children: [
                  Icon(e.icon, color: ink, size: 18),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      e.category.label,
                      style: TT.small.copyWith(
                        color: ink,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ),
                  if (e.tag != null) StatusTag(e.tag!, color: ink),
                ],
              ),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(14, 12, 14, 14),
              child: Row(
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(e.title, style: TT.h3.copyWith(fontSize: 16)),
                        const SizedBox(height: 2),
                        Text(e.subtitle, style: TT.small),
                        if (e.progress != null) ...[
                          const SizedBox(height: 8),
                          ProgressBar(
                            value: e.progress!,
                            color: ink,
                            track: TC.line,
                            height: 4,
                          ),
                        ],
                      ],
                    ),
                  ),
                  const SizedBox(width: 12),
                  Icon(Ic.arrowRight, color: TC.ink, size: 20),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
