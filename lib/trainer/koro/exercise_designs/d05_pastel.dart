import 'package:flutter/material.dart';

import '../../../domain/lang.dart';
import '../../ui/kit.dart';
import '../exercise_catalog.dart';
import 'design_common.dart';

/// 05 · Pastel deste — original reading of the Click Learning kit's Home:
/// a stack of full-width pastel cards, each with a small meta line, a large
/// title and a round white arrow button.
class ExerciseDesignPastel extends StatelessWidget {
  const ExerciseDesignPastel({super.key});

  @override
  Widget build(BuildContext context) {
    final deck = ExerciseDeck.of(context);
    final shown = deck.shown(ExerciseArea.all);
    final cont = deck.cont;
    return ColoredBox(
      color: TC.canvas,
      child: SafeArea(
        bottom: false,
        child: ListView(
          padding: const EdgeInsets.fromLTRB(16, 12, 16, 0),
          children: [
            Row(
              children: [
                Icon(Ic.house, color: TC.ink, size: 22),
                const SizedBox(width: 10),
                Expanded(
                  child: Text(tr('Egzersizler', 'Exercises'), style: TT.h3),
                ),
              ],
            ),
            const SizedBox(height: 16),
            _Pastel(
              key: const Key('lib_continue_go'),
              face: TC.deckTints[0],
              meta: trCaps(tr('Kaldığın yer', 'Pick up where you left')),
              title: cont.title,
              detail: cont.detail,
              progress: cont.fraction,
              onTap: () => cont.open(context),
              big: true,
            ),
            for (var i = 0; i < shown.length; i++)
              _Pastel(
                key: shown[i].key,
                face: TC.deckTints[(i + 1) % TC.deckTints.length],
                meta: shown[i].subtitle,
                title: shown[i].title,
                icon: shown[i].icon,
                tag: shown[i].tag,
                progress: shown[i].progress,
                onTap: shown[i].onTap,
              ),
            if (deck.due > 0)
              _Pastel(
                key: const Key('lib_review'),
                face: TC.streak,
                meta: tr('${deck.due} kart hazır', '${deck.due} cards ready'),
                title: tr('Tekrar', 'Review'),
                icon: Ic.repeat,
                onTap: () => openReview(context),
              ),
            const SizedBox(height: 6),
            ExamAndRange(deck: deck),
            DesignFooter(showNote: deck.unfinishedCount > 0),
          ],
        ),
      ),
    );
  }
}

class _Pastel extends StatelessWidget {
  const _Pastel({
    super.key,
    required this.face,
    required this.meta,
    required this.title,
    required this.onTap,
    this.detail,
    this.icon,
    this.tag,
    this.progress,
    this.big = false,
  });
  final Color face;
  final String meta;
  final String title;
  final String? detail;
  final IconData? icon;
  final String? tag;
  final double? progress;
  final VoidCallback onTap;
  final bool big;
  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.only(bottom: 10),
    child: Tappable(
      onTap: onTap,
      color: face,
      radius: 26,
      label: title,
      child: Padding(
        padding: const EdgeInsets.fromLTRB(18, 16, 14, 14),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              meta,
              style: TT.small.copyWith(color: TC.body),
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
            ),
            const SizedBox(height: 6),
            Text(title, style: (big ? TT.h2 : TT.h3).copyWith(color: TC.ink)),
            if (detail != null) ...[
              const SizedBox(height: 4),
              Text(detail!, style: TT.small),
            ],
            const SizedBox(height: 14),
            Row(
              children: [
                if (icon != null) ...[
                  IconDisc(icon!, size: 34),
                  const SizedBox(width: 8),
                ],
                if (tag != null) StatusTag(tag!),
                if (progress != null && tag == null)
                  Expanded(
                    child: Padding(
                      padding: const EdgeInsets.only(right: 12),
                      child: ProgressBar(
                        value: progress!,
                        color: TC.primary,
                        track: TC.card,
                        height: 6,
                      ),
                    ),
                  )
                else
                  const Spacer(),
                Container(
                  width: 44,
                  height: 44,
                  decoration: BoxDecoration(
                    color: TC.card,
                    shape: BoxShape.circle,
                  ),
                  child: Icon(Ic.arrowRight, color: TC.ink, size: 20),
                ),
              ],
            ),
          ],
        ),
      ),
    ),
  );
}
