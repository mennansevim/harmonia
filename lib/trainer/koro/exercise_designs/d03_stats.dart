import 'package:flutter/material.dart';

import '../../../domain/lang.dart';
import '../../domain/trainers.dart';
import '../../learn/skill_screen.dart';
import '../../ui/kit.dart';
import '../../ui/mascot_catalog.dart';
import '../exercise_catalog.dart';
import 'design_common.dart';

/// 03 · Pano — original reading of the Music Education kit's Statistic
/// screen: an encouraging card, three counters and a bar chart. Every figure
/// is a stored value (lessons done, due review cards, last range); the bars
/// are each path's mastery and open that path.
class ExerciseDesignStats extends StatelessWidget {
  const ExerciseDesignStats({super.key});

  @override
  Widget build(BuildContext context) {
    final deck = ExerciseDeck.of(context);
    final store = deck.store;
    return ColoredBox(
      color: TC.canvas,
      child: SafeArea(
        bottom: false,
        child: ListView(
          padding: const EdgeInsets.fromLTRB(20, 12, 20, 0),
          children: [
            Center(child: Text(tr('Egzersizler', 'Exercises'), style: TT.h3)),
            const SizedBox(height: 16),
            Tappable(
              key: const Key('lib_continue_go'),
              onTap: () => deck.cont.open(context),
              color: TC.card,
              border: TC.line,
              child: Padding(
                padding: const EdgeInsets.all(14),
                child: Row(
                  children: [
                    if (mascotEnabled(context))
                      const MascotView(
                        MascotState.reading,
                        size: 64,
                        badge: true,
                      )
                    else
                      Icon(Ic.bookOpen, color: TC.primary, size: 40),
                    const SizedBox(width: 14),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            deck.lessonsDone == 0
                                ? tr(
                                    'İlk dersin seni bekliyor',
                                    'Your first lesson awaits',
                                  )
                                : tr('Güzel gidiyorsun', 'Nice going'),
                            style: TT.h3,
                          ),
                          const SizedBox(height: 4),
                          Text(
                            '${deck.cont.title} · ${deck.cont.action}',
                            style: TT.small,
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 12),
            Container(
              padding: const EdgeInsets.symmetric(vertical: 16, horizontal: 8),
              decoration: BoxDecoration(
                color: TC.card,
                borderRadius: BorderRadius.circular(18),
                border: Border.all(color: TC.line),
              ),
              child: Row(
                children: [
                  _Counter(
                    icon: Ic.music,
                    tone: (TC.coralSoft, TC.coralDeep),
                    label: tr('Biten ders', 'Lessons done'),
                    value: '${deck.lessonsDone}',
                  ),
                  _Counter(
                    icon: Ic.repeat,
                    tone: (TC.streak, TC.onStreak),
                    label: tr('Tekrar kartı', 'Review cards'),
                    value: '${deck.due}',
                    onTap: deck.due == 0 ? null : () => openReview(context),
                    tapKey: const Key('lib_review'),
                  ),
                  _Counter(
                    icon: Ic.ruler,
                    tone: (TC.primarySoft, TC.primary),
                    label: tr('Ses aralığı', 'Range'),
                    value: deck.rangeText ?? tr('Ölçülmedi', 'Not measured'),
                    small: true,
                    onTap: () => openRangeTest(context),
                    tapKey: const Key('koro_range'),
                  ),
                ],
              ),
            ),
            DesignSection(tr('Beceri yolları', 'Skill paths')),
            Container(
              padding: const EdgeInsets.fromLTRB(12, 16, 12, 12),
              decoration: BoxDecoration(
                color: TC.card,
                borderRadius: BorderRadius.circular(18),
                border: Border.all(color: TC.line),
              ),
              child: SizedBox(
                height: 210,
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: [
                    for (final kind in TrainerKind.values)
                      Expanded(
                        child: _Bar(
                          kind: kind,
                          value: store.mastery(kind),
                          lead: kind == deck.cont.kind,
                          label: deck.lessons
                              .firstWhere((e) => e.skill == kind)
                              .title,
                        ),
                      ),
                  ],
                ),
              ),
            ),
            DesignSection(tr('Pratik', 'Practice')),
            DesignGrid(
              children: [
                for (final e in deck.practice)
                  Tappable(
                    key: e.key,
                    onTap: e.onTap,
                    color: TC.card,
                    border: TC.line,
                    child: Padding(
                      padding: const EdgeInsets.all(12),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          EntryIcon(e, size: 36),
                          const SizedBox(height: 8),
                          Text(e.title, style: TT.title.copyWith(height: 1.25)),
                          Text(e.subtitle, style: TT.small, maxLines: 2),
                          if (e.tag != null) ...[
                            const SizedBox(height: 8),
                            StatusTag(e.tag!),
                          ],
                        ],
                      ),
                    ),
                  ),
              ],
            ),
            DesignSection(tr('Sınav', 'Exam')),
            ExamAndRange(deck: deck),
            DesignFooter(showNote: deck.unfinishedCount > 0),
          ],
        ),
      ),
    );
  }
}

class _Counter extends StatelessWidget {
  const _Counter({
    required this.icon,
    required this.tone,
    required this.label,
    required this.value,
    this.small = false,
    this.onTap,
    this.tapKey,
  });
  final IconData icon;
  final (Color, Color) tone;
  final String label;
  final String value;
  final bool small;
  final VoidCallback? onTap;
  final Key? tapKey;
  @override
  Widget build(BuildContext context) => Expanded(
    child: Tappable(
      key: tapKey,
      onTap: onTap,
      radius: 12,
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 4, horizontal: 2),
        child: Column(
          children: [
            Container(
              width: 44,
              height: 44,
              decoration: BoxDecoration(
                color: tone.$1,
                borderRadius: BorderRadius.circular(12),
              ),
              child: Icon(icon, color: tone.$2, size: 22),
            ),
            const SizedBox(height: 8),
            Text(label, style: TT.small, textAlign: TextAlign.center),
            const SizedBox(height: 2),
            Text(
              value,
              textAlign: TextAlign.center,
              style: small ? TT.title : TT.h3,
            ),
          ],
        ),
      ),
    ),
  );
}

class _Bar extends StatelessWidget {
  const _Bar({
    required this.kind,
    required this.value,
    required this.lead,
    required this.label,
  });
  final TrainerKind kind;
  final double value;
  final bool lead;
  final String label;
  @override
  Widget build(BuildContext context) {
    final pct = (value * 100).round();
    return Tappable(
      key: Key('skill_${kind.id}'),
      onTap: () => openSkill(context, kind),
      radius: 10,
      label: '$label · %$pct',
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 4),
        child: ExcludeSemantics(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.end,
            children: [
              Text(
                '%$pct',
                style: TT.small.copyWith(
                  color: lead ? TC.primary : TC.muted,
                  fontWeight: FontWeight.w700,
                ),
              ),
              const SizedBox(height: 4),
              Expanded(
                child: LayoutBuilder(
                  builder: (_, box) => Align(
                    alignment: Alignment.bottomCenter,
                    child: Stack(
                      alignment: Alignment.bottomCenter,
                      children: [
                        Container(
                          width: 22,
                          height: box.maxHeight,
                          decoration: BoxDecoration(
                            color: TC.line,
                            borderRadius: BorderRadius.circular(11),
                          ),
                        ),
                        Container(
                          width: 22,
                          height: (box.maxHeight * value.clamp(0.0, 1.0)).clamp(
                            6.0,
                            box.maxHeight,
                          ),
                          decoration: BoxDecoration(
                            color: lead ? TC.primary : TC.bar,
                            borderRadius: BorderRadius.circular(11),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
              const SizedBox(height: 6),
              Text(
                label,
                style: TT.small.copyWith(fontSize: 10),
                maxLines: 2,
                textAlign: TextAlign.center,
                overflow: TextOverflow.ellipsis,
              ),
            ],
          ),
        ),
      ),
    );
  }
}
