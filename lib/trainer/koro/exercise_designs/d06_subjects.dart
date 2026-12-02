import 'package:flutter/material.dart';

import '../../../domain/lang.dart';
import '../../ui/kit.dart';
import '../exercise_catalog.dart';
import 'design_common.dart';

/// 06 · Konular — original reading of the Click Learning kit's Subjects
/// screen: large text tabs, two square feature cards (pick up, range) and a
/// "recommended" list on a raised white sheet with small start pills.
class ExerciseDesignSubjects extends StatefulWidget {
  const ExerciseDesignSubjects({super.key});
  @override
  State<ExerciseDesignSubjects> createState() => _State();
}

class _State extends State<ExerciseDesignSubjects> {
  var _area = ExerciseArea.ear;

  @override
  Widget build(BuildContext context) {
    final deck = ExerciseDeck.of(context);
    final shown = _area == ExerciseArea.exam
        ? const <ExerciseEntry>[]
        : deck.shown(_area);
    return ColoredBox(
      color: TC.canvas,
      child: SafeArea(
        bottom: false,
        child: ListView(
          padding: EdgeInsets.zero,
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 12, 20, 0),
              child: Row(
                children: [
                  Icon(Ic.layers, color: TC.ink),
                  const SizedBox(width: 10),
                  Text(tr('Konular', 'Subjects'), style: TT.h3),
                ],
              ),
            ),
            const SizedBox(height: 14),
            SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              padding: const EdgeInsets.symmetric(horizontal: 12),
              child: Row(
                children: [
                  for (final a in const [
                    ExerciseArea.ear,
                    ExerciseArea.rhythm,
                    ExerciseArea.voice,
                    ExerciseArea.exam,
                  ])
                    Semantics(
                      selected: a == _area,
                      child: Tappable(
                        key: Key('cat_${a.name}'),
                        onTap: () => setState(() => _area = a),
                        radius: 12,
                        label: a.label,
                        child: Padding(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 8,
                            vertical: 8,
                          ),
                          child: ExcludeSemantics(
                            child: Text(
                              a.label,
                              style: TT.h2.copyWith(
                                color: a == _area ? TC.ink : TC.faint,
                              ),
                            ),
                          ),
                        ),
                      ),
                    ),
                ],
              ),
            ),
            const SizedBox(height: 14),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 20),
              child: IntrinsicHeight(
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Expanded(
                      child: _Square(
                        key: const Key('lib_continue_go'),
                        face: TC.deckTints[2],
                        icon: Ic.bookOpen,
                        title: tr('Kaldığın yer', 'Pick up'),
                        detail: deck.cont.title,
                        onTap: () => deck.cont.open(context),
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: _Square(
                        key: const Key('koro_range'),
                        face: TC.deckTints[3],
                        icon: Ic.ruler,
                        title: tr('Ses aralığı', 'Range'),
                        detail:
                            deck.rangeText ??
                            tr('Ölç · deneysel', 'Measure · experimental'),
                        onTap: () => openRangeTest(context),
                      ),
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 18),
            Container(
              padding: const EdgeInsets.fromLTRB(20, 18, 20, 0),
              decoration: BoxDecoration(
                color: TC.card,
                borderRadius: const BorderRadius.vertical(
                  top: Radius.circular(28),
                ),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  DesignSection(
                    _area == ExerciseArea.exam
                        ? tr('Sınav', 'Exam')
                        : tr('Önerilen', 'Recommended'),
                    top: 0,
                  ),
                  for (var i = 0; i < shown.length; i++)
                    _Line(shown[i], number: i + 1),
                  if (_area == ExerciseArea.ear) ReviewRow(due: deck.due),
                  if (_area == ExerciseArea.exam)
                    _Line.exam(onTap: () => openMockExam(context)),
                  DesignFooter(showNote: shown.any((e) => e.unfinished)),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _Square extends StatelessWidget {
  const _Square({
    super.key,
    required this.face,
    required this.icon,
    required this.title,
    required this.detail,
    required this.onTap,
  });
  final Color face;
  final IconData icon;
  final String title;
  final String detail;
  final VoidCallback onTap;
  @override
  Widget build(BuildContext context) => Tappable(
    onTap: onTap,
    color: face,
    radius: 24,
    label: '$title · $detail',
    child: ConstrainedBox(
      constraints: const BoxConstraints(minHeight: 132),
      child: Padding(
        padding: const EdgeInsets.all(14),
        child: ExcludeSemantics(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              IconDisc(icon, size: 40),
              const Spacer(),
              const SizedBox(height: 12),
              Text(title, style: TT.title.copyWith(color: TC.ink)),
              Text(
                detail,
                style: TT.small,
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
              ),
            ],
          ),
        ),
      ),
    ),
  );
}

class _Line extends StatelessWidget {
  const _Line(ExerciseEntry this.e, {required this.number}) : onExam = null;
  const _Line.exam({required VoidCallback onTap})
    : e = null,
      number = 1,
      onExam = onTap;
  final ExerciseEntry? e;
  final int number;
  final VoidCallback? onExam;
  @override
  Widget build(BuildContext context) {
    final title =
        e?.title ?? tr('Konservatuvar denemesi', 'Conservatory mock exam');
    final sub =
        e?.subtitle ?? tr('Deneme sınavı · puansız', 'Mock exam · unscored');
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Tappable(
        key: e?.key ?? const Key('lib_mock_exam'),
        onTap: e?.onTap ?? onExam,
        radius: 14,
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: 8, horizontal: 4),
          child: Row(
            children: [
              Container(
                width: 40,
                height: 40,
                decoration: BoxDecoration(
                  color: TC.canvas,
                  shape: BoxShape.circle,
                  border: Border.all(color: TC.line),
                ),
                alignment: Alignment.center,
                child: Text('$number', style: TT.title),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(title, style: TT.title),
                    Row(
                      children: [
                        Icon(
                          e?.icon ?? Ic.graduationCap,
                          size: 14,
                          color: TC.muted,
                        ),
                        const SizedBox(width: 4),
                        Flexible(child: Text(sub, style: TT.small)),
                      ],
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 8),
              if (e?.tag != null)
                StatusTag(e!.tag!)
              else
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 12,
                    vertical: 6,
                  ),
                  decoration: BoxDecoration(
                    color: TC.ink,
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: Text(
                    tr('Başla', 'Start'),
                    style: TextStyle(
                      color: TC.contrastOn(TC.ink),
                      fontSize: 12,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }
}
