import 'package:flutter/material.dart';

import '../../domain/lang.dart';
import '../app/scope.dart';
import '../ui/kit.dart';

/// One step of today's route as the walk sees it: how to tell it is done
/// and the page that runs it. The home card builds the same list it shows.
class TodayStep {
  const TodayStep({
    required this.id,
    required this.short,
    required this.title,
    required this.subtitle,
    required this.icon,
    required this.isDone,
    this.unavailable,
    required this.page,
    this.afterFirst,
    required this.startWith,
    this.duration,
    this.optional = false,
    this.manualOnly = false,
  });

  /// Stable id ('breath', 'warmup', 'review', 'lesson', 'echo', 'voice').
  final String id;

  /// Short name, used in "Sırada: …" on the step strip.
  final String short;

  /// Its real name on today's card (e.g. "Perde: Do ve Sol") and what it asks.
  final String title;
  final String subtitle;
  final IconData icon;

  /// How today's card says the day begins with this step ("Nefesle başla").
  /// Written per step: Turkish suffixes are not derived from [short].
  final String startWith;

  /// How long the step runs, only when the step itself fixes it (the timed
  /// breathing guide). Null = not known: the card shows no time for it and
  /// never guesses one.
  final Duration? duration;

  /// Why the step cannot open here (e.g. device-only); null = it can.
  final String? unavailable;

  /// Whether the step counts as done today (read live from the store).
  final bool Function() isDone;

  /// The page that runs the step; null = nothing to open (e.g. no lesson).
  final Widget? Function() page;

  /// A second page opened after the first one returns true (the lesson's
  /// intro, then the lesson). Null = the step is one page.
  final Widget? Function()? afterFirst;

  /// Offered on the route but never holding today's plan open (the draft
  /// warm-up): the plan is done without it, and it is ticked only when
  /// really done.
  final bool optional;

  /// Available by opening its card, never inserted into an automatic walk.
  final bool manualOnly;
}

/// The step today's button opens: the first required step not done today;
/// -1 = the plan is done. Optional steps stay on the route and the walk
/// visits those that are not manual-only, but never keep the plan open.
int nextRequiredStep(List<TodayStep> steps, List<bool> done) {
  for (var i = 0; i < steps.length; i++) {
    if (!steps[i].optional && !done[i]) return i;
  }
  return -1;
}

/// A step's known length as the card writes it: "2 dk" / "2 min"; seconds
/// are kept, never rounded into minutes ("1 dk 30 sn", "45 sn").
String stepDurationLabel(Duration d) {
  final m = d.inSeconds ~/ 60;
  final s = d.inSeconds % 60;
  if (m == 0) return tr('$s sn', '$s s');
  if (s == 0) return tr('$m dk', '$m min');
  return tr('$m dk $s sn', '$m min $s s');
}

/// What a step page popped with when the learner pressed the strip's
/// "skip" / "next" button.
const todayNext = #todayNext;

/// What a step page popped with when the learner chose "Şimdilik bitir":
/// the walk ends here, even when the step got done.
const todayStop = #todayStop;

/// "Şimdilik bitir" on a step page: inside today's walk it leaves the step
/// and ends the walk; outside it, it just closes the page as done.
void stopForNow(BuildContext context) {
  final frame = TodayStepFrame.maybeOf(context);
  if (frame != null) {
    frame.stopWalk();
  } else {
    Navigator.of(context).pop(true);
  }
}

/// Walks [steps] in order from the first one not done today. Each step page
/// carries a strip with "skip" (or "next" once done), so the learner can
/// move between exercises. Leaving a step any other way (back, close) ends
/// the walk unless the step got done meanwhile or said "go on" (true);
/// "Şimdilik bitir" ([todayStop]) always ends it.
///
/// [from] starts the walk at a step the learner tapped; earlier steps are
/// left as they are.
Future<void> walkToday(
  NavigatorState nav,
  List<TodayStep> allSteps, {
  int from = 0,
}) async {
  if (from < 0 || from >= allSteps.length) return;
  final steps = [
    for (final (index, step) in allSteps.indexed)
      if (!step.manualOnly || index == from) step,
  ];
  final start = allSteps.take(from).where((step) => !step.manualOnly).length;
  for (var i = start; i < steps.length; i++) {
    final step = steps[i];
    if (i != start && step.isDone()) continue;
    final page = step.page();
    if (page == null) continue;
    final nextIndex = steps.indexed
        .skip(i + 1)
        .where((e) => !e.$2.isDone())
        .map((e) => e.$1)
        .firstOrNull;
    final next = nextIndex == null ? null : steps[nextIndex].short;
    Future<Object?> open(Widget child) => nav.push<Object?>(
      MaterialPageRoute<Object?>(
        builder: (_) => TodayStepFrame(
          position: i + 1,
          count: steps.length,
          next: next,
          isDone: step.isDone,
          child: child,
        ),
      ),
    );
    var result = await open(page);
    if (result == true && step.afterFirst != null) {
      final second = step.afterFirst!();
      if (second != null) result = await open(second);
    }
    if (!nav.mounted) return;
    if (result == todayStop) return;
    final goOn = result == todayNext || result == true || step.isDone();
    if (!goOn) return;
  }
}

/// A step page plus the route strip under it: "Adım 2/4 · Sırada: Ders" and
/// a skip button. The page itself can be swapped in place ([swap]) so a
/// lesson that moves on to its next node stays inside the same walk.
class TodayStepFrame extends StatefulWidget {
  const TodayStepFrame({
    super.key,
    required this.position,
    required this.count,
    required this.next,
    required this.isDone,
    required this.child,
  });
  final int position;
  final int count;

  /// Short name of the next step not done today; null = this is the last.
  final String? next;
  final bool Function() isDone;
  final Widget child;

  /// The frame around [context], if the page runs inside today's walk.
  static TodayStepFrameState? maybeOf(BuildContext context) =>
      context.findAncestorStateOfType<TodayStepFrameState>();

  @override
  State<TodayStepFrame> createState() => TodayStepFrameState();
}

class TodayStepFrameState extends State<TodayStepFrame> {
  late Widget _child = widget.child;
  int _generation = 0;

  /// Short name of the step this one leads to; null = the last one.
  String? get nextStep => widget.next;

  /// Leaves this step and ends today's walk.
  void stopWalk() => Navigator.of(context).pop(todayStop);

  /// Replaces the page in place (a fresh state), keeping the walk going.
  void swap(Widget page) => setState(() {
    _generation++;
    _child = page;
  });

  @override
  Widget build(BuildContext context) {
    // The store tells the strip the moment the step is done, so "skip"
    // does not stay under a finished round.
    context.dependOnInheritedWidgetOfExactType<TrainerScope>();
    final done = widget.isDone();
    final next = widget.next;
    final label = next == null
        ? (done ? tr('Bitir', 'Finish') : tr('Atla ve bitir', 'Skip, finish'))
        : (done ? tr('Sıradaki', 'Next') : tr('Atla', 'Skip'));
    return Material(
      color: TC.canvas,
      child: Column(
        children: [
          Expanded(
            child: MediaQuery.removePadding(
              context: context,
              removeBottom: true,
              child: KeyedSubtree(key: ValueKey(_generation), child: _child),
            ),
          ),
          DecoratedBox(
            decoration: BoxDecoration(
              color: TC.card,
              border: Border(top: BorderSide(color: TC.line)),
            ),
            child: SafeArea(
              top: false,
              child: Padding(
                padding: const EdgeInsets.fromLTRB(20, 6, 8, 6),
                child: Row(
                  children: [
                    Expanded(
                      child: Text.rich(
                        TextSpan(
                          children: [
                            TextSpan(
                              text: tr(
                                'ADIM ${widget.position}/${widget.count}',
                                'STEP ${widget.position}/${widget.count}',
                              ),
                              style: TT.caps,
                            ),
                            if (next != null)
                              TextSpan(
                                text: tr(
                                  '  ·  Sırada: $next',
                                  '  ·  Up next: $next',
                                ),
                                style: TT.small,
                              ),
                          ],
                        ),
                        key: const Key('today_step_position'),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                    TextButton.icon(
                      key: const Key('today_step_skip'),
                      onPressed: () => Navigator.of(context).pop(todayNext),
                      style: TextButton.styleFrom(
                        foregroundColor: TC.primary,
                        minimumSize: const Size(48, 48),
                      ),
                      iconAlignment: IconAlignment.end,
                      icon: const Icon(Ic.chevronRight, size: 18),
                      label: Text(
                        label,
                        style: const TextStyle(fontWeight: FontWeight.w700),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
