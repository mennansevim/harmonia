import 'package:flutter/material.dart';

import '../../../domain/lang.dart';
import '../../app/scope.dart';
import '../../ui/kit.dart';
import '../exercise_catalog.dart';
import 'design_common.dart';

/// 02 · Çalma listesi — original reading of the Music Education kit's
/// Overview screen: the lesson to go on with as a "player" card with a
/// lesson scrubber, a two-way segment, numbered playlist rows and one wide
/// action at the foot.
class ExerciseDesignPlaylist extends StatefulWidget {
  const ExerciseDesignPlaylist({super.key});
  @override
  State<ExerciseDesignPlaylist> createState() => _State();
}

class _State extends State<ExerciseDesignPlaylist> {
  var _practice = false;

  @override
  Widget build(BuildContext context) {
    final deck = ExerciseDeck.of(context);
    final cont = deck.cont;
    final list = _practice ? deck.practice : deck.lessons;
    return ColoredBox(
      color: TC.canvas,
      child: SafeArea(
        bottom: false,
        child: Column(
          children: [
            Expanded(
              child: ListView(
                padding: const EdgeInsets.fromLTRB(20, 12, 20, 16),
                children: [
                  Center(
                    child: Text(tr('Egzersizler', 'Exercises'), style: TT.h3),
                  ),
                  const SizedBox(height: 18),
                  Text(cont.title, style: TT.h2.copyWith(height: 1.25)),
                  const SizedBox(height: 14),
                  _Player(cont: cont),
                  const SizedBox(height: 18),
                  Segmented<bool>(
                    key: const Key('d2_segment'),
                    values: const [false, true],
                    selected: _practice,
                    label: (v) => v
                        ? tr('Pratik', 'Practice')
                        : tr('Ders yolları', 'Lesson paths'),
                    onChanged: (v) => setState(() => _practice = v),
                  ),
                  const SizedBox(height: 8),
                  for (var i = 0; i < list.length; i++)
                    _Track(list[i], index: i, first: i == 0),
                  DesignSection(tr('Sınav ve ölçüm', 'Exam and measuring')),
                  ReviewRow(due: deck.due),
                  ExamAndRange(deck: deck),
                  DesignFooter(showNote: _practice),
                ],
              ),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 8, 20, 12),
              child: BigButton(
                key: const Key('lib_continue_go'),
                label: cont.action,
                onPressed: () => cont.open(context),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _Player extends StatelessWidget {
  const _Player({required this.cont});
  final ContinueInfo cont;
  @override
  Widget build(BuildContext context) => Container(
    key: const Key('lib_continue'),
    decoration: BoxDecoration(
      color: TC.card,
      borderRadius: BorderRadius.circular(18),
      border: Border.all(color: TC.line),
    ),
    child: Column(
      children: [
        Container(
          height: 150,
          margin: const EdgeInsets.all(8),
          decoration: BoxDecoration(
            gradient: LinearGradient(colors: [TC.heroFrom, TC.heroTo]),
            borderRadius: BorderRadius.circular(12),
          ),
          alignment: Alignment.center,
          child: Tappable(
            onTap: () => cont.open(context),
            radius: 40,
            color: TC.card,
            label: cont.action,
            child: SizedBox(
              width: 64,
              height: 64,
              child: Icon(Ic.play, color: TC.primary, size: 30),
            ),
          ),
        ),
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 6, 16, 14),
          child: Column(
            children: [
              ProgressBar(
                value: cont.fraction,
                color: TC.primary,
                track: TC.line,
                height: 4,
              ),
              const SizedBox(height: 8),
              Row(
                children: [
                  Text(
                    tr('${cont.done} ders', '${cont.done} lessons'),
                    style: TT.small,
                  ),
                  const Spacer(),
                  Text(
                    tr('${cont.total} ders', '${cont.total} lessons'),
                    style: TT.small,
                  ),
                ],
              ),
            ],
          ),
        ),
      ],
    ),
  );
}

class _Track extends StatelessWidget {
  const _Track(this.e, {required this.index, required this.first});
  final ExerciseEntry e;
  final int index;
  final bool first;
  @override
  Widget build(BuildContext context) {
    final store = TrainerScope.of(context).store;
    final ink = TC.primary;
    return Tappable(
      key: e.key,
      onTap: e.onTap,
      radius: 12,
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 4),
        decoration: BoxDecoration(
          border: Border(bottom: BorderSide(color: TC.line)),
        ),
        child: Row(
          children: [
            Container(
              width: 36,
              height: 36,
              decoration: BoxDecoration(
                color: first ? ink : null,
                shape: BoxShape.circle,
                border: first ? null : Border.all(color: TC.line),
              ),
              alignment: Alignment.center,
              child: first
                  ? Icon(Ic.play, color: TC.contrastOn(ink), size: 16)
                  : Text('${index + 1}', style: TT.small),
            ),
            const SizedBox(width: 14),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(e.title, style: TT.title),
                  Text(e.subtitle, style: TT.small),
                ],
              ),
            ),
            const SizedBox(width: 8),
            if (e.tag != null)
              StatusTag(e.tag!)
            else if (e.skill != null && store.mastery(e.skill!) >= 1)
              Icon(Ic.circleCheck, color: TC.green, size: 20)
            else
              Icon(Ic.chevronRight, color: TC.muted, size: 18),
          ],
        ),
      ),
    );
  }
}
