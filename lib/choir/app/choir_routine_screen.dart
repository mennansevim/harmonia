import 'package:flutter/material.dart';

import '../../domain/lang.dart';
import '../../trainer/prepare/breath_screen.dart';
import '../../trainer/prepare/warm_up_screen.dart';
import '../../trainer/ui/exercise_header.dart';
import '../../trainer/ui/kit.dart';
import '../domain/choir.dart';
import '../domain/guided_blocks.dart';
import 'guided_block_screen.dart';

/// A ready-made 5 or 10 minute order (KORO-EX-01 Faz 2a, plan §2.1). Each
/// item opens on its own; the breath and warm-up screens are the existing
/// ones, unchanged and opened as the exercise catalog opens them. Moving on
/// is the singer's choice: the list marks an item as passed when its
/// screen closes, which is not a claim that it was done well.
class ChoirRoutineScreen extends StatefulWidget {
  const ChoirRoutineScreen({super.key, required this.routine, this.part});
  final ChoirRoutine routine;

  /// My part in the choir, for where the warm-up is played.
  final ChoirPart? part;

  @override
  State<ChoirRoutineScreen> createState() => _ChoirRoutineScreenState();
}

class _ChoirRoutineScreenState extends State<ChoirRoutineScreen> {
  var _next = 0;

  List<RoutineItem> get _items => widget.routine.items;

  static String itemTitle(RoutineItem item) => switch (item) {
    RoutineBlock(:final block) => tr(block.titleTr, block.titleEn),
    RoutineBreath() => tr('Nefes', 'Breath'),
    RoutineWarmUp() => tr('Ses ısınması', 'Vocal warm-up'),
  };

  static String itemTime(RoutineItem item) => switch (item) {
    RoutineBlock(:final block) => tr(
      '${block.minutes} dk',
      '${block.minutes} min',
    ),
    RoutineBreath(:final seconds) => tr(
      '${(seconds / 60).ceil()} dk',
      '${(seconds / 60).ceil()} min',
    ),
    RoutineWarmUp() => tr('3 kalıp', '3 patterns'),
  };

  Future<void> _open() async {
    final i = _next;
    final label = tr(
      'RUTİN ${i + 1} / ${_items.length}',
      'ROUTINE ${i + 1} / ${_items.length}',
    );
    final screen = switch (_items[i]) {
      RoutineBlock(:final block) => GuidedBlockScreen(
        block: block,
        stepLabel: label,
      ),
      RoutineBreath(:final seconds) => BreathScreen(
        totalSeconds: seconds,
        stepLabel: label,
        // The next item is the routine's, not an ear lesson.
        lessonNext: false,
      ),
      RoutineWarmUp() => WarmUpScreen(part: widget.part?.voice),
    };
    await Navigator.of(
      context,
    ).push(MaterialPageRoute<Object?>(builder: (_) => screen));
    if (mounted) setState(() => _next = i + 1);
  }

  @override
  Widget build(BuildContext context) {
    final done = _next >= _items.length;
    return Scaffold(
      backgroundColor: TC.canvas,
      body: SafeArea(
        child: Column(
          children: [
            ExerciseHeader(
              category: tr('HAZIR RUTİN', 'READY ROUTINE'),
              title: tr(
                '${widget.routine.minutes} dakikalık rutin',
                '${widget.routine.minutes}-minute routine',
              ),
              onBack: () => Navigator.of(context).pop(),
              progress: _next / _items.length,
              chips: [
                ExerciseChip(
                  tr('Taslak · ölçüm yok', 'Draft · not measured'),
                  key: const Key('routine_draft_label'),
                  warn: true,
                ),
              ],
            ),
            Expanded(
              child: ListView(
                padding: const EdgeInsets.fromLTRB(20, 8, 20, 20),
                children: [
                  Text(
                    tr(
                      'Sırayla ilerle. Bir adımı kapatınca sıradakine '
                          'geçilir; istediğin yerde bırakabilirsin.',
                      'Go in order. Closing a step moves on to the next; '
                          'you can stop anywhere.',
                    ),
                    style: TT.small,
                  ),
                  const SizedBox(height: 12),
                  for (final (i, item) in _items.indexed)
                    Padding(
                      key: Key('routine_item_$i'),
                      padding: const EdgeInsets.only(bottom: 8),
                      child: Row(
                        children: [
                          Icon(
                            i < _next
                                ? Ic.circleCheck
                                : i == _next
                                ? Ic.circleDot
                                : Ic.circle,
                            size: 20,
                            color: i <= _next ? TC.primary : TC.muted,
                          ),
                          const SizedBox(width: 10),
                          Expanded(
                            child: Text(
                              '${i + 1}. ${itemTitle(item)}',
                              style: i == _next ? TT.title : TT.body,
                            ),
                          ),
                          Text(itemTime(item), style: TT.small),
                        ],
                      ),
                    ),
                  const SizedBox(height: 14),
                  if (done) ...[
                    Text(
                      tr(
                        'Rutinin sonuna geldin. Ölçüm yapılmadı.',
                        'You reached the end of the routine. Nothing was '
                            'measured.',
                      ),
                      key: const Key('routine_finished'),
                      style: TT.body,
                    ),
                    const SizedBox(height: 12),
                    BigButton(
                      key: const Key('routine_close'),
                      label: tr('Kapat', 'Close'),
                      onPressed: () => Navigator.of(context).pop(),
                    ),
                  ] else
                    BigButton(
                      key: const Key('routine_next'),
                      label: _next == 0
                          ? tr('Başla', 'Start')
                          : tr(
                              'Sıradaki: ${itemTitle(_items[_next])}',
                              'Next: ${itemTitle(_items[_next])}',
                            ),
                      onPressed: _open,
                    ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
