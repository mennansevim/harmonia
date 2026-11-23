import 'daily_goal.dart';
import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../../choir/app/choir_mode.dart';
import '../../choir/app/choir_scope.dart';
import '../../choir/data/choir_store.dart';
import '../../choir/domain/choir.dart';
import '../../choir/app/assignment_screen.dart';
import '../../choir/app/choir_tab.dart';
import '../../choir/app/choir_text.dart';
import '../../choir/app/events_screen.dart';
import '../app/scope.dart';
import '../domain/curriculum.dart';
import '../domain/placement.dart';
import '../domain/trainers.dart';
import '../domain/music.dart';
import '../koro/clap_rhythm.dart';
import '../koro/koro_hub.dart';
import '../koro/melody_echo.dart';
import '../koro/range_test.dart';
import '../koro/voice_count.dart';
import '../learn/review_cards.dart';
import '../prepare/breath_screen.dart';
import '../learn/lesson_flow.dart';
import '../learn/placement_flow.dart';
import '../practice/practice_setup.dart';
import '../settings/settings_tab.dart';
import '../state/trainer_store.dart';
import '../stats/stats_tab.dart';
import '../ui/guide_corner.dart';
import '../ui/kit.dart';
import 'daily_route.dart';
import 'today_steps.dart';
import 'week_plan_screen.dart';
import '../learn/skill_screen.dart';
import '../../domain/lang.dart';
import '../ui/mascot_catalog.dart';

class HomeShell extends StatefulWidget {
  const HomeShell({super.key});
  @override
  State<HomeShell> createState() => _HomeShellState();
}

class _HomeShellState extends State<HomeShell> {
  String _tab = 'tab_0';
  String _choirTab = 'choir_tab_home';
  var _openingChecked = false;

  /// The choir module is part of this build (it always is in the app; some
  /// tests run the trainer alone).
  bool get _choirBuilt => ChoirScope.maybeOf(context) != null;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_openingChecked) return;
    _openingChecked = true;
    final store = TrainerScope.of(context).store;
    final choir = ChoirScope.maybeOf(context)?.store;
    // A rehearsal or a deadline within two days opens the choir mode.
    if (choir != null && choirIsPressing(choir)) store.appMode = 'choir';
  }

  void _setMode(TrainerStore store, String mode) {
    if (store.appMode == mode) return;
    setState(() => store.appMode = mode);
    store.save();
  }

  void _pickChoir(TrainerStore store, String id) {
    setState(() {
      store.choirModeId = id;
      _choirTab = 'choir_tab_home';
    });
    store.save();
  }

  /// What the guide bird should say right now, read from the learner's own
  /// record: cards due today, or a streak that today's practice would keep.
  /// One id per fact per day, so each is announced once.
  GuideNotice? _guideNotice(TrainerStore store) {
    final day = dayKey(store.now);
    final due = store.dueReview.length;
    if (due > 0 && !store.reviewedToday) {
      return GuideNotice(
        'review-$day',
        tr(
          'Tekrar zamanı: $due kart seni bekliyor.',
          due == 1
              ? 'Review time: 1 card is waiting for you.'
              : 'Review time: $due cards are waiting for you.',
        ),
      );
    }
    final streak = store.streak;
    // A quiet day is rest on purpose: no nudge (DESIGN-29).
    if (streak > 0 && !store.practicedToday && !store.quietToday) {
      return GuideNotice(
        'streak-$day',
        tr(
          '$streak günlük serin sürüyor. Bugün kısa bir çalışma onu korur.',
          streak == 1
              ? 'You have a 1-day streak. A short practice today keeps it.'
              : 'You have a $streak-day streak. A short practice today '
                    'keeps it.',
        ),
      );
    }
    return null;
  }

  List<ShellTab> _voiceTabs() => [
    ShellTab(
      'tab_0',
      Ic.house,
      tr('Bugün', 'Today'),
      PlayTab(onSeeAll: () => setState(() => _tab = 'tab_1')),
    ),
    ShellTab(
      'tab_1',
      Ic.layoutGrid,
      tr('Egzersizler', 'Exercises'),
      KoroHub(asTab: true),
    ),
    ShellTab(
      'tab_2',
      Ic.chartNoAxesColumn,
      tr('Gelişim', 'Progress'),
      StatsTab(onStart: () => setState(() => _tab = 'tab_1')),
    ),
  ];

  @override
  Widget build(BuildContext context) {
    final store = TrainerScope.of(context).store;
    final choirScope = ChoirScope.maybeOf(context);
    return ListenableBuilder(
      listenable: Listenable.merge([store, ?choirScope?.store]),
      builder: (context, _) {
        final choirMode = _choirBuilt && store.appMode == 'choir';
        final choir = choirMode
            ? choirModeChoir(context, store.choirModeId)
            : null;
        final items = choirMode
            ? (choir == null ? <ShellTab>[] : choirTabs(context, choir))
            : _voiceTabs();
        final current = choirMode ? _choirTab : _tab;
        final index = items.indexWhere((d) => d.key == current);
        final selected = index < 0 ? 0 : index;
        void select(int i) => setState(() {
          if (choirMode) {
            _choirTab = items[i].key;
          } else {
            _tab = items[i].key;
          }
        });

        Widget body = items.isEmpty
            // No choir on this device yet: the way in.
            ? const ChoirTab(trailing: ProfileButton())
            : IndexedStack(
                index: selected,
                children: [
                  for (final d in items)
                    KeyedSubtree(key: ValueKey('page_${d.key}'), child: d.body),
                ],
              );
        // The voice/choir switch belongs to each mode's first tab only; the
        // other tabs keep their own header and skip the repeated bar.
        // The Column stays in place either way so the tabs keep their state.
        // In the choir mode the other tabs keep a compact row: the choir's
        // name with its picker and the profile button, without the switch.
        final firstTab = items.isEmpty || selected == 0;
        final showModeBar = firstTab || choirMode;
        if (_choirBuilt) {
          body = Column(
            children: [
              if (showModeBar)
                SafeArea(
                  bottom: false,
                  child: _ModeBar(
                    compact: !firstTab,
                    choirMode: choirMode,
                    onMode: (m) => _setMode(store, m),
                    choir: choir,
                    onPickChoir: choir == null
                        ? null
                        : () => showChoirPicker(
                            context,
                            selected: choir.id,
                            onPick: (id) => _pickChoir(store, id),
                            onManage: () => Navigator.of(context).push(
                              MaterialPageRoute<void>(
                                builder: (_) => const ChoirTab(asTab: false),
                              ),
                            ),
                          ),
                  ),
                ),
              Expanded(
                key: const ValueKey('shell_body'),
                child: MediaQuery.removePadding(
                  context: context,
                  removeTop: showModeBar,
                  child: body,
                ),
              ),
            ],
          );
        }
        return Scaffold(
          backgroundColor: TC.canvas,
          body: Stack(
            children: [
              body,
              if (!choirMode)
                Positioned(
                  left: 0,
                  right: 0,
                  bottom: 0,
                  child: GuideCorner(notice: _guideNotice(store)),
                ),
            ],
          ),
          bottomNavigationBar: items.length < 2
              ? null
              : _NavBar(items: items, index: selected, onTap: select),
        );
      },
    );
  }
}

/// True when a rehearsal, concert or assignment deadline of one of my
/// choirs falls within the next two days: the app then opens in the choir
/// mode (STRAT-03 Faz 1).
bool choirIsPressing(ChoirStore choir) {
  const window = Duration(hours: 48);
  if (choir.nextEvent(within: window) != null) return true;
  final due = choir.nextDue();
  return due != null && !due.$2.dueAt!.isAfter(choir.now.add(window));
}

/// The two halves of the app, side by side at the top: voice training and
/// choir. In the choir mode it also names the choir shown and opens the
/// choir picker, with Settings beside it.
class _ModeBar extends StatelessWidget {
  const _ModeBar({
    this.compact = false,
    required this.choirMode,
    required this.onMode,
    required this.choir,
    required this.onPickChoir,
  });
  final bool choirMode;
  final ValueChanged<String> onMode;
  final Choir? choir;
  final VoidCallback? onPickChoir;

  /// A choir tab other than the first: the choir picker and the profile
  /// button only, no voice/choir switch.
  final bool compact;

  Widget _picker() => InkWell(
    key: const Key('choir_picker'),
    borderRadius: BorderRadius.circular(16),
    onTap: onPickChoir,
    child: Padding(
      padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 10),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Flexible(
            child: Text(
              choir!.name,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: TT.title,
            ),
          ),
          Icon(Ic.chevronDown, size: 18, color: TC.muted),
        ],
      ),
    ),
  );

  @override
  Widget build(BuildContext context) {
    if (compact && choir != null) {
      return Padding(
        padding: const EdgeInsets.fromLTRB(16, 8, 16, 4),
        child: Row(
          children: [
            Expanded(
              child: Align(
                alignment: AlignmentDirectional.centerStart,
                child: _picker(),
              ),
            ),
            const SizedBox(width: 8),
            const ProfileButton(),
          ],
        ),
      );
    }
    final text = CT.of(context);
    Widget segment(String mode, String label, IconData icon) {
      final on = (mode == 'choir') == choirMode;
      return Expanded(
        child: Semantics(
          selected: on,
          button: true,
          label: label,
          excludeSemantics: true,
          child: InkWell(
            key: Key('mode_$mode'),
            borderRadius: BorderRadius.circular(14),
            onTap: () {
              tapHaptic();
              onMode(mode);
            },
            // The sun thumb slides underneath (DESIGN-22); the segment
            // itself stays transparent.
            child: Container(
              constraints: const BoxConstraints(minHeight: 44),
              padding: const EdgeInsets.symmetric(horizontal: 10),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(icon, size: 16, color: on ? TC.ink : TC.muted),
                  const SizedBox(width: 6),
                  Flexible(
                    child: Text(
                      label,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        fontSize: 14,
                        fontWeight: FontWeight.w600,
                        color: on ? TC.ink : TC.muted,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      );
    }

    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 8, 16, 4),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          const Padding(
            padding: EdgeInsets.fromLTRB(4, 4, 4, 18),
            child: VocalartWordmark(),
          ),
          Row(
            children: [
              Expanded(
                flex: 3,
                child: Semantics(
                  container: true,
                  label: text.modeSwitchLabel,
                  // One iOS-style segmented toggle: a track with a sliding thumb.
                  child: Container(
                    padding: const EdgeInsets.all(4),
                    decoration: BoxDecoration(
                      color: TC.card,
                      borderRadius: BorderRadius.circular(18),
                      border: Border.all(color: TC.line),
                    ),
                    child: Stack(
                      children: [
                        Positioned.fill(
                          child: AnimatedAlign(
                            duration: MediaQuery.disableAnimationsOf(context)
                                ? Duration.zero
                                : const Duration(milliseconds: 220),
                            curve: Curves.easeOutCubic,
                            alignment: choirMode
                                ? AlignmentDirectional.centerEnd
                                : AlignmentDirectional.centerStart,
                            child: FractionallySizedBox(
                              widthFactor: 0.5,
                              heightFactor: 1,
                              child: DecoratedBox(
                                decoration: BoxDecoration(
                                  color: TC.primarySoft,
                                  borderRadius: BorderRadius.circular(14),
                                ),
                              ),
                            ),
                          ),
                        ),
                        Row(
                          children: [
                            // Beside the choir name there is room for the short
                            // label only.
                            segment(
                              'voice',
                              choirMode && choir != null
                                  ? text.modeVoiceShort
                                  : text.modeVoice,
                              Ic.mic,
                            ),
                            segment('choir', text.modeChoir, Ic.users),
                          ],
                        ),
                      ],
                    ),
                  ),
                ),
              ),
              if (choirMode && choir != null) ...[
                const SizedBox(width: 8),
                Flexible(flex: 2, child: _picker()),
                const ProfileButton(),
              ],
            ],
          ),
        ],
      ),
    );
  }
}

/// Three destinations in voice training; the choir mode has its own bar
/// (STRAT-03). Settings sits behind the profile button (DESIGN-09).
/// The selected tab's glyph and label: lime on the dark bar, ink on the
/// light one, where lime would not read on white (DESIGN-22).
Color get _navOn => TC.primary;

class _NavBar extends StatelessWidget {
  const _NavBar({
    required this.items,
    required this.index,
    required this.onTap,
  });
  final List<ShellTab> items;
  final int index;
  final ValueChanged<int> onTap;
  @override
  Widget build(BuildContext context) {
    return DecoratedBox(
      decoration: BoxDecoration(
        color: TC.navBar,
        border: Border(top: BorderSide(color: TC.line)),
      ),
      child: SafeArea(
        top: false,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(6, 8, 6, 6),
          child: Row(
            children: [
              for (var i = 0; i < items.length; i++)
                Expanded(
                  child: Semantics(
                    selected: i == index,
                    button: true,
                    label: items[i].label,
                    excludeSemantics: true,
                    child: InkWell(
                      key: Key(items[i].key),
                      borderRadius: BorderRadius.circular(16),
                      onTap: () {
                        tapHaptic();
                        onTap(i);
                      },
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          // DESIGN-19: the selected icon sits in a soft gold
                          // pill; the label turns gold with it.
                          AnimatedContainer(
                            duration: const Duration(milliseconds: 180),
                            width: 40,
                            height: 32,
                            decoration: BoxDecoration(
                              color: i == index
                                  ? (TC.isDark
                                        ? TC.sun.withValues(alpha: 0.12)
                                        : TC.navPill)
                                  : Colors.transparent,
                              borderRadius: BorderRadius.circular(10),
                            ),
                            child: Icon(
                              items[i].icon,
                              color: i == index ? _navOn : TC.muted,
                              size: 20,
                            ),
                          ),
                          const SizedBox(height: 5),
                          Text(
                            items[i].label,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: TextStyle(
                              fontSize: 10.5,
                              fontWeight: FontWeight.w700,
                              color: i == index ? _navOn : TC.muted,
                            ),
                          ),
                        ],
                      ),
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

/// Which trainer today's session focuses on. With a goal: the first
/// unfinished path on the track of the goal whose day it is (PLACE-01,
/// GOAL-MULTI-01). Without one (older
/// saves): the last trainer used, else the onboarding focus, else the first
/// trainer with an unfinished path.
/// Finished lessons of a skill's path as a whole percentage ("%7"):
/// counted from completed lessons, never estimated (DESIGN-22).
String lessonShare(TrainerStore store, TrainerKind kind) {
  final total = trainerPaths[kind]!.lessonCount;
  return percent(total == 0 ? 0 : store.completedCount(kind) / total);
}

TrainerKind focusTrainer(TrainerStore store) {
  // Today's goal first; when its track is finished (or it has none), the
  // other chosen goals in the learner's order.
  final route = store.route;
  for (final goal in [?route.goal, ...route.goals]) {
    for (final k in goal.track) {
      if (store.nextNode(k) != null) return k;
    }
  }
  final focus = store.answers['focus'];
  final candidates = <TrainerKind>[
    if (store.lastTrainer != null)
      ...TrainerKind.values.where((k) => k.id == store.lastTrainer),
    if (focus is List)
      for (final f in focus.whereType<String>())
        ...TrainerKind.values.where((k) => k.id == f),
    ...TrainerKind.values,
  ];
  for (final k in candidates) {
    if (store.nextNode(k) != null) return k;
  }
  return TrainerKind.pitch;
}

/// Today's session: the focus trainer's next node (intro first if needed).
Future<void> startTodaySession(TrainerStore store, NavigatorState nav) async {
  final kind = focusTrainer(store);
  var node = store.nextNode(kind);
  if (node == null) return;
  if (node.kind == NodeKind.intro) {
    final ok = await nav.push<bool>(
      MaterialPageRoute(builder: (_) => LessonFlow(node: node!)),
    );
    if (ok != true) return;
    node = store.nextNode(kind);
    if (node == null) return;
  }
  await nav.push<bool>(
    MaterialPageRoute(builder: (_) => LessonFlow(node: node!)),
  );
}

class PlayTab extends StatefulWidget {
  const PlayTab({super.key, this.onSeeAll});

  /// "Tümünü gör": switches to the Exercises tab.
  final VoidCallback? onSeeAll;
  @override
  State<PlayTab> createState() => _PlayTabState();
}

/// Walks today's route step by step (breath → review → lesson → echo →
/// voice, as the route has them), from the first step not done today or
/// from the step the learner tapped ([from]). Each step page carries a strip
/// to skip to the next one. Voice and echo pages open on their own start
/// screen; nothing here opens the microphone.
Future<void> beginTodayRoute(
  TrainerStore store,
  NavigatorState nav, {
  int? from,
}) {
  final steps = todaySteps(
    store,
    liveAudio: TrainerScope.read(nav.context).liveAudio,
  );
  final start = from ?? steps.indexWhere((s) => !s.isDone());
  if (start < 0) return Future.value();
  return walkToday(nav, steps, from: start);
}

/// Today's steps, in walking order, with what the home card shows for each.
List<TodayStep> todaySteps(TrainerStore store, {required bool liveAudio}) {
  final route = store.route;
  final trainer = focusTrainer(store);
  final lesson = store.nextNode(trainer);
  final hasRange = store.koroRange != null;
  final due = store.dueReview;
  final weak = route.weakStep ? store.weakPracticeTrainer(trainer) : null;
  return [
    if (route.breath)
      TodayStep(
        id: 'breath',
        short: tr('Nefes', 'Breath'),
        title: tr('Nefes', 'Breath'),
        subtitle: tr(
          '${route.breathSeconds ~/ 60} dk · adım adım, mikrofonsuz',
          '${route.breathSeconds ~/ 60} min · guided, no microphone',
        ),
        icon: Ic.wind,
        isDone: () => store.breathedToday,
        page: () => BreathScreen(
          totalSeconds: route.breathSeconds,
          lessonNext: route.lesson,
          stepLabel: tr(
            'ADIM 1 / ${route.stepCount}',
            'STEP 1 / ${route.stepCount}',
          ),
        ),
      ),
    // Spaced review: shown while cards are due, ticked once done today.
    if (due.isNotEmpty || store.reviewedToday)
      TodayStep(
        id: 'review',
        short: tr('Tekrar', 'Review'),
        title: tr('Tekrar kartları', 'Review cards'),
        subtitle: due.isEmpty
            ? tr('Bugünlük tamam', 'Done for today')
            : tr(
                '${due.length} kart · ~${(due.length * 15 / 60).ceil()} dk · karışık',
                '${due.length} cards · ~${(due.length * 15 / 60).ceil()} min · mixed',
              ),
        icon: Ic.repeat,
        isDone: () => store.reviewedToday || store.dueReview.isEmpty,
        page: () => const ReviewSession(),
      ),
    if (route.lesson)
      TodayStep(
        id: 'lesson',
        short: tr('Ders', 'Lesson'),
        title: lesson == null
            ? tr('${trainer.title} tamam', '${trainer.title} done')
            : '${trainer.shortTitle}: ${lesson.title}',
        subtitle: lesson == null
            ? tr('Serbest pratikle devam et', 'Keep going with free practice')
            : lesson.kind == NodeKind.intro
            ? tr(
                'Kısa tanıtım, sonra ilk ders',
                'Short intro, then the first lesson',
              )
            : tr('Dinle, söyle, ayırt et', 'Listen, sing, tell apart'),
        icon: trainerIcon(trainer),
        isDone: () => store.sessionToday,
        page: () {
          final node = store.nextNode(trainer);
          if (node == null) return PracticeSetupScreen(trainer: trainer);
          return LessonFlow(node: node);
        },
        // The intro is read first; the first real lesson follows it.
        afterFirst: lesson?.kind == NodeKind.intro
            ? () {
                final node = store.nextNode(trainer);
                return node == null ? null : LessonFlow(node: node);
              }
            : null,
      ),
    // Deep session: practice on the weakest measured listening skill other
    // than today's lesson (F3). Left out without such evidence.
    if (weak != null)
      TodayStep(
        id: 'weak',
        short: tr('Zayıf beceri', 'Weak skill'),
        title: tr(
          'Zayıf beceri · ${weak.shortTitle}',
          'Weak skill · ${weak.shortTitle}',
        ),
        subtitle: store.answersToday(weak) >= weakStepAnswers
            ? tr('Bugün yapıldı', 'Done today')
            : tr(
                '$weakStepAnswers soru serbest pratik · ilk denemesi en düşük',
                '$weakStepAnswers questions of free practice · lowest first try',
              ),
        icon: trainerIcon(weak),
        isDone: () => store.answersToday(weak) >= weakStepAnswers,
        page: () => PracticeSetupScreen(trainer: weak),
      ),
    // Exam route: one repetition exercise, alternating melody / clap.
    // "Done", not "measured": a draft lab exercise that feeds no XP,
    // streak or mastery.
    if (route.echoStep case final echo?)
      TodayStep(
        id: 'echo',
        short: tr('Yankı', 'Echo'),
        title: switch (echo) {
          EchoStep.melody => tr(
            'Tekrar alıştırması · melodi yankısı',
            'Repeat practice · melody echo',
          ),
          EchoStep.clap => tr(
            'Tekrar alıştırması · alkışla ritim',
            'Repeat practice · clap the rhythm',
          ),
        },
        subtitle: store.echoedToday
            ? tr('Bugün yapıldı', 'Done today')
            : tr(
                'taslak ölçüm · mikrofon isteğe bağlı',
                'draft measurement · microphone optional',
              ),
        icon: echo == EchoStep.melody ? Ic.music2 : Ic.hand,
        isDone: () => store.echoedToday,
        // Melody echo needs the real microphone pipeline, as in the lab.
        unavailable: echo == EchoStep.melody && !liveAudio
            ? tr(
                'Bu çalışma yalnız cihazda açılır.',
                'This exercise opens on a device only.',
              )
            : null,
        page: () => echo == EchoStep.melody && !liveAudio
            ? null
            : switch (echo) {
                EchoStep.melody => MelodyEchoScreen(
                  onRoundFinished: () => store.markEchoDone(echo),
                ),
                EchoStep.clap => ClapRhythmScreen(
                  onRoundFinished: () => store.markEchoDone(echo),
                ),
              },
      ),
    if (route.voiceStep)
      TodayStep(
        id: 'voice',
        short: tr('Ses', 'Voice'),
        title: hasRange
            ? tr('Kaç ses duyuyorsun?', 'How many voices do you hear?')
            : tr('Ses aralığı testi', 'Vocal range test'),
        subtitle: hasRange
            ? tr(
                'Ses · 2/3/4 sesli dokuyu ayırt et',
                'Voice · tell 2, 3 and 4-part textures apart',
              )
            : tr(
                'Ses · isteğe bağlı mikrofon, taslak ölçüm',
                'Voice · optional microphone, draft measurement',
              ),
        icon: hasRange ? Ic.layers : Ic.mic,
        isDone: () => store.voicedToday,
        page: () =>
            hasRange ? const VoiceCountScreen() : const RangeTestScreen(),
      ),
  ];
}

/// Placement test on the goal's first path (PLACE-01), then today's lesson
/// if the learner asks for it. A beginner level asks for the "some" start.
Future<void> beginPlacement(
  TrainerStore store,
  NavigatorState nav, {
  TrainerKind? trainer,
}) async {
  final kind =
      trainer ??
      PracticeGoalInfo.fromId(store.answers['goal'])?.lesson ??
      focusTrainer(store);
  final stated = ExperienceLevelInfo.fromId(store.answers['level']);
  final level = stated != null && stated.offersPlacement
      ? stated
      : ExperienceLevel.some;
  final go = await nav.push<bool>(
    MaterialPageRoute(
      builder: (_) => PlacementFlow(trainer: kind, level: level),
    ),
  );
  if (go == true) await startTodaySession(store, nav);
}

class _PlayTabState extends State<PlayTab> {
  Future<void> _beginToday(int from) => beginTodayRoute(
    TrainerScope.of(context).store,
    Navigator.of(context),
    from: from,
  );

  @override
  Widget build(BuildContext context) {
    final store = TrainerScope.of(context).store;
    final resume = TrainerKind.values
        .where((k) => k.id == store.lastTrainer)
        .firstOrNull;
    final name = store.username.trim();
    return Stack(
      children: [
        // DESIGN-19: a soft blue glow behind the header.
        const PageGlow(),
        SafeArea(
          bottom: false,
          child: ListView(
            padding: const EdgeInsets.fromLTRB(20, 14, 20, 28),
            children: [
              // Date eyebrow and greeting, profile on the right (Figma
              // "soft-wink" Bugün).
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(trCaps(_dateLine(store.now)), style: TT.crumb),
                        const SizedBox(height: 6),
                        Semantics(
                          header: true,
                          child: Text(
                            name.isEmpty
                                ? tr('Merhaba', 'Hello')
                                : tr('Merhaba, $name', 'Hello, $name'),
                            style: TT.h1,
                          ),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          tr(
                            'Bugünkü ~${store.sessionMinutes} dakikalık çalışman hazır.',
                            'Your ~${store.sessionMinutes}-minute practice is ready.',
                          ),
                          style: TT.body.copyWith(color: TC.muted),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(width: 8),
                  const AppearanceButton(),
                  const ProfileButton(),
                ],
              ),
              const SizedBox(height: 20),
              _DailyRoute(store: store, onBegin: _beginToday),
              if (resume != null) ...[
                const SizedBox(height: 18),
                _SectionHeading(
                  tr('Kaldığın yerden', 'Pick up where you left'),
                ),
                _ResumeCard(kind: resume, store: store),
              ],
              const SizedBox(height: 18),
              _SectionHeading(
                tr('Hızlı egzersizler', 'Quick exercises'),
                action: widget.onSeeAll == null
                    ? null
                    : (tr('Tümünü gör', 'See all'), widget.onSeeAll!),
              ),
              SingleChildScrollView(
                scrollDirection: Axis.horizontal,
                clipBehavior: Clip.none,
                child: IntrinsicHeight(
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      for (final (i, k) in TrainerKind.values.indexed) ...[
                        if (i > 0) const SizedBox(width: 10),
                        SizedBox(
                          width: 116,
                          child: _QuickCard(kind: k, tone: i, store: store),
                        ),
                      ],
                    ],
                  ),
                ),
              ),
              if (store.activeDayCount > 0) ...[
                const SizedBox(height: 24),
                _SectionHeading(tr('Çalışma düzenin', 'Your routine')),
                Row(
                  children: [
                    Expanded(child: _StreakChip(days: store.streak)),
                    const SizedBox(width: 10),
                    Expanded(child: _WeekChip(store: store)),
                  ],
                ),
                const SizedBox(height: 14),
                DailyGoalCard(store: store),
              ],
              if (reminderNudgeDue(store)) const _ReminderNudge(),
              const _ChoirDue(),
              const _ChoirEvent(),
            ],
          ),
        ),
      ],
    );
  }
}

/// The daily reminder is offered once, after the learner's first real
/// session or breath guide (WIDE-01), never during onboarding. Saves from
/// before WIDE-01 have no pending flag and are not asked again.
bool reminderNudgeDue(TrainerStore store) =>
    store.answers['reminderAsked'] == false &&
    !store.notifications &&
    (store.activeDayCount > 0 || store.breathDay != null);

class _ReminderNudge extends StatefulWidget {
  const _ReminderNudge();
  @override
  State<_ReminderNudge> createState() => _ReminderNudgeState();
}

class _ReminderNudgeState extends State<_ReminderNudge> {
  bool _busy = false;

  void _close(TrainerStore store) => store
    ..answers['reminderAsked'] = true
    ..save();

  Future<void> _allow() async {
    final store = TrainerScope.of(context).store;
    setState(() => _busy = true);
    final error = await setReminder(context, true);
    if (!mounted) return;
    setState(() => _busy = false);
    if (error != null) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text(error)));
    }
    _close(store);
  }

  @override
  Widget build(BuildContext context) {
    final store = TrainerScope.of(context).store;
    return Padding(
      padding: const EdgeInsets.only(top: 14),
      child: AppCard(
        key: const Key('reminder_nudge'),
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Row(
              children: [
                Icon(Ic.bellRing, color: TC.primary),
                const SizedBox(width: 12),
                Expanded(
                  child: Text(
                    tr(
                      'Günlük hatırlatma ister misin?',
                      'Would you like a daily reminder?',
                    ),
                    style: TT.title,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 6),
            Text(
              tr(
                'Günde tek bir bildirim. Ayarlar\'dan istediğin zaman '
                    'kapatabilirsin.',
                'One notification a day. You can turn it off in Settings '
                    'any time.',
              ),
              style: TT.small,
            ),
            const SizedBox(height: 12),
            // Secondary on purpose: the route above keeps the one primary
            // action on Today.
            SoftButton(
              key: const Key('reminder_allow'),
              label: tr('Hatırlat', 'Remind me'),
              onPressed: _busy ? null : _allow,
            ),
            TextLink(
              tr('Şimdilik hayır', 'Not now'),
              key: const Key('reminder_skip'),
              onTap: _busy ? () {} : () => _close(store),
            ),
          ],
        ),
      ),
    );
  }
}

/// Sentence-case section title with an optional violet link on the right.
class _SectionHeading extends StatelessWidget {
  const _SectionHeading(this.title, {this.action});
  final String title;
  final (String, VoidCallback)? action;
  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.only(bottom: 8),
    child: Row(
      children: [
        Expanded(
          child: Semantics(header: true, child: Text(title, style: TT.section)),
        ),
        if (action case (final label, final onTap))
          TextButton(
            key: const Key('today_see_all'),
            onPressed: onTap,
            style: TextButton.styleFrom(
              foregroundColor: TC.primary,
              minimumSize: const Size(48, 44),
              padding: const EdgeInsets.only(left: 8),
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  label,
                  style: const TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                const Icon(Ic.chevronRight, size: 16),
              ],
            ),
          ),
      ],
    ),
  );
}

/// Days practised this week, Monday first (DESIGN-19 stat tile).
class _WeekChip extends StatelessWidget {
  const _WeekChip({required this.store});
  final TrainerStore store;
  @override
  Widget build(BuildContext context) {
    final now = store.now;
    final monday = DateTime(now.year, now.month, now.day - (now.weekday - 1));
    var days = 0;
    for (var i = 0; i < now.weekday; i++) {
      if (store.activeOn(DateTime(monday.year, monday.month, monday.day + i))) {
        days++;
      }
    }
    return StatTile(
      key: const Key('week_chip'),
      value: '$days',
      label: tr('gün bu hafta', days == 1 ? 'day this week' : 'days this week'),
      icon: Ic.calendarCheck,
      tint: 0,
      compact: true,
      semanticLabel: tr(
        'Bu hafta $days gün çalıştın',
        days == 1
            ? 'You practised 1 day this week'
            : 'You practised $days days this week',
      ),
    );
  }
}

/// "18 Kasım · Çarşamba": today's date over the greeting.
String _dateLine(DateTime d) {
  const trMonths = [
    'Ocak', 'Şubat', 'Mart', 'Nisan', 'Mayıs', 'Haziran', 'Temmuz', //
    'Ağustos', 'Eylül', 'Ekim', 'Kasım', 'Aralık',
  ];
  const enMonths = [
    'January', 'February', 'March', 'April', 'May', 'June', 'July', //
    'August', 'September', 'October', 'November', 'December',
  ];
  const trDays = [
    'Pazartesi', 'Salı', 'Çarşamba', 'Perşembe', 'Cuma', 'Cumartesi', //
    'Pazar',
  ];
  const enDays = [
    'Monday', 'Tuesday', 'Wednesday', 'Thursday', 'Friday', 'Saturday', //
    'Sunday',
  ];
  return tr(
    '${d.day} ${trMonths[d.month - 1]} · ${trDays[d.weekday - 1]}',
    '${enDays[d.weekday - 1]} · ${enMonths[d.month - 1]} ${d.day}',
  );
}

/// A one-tap shortcut into a skill (Hızlı egzersizler row).
class _QuickCard extends StatelessWidget {
  const _QuickCard({
    required this.kind,
    required this.tone,
    required this.store,
  });
  final TrainerKind kind;
  final int tone;
  final TrainerStore store;
  @override
  Widget build(BuildContext context) => AppCard(
    key: Key('quick_${kind.id}'),
    radius: 22,
    padding: const EdgeInsets.all(13),
    onTap: () => openSkill(context, kind),
    child: ConstrainedBox(
      constraints: const BoxConstraints(minHeight: 100),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          ToneIcon(trainerIcon(kind), tone: tone),
          const SizedBox(height: 18),
          const Spacer(),
          Text(
            kind.shortTitle,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: TT.title.copyWith(fontSize: 13, height: 1.3),
          ),
          const SizedBox(height: 2),
          Text(
            tr(
              '${store.completedCount(kind)}/${trainerPaths[kind]!.lessonCount} ders',
              '${store.completedCount(kind)}/${trainerPaths[kind]!.lessonCount} lessons',
            ),
            style: TT.small.copyWith(fontSize: 11),
          ),
          // Share of the path's lessons finished: counted, not estimated.
          Text(
            lessonShare(store, kind),
            key: Key('quick_share_${kind.id}'),
            style: TT.small.copyWith(
              fontSize: 11,
              color: TC.ink,
              fontWeight: FontWeight.w800,
            ),
          ),
        ],
      ),
    ),
  );
}

/// The last skill worked on, with its measured path progress.
class _ResumeCard extends StatelessWidget {
  const _ResumeCard({required this.kind, required this.store});
  final TrainerKind kind;
  final TrainerStore store;
  @override
  Widget build(BuildContext context) {
    final done = store.completedCount(kind);
    final total = trainerPaths[kind]!.lessonCount;
    return AppCard(
      key: const Key('today_resume'),
      padding: const EdgeInsets.all(12),
      onTap: () => openSkill(context, kind),
      child: Row(
        children: [
          ToneIcon(trainerIcon(kind), size: 48),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(kind.title, style: TT.title),
                Text(
                  tr(
                    'Ders ${math.min(done + 1, total)}/$total · '
                        '${lessonShare(store, kind)} tamamlandı',
                    'Lesson ${math.min(done + 1, total)}/$total · '
                        '${lessonShare(store, kind)} done',
                  ),
                  style: TT.small,
                ),
                const SizedBox(height: 8),
                ProgressBar(
                  value: store.mastery(kind),
                  height: 3,
                  color: TC.primaryFill,
                ),
              ],
            ),
          ),
          const SizedBox(width: 10),
          Container(
            width: 32,
            height: 32,
            decoration: BoxDecoration(
              color: TC.primarySoft,
              shape: BoxShape.circle,
            ),
            child: Icon(Ic.chevronRight, color: TC.primary, size: 18),
          ),
        ],
      ),
    );
  }
}

/// The next rehearsal or concert of my choirs, when one is within a week.
class _ChoirEvent extends StatelessWidget {
  const _ChoirEvent();
  @override
  Widget build(BuildContext context) {
    final store = ChoirScope.maybeOf(context)?.store;
    final next = store?.nextEvent();
    if (store == null || next == null) return const SizedBox.shrink();
    final (choir, event) = next;
    final text = CT.of(context);
    final local = event.startsAt.toLocal();
    final time = MaterialLocalizations.of(
      context,
    ).formatTimeOfDay(TimeOfDay.fromDateTime(local));
    return Padding(
      padding: const EdgeInsets.only(top: 12),
      child: Semantics(
        button: true,
        child: InkWell(
          key: const Key('today_choir_event'),
          borderRadius: BorderRadius.circular(16),
          onTap: () => Navigator.of(context).push(
            MaterialPageRoute<void>(
              builder: (_) => EventScreen(eventId: event.id),
            ),
          ),
          child: ConstrainedBox(
            constraints: const BoxConstraints(minHeight: 60),
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 4),
              child: Row(
                children: [
                  const ToneIcon(Ic.calendarDays, tone: 2, size: 38),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Text(choir.name, style: TT.title.copyWith(height: 1.3)),
                        Text('${event.title} · $time', style: TT.small),
                      ],
                    ),
                  ),
                  const SizedBox(width: 8),
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 8,
                      vertical: 5,
                    ),
                    decoration: ShapeDecoration(
                      color: TC.primarySoft,
                      shape: StadiumBorder(),
                    ),
                    child: Text(
                      text.eventIn(store.now, event.startsAt),
                      style: TextStyle(
                        color: TC.primary,
                        fontSize: 11,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ),
                  Icon(Ic.chevronRight, color: TC.muted, size: 18),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// The nearest choir deadline, when there is work still to send.
class _ChoirDue extends StatelessWidget {
  const _ChoirDue();
  @override
  Widget build(BuildContext context) {
    final store = ChoirScope.maybeOf(context)?.store;
    final next = store?.nextDue();
    if (store == null || next == null) return const SizedBox.shrink();
    final (choir, assignment) = next;
    final text = CT.of(context);
    return Padding(
      padding: const EdgeInsets.only(top: 12),
      child: Semantics(
        button: true,
        child: InkWell(
          key: const Key('today_choir_due'),
          borderRadius: BorderRadius.circular(16),
          onTap: () => Navigator.of(context).push(
            MaterialPageRoute<void>(
              builder: (_) => AssignmentScreen(assignmentId: assignment.id),
            ),
          ),
          child: ConstrainedBox(
            constraints: const BoxConstraints(minHeight: 60),
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 4),
              child: Row(
                children: [
                  const ToneIcon(Ic.users, tone: 1, size: 38),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Text(choir.name, style: TT.title.copyWith(height: 1.3)),
                        Text(assignment.title, style: TT.small),
                      ],
                    ),
                  ),
                  const SizedBox(width: 8),
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 8,
                      vertical: 5,
                    ),
                    decoration: ShapeDecoration(
                      color: TC.coralSoft,
                      shape: StadiumBorder(),
                    ),
                    child: Text(
                      text.dueLabel(store.now, assignment.dueAt!),
                      style: TextStyle(
                        color: TC.coralDeep,
                        fontSize: 11,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ),
                  Icon(Ic.chevronRight, color: TC.muted, size: 18),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _StreakChip extends StatelessWidget {
  const _StreakChip({required this.days});
  final int days;
  @override
  Widget build(BuildContext context) => StatTile(
    key: const Key('streak_badge'),
    value: '$days',
    label: tr('gün seri', days == 1 ? 'day streak' : 'day streak'),
    icon: Ic.flame,
    tint: 2,
    compact: true,
    semanticLabel: tr('$days günlük seri', '$days-day streak'),
  );
}

/// Picker shared by home and settings. Changes playback only, never scores.
Future<void> showVoicePartSheet(BuildContext context) {
  final store = TrainerScope.of(context).store;
  return showTrainerSheet<void>(
    context,
    (sheet) => Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text(
          tr(
            'Sesin hangi aralığa yakın?',
            'Which range is your voice close to?',
          ),
          style: TT.h3,
        ),
        const SizedBox(height: 6),
        Text(
          tr(
            'Tenor ve bas seçilince dersler bir oktav pesten çalar. '
                'Emin değilsen Egzersizler sekmesindeki ses aralığı testi taslak bir öneri verir.',
            'With tenor or bass, lessons play an octave lower. '
                'If you are not sure, the range test in the Exercises tab gives a draft suggestion.',
          ),
          style: TT.small,
        ),
        const SizedBox(height: 14),
        for (final p in VoicePart.values)
          ChoiceTile(
            key: Key('part_${p.name}'),
            label: p.title,
            multi: false,
            selected: store.voicePart == p.name,
            onTap: () {
              store.voicePart = p.name;
              store.save();
              Navigator.pop(sheet);
            },
          ),
        TextLink(
          tr(
            'Seçme, varsayılan aralıkta çal',
            'Skip, play in the default range',
          ),
          onTap: () {
            store.voicePart = null;
            store.save();
            Navigator.pop(sheet);
          },
        ),
      ],
    ),
  );
}

/// Today's plan in one hero: what today holds (each step by its real name),
/// which one is next, how far along the day is, and one primary action.
/// Any open step can be tapped to start the walk from there.
/// Answers in the weak skill today that tick the deep-session step.
const weakStepAnswers = 10;

/// Today's session length: short, normal or deep (F3). Changes today's
/// route only; the daily setting and XP goal stay as they are.
class SessionPicker extends StatelessWidget {
  const SessionPicker({super.key, required this.store});
  final TrainerStore store;

  static String label(int m) => switch (m) {
    3 => tr('Kısa', 'Short'),
    8 => tr('Normal', 'Normal'),
    _ => tr('Derin', 'Deep'),
  };

  @override
  Widget build(BuildContext context) => Semantics(
    label: tr('Bugünkü seans süresi', 'Today\'s session length'),
    child: Wrap(
      spacing: 6,
      runSpacing: 6,
      children: [
        for (final m in sessionChoices)
          ChoiceChip(
            key: Key('session_$m'),
            label: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(label(m)),
                const SizedBox(height: 2),
                Text(tr('$m dk', '$m min'), style: TT.small),
              ],
            ),
            selected: store.sessionChoice == m,
            showCheckmark: false,
            materialTapTargetSize: MaterialTapTargetSize.padded,
            labelStyle: TextStyle(
              fontWeight: FontWeight.w700,
              fontSize: 13,
              color: store.sessionChoice == m ? TC.primary : TC.ink,
            ),
            selectedColor: TC.primarySoft,
            backgroundColor: TC.card,
            side: BorderSide(color: TC.line),
            onSelected: (_) => store.pickSession(m),
          ),
      ],
    ),
  );
}

class _DailyRoute extends StatelessWidget {
  const _DailyRoute({required this.store, required this.onBegin});
  final TrainerStore store;
  final void Function(int from) onBegin;

  @override
  Widget build(BuildContext context) {
    final route = store.route;
    final pending = route.goal?.pendingContent;
    final hasRange = store.koroRange != null;
    final part = store.part;
    final steps = todaySteps(
      store,
      liveAudio: TrainerScope.of(context).liveAudio,
    );
    final done = [for (final s in steps) s.isDone()];
    final doneCount = done.where((d) => d).length;
    final current = done.indexOf(false);
    final allDone = current < 0;
    final percent = steps.isEmpty
        ? 0
        : (100 * doneCount / steps.length).round();
    final String action;
    if (allDone) {
      action = tr('Bugünlük plan tamam', 'Today\'s plan is done');
    } else if (!route.lesson && doneCount == 0) {
      action = tr('Hazırlığa başla', 'Start preparing');
    } else if (steps[current].id == 'lesson') {
      action = store.nextNode(focusTrainer(store)) == null
          ? tr('Pratik yap', 'Practise')
          : tr('Derse başla', 'Start the lesson');
    } else if (doneCount == 0) {
      action = tr('Çalışmaya başla', 'Start practising');
    } else {
      action = tr(
        'Devam et · ${steps[current].short}',
        'Continue · ${steps[current].short}',
      );
    }
    void open(int i) {
      final reason = steps[i].unavailable;
      if (reason != null) {
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(SnackBar(content: Text(reason)));
        return;
      }
      onBegin(i);
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        // One study card (UX notes 2026-11-18): mascot, minutes, the steps,
        // how far the day is and the one gold action, nothing repeated.
        HeroCard(
          orbs: HeroOrbs.none,
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              SessionPicker(store: store),
              const SizedBox(height: 12),
              Row(
                crossAxisAlignment: CrossAxisAlignment.center,
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          tr(
                            'SANA ÖZEL · ~${store.sessionMinutes} DK',
                            'FOR YOU · ~${store.sessionMinutes} MIN',
                          ),
                          style: TT.heroCaps,
                        ),
                        const SizedBox(height: 8),
                        Text(
                          allDone
                              ? tr('Bugünlük tamam', 'Done for today')
                              : tr(
                                  'Bugün ${steps.length} adım',
                                  '${steps.length} steps today',
                                ),
                          key: const Key('today_title'),
                          style: TT.display.copyWith(
                            fontSize: 24,
                            height: 1.2,
                            letterSpacing: -0.4,
                          ),
                        ),
                        const SizedBox(height: 8),
                        _DayProgress(
                          done: doneCount,
                          total: steps.length,
                          percent: percent,
                        ),
                      ],
                    ),
                  ),
                  if (mascotEnabled(context)) ...[
                    const SizedBox(width: 12),
                    const MascotView(
                      MascotState.reading,
                      size: 96,
                      badge: true,
                    ),
                  ],
                ],
              ),
              const SizedBox(height: 16),
              Column(
                key: const Key('daily_plan'),
                children: [
                  for (var i = 0; i < steps.length; i++)
                    _AgendaRow(
                      step: steps[i],
                      number: i + 1,
                      done: done[i],
                      current: i == current,
                      last: i == steps.length - 1,
                      onTap: done[i] ? null : () => open(i),
                    ),
                ],
              ),
              const SizedBox(height: 16),
              BigButton(
                key: const Key('today_begin'),
                label: action,
                icon: Ic.play,
                color: TC.sun,
                onPressed: allDone ? null : () => open(current),
              ),
              // The route already offers the test when it has a voice step.
              if (part == null && !(route.voiceStep && !hasRange))
                // Measured, not asked (ADR-040).
                Align(
                  alignment: Alignment.center,
                  child: _PartLink(
                    onTap: () => Navigator.of(context).push(
                      MaterialPageRoute<void>(
                        builder: (_) => const RangeTestScreen(),
                      ),
                    ),
                  ),
                ),
            ],
          ),
        ),
        Align(
          alignment: Alignment.center,
          child: TextButton.icon(
            key: const Key('week_plan_link'),
            onPressed: () => Navigator.of(context).push(
              MaterialPageRoute<void>(builder: (_) => const WeekPlanScreen()),
            ),
            icon: Icon(Ic.calendarDays, size: 18),
            label: Text(tr('7 günlük planı gör', 'See the 7-day plan')),
          ),
        ),
        if (store.rangeRetestDue) ...[
          const SizedBox(height: 4),
          _RetestCard(days: store.daysSinceRangeTest!),
        ],
        const SizedBox(height: 12),
        if (pending != null) _PendingContent(text: pending),
      ],
    );
  }
}

/// F4 weekly re-test: a week after the last range test, ask once more.
/// The result stays an experimental indicator (ADR-045), so the card
/// promises no change, only a fresh look.
class _RetestCard extends StatelessWidget {
  const _RetestCard({required this.days});
  final int days;

  @override
  Widget build(BuildContext context) => AppCard(
    key: const Key('range_retest'),
    onTap: () => Navigator.of(
      context,
    ).push(MaterialPageRoute<void>(builder: (_) => const RangeTestScreen())),
    child: Row(
      children: [
        TintIcon(Ic.mic, tint: 2),
        const SizedBox(width: 12),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                tr('Sesin değişti mi?', 'Has your voice changed?'),
                style: TT.title,
              ),
              Text(
                tr(
                  'Son aralık testinden $days gün geçti; bir daha bak. '
                      'Deneysel gösterge, doğrulanmış ölçüm değil.',
                  '$days days since your last range test; take another '
                      'look. An experimental indicator, not a validated '
                      'measurement.',
                ),
                style: TT.small,
              ),
            ],
          ),
        ),
        Icon(Ic.chevronRight, color: TC.muted),
      ],
    ),
  );
}

/// One step on the hero: its number (or a tick), its real name and what it
/// asks for; the next open step is marked "Şimdi".
class _AgendaRow extends StatelessWidget {
  const _AgendaRow({
    required this.step,
    required this.number,
    required this.done,
    required this.current,
    required this.last,
    required this.onTap,
  });
  final TodayStep step;
  final int number;
  final bool done;
  final bool current;
  final bool last;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) => Padding(
    padding: EdgeInsets.only(bottom: last ? 0 : 8),
    child: Material(
      color: current
          ? (TC.isDark ? Colors.white.withValues(alpha: 0.12) : TC.card)
          : (TC.isDark ? Colors.white.withValues(alpha: 0.05) : TC.heroGlass),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(14),
        side: current
            ? BorderSide(color: TC.isDark ? TC.sun : TC.limeShadow, width: 1.2)
            : BorderSide.none,
      ),
      child: InkWell(
        key: Key('route_${step.id}'),
        borderRadius: BorderRadius.circular(14),
        onTap: onTap == null
            ? null
            : () {
                tapHaptic();
                onTap!();
              },
        child: ConstrainedBox(
          constraints: const BoxConstraints(minHeight: 56),
          child: Padding(
            padding: const EdgeInsets.fromLTRB(8, 8, 12, 8),
            child: Row(
              children: [
                // Done: a teal tick; open: the step's own tinted icon.
                done
                    ? Container(
                        width: 36,
                        height: 36,
                        decoration: BoxDecoration(
                          color: TC.teal.withValues(alpha: 0.18),
                          borderRadius: BorderRadius.circular(11),
                        ),
                        child: Icon(Ic.check, size: 18, color: TC.teal),
                      )
                    : TintIcon(
                        step.icon,
                        tint: (number - 1) % TC.tints.length,
                        size: 36,
                      ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        step.title,
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(
                          color: done ? TC.heroMuted : TC.ink,
                          fontWeight: FontWeight.w700,
                          fontSize: 14,
                          height: 1.25,
                          decoration: done ? TextDecoration.lineThrough : null,
                          decorationColor: TC.heroMuted,
                        ),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        step.subtitle,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(
                          color: done ? TC.teal : TC.heroMuted,
                          fontSize: 12,
                          fontWeight: done ? FontWeight.w700 : FontWeight.w500,
                          height: 1.3,
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: 8),
                if (current)
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 10,
                      vertical: 4,
                    ),
                    decoration: ShapeDecoration(
                      color: TC.sun,
                      shape: StadiumBorder(),
                    ),
                    child: Text(
                      tr('Şimdi', 'Now'),
                      style: TextStyle(
                        color: TC.onSun,
                        fontSize: 11,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  )
                else if (!done)
                  Icon(Ic.chevronRight, color: TC.heroMuted, size: 18),
              ],
            ),
          ),
        ),
      ),
    ),
  );
}

/// "1/3 tamamlandı · %33" over a thin bar.
class _DayProgress extends StatelessWidget {
  const _DayProgress({
    required this.done,
    required this.total,
    required this.percent,
  });
  final int done;
  final int total;
  final int percent;
  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    children: [
      ClipRRect(
        borderRadius: BorderRadius.circular(4),
        child: LinearProgressIndicator(
          value: total == 0 ? 0 : done / total,
          minHeight: 4,
          color: TC.sun,
          backgroundColor: TC.heroTrack,
        ),
      ),
      const SizedBox(height: 7),
      Row(
        children: [
          Expanded(
            child: Text(
              tr('$done/$total tamamlandı', '$done/$total done'),
              style: TextStyle(
                color: TC.heroMuted,
                fontSize: 11,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
          Text(
            '%$percent',
            style: TextStyle(
              color: TC.heroMuted,
              fontSize: 11,
              fontWeight: FontWeight.w600,
            ),
          ),
        ],
      ),
    ],
  );
}

/// Content the learner's goal needs but that is not ready yet: said plainly,
/// never offered as a step.
class _PendingContent extends StatelessWidget {
  const _PendingContent({required this.text});
  final String text;
  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.only(bottom: 10),
    child: AppCard(
      key: const Key('route_pending'),
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(Ic.hourglass, color: TC.muted),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(tr('Hazırlanıyor', 'In preparation'), style: TT.title),
                const SizedBox(height: 2),
                Text(text, style: TT.small),
              ],
            ),
          ),
        ],
      ),
    ),
  );
}

class _PartLink extends StatelessWidget {
  const _PartLink({required this.onTap});
  final VoidCallback onTap;
  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.only(top: 2),
    child: TextButton.icon(
      key: const Key('part_chip'),
      onPressed: onTap,
      style: TextButton.styleFrom(
        foregroundColor: TC.sunInk,
        padding: EdgeInsets.zero,
        minimumSize: const Size(0, 44),
        tapTargetSize: MaterialTapTargetSize.shrinkWrap,
      ),
      icon: const Icon(Ic.audioLines, size: 18),
      label: Text(
        tr('Ses aralığını ölç', 'Measure your range'),
        style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 13),
      ),
    ),
  );
}
