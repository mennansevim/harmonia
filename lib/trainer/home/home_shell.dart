import 'daily_goal.dart';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../app/theme/resonia_theme.dart';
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
import '../domain/learning_package.dart';
import '../domain/step_review.dart';
import '../domain/placement.dart';
import '../domain/trainers.dart';
import '../domain/music.dart';
import '../exam/exam_plan_view.dart';
import '../koro/clap_rhythm.dart';
import '../koro/koro_hub.dart';
import '../koro/melody_echo.dart';
import '../koro/range_test.dart';
import '../koro/voice_count.dart';
import '../learn/review_cards.dart';
import '../prepare/breath_screen.dart';
import '../prepare/warm_up_screen.dart';
import '../learn/lesson_flow.dart';
import '../learn/package_flow.dart';
import '../learn/placement_flow.dart';
import '../practice/practice_setup.dart';
import '../settings/settings_tab.dart';
import '../state/trainer_store.dart';
import '../stats/stats_tab.dart';
import '../ranking/daily_challenge_view.dart';
import '../stats/streak_screen.dart';
import '../ui/glass.dart';
import '../ui/guide_corner.dart';
import '../ui/kit.dart';
import '../ui/mascot_catalog.dart';
import '../ui/study_page_header.dart';
import 'daily_route.dart';
import 'today_steps.dart';
import 'week_plan_screen.dart';
import '../../domain/lang.dart';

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

  /// The orb (DESIGN-47): today's next step, as the Today card's button
  /// opens it; with the day done, the exercise catalogue.
  void _practiseNow(TrainerStore store) {
    final steps = todaySteps(
      store,
      liveAudio: TrainerScope.of(context).liveAudio,
    );
    final current = nextRequiredStep(steps, [
      for (final s in steps) s.isDone(),
    ]);
    if (current < 0) {
      setState(() => _tab = 'tab_1');
      return;
    }
    final reason = steps[current].unavailable;
    if (reason != null) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text(reason)));
      return;
    }
    beginTodayRoute(store, Navigator.of(context), from: current);
  }

  List<ShellTab> _voiceTabs() => [
    ShellTab(
      'tab_0',
      Ic.house,
      tr('Bugün', 'Today'),
      PlayTab(
        onSeeAll: () => setState(() => _tab = 'tab_1'),
        onSeeProgress: () => setState(() => _tab = 'tab_2'),
      ),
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
    // A tab like the others (usability review 2026-12-06): the bar stays
    // and there is no back arrow to a place the learner never left.
    ShellTab('tab_3', Ic.user, tr('Profil', 'Profile'), const SettingsTab()),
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
        // The voice mode shows no switch on top (user decision 2026-12-02):
        // Today opens with the learner's day, and the switch lives in
        // Settings ("Uygulama modu"). The choir mode keeps its bar, which
        // also carries the choir picker and the way back.
        final showModeBar = choirMode;
        if (_choirBuilt) {
          body = Column(
            children: [
              if (showModeBar)
                _StageBehind(
                  on: !choirMode && firstTab,
                  child: SafeArea(
                    bottom: false,
                    child: _ModeBar(
                      // ENVATO-ADAPT-01: the voice Today stage is the soft
                      // tint now, so the switch keeps its card look.
                      onStage: false,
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
              : _NavBar(
                  items: items,
                  index: selected,
                  onTap: select,
                  onPlay: choirMode ? null : () => _practiseNow(store),
                ),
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

/// The soft stage under the status bar and the mode bar of the voice Today
/// tab, so it runs on into the Today page (DESIGN-EX10, ENVATO-ADAPT-01).
class _StageBehind extends StatelessWidget {
  const _StageBehind({required this.on, required this.child});
  final bool on;
  final Widget child;
  @override
  Widget build(BuildContext context) {
    if (!on) return child;
    // ENVATO-ADAPT-01: the soft primary tint the Today page fades from.
    final light = TC.primarySoft.computeLuminance() < 0.5;
    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: (light ? SystemUiOverlayStyle.light : SystemUiOverlayStyle.dark)
          .copyWith(statusBarColor: Colors.transparent),
      child: ColoredBox(color: TC.primarySoft, child: child),
    );
  }
}

/// The two halves of the app, side by side at the top: voice training and
/// choir. In the choir mode it also names the choir shown and opens the
/// choir picker, with Settings beside it.
class _ModeBar extends StatelessWidget {
  const _ModeBar({
    this.compact = false,
    this.onStage = false,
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

  /// Drawn on the blue stage of the voice Today tab (DESIGN-EX10): light
  /// wordmark, a translucent track, the thumb stays a card.
  final bool onStage;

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
    final stageInk = TC.contrastOn(TC.primary);
    final offInk = onStage ? stageInk : TC.muted;
    Widget segment(String mode, String label, IconData icon) {
      final on = (mode == 'choir') == choirMode;
      return Expanded(
        child: Semantics(
          selected: on,
          button: true,
          label: label,
          excludeSemantics: true,
          // A screen reader activates the node itself: excludeSemantics drops
          // the inner tap (dogfood 2026-12-07).
          onTap: () => onMode(mode),
          child: InkWell(
            key: Key('mode_$mode'),
            borderRadius: BorderRadius.circular(14),
            onTap: () {
              tapHaptic(context);
              onMode(mode);
            },
            // The sun thumb slides underneath (DESIGN-22); the segment
            // itself stays transparent. 48: Android's touch minimum.
            child: Container(
              constraints: const BoxConstraints(minHeight: 48),
              padding: const EdgeInsets.symmetric(horizontal: 10),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(icon, size: 16, color: on ? TC.ink : offInk),
                  const SizedBox(width: 6),
                  Flexible(
                    child: Text(
                      label,
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        fontSize: 14,
                        fontWeight: FontWeight.w600,
                        color: on ? TC.ink : offInk,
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
          Padding(
            padding: const EdgeInsets.fromLTRB(4, 4, 4, 18),
            child: VocalartWordmark(color: onStage ? stageInk : null),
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
                      color: onStage
                          ? stageInk.withValues(alpha: 0.14)
                          : TC.card,
                      borderRadius: BorderRadius.circular(18),
                      border: onStage ? null : Border.all(color: TC.line),
                    ),
                    child: Stack(
                      children: [
                        Positioned.fill(
                          child: AnimatedAlign(
                            duration: ResoniaMotion.of(
                              context,
                              ResoniaMotion.enter,
                            ),
                            curve: Curves.easeOutCubic,
                            alignment: choirMode
                                ? AlignmentDirectional.centerEnd
                                : AlignmentDirectional.centerStart,
                            child: FractionallySizedBox(
                              widthFactor: 0.5,
                              heightFactor: 1,
                              child: DecoratedBox(
                                decoration: BoxDecoration(
                                  color: onStage ? TC.card : TC.primarySoft,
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

/// The bottom bar (NAV-B, after the Fundexa kit on Envato): a plain bar
/// across the screen, icon-over-label tabs and, in voice mode, the
/// "practise now" button raised in the middle of the bar, with a Profile
/// slot on the right (it opens Settings, as the avatar does) so the button
/// sits in the true centre.
class _NavBar extends StatelessWidget {
  const _NavBar({
    required this.items,
    required this.index,
    required this.onTap,
    this.onPlay,
  });
  final List<ShellTab> items;
  final int index;
  final ValueChanged<int> onTap;

  /// Opens today's next step (voice mode only); null hides the button and
  /// its centre slot.
  final VoidCallback? onPlay;

  static const _height = 62.0;
  static const _play = 56.0;

  /// How far the play button rises above the bar.
  static const _rise = 24.0;

  Widget _slot(
    BuildContext context, {
    required Key key,
    required IconData icon,
    required String label,
    required bool on,
    required VoidCallback onTap,
  }) {
    final color = on ? _navOn : TC.muted;
    return Semantics(
      selected: on,
      button: true,
      label: label,
      excludeSemantics: true,
      // A screen reader activates the node itself: excludeSemantics drops
      // the inner tap (dogfood 2026-12-07).
      onTap: onTap,
      child: InkWell(
        key: key,
        borderRadius: BorderRadius.circular(16),
        onTap: () {
          tapHaptic(context);
          onTap();
        },
        child: SizedBox(
          height: _height,
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(icon, color: color, size: 24),
              const SizedBox(height: 4),
              FittedBox(
                fit: BoxFit.scaleDown,
                child: Text(
                  label,
                  maxLines: 1,
                  textScaler: TextScaler.noScaling,
                  style: TextStyle(
                    fontSize: 12,
                    fontWeight: on ? FontWeight.w700 : FontWeight.w600,
                    color: color,
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _tab(BuildContext context, int i) => _slot(
    context,
    key: Key(items[i].key),
    icon: items[i].icon,
    label: items[i].label,
    on: i == index,
    onTap: () => onTap(i),
  );

  Widget _playButton(BuildContext context) => Semantics(
    button: true,
    label: tr('Hemen çalış', 'Practise now'),
    excludeSemantics: true,
    // A screen reader activates the node itself: excludeSemantics drops
    // the inner tap (dogfood 2026-12-07).
    onTap: onPlay,
    child: GestureDetector(
      key: const Key('nav_orb'),
      onTap: () {
        tapHaptic(context);
        onPlay!();
      },
      child: Container(
        width: _play + 10,
        height: _play + 10,
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          color: TC.primary,
          border: Border.all(color: TC.navBar, width: 5),
          boxShadow: [
            BoxShadow(
              color: TC.ink.withValues(alpha: 0.12),
              blurRadius: 12,
              offset: const Offset(0, 3),
            ),
          ],
        ),
        alignment: Alignment.center,
        child: Icon(Ic.circlePlay, size: 26, color: TC.contrastOn(TC.primary)),
      ),
    ),
  );

  @override
  Widget build(BuildContext context) {
    final bottom = MediaQuery.paddingOf(context).bottom;
    final inset = bottom > 4 ? bottom : 4.0;
    final play = onPlay != null;
    // Side slots: the tabs (Profile is one of them in voice mode), split
    // evenly around a centre slot that the raised button stands over.
    final side = [for (var i = 0; i < items.length; i++) _tab(context, i)];
    final half = side.length ~/ 2;
    // The raised button needs its whole circle inside this box to take
    // taps, so the box is taller than the bar by [_rise] when it shows.
    final rise = play ? _rise : 0.0;
    return SizedBox(
      height: rise + _height + inset,
      child: Stack(
        children: [
          Positioned(
            left: 0,
            right: 0,
            bottom: 0,
            height: _height + inset,
            child: DecoratedBox(
              decoration: BoxDecoration(
                color: TC.navBar,
                border: Border(top: BorderSide(color: TC.line)),
              ),
              child: Padding(
                padding: EdgeInsets.only(bottom: inset),
                child: Row(
                  children: [
                    for (final (i, w) in side.indexed) ...[
                      if (play && i == half) const Spacer(),
                      Expanded(child: w),
                    ],
                  ],
                ),
              ),
            ),
          ),
          if (play)
            Positioned(
              top: 0,
              left: 0,
              right: 0,
              child: Center(child: _playButton(context)),
            ),
        ],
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
  // PKG-01: a package day opens the package's one next step, not a lesson
  // of the old track (e.g. right after placement).
  final cursor = store.packageCursor;
  if (store.packageInToday && cursor != null) {
    final step = cursor.step;
    await nav.push<Object?>(
      MaterialPageRoute(
        builder: (_) => step == null
            ? const PackageCompleteScreen()
            : packageStepPage(cursor.package, step),
      ),
    );
    return;
  }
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
  const PlayTab({super.key, this.onSeeAll, this.onSeeProgress});

  /// "Egzersiz seç": switches to the Exercises tab.
  final VoidCallback? onSeeAll;

  /// The XP ladder: switches to the Progress tab.
  final VoidCallback? onSeeProgress;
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
  final start =
      from ?? nextRequiredStep(steps, [for (final s in steps) s.isDone()]);
  if (start < 0) return Future.value();
  return walkToday(nav, steps, from: start);
}

/// Today's steps, in walking order, with what the home card shows for each.
enum _VoiceStep { range, sing, listen }

/// The choir goal's weekly listening day (Monday): the voice step is
/// "Kaç ses duyuyorsun?" instead of the singing step (2026-12-09 plan §5).
bool choirListeningDay(TrainerStore store) =>
    store.route.goal == PracticeGoal.choir &&
    store.now.weekday == DateTime.monday;

/// The singing step of the learner's current programme level (the last
/// level once the programme is finished), or null when that level has none.
({LearningPackage package, PackageStep step, int level})? currentSingStep(
  TrainerStore store,
) {
  final cursor = programmeCursor(store.ledgerOf);
  final step = cursor.level.singStep;
  return step == null
      ? null
      : (package: cursor.package, step: step, level: cursor.level.number);
}

List<TodayStep> todaySteps(TrainerStore store, {required bool liveAudio}) {
  final route = store.route;
  final trainer = focusTrainer(store);
  final lesson = store.nextNode(trainer);
  final hasRange = store.koroRange != null;
  final sing = route.voiceStep && liveAudio ? currentSingStep(store) : null;
  final optionalSing = route.optionalSingStep && liveAudio && hasRange
      ? currentSingStep(store)
      : null;
  final voice = !hasRange
      ? _VoiceStep.range
      : sing == null || choirListeningDay(store)
      ? _VoiceStep.listen
      : _VoiceStep.sing;
  final due = store.dueReview;
  final weak = route.weakStep ? store.weakPracticeTrainer(trainer) : null;
  // Listening goals open with the lesson, the music itself; the breathing
  // guide follows (UX benchmark 2026-12-02: a beginner waiting two minutes
  // for the first sound is a drop-off risk). Voice goals keep breath first.
  final lessonFirst =
      route.lesson &&
      route.breath &&
      (route.goal == PracticeGoal.beginner ||
          route.goal == PracticeGoal.ear ||
          store.packageInToday);
  final steps = [
    if (route.breath)
      TodayStep(
        id: 'breath',
        short: tr('Nefes', 'Breath'),
        title: tr('Nefes', 'Breath'),
        startWith: tr('Nefesle başla', 'Start with breath'),
        // The guide runs exactly this long: the one step with a known time.
        duration: Duration(seconds: route.breathSeconds),
        subtitle: tr(
          '${stepDurationLabel(Duration(seconds: route.breathSeconds))} · '
              'adım adım, mikrofonsuz',
          '${stepDurationLabel(Duration(seconds: route.breathSeconds))} · '
              'guided, no microphone',
        ),
        icon: Ic.lungs,
        isDone: () => store.breathedToday,
        page: () => BreathScreen(
          totalSeconds: route.breathSeconds,
          lessonNext: route.lesson && !lessonFirst,
          stepLabel: tr(
            'ADIM ${lessonFirst ? 2 : 1} / ${route.stepCount}',
            'STEP ${lessonFirst ? 2 : 1} / ${route.stepCount}',
          ),
        ),
      ),
    // The draft warm-up (user decision 2026-12-07): optional, never holds
    // the plan open, and says it awaits educator approval.
    if (route.warmUpStep)
      TodayStep(
        id: 'warmup',
        short: tr('Isınma', 'Warm-up'),
        startWith: tr('Isınmayla başla', 'Start with the warm-up'),
        title: tr('Ses ısınması', 'Vocal warm-up'),
        subtitle: tr(
          'İsteğe bağlı · taslak, eğitimci onayı bekliyor',
          'Optional · draft, awaiting educator approval',
        ),
        icon: Ic.music2,
        optional: true,
        isDone: () => store.warmedUpToday,
        page: () => WarmUpScreen(onFinished: store.markWarmUpDone),
      ),
    // Spaced review: shown while cards are due, ticked once done today.
    if (due.isNotEmpty || store.reviewedToday)
      TodayStep(
        id: 'review',
        short: tr('Tekrar', 'Review'),
        startWith: tr('Tekrar kartlarıyla başla', 'Start with review cards'),
        title: tr('Tekrar kartları', 'Review cards'),
        subtitle: due.isEmpty
            ? tr('Bugünlük tamam', 'Done for today')
            : tr(
                '${due.length} kart · ~${(due.length * 15 / 60).ceil()} dk · karışık',
                '${due.length} cards · ~${(due.length * 15 / 60).ceil()} min · mixed',
              ),
        icon: Ic.cards,
        isDone: () => store.reviewedToday || store.dueReview.isEmpty,
        page: () => const ReviewSession(),
      ),
    // PKG-01: on a beginner day the lesson is the package's one next step
    // (same id, one entry), read from the shared cursor.
    if (route.lesson && store.packageInToday)
      _packageStep(store)
    else if (route.lesson)
      TodayStep(
        id: 'lesson',
        short: tr('Ders', 'Lesson'),
        startWith: lesson == null
            ? tr('Serbest pratikle başla', 'Start with free practice')
            : tr('Dersle başla', 'Start with the lesson'),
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
    if (optionalSing != null)
      TodayStep(
        id: 'sing',
        short: tr('Söyle', 'Sing'),
        startWith: tr('Söyle adımını aç', 'Open singing practice'),
        title: optionalSing.step.title,
        subtitle: tr(
          'İsteğe bağlı · Seviye ${optionalSing.level} · puansız, mikrofon gerekir',
          'Optional · Level ${optionalSing.level} · unscored, needs the microphone',
        ),
        icon: Ic.micVocal,
        optional: true,
        manualOnly: true,
        isDone: () => store.voicedToday,
        page: () => packageStepPage(optionalSing.package, optionalSing.step),
      ),
    // Deep session: practice on the weakest measured listening skill other
    // than today's lesson (F3). Left out without such evidence.
    if (weak != null)
      TodayStep(
        id: 'weak',
        short: tr('Zayıf beceri', 'Weak skill'),
        startWith: tr(
          'Zayıf beceri pratiğiyle başla',
          'Start with weak-skill practice',
        ),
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
        startWith: tr(
          'Tekrar alıştırmasıyla başla',
          'Start with repeat practice',
        ),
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
        icon: echo == EchoStep.melody ? Ic.repeatOnce : Ic.hand,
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
      // 2026-12-09 revision: once the range is measured the voice step is
      // the programme level's own singing step (unscored). Without live
      // audio, and on the choir goal's weekly listening day, it stays the
      // "Kaç ses duyuyorsun?" listening task, which needs no microphone.
      switch (voice) {
        _VoiceStep.range => TodayStep(
          id: 'voice',
          short: tr('Ses', 'Voice'),
          startWith: tr('Ses adımıyla başla', 'Start with the voice step'),
          title: tr('Ses aralığı testi', 'Vocal range test'),
          subtitle: tr(
            'Ses · isteğe bağlı mikrofon, taslak ölçüm',
            'Voice · optional microphone, draft measurement',
          ),
          icon: Ic.micVocal,
          isDone: () => store.voicedToday,
          page: () => const RangeTestScreen(),
        ),
        _VoiceStep.sing => TodayStep(
          id: 'voice',
          short: tr('Ses', 'Voice'),
          startWith: tr('Ses adımıyla başla', 'Start with the voice step'),
          title: sing!.step.title,
          subtitle: tr(
            'Ses · Seviye ${sing.level} · puansız, mikrofon gerekir',
            'Voice · Level ${sing.level} · unscored, needs the microphone',
          ),
          icon: Ic.micVocal,
          isDone: () => store.voicedToday,
          page: () => packageStepPage(sing.package, sing.step),
        ),
        _VoiceStep.listen => TodayStep(
          id: 'voice',
          short: tr('Ses', 'Voice'),
          startWith: tr('Ses adımıyla başla', 'Start with the voice step'),
          title: tr('Kaç ses duyuyorsun?', 'How many voices do you hear?'),
          subtitle: tr(
            'Ses · 2/3/4 sesli dokuyu ayırt et',
            'Voice · tell 2, 3 and 4-part textures apart',
          ),
          icon: Ic.layers3,
          isDone: () => store.voicedToday,
          page: () => const VoiceCountScreen(),
        ),
      },
  ];
  if (lessonFirst) {
    final i = steps.indexWhere((s) => s.id == 'lesson');
    if (i > 0) steps.insert(0, steps.removeAt(i));
  }
  return steps;
}

/// Today's lesson step from the active package's cursor. Done once a
/// package attempt finished today; the strip's skip only leaves it for this
/// walk, so the step is still there on return.
TodayStep _packageStep(TrainerStore store) {
  final cursor = store.packageCursor!;
  final step = cursor.step;
  final level = tr(
    'Seviye ${cursor.level.number} · ${cursor.level.title}',
    'Level ${cursor.level.number} · ${cursor.level.title}',
  );
  final coming = comingLevelTitle;
  // Done today: the row says a round was done (not that it passed) and
  // names the step that opens tomorrow, never as if it had been done.
  final doneToday = store.packageDoneToday;
  final over = cursor.finished || cursor.programmeDone;
  return TodayStep(
    id: 'lesson',
    short: tr('Ders', 'Lesson'),
    // Read from the cursor: the same row can be a new step, a spaced review,
    // a failed check's review or a level's consolidation re-check.
    startWith: step == null
        ? tr('Önceki çalışmalarla başla', 'Start with earlier steps')
        : step.isConsolidation
        ? tr('Pekiştirmeyle başla', 'Start with consolidation')
        : cursor.spaced != null
        ? tr('Aralıklı tekrarla başla', 'Start with spaced review')
        : cursor.review != null
        ? tr('Kontrol tekrarıyla başla', 'Start with the check review')
        : step.isCheck
        ? tr('Seviye kontrolüyle başla', 'Start with the level check')
        : tr('Paket adımıyla başla', 'Start with the package step'),
    title: doneToday
        ? (over
              ? tr('Bugünkü tekrar tamam', "Today's review is done")
              : tr('Bugünkü tur yapıldı', "Today's round is done"))
        : step == null
        ? coming
        : cursor.spaced != null
        ? tr('Tekrar: ${step.title}', 'Review: ${step.title}')
        : step.title,
    subtitle: doneToday
        ? (step == null
              ? (over
                    ? tr(
                        '$coming · yarın yeni tekrarlar',
                        '$coming · new reviews tomorrow',
                      )
                    : coming)
              : tr(
                  'Yarın: ${step.title} · $level',
                  'Tomorrow: ${step.title} · $level',
                ))
        : step == null
        ? tr('Önceki çalışmalara dön', 'Back to earlier steps')
        : cursor.spaced != null
        ? (cursor.programmeDone
              ? tr(
                  '$level · günün tekrarı '
                      '${store.stepReviews.doneOn(dayKey(store.now)) + 1}/'
                      '$spacedPerDayAfterProgramme',
                  "$level · today's review "
                      '${store.stepReviews.doneOn(dayKey(store.now)) + 1}/'
                      '$spacedPerDayAfterProgramme',
                )
              : tr(
                  '$level · aralıklı tekrar, sonra yeni adım',
                  '$level · spaced review, then a new step',
                ))
        : cursor.review != null
        ? tr('$level · tekrar', '$level · review')
        : cursor.checkWaiting
        ? tr(
            '$level · kontrol başka bir gün açılır',
            '$level · the check opens on another day',
          )
        : level,
    icon: step?.isCheck == true ? Ic.flag : Ic.notes,
    isDone: () => store.packageDoneToday,
    page: () {
      // Read again: the walk may open it after another step changed it.
      final now = store.packageCursor;
      if (now == null) return null;
      final next = now.step;
      // A finished package opens its end, where the next one starts.
      return next == null
          ? const PackageCompleteScreen()
          : packageStepPage(now.package, next);
    },
  );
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
    // HOME-DECK-01: "Bugün" with the plan, streak and XP-ring buttons, the
    // steps as a horizontal deck, then the practice-level ladder. The plan
    // and its preferences sit behind the calendar button.
    return DecoratedBox(
      decoration: BoxDecoration(gradient: softStageGradient()),
      child: SoftHaze(
        child: ListView(
          // Without the mode bar (trainer-only builds) the page keeps clear
          // of the status bar itself.
          padding: EdgeInsets.fromLTRB(
            20,
            8 + MediaQuery.paddingOf(context).top,
            20,
            32,
          ),
          children: [
            _TodayBoard(
              store: store,
              onBegin: _beginToday,
              onSeeProgress: widget.onSeeProgress,
            ),
            if (reminderNudgeDue(store)) const _ReminderNudge(),
            const _ChoirDue(),
            const _ChoirEvent(),
          ],
        ),
      ),
    );
  }
}

/// A round card-coloured icon button of the light Today header.
class _RoundAction extends StatelessWidget {
  const _RoundAction({
    super.key,
    required this.icon,
    required this.label,
    required this.onTap,
  });
  final IconData icon;
  final String label;
  final VoidCallback onTap;
  @override
  Widget build(BuildContext context) => Semantics(
    button: true,
    label: label,
    excludeSemantics: true,
    // A screen reader activates the node itself: excludeSemantics drops
    // the inner tap (dogfood 2026-12-07).
    onTap: onTap,
    // A 44 pt circle in a 48 pt touch area (Android's minimum); the ring
    // around it answers too.
    child: GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: () {
        tapHaptic(context);
        onTap();
      },
      child: Padding(
        padding: const EdgeInsets.all(2),
        child: Material(
          color: TC.card,
          shape: const CircleBorder(),
          elevation: 0,
          child: InkWell(
            customBorder: const CircleBorder(),
            onTap: () {
              tapHaptic(context);
              onTap();
            },
            child: SizedBox(
              width: 44,
              height: 44,
              child: Icon(icon, size: 20, color: TC.ink),
            ),
          ),
        ),
      ),
    ),
  );
}

/// What the Today button says for the open step.
String _todayAction(
  TrainerStore store,
  List<TodayStep> steps,
  List<bool> done,
) {
  final route = store.route;
  final doneCount = done.where((d) => d).length;
  final current = nextRequiredStep(steps, done);
  if (current < 0) return tr('Bugünlük plan tamam', 'Today\'s plan is done');
  if (!route.lesson && doneCount == 0) {
    return tr('Hazırlığa başla', 'Start preparing');
  }
  if (steps[current].id == 'lesson' && store.packageInToday) {
    return tr('Başla', 'Start');
  }
  if (steps[current].id == 'lesson') {
    return store.nextNode(focusTrainer(store)) == null
        ? tr('Pratik yap', 'Practise')
        : tr('Derse başla', 'Start the lesson');
  }
  if (doneCount == 0) return tr('Çalışmaya başla', 'Start practising');
  return tr(
    'Devam et · ${steps[current].short}',
    'Continue · ${steps[current].short}',
  );
}

/// "Bugün 3 adım", with an optional step named apart so the heading and
/// the card's "0/3" agree: "Bugün 3 adım · 1 isteğe bağlı".
String todayStepsHeading(List<TodayStep> steps) {
  final optional = steps.where((s) => s.optional).length;
  final required = steps.length - optional;
  if (optional == 0) {
    return tr('Bugün $required adım', '$required steps today');
  }
  return tr(
    'Bugün $required adım · $optional isteğe bağlı',
    '$required steps today · $optional optional',
  );
}

/// The plan's size under "Bugün": the required steps (an optional one
/// named apart) and the session the route was sized for (the learner's pick
/// today, else the daily setting). It is the plan's budget, never the next
/// step's time.
String todaySummaryLine(List<TodayStep> steps, int minutes) {
  final optional = steps.where((s) => s.optional).length;
  final required = steps.length - optional;
  final count = optional == 0
      ? tr('$required adım', '$required ${required == 1 ? 'step' : 'steps'}')
      : tr(
          '$required adım + $optional isteğe bağlı',
          '$required ${required == 1 ? 'step' : 'steps'} + $optional optional',
        );
  return tr('$count, yaklaşık $minutes dk', '$count, about $minutes min');
}

/// The line under the step on today's card, from the real order: how the
/// day starts, what is next and how many steps remain, or that it is done.
/// A time appears only for a step that knows its own ([TodayStep.duration]).
String todayNextLine(List<TodayStep> steps, List<bool> done, int current) {
  final required = [
    for (var i = 0; i < steps.length; i++)
      if (!steps[i].optional) i,
  ];
  if (current < 0) {
    return tr(
      '${required.length} adımın hepsi bitti',
      'All ${required.length} steps done',
    );
  }
  final step = steps[current];
  final time = step.duration == null || step.duration == Duration.zero
      ? ''
      : ' · ${stepDurationLabel(step.duration!)}';
  if (!done.contains(true)) return '${step.startWith}$time';
  final left = required.where((i) => !done[i]).length;
  return tr(
    'Sırada: ${step.short}$time · $left adım kaldı',
    'Up next: ${step.short}$time · $left ${left == 1 ? 'step' : 'steps'} left',
  );
}

/// The bird that fits the open step; nothing measured, never a trophy.
MascotState _stepMascot(String? id) => switch (id) {
  'breath' => MascotState.breath,
  'lesson' || 'review' => MascotState.reading,
  'voice' => MascotState.listening,
  'echo' => MascotState.yourTurn,
  null => MascotState.progress,
  _ => MascotState.lessonStart,
};

/// HOME-DECK-01 Today body (design canvas "C1 · Son hali", 2026-12-09):
/// a short header (plan, streak, the profile inside today's XP ring), the
/// day's steps as a horizontal deck with the open step in front, the
/// practice-level ladder, then the notes the route may need below the fold.
class _TodayBoard extends StatelessWidget {
  const _TodayBoard({
    required this.store,
    required this.onBegin,
    required this.onSeeProgress,
  });
  final TrainerStore store;
  final void Function(int from) onBegin;
  final VoidCallback? onSeeProgress;

  @override
  Widget build(BuildContext context) {
    final route = store.route;
    final pending = route.goal?.pendingContent;
    final hasRange = store.koroRange != null;
    final steps = todaySteps(
      store,
      liveAudio: TrainerScope.of(context).liveAudio,
    );
    final done = [for (final s in steps) s.isDone()];
    final current = nextRequiredStep(steps, done);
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
        _TodayHeader(
          store: store,
          summary: todaySummaryLine(steps, store.sessionMinutes),
        ),
        const SizedBox(height: 20),
        _TodayDeck(
          store: store,
          steps: steps,
          done: done,
          current: current,
          action: _todayAction(store, steps, done),
          onOpen: open,
        ),
        const SizedBox(height: 18),
        _XpLadder(store: store, onTap: onSeeProgress),
        const SizedBox(height: 18),
        // Below the first screen: the week's exam focus (P5) and the daily
        // challenge stay on Today, out of the way of the deck.
        const ExamFocusCard(),
        const SizedBox(height: 12),
        // Something new every day, the programme finished or not.
        const DailyChallengeCard(),
        // The route already offers the test when it has a voice step.
        if (store.part == null && !(route.voiceStep && !hasRange))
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
        if (store.rangeRetestDue) ...[
          const SizedBox(height: 8),
          _RetestCard(days: store.daysSinceRangeTest!),
        ],
        const SizedBox(height: 12),
        if (pending != null) _PendingContent(text: pending),
      ],
    );
  }
}

/// "Bugün", the plan's size and the three header buttons. On a narrow
/// screen or with large text the buttons take their own row, so the title
/// never breaks words.
class _TodayHeader extends StatelessWidget {
  const _TodayHeader({required this.store, required this.summary});
  final TrainerStore store;
  final String summary;

  @override
  Widget build(BuildContext context) {
    final text = Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Semantics(
          header: true,
          child: Text(
            tr('Bugün', 'Today'),
            key: const Key('today_greeting'),
            style: TT.h1.copyWith(fontSize: 34, height: 1.1, letterSpacing: -1),
          ),
        ),
        const SizedBox(height: 2),
        Text(
          summary,
          key: const Key('today_plan_total'),
          style: TT.body.copyWith(color: TC.heroMuted),
        ),
      ],
    );
    final buttons = [
      _RoundAction(
        key: const Key('today_details'),
        icon: Ic.calendarDays,
        label: tr('Plan ve çalışma düzeni', 'Plan and routine'),
        onTap: () => Navigator.of(
          context,
        ).push(MaterialPageRoute<void>(builder: (_) => const _TodayDetails())),
      ),
      const SizedBox(width: 6),
      _StreakPill(store: store),
      const SizedBox(width: 6),
      _GoalRingProfile(store: store),
    ];
    return LayoutBuilder(
      builder: (context, box) {
        final scale = MediaQuery.textScalerOf(context).scale(16) / 16;
        if (box.maxWidth >= 340 && scale <= 1.3) {
          return Row(
            children: [
              Expanded(child: text),
              const SizedBox(width: 8),
              ...buttons,
            ],
          );
        }
        return Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Row(children: [const Spacer(), ...buttons]),
            const SizedBox(height: 8),
            text,
          ],
        );
      },
    );
  }
}

/// The streak as a flame and its day count; opens the streak calendar.
class _StreakPill extends StatelessWidget {
  const _StreakPill({required this.store});
  final TrainerStore store;

  @override
  Widget build(BuildContext context) {
    final days = store.streak;
    void open() => Navigator.of(
      context,
    ).push(MaterialPageRoute<void>(builder: (_) => const StreakScreen()));
    return Semantics(
      button: true,
      label: days > 0
          ? tr('Seri: $days gün', 'Streak: $days days')
          : tr('Seri: bugün başlat', 'Streak: start today'),
      excludeSemantics: true,
      onTap: open,
      child: Material(
        color: TC.card,
        shape: const StadiumBorder(),
        child: InkWell(
          key: const Key('today_streak'),
          customBorder: const StadiumBorder(),
          onTap: () {
            tapHaptic(context);
            open();
          },
          child: Container(
            height: 48,
            constraints: const BoxConstraints(minWidth: 48),
            padding: const EdgeInsets.symmetric(horizontal: 12),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(Ic.flame, size: 19, color: TC.amber),
                const SizedBox(width: 4),
                Text(
                  '$days',
                  style: TT.title.copyWith(
                    fontSize: 16,
                    fontWeight: FontWeight.w800,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/// The profile button inside today's XP goal ring.
class _GoalRingProfile extends StatelessWidget {
  const _GoalRingProfile({required this.store});
  final TrainerStore store;

  @override
  Widget build(BuildContext context) {
    final xp = store.todayXp;
    final goal = store.dailyXpGoal;
    final value = goal <= 0 ? 1.0 : (xp / goal).clamp(0.0, 1.0);
    return SizedBox.square(
      key: const Key('today_goal_ring'),
      dimension: 58,
      child: Stack(
        alignment: Alignment.center,
        children: [
          Semantics(
            label: tr(
              'Günlük hedef: $xp / $goal XP',
              'Daily goal: $xp of $goal XP',
            ),
            excludeSemantics: true,
            child: SizedBox.square(
              dimension: 58,
              child: TweenAnimationBuilder<double>(
                tween: Tween(end: value),
                duration: ResoniaMotion.slow,
                curve: Curves.easeOutCubic,
                builder: (context, v, _) => CircularProgressIndicator(
                  value: v,
                  strokeWidth: 4,
                  strokeCap: StrokeCap.round,
                  color: TC.amber,
                  backgroundColor: TC.line,
                ),
              ),
            ),
          ),
          const ProfileButton(),
        ],
      ),
    );
  }
}

/// Snaps the deck to whole cards, as a page view does for full pages.
class _DeckPhysics extends ScrollPhysics {
  const _DeckPhysics({required this.extent, super.parent});
  final double extent;

  @override
  _DeckPhysics applyTo(ScrollPhysics? ancestor) =>
      _DeckPhysics(extent: extent, parent: buildParent(ancestor));

  @override
  Simulation? createBallisticSimulation(
    ScrollMetrics position,
    double velocity,
  ) {
    if ((velocity <= 0 && position.pixels <= position.minScrollExtent) ||
        (velocity >= 0 && position.pixels >= position.maxScrollExtent)) {
      return super.createBallisticSimulation(position, velocity);
    }
    final tolerance = toleranceFor(position);
    var page = position.pixels / extent;
    if (velocity < -tolerance.velocity) {
      page -= 0.5;
    } else if (velocity > tolerance.velocity) {
      page += 0.5;
    }
    final target = (page.roundToDouble() * extent).clamp(
      position.minScrollExtent,
      position.maxScrollExtent,
    );
    if ((target - position.pixels).abs() < tolerance.distance) return null;
    return ScrollSpringSimulation(
      spring,
      position.pixels,
      target,
      velocity,
      tolerance: tolerance,
    );
  }
}

/// The day's steps as cards side by side, the open step in front and the
/// next one peeking at the edge. Every card is built (no lazy pages), so
/// each step keeps its `route_<id>` key; dots under the deck follow it.
class _TodayDeck extends StatefulWidget {
  const _TodayDeck({
    required this.store,
    required this.steps,
    required this.done,
    required this.current,
    required this.action,
    required this.onOpen,
  });
  final TrainerStore store;
  final List<TodayStep> steps;
  final List<bool> done;

  /// The step the front card opens: the first one not done; -1 = none.
  final int current;
  final String action;
  final void Function(int i) onOpen;

  @override
  State<_TodayDeck> createState() => _TodayDeckState();
}

class _TodayDeckState extends State<_TodayDeck> {
  final _scroll = ScrollController();
  double _extent = 1;
  int _page = 0;
  bool _placed = false;

  @override
  void initState() {
    super.initState();
    _scroll.addListener(_follow);
  }

  @override
  void didUpdateWidget(covariant _TodayDeck old) {
    super.didUpdateWidget(old);
    if (old.current != widget.current) _placed = false;
  }

  @override
  void dispose() {
    _scroll
      ..removeListener(_follow)
      ..dispose();
    super.dispose();
  }

  void _follow() {
    final page = (_scroll.offset / _extent).round();
    if (page != _page) setState(() => _page = page);
  }

  /// Puts the open step in front once per change of the open step.
  void _place(int index) {
    if (_placed) return;
    _placed = true;
    _page = index;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted || !_scroll.hasClients) return;
      _scroll.jumpTo(
        (index * _extent).clamp(0.0, _scroll.position.maxScrollExtent),
      );
    });
  }

  @override
  Widget build(BuildContext context) {
    final steps = widget.steps;
    final done = widget.done;
    final allDone = widget.current < 0;
    final bigText = MediaQuery.textScalerOf(context).scale(16) > 22;
    final showBird = mascotEnabled(context) && !bigText;
    final required = [
      for (var i = 0; i < steps.length; i++)
        if (!steps[i].optional) i,
    ];
    final doneCount = required.where((i) => done[i]).length;
    final tomorrow = allDone && widget.store.packageDoneToday
        ? widget.store.packageCursor?.step
        : null;
    final cardCount = steps.length + (allDone ? 1 : 0);
    _place(allDone ? 0 : widget.current);
    return Column(
      key: const Key('today_hero'),
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        LayoutBuilder(
          builder: (context, box) {
            final width = (box.maxWidth * 0.84).floorToDouble();
            const gap = 12.0;
            _extent = width + gap;
            // With large text the cards grow with their words instead.
            final height = bigText ? null : 400.0;
            return SingleChildScrollView(
              key: const Key('daily_plan'),
              controller: _scroll,
              scrollDirection: Axis.horizontal,
              physics: _DeckPhysics(extent: _extent),
              clipBehavior: Clip.none,
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  if (allDone) ...[
                    SizedBox(
                      width: width,
                      height: height,
                      child: _DoneCard(
                        showBird: showBird,
                        fixed: !bigText,
                        next: tomorrow != null
                            ? tr(
                                'Yarın: ${tomorrow.title}',
                                'Tomorrow: ${tomorrow.title}',
                              )
                            : todayNextLine(steps, done, widget.current),
                      ),
                    ),
                    const SizedBox(width: gap),
                  ],
                  for (var i = 0; i < steps.length; i++) ...[
                    if (i > 0) const SizedBox(width: gap),
                    SizedBox(
                      width: width,
                      height: height,
                      child: _StepCard(
                        step: steps[i],
                        index: i,
                        done: done[i],
                        front: i == widget.current,
                        showBird: showBird,
                        fixed: !bigText,
                        next: i == widget.current
                            ? todayNextLine(steps, done, widget.current)
                            : null,
                        action: widget.action,
                        onTap: done[i] ? null : () => widget.onOpen(i),
                      ),
                    ),
                  ],
                ],
              ),
            );
          },
        ),
        const SizedBox(height: 14),
        Semantics(
          label: tr(
            '${required.length} adımdan $doneCount tamamlandı',
            '$doneCount of ${required.length} steps done',
          ),
          excludeSemantics: true,
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              for (var k = 0; k < cardCount; k++)
                AnimatedContainer(
                  duration: ResoniaMotion.quick,
                  width: k == _page ? 24 : 8,
                  height: 8,
                  margin: const EdgeInsets.symmetric(horizontal: 3),
                  decoration: BoxDecoration(
                    color: k == _page
                        ? TC.primary
                        : TC.primary.withValues(alpha: 0.22),
                    borderRadius: BorderRadius.circular(99),
                  ),
                ),
            ],
          ),
        ),
      ],
    );
  }
}

/// The card's soft disc behind the bird, in the card's own ink.
Widget _deckDisc(Color ink) => Positioned(
  right: -36,
  top: -36,
  child: Container(
    width: 210,
    height: 210,
    decoration: BoxDecoration(
      color: ink.withValues(alpha: 0.08),
      shape: BoxShape.circle,
    ),
  ),
);

/// The step's icon and short name at the top of a card.
Widget _deckChip(IconData icon, String label, Color ink) => Container(
  padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
  decoration: ShapeDecoration(
    color: ink.withValues(alpha: 0.14),
    shape: const StadiumBorder(),
  ),
  child: Row(
    mainAxisSize: MainAxisSize.min,
    children: [
      Icon(icon, size: 16, color: ink),
      const SizedBox(width: 6),
      Flexible(
        child: Text(
          label,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: TT.small.copyWith(color: ink, fontWeight: FontWeight.w700),
        ),
      ),
    ],
  ),
);

/// One step of the deck. The open step is solid blue and keeps its mascot
/// and start button. The other cards open their own step or show completion.
class _StepCard extends StatelessWidget {
  const _StepCard({
    required this.step,
    required this.index,
    required this.done,
    required this.front,
    required this.showBird,
    required this.fixed,
    required this.next,
    required this.action,
    required this.onTap,
  });
  final TodayStep step;
  final int index;
  final bool done;
  final bool front;
  final bool showBird;

  /// A fixed-height card pushes its words to the bottom; a large-text card
  /// grows with them instead.
  final bool fixed;
  final String? next;
  final String action;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final (artwork, tintIndex) = switch (step.id) {
      'lesson' => ('lesson', 1),
      'breath' => ('breath', 2),
      'warmup' => ('warmup', 3),
      'voice' when step.icon == Ic.micVocal => ('voice', 0),
      _ => (null, index + 1),
    };
    final tints = TC.deckTints;
    final fill = front ? TC.primary : tints[tintIndex % tints.length];
    final ink = front ? TC.contrastOn(TC.primary) : TC.ink;
    final bird = front && showBird ? _stepMascot(step.id) : null;
    final card = Material(
      color: fill,
      borderRadius: BorderRadius.circular(30),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        key: Key('route_${step.id}'),
        onTap: onTap == null
            ? null
            : () {
                tapHaptic(context);
                onTap!();
              },
        child: Stack(
          children: [
            if (artwork == null || bird != null) _deckDisc(ink),
            if (artwork == null && bird != null)
              Positioned(
                right: 10,
                top: 18,
                child: MascotView(bird, size: 130),
              ),
            Padding(
              padding: const EdgeInsets.all(20),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Align(
                    alignment: Alignment.centerLeft,
                    child: _deckChip(step.icon, step.short, ink),
                  ),
                  if (!fixed)
                    const SizedBox(height: 28)
                  else if (artwork != null)
                    Expanded(
                      child: _StepArtwork(
                        asset: artwork,
                        bird: bird,
                        done: done,
                      ),
                    )
                  else
                    const Spacer(),
                  Text(
                    step.title,
                    key: front ? const Key('today_title') : null,
                    maxLines: fixed ? 3 : null,
                    overflow: fixed ? TextOverflow.ellipsis : null,
                    style: TT.display.copyWith(
                      color: done ? ink.withValues(alpha: 0.6) : ink,
                      fontSize: front ? 28 : 22,
                      height: 1.12,
                      letterSpacing: -0.6,
                    ),
                  ),
                  const SizedBox(height: 6),
                  // What kind of step it is (draft, unscored, optional):
                  // never hidden behind the card.
                  Text(
                    step.subtitle,
                    maxLines: fixed ? 2 : null,
                    overflow: fixed ? TextOverflow.ellipsis : null,
                    style: TT.small.copyWith(color: ink.withValues(alpha: 0.8)),
                  ),
                  if (next != null) ...[
                    const SizedBox(height: 4),
                    // Wraps, never cut: the step's time stays readable.
                    Text(
                      next!,
                      key: const Key('today_next_step'),
                      style: TT.small.copyWith(
                        color: ink,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ],
                  const SizedBox(height: 16),
                  if (front)
                    _DeckStart(label: action, onTap: onTap)
                  else if (done)
                    Row(
                      children: [
                        Icon(Ic.check, size: 18, color: TC.teal),
                        const SizedBox(width: 6),
                        Flexible(
                          child: Text(
                            tr('Tamam', 'Done'),
                            style: TT.small.copyWith(
                              color: ink,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                        ),
                      ],
                    )
                  else
                    Align(
                      alignment: Alignment.centerRight,
                      child: Container(
                        width: 48,
                        height: 48,
                        decoration: BoxDecoration(
                          color: TC.card,
                          shape: BoxShape.circle,
                        ),
                        child: Icon(Ic.chevronRight, size: 20, color: TC.ink),
                      ),
                    ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
    // The front card keeps its start button as its own control; the other
    // cards read as one button each.
    return Semantics(
      button: onTap != null,
      selected: front,
      label: '${step.title}. ${step.subtitle}',
      excludeSemantics: !front,
      onTap: onTap,
      child: card,
    );
  }
}

class _StepArtwork extends StatelessWidget {
  const _StepArtwork({
    required this.asset,
    required this.bird,
    required this.done,
  });

  final String asset;
  final MascotState? bird;
  final bool done;

  @override
  Widget build(BuildContext context) {
    final artwork = Image.asset(
      'assets/today/$asset.webp',
      fit: BoxFit.contain,
      excludeFromSemantics: true,
      opacity: AlwaysStoppedAnimation(done || bird != null ? 0.74 : 0.94),
    );
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8),
      child: Stack(
        children: [
          if (bird case final mascot?) ...[
            Align(
              alignment: const Alignment(-1, 0.45),
              child: FractionallySizedBox(widthFactor: 0.63, child: artwork),
            ),
            Align(
              alignment: Alignment.topRight,
              child: MascotView(mascot, size: 125),
            ),
          ] else
            Center(child: SizedBox(width: 236, height: 186, child: artwork)),
        ],
      ),
    );
  }
}

/// The white start button on the front card.
class _DeckStart extends StatelessWidget {
  const _DeckStart({required this.label, required this.onTap});
  final String label;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) => Semantics(
    button: true,
    label: label,
    excludeSemantics: true,
    onTap: onTap,
    child: Material(
      color: TC.card,
      shape: const StadiumBorder(),
      child: InkWell(
        key: const Key('today_begin'),
        customBorder: const StadiumBorder(),
        onTap: onTap == null
            ? null
            : () {
                tapHaptic(context);
                onTap!();
              },
        child: Container(
          constraints: const BoxConstraints(minHeight: 56),
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(Ic.play, size: 20, color: TC.primary),
              const SizedBox(width: 8),
              Flexible(
                child: Text(
                  label,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  textAlign: TextAlign.center,
                  style: TT.title.copyWith(
                    fontSize: 17,
                    fontWeight: FontWeight.w800,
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

/// The deck's first card once every step is done: no start button, only
/// what comes tomorrow (or that all steps are done) and the plan.
class _DoneCard extends StatelessWidget {
  const _DoneCard({
    required this.showBird,
    required this.fixed,
    required this.next,
  });
  final bool showBird;
  final bool fixed;
  final String next;

  @override
  Widget build(BuildContext context) {
    final ink = TC.contrastOn(TC.primary);
    return Material(
      color: TC.primary,
      borderRadius: BorderRadius.circular(30),
      clipBehavior: Clip.antiAlias,
      child: Stack(
        children: [
          _deckDisc(ink),
          if (showBird)
            Positioned(
              right: 10,
              top: 18,
              child: ExcludeSemantics(
                child: MascotView(_stepMascot(null), size: 130),
              ),
            ),
          Padding(
            padding: const EdgeInsets.all(20),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Align(
                  alignment: Alignment.centerLeft,
                  child: _deckChip(Ic.check, tr('Tamam', 'Done'), ink),
                ),
                if (fixed) const Spacer() else const SizedBox(height: 28),
                Text(
                  tr('Bugünlük tamam', 'Done for today'),
                  key: const Key('today_title'),
                  maxLines: 3,
                  overflow: TextOverflow.ellipsis,
                  style: TT.display.copyWith(
                    color: ink,
                    fontSize: 28,
                    height: 1.12,
                    letterSpacing: -0.6,
                  ),
                ),
                const SizedBox(height: 6),
                Text(
                  next,
                  key: const Key('today_next_step'),
                  style: TT.small.copyWith(
                    color: ink.withValues(alpha: 0.8),
                    fontWeight: FontWeight.w600,
                  ),
                ),
                const SizedBox(height: 16),
                _GhostPill(
                  key: const Key('today_plan'),
                  label: tr('Planı gör', 'See the plan'),
                  onTap: () => Navigator.of(context).push(
                    MaterialPageRoute<void>(
                      builder: (_) => const _TodayDetails(),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

/// The practice level as a ladder of the six levels (Dinleyici … Maestro):
/// the level's name, total XP against the next level's threshold, a node
/// per level and the bar to the next one. Total XP only: it is earned for
/// practice and says nothing measured about the voice. Opens Progress.
class _XpLadder extends StatelessWidget {
  const _XpLadder({required this.store, required this.onTap});
  final TrainerStore store;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final levels = practiceLevels;
    final xp = store.xp;
    var at = 0;
    while (at + 1 < levels.length && xp >= levels[at + 1].$1) {
      at++;
    }
    final next = at + 1 < levels.length ? levels[at + 1] : null;
    final progress = next == null
        ? 1.0
        : ((xp - levels[at].$1) / (next.$1 - levels[at].$1)).clamp(0.0, 1.0);
    final label = next == null
        ? tr(
            'Pratik seviyesi ${at + 1}, ${levels[at].$2}, $xp XP',
            'Practice level ${at + 1}, ${levels[at].$2}, $xp XP',
          )
        : tr(
            'Pratik seviyesi ${at + 1}, ${levels[at].$2}, $xp XP. '
                '${next.$2} için ${next.$1 - xp} XP',
            'Practice level ${at + 1}, ${levels[at].$2}, $xp XP. '
                '${next.$1 - xp} XP to ${next.$2}',
          );
    return Semantics(
      button: onTap != null,
      label: label,
      excludeSemantics: true,
      onTap: onTap,
      child: Material(
        color: TC.card,
        borderRadius: BorderRadius.circular(24),
        child: InkWell(
          key: const Key('today_xp'),
          borderRadius: BorderRadius.circular(24),
          onTap: onTap == null
              ? null
              : () {
                  tapHaptic(context);
                  onTap!();
                },
          child: Padding(
            padding: const EdgeInsets.fromLTRB(18, 16, 18, 14),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                // Side by side; with large text the total wraps under the
                // name instead of overflowing.
                Wrap(
                  alignment: WrapAlignment.spaceBetween,
                  crossAxisAlignment: WrapCrossAlignment.end,
                  spacing: 8,
                  runSpacing: 2,
                  children: [
                    Text(
                      levels[at].$2,
                      key: const Key('today_xp_level'),
                      style: TT.title.copyWith(
                        fontSize: 17,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                    Text.rich(
                      TextSpan(
                        text: '$xp',
                        children: [
                          TextSpan(
                            text: next == null ? ' XP' : ' / ${next.$1} XP',
                            style: TT.small.copyWith(
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ],
                      ),
                      key: const Key('today_xp_total'),
                      style: TT.title.copyWith(
                        fontSize: 17,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                _LadderTrack(levels: levels, at: at, progress: progress),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/// The ladder's nodes, the bars between them and the labels under the
/// current, the next and the last level.
class _LadderTrack extends StatelessWidget {
  const _LadderTrack({
    required this.levels,
    required this.at,
    required this.progress,
  });
  final List<(int, String, IconData)> levels;
  final int at;
  final double progress;

  @override
  Widget build(BuildContext context) {
    const node = 28.0;
    const labelWidth = 76.0;
    final n = levels.length;
    final gold = TC.amber;
    final labelStyle = TT.small.copyWith(fontSize: 12);
    final labelHeight = MediaQuery.textScalerOf(context).scale(12) * 1.4;
    return LayoutBuilder(
      builder: (context, box) {
        final w = box.maxWidth;
        final step = (w - node) / (n - 1);
        double center(int k) => node / 2 + k * step;
        Widget label(int k, String text) {
          final left = (center(k) - labelWidth / 2).clamp(0.0, w - labelWidth);
          final align = left <= 0
              ? TextAlign.left
              : left >= w - labelWidth
              ? TextAlign.right
              : TextAlign.center;
          return Positioned(
            left: left,
            top: node + 8,
            width: labelWidth,
            child: Text(
              text,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              textAlign: align,
              style: labelStyle,
            ),
          );
        }

        final labels = <int, String>{
          at: tr('Şimdi', 'Now'),
          if (at + 1 < n) at + 1: levels[at + 1].$2,
          if (at + 1 < n - 1) n - 1: levels[n - 1].$2,
        };
        return SizedBox(
          height: node + 8 + labelHeight,
          child: Stack(
            children: [
              for (var k = 0; k + 1 < n; k++)
                Positioned(
                  left: center(k) + node / 2 + 4,
                  width: step - node - 8,
                  top: node / 2 - 2,
                  height: 4,
                  child: ClipRRect(
                    borderRadius: BorderRadius.circular(2),
                    child: LinearProgressIndicator(
                      value: k < at ? 1 : (k == at ? progress : 0),
                      minHeight: 4,
                      color: gold,
                      backgroundColor: TC.line,
                    ),
                  ),
                ),
              for (var k = 0; k < n; k++)
                Positioned(
                  left: center(k) - node / 2,
                  top: 0,
                  width: node,
                  height: node,
                  child: _LadderNode(
                    number: k + 1,
                    last: k == n - 1,
                    reached: k < at,
                    current: k == at,
                    next: k == at + 1,
                  ),
                ),
              for (final e in labels.entries) label(e.key, e.value),
            ],
          ),
        );
      },
    );
  }
}

class _LadderNode extends StatelessWidget {
  const _LadderNode({
    required this.number,
    required this.last,
    required this.reached,
    required this.current,
    required this.next,
  });
  final int number;
  final bool last;
  final bool reached;
  final bool current;
  final bool next;

  @override
  Widget build(BuildContext context) {
    final gold = TC.amber;
    final onGold = TC.contrastOn(gold);
    final lit = reached || current;
    final fill = lit ? gold : (last ? TC.ink : (next ? TC.card : TC.line));
    final ink = lit
        ? onGold
        : last
        ? gold
        : next
        ? gold
        : TC.heroMuted;
    return Container(
      decoration: BoxDecoration(
        color: fill,
        shape: BoxShape.circle,
        border: next && !last ? Border.all(color: gold, width: 2) : null,
        boxShadow: current
            ? [BoxShadow(color: gold.withValues(alpha: 0.25), spreadRadius: 4)]
            : null,
      ),
      alignment: Alignment.center,
      child: last
          ? Icon(Ic.crown, size: 15, color: ink)
          : reached
          ? Icon(Ic.check, size: 15, color: ink)
          : Text(
              '$number',
              textScaler: TextScaler.noScaling,
              style: TextStyle(
                color: ink,
                fontSize: 12,
                fontWeight: FontWeight.w800,
              ),
            ),
    );
  }
}

/// A white pill action beside the blue one on the Today card.
class _GhostPill extends StatelessWidget {
  const _GhostPill({super.key, required this.label, required this.onTap});
  final String label;
  final VoidCallback onTap;
  @override
  Widget build(BuildContext context) => Semantics(
    button: true,
    label: label,
    excludeSemantics: true,
    // A screen reader activates the node itself: excludeSemantics drops
    // the inner tap (dogfood 2026-12-07).
    onTap: onTap,
    child: Material(
      color: TC.card,
      borderRadius: BorderRadius.circular(99),
      child: InkWell(
        borderRadius: BorderRadius.circular(99),
        onTap: () {
          tapHaptic(context);
          onTap();
        },
        child: Container(
          height: 56,
          alignment: Alignment.center,
          padding: const EdgeInsets.symmetric(horizontal: 12),
          child: Text(
            label,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: TT.title.copyWith(fontSize: 15, fontWeight: FontWeight.w700),
          ),
        ),
      ),
    ),
  );
}

/// ENVATO-ADAPT-02: the plan page as a quiet, card-less sheet after the
/// "Routine Tracker" reference: one soft circle, a large two-line title,
/// text tabs, a thin timeline of today's steps, one action and the routine
/// as a plain settings-like list.
class _TodayDetails extends StatefulWidget {
  const _TodayDetails();

  @override
  State<_TodayDetails> createState() => _TodayDetailsState();
}

class _TodayDetailsState extends State<_TodayDetails> {
  int _tab = 0;

  @override
  Widget build(BuildContext context) {
    final store = TrainerScope.of(context).store;
    return ListenableBuilder(
      listenable: store,
      builder: (context, _) {
        final scope = TrainerScope.of(context);
        final today = todaySteps(store, liveAudio: scope.liveAudio);
        final days = weekPlan(
          store.answers,
          store.dailyMinutes,
          today: store.now,
          hasLesson: (k) => store.nextNode(k) != null,
        );
        final tomorrow = days[1];
        final tomorrowSteps = WeekPlanScreen.stepNames(tomorrow);
        final title = switch (_tab) {
          0 => tr('Bugünkü\nplanın', 'Your plan\nfor today'),
          1 => tr('Yarınki\nplanın', 'Your plan\nfor tomorrow'),
          _ => tr('Bu haftanın\nplanı', 'This week’s\nplan'),
        };
        return Scaffold(
          backgroundColor: TC.canvas,
          body: Stack(
            children: [
              // The one soft shape of the page.
              Positioned(
                right: -70,
                top: -40,
                child: ExcludeSemantics(
                  child: Container(
                    width: 220,
                    height: 220,
                    decoration: BoxDecoration(
                      color: TC.primarySoft,
                      shape: BoxShape.circle,
                    ),
                  ),
                ),
              ),
              SafeArea(
                child: ListView(
                  padding: const EdgeInsets.fromLTRB(20, 4, 20, 32),
                  children: [
                    Align(
                      alignment: AlignmentDirectional.centerStart,
                      child: BackButton(color: TC.ink),
                    ),
                    const SizedBox(height: 8),
                    Text(_dateLine(store.now), style: TT.small),
                    const SizedBox(height: 4),
                    // Two short words a line; with large text the title
                    // shrinks to the width instead of breaking a word.
                    Semantics(
                      header: true,
                      child: FittedBox(
                        fit: BoxFit.scaleDown,
                        alignment: AlignmentDirectional.centerStart,
                        child: Text(
                          title,
                          key: const Key('plan_title'),
                          style: TT.h1.copyWith(
                            fontSize: 34,
                            height: 1.1,
                            letterSpacing: -0.8,
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(height: 18),
                    _PlanTabBar(
                      labels: [
                        tr(
                          'Bugün · ${today.length}',
                          'Today · ${today.length}',
                        ),
                        tr(
                          'Yarın · ${tomorrowSteps.length}',
                          'Tomorrow · ${tomorrowSteps.length}',
                        ),
                        tr('Bu hafta', 'This week'),
                      ],
                      selected: _tab,
                      onSelect: (i) => setState(() => _tab = i),
                    ),
                    const SizedBox(height: 18),
                    switch (_tab) {
                      0 => _PlanToday(
                        store: store,
                        tomorrowSteps: tomorrowSteps.length,
                        onBegin: (from) => beginTodayRoute(
                          store,
                          Navigator.of(context),
                          from: from,
                        ),
                      ),
                      1 => _PlanTomorrow(
                        weekday: WeekPlanScreen.weekday(tomorrow.date),
                        goal: tomorrow.goal?.title,
                        steps: tomorrowSteps,
                      ),
                      _ => const KeyedSubtree(
                        key: Key('plan_week'),
                        child: WeekPlanList(),
                      ),
                    },
                    const SizedBox(height: 28),
                    _RoutineList(store: store),
                  ],
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}

/// Three text tabs with a short underline under the selected one.
class _PlanTabBar extends StatelessWidget {
  const _PlanTabBar({
    required this.labels,
    required this.selected,
    required this.onSelect,
  });
  final List<String> labels;
  final int selected;
  final ValueChanged<int> onSelect;

  @override
  Widget build(BuildContext context) => Wrap(
    key: const Key('plan_tabs'),
    spacing: 18,
    runSpacing: 6,
    children: [
      for (var i = 0; i < labels.length; i++)
        Semantics(
          button: true,
          selected: i == selected,
          child: InkWell(
            borderRadius: BorderRadius.circular(8),
            onTap: () {
              tapHaptic(context);
              onSelect(i);
            },
            child: ConstrainedBox(
              constraints: const BoxConstraints(minHeight: 44),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                mainAxisAlignment: MainAxisAlignment.center,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    labels[i],
                    style: TextStyle(
                      fontSize: 15,
                      fontWeight: i == selected
                          ? FontWeight.w800
                          : FontWeight.w600,
                      color: i == selected ? TC.ink : TC.muted,
                    ),
                  ),
                  const SizedBox(height: 5),
                  AnimatedContainer(
                    duration: ResoniaMotion.quick,
                    width: i == selected ? 22 : 0,
                    height: 3,
                    decoration: BoxDecoration(
                      color: TC.primary,
                      borderRadius: BorderRadius.circular(2),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
    ],
  );
}

/// Today: session length, the steps on a thin timeline (keys stay
/// `route_<id>`), tomorrow as a faded last row, one action.
class _PlanToday extends StatelessWidget {
  const _PlanToday({
    required this.store,
    required this.onBegin,
    required this.tomorrowSteps,
  });
  final TrainerStore store;
  final void Function(int from) onBegin;
  final int tomorrowSteps;

  @override
  Widget build(BuildContext context) {
    final steps = todaySteps(
      store,
      liveAudio: TrainerScope.of(context).liveAudio,
    );
    final done = [for (final s in steps) s.isDone()];
    final current = nextRequiredStep(steps, done);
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
        SessionPicker(store: store),
        const SizedBox(height: 22),
        Row(
          crossAxisAlignment: CrossAxisAlignment.baseline,
          textBaseline: TextBaseline.alphabetic,
          children: [
            Expanded(child: Text(todayStepsHeading(steps), style: TT.section)),
            Text(
              tr('~${store.sessionMinutes} dk', '~${store.sessionMinutes} min'),
              style: TT.small,
            ),
          ],
        ),
        const SizedBox(height: 12),
        for (var i = 0; i < steps.length; i++)
          _TimelineRow(
            step: steps[i],
            number: i + 1,
            done: done[i],
            current: i == current,
            last: i == steps.length - 1 && tomorrowSteps == 0,
            onTap: done[i] ? null : () => open(i),
          ),
        if (tomorrowSteps > 0) _TimelineRow.tomorrow(count: tomorrowSteps),
        const SizedBox(height: 16),
        BigButton(
          key: const Key('today_begin'),
          label: _todayAction(store, steps, done),
          icon: Ic.play,
          onPressed: current < 0 ? null : () => open(current),
        ),
      ],
    );
  }
}

/// One row of the timeline: a dot on a thin rail, then the step. The open
/// step sits in a soft card with a "Şimdi" pill; the others are plain text.
class _TimelineRow extends StatelessWidget {
  const _TimelineRow({
    required this.step,
    required this.number,
    required this.done,
    required this.current,
    required this.last,
    required this.onTap,
  }) : tomorrowCount = null;

  const _TimelineRow.tomorrow({required int count})
    : step = null,
      number = 0,
      done = false,
      current = false,
      last = true,
      onTap = null,
      tomorrowCount = count;

  final TodayStep? step;
  final int number;
  final bool done;
  final bool current;
  final bool last;
  final VoidCallback? onTap;
  final int? tomorrowCount;

  @override
  Widget build(BuildContext context) {
    final ghost = step == null;
    final title = ghost ? tr('Yarın', 'Tomorrow') : step!.title;
    final note = ghost
        ? tr(
            '$tomorrowCount adım · taslak plan',
            '$tomorrowCount steps · draft plan',
          )
        : step!.subtitle;
    final dot = Container(
      width: 22,
      height: 22,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        color: done ? TC.primary : TC.canvas,
        border: Border.all(
          color: done || current ? TC.primary : TC.pillLine,
          width: 2,
        ),
      ),
      child: done
          ? Icon(Ic.check, size: 13, color: TC.contrastOn(TC.primary))
          : current
          ? Center(
              child: Container(
                width: 8,
                height: 8,
                decoration: BoxDecoration(
                  color: TC.primary,
                  shape: BoxShape.circle,
                ),
              ),
            )
          : null,
    );
    final text = Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Expanded(
              child: Text(
                title,
                style: TextStyle(
                  color: done ? TC.heroMuted : TC.ink,
                  fontWeight: FontWeight.w700,
                  fontSize: 15,
                  height: 1.25,
                  decoration: done ? TextDecoration.lineThrough : null,
                  decorationColor: TC.heroMuted,
                ),
              ),
            ),
            if (current) ...[
              const SizedBox(width: 8),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                decoration: ShapeDecoration(
                  color: TC.primary,
                  shape: const StadiumBorder(),
                ),
                child: Text(
                  tr('Şimdi', 'Now'),
                  style: TextStyle(
                    color: TC.contrastOn(TC.primary),
                    fontSize: 11,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
            ],
          ],
        ),
        const SizedBox(height: 3),
        Text(
          note,
          style: TextStyle(
            color: done ? TC.teal : TC.heroMuted,
            fontSize: 12.5,
            fontWeight: done ? FontWeight.w700 : FontWeight.w500,
            height: 1.3,
          ),
        ),
      ],
    );
    return Semantics(
      button: onTap != null,
      selected: current,
      label: '$title. $note',
      excludeSemantics: true,
      // A screen reader activates the node itself: excludeSemantics drops
      // the inner tap (dogfood 2026-12-07).
      onTap: onTap,
      child: Opacity(
        opacity: ghost ? 0.5 : 1,
        child: IntrinsicHeight(
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              SizedBox(
                width: 22,
                child: Column(
                  children: [
                    Padding(
                      padding: EdgeInsets.only(top: current ? 14 : 2),
                      child: dot,
                    ),
                    if (!last)
                      Expanded(
                        child: Container(
                          width: 2,
                          margin: const EdgeInsets.symmetric(vertical: 4),
                          color: TC.line,
                        ),
                      ),
                  ],
                ),
              ),
              const SizedBox(width: 14),
              Expanded(
                child: Padding(
                  padding: const EdgeInsets.only(bottom: 14),
                  child: Material(
                    color: current ? TC.primarySoft : Colors.transparent,
                    borderRadius: BorderRadius.circular(18),
                    child: InkWell(
                      key: ghost
                          ? const Key('plan_road_tomorrow')
                          : Key('route_${step!.id}'),
                      borderRadius: BorderRadius.circular(18),
                      onTap: onTap == null
                          ? null
                          : () {
                              tapHaptic(context);
                              onTap!();
                            },
                      child: Padding(
                        padding: current
                            ? const EdgeInsets.fromLTRB(14, 12, 12, 12)
                            : const EdgeInsets.fromLTRB(2, 0, 4, 0),
                        child: text,
                      ),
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

/// Tomorrow: the weekday, the goal of the day and its draft steps.
class _PlanTomorrow extends StatelessWidget {
  const _PlanTomorrow({
    required this.weekday,
    required this.goal,
    required this.steps,
  });
  final String weekday;
  final String? goal;
  final List<String> steps;

  @override
  Widget build(BuildContext context) => Padding(
    key: const Key('plan_tomorrow'),
    padding: const EdgeInsets.symmetric(horizontal: 2),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          trCaps(tr('Yarın · $weekday', 'Tomorrow · $weekday')),
          style: TT.crumb,
        ),
        if (goal != null) ...[
          const SizedBox(height: 6),
          Text(goal!, style: TT.h3),
        ],
        const SizedBox(height: 10),
        for (final name in steps)
          Padding(
            padding: const EdgeInsets.symmetric(vertical: 7),
            child: Row(
              children: [
                Container(
                  width: 8,
                  height: 8,
                  decoration: BoxDecoration(
                    color: TC.pillLine,
                    shape: BoxShape.circle,
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(child: Text(name, style: TT.title)),
              ],
            ),
          ),
        const SizedBox(height: 6),
        Text(
          tr(
            'Taslak plan: ders bitirdikçe değişir.',
            'Draft plan: it changes as you finish lessons.',
          ),
          style: TT.small,
        ),
      ],
    ),
  );
}

/// Days of this week (Monday on) with practice.
int _daysThisWeek(TrainerStore store) {
  final now = store.now;
  final monday = DateTime(now.year, now.month, now.day - (now.weekday - 1));
  var days = 0;
  for (var i = 0; i < now.weekday; i++) {
    if (store.activeOn(DateTime(monday.year, monday.month, monday.day + i))) {
      days++;
    }
  }
  return days;
}

/// "Çalışma düzenin" as a plain list: streak and this week (once there is
/// practice), the 7-day plan, then the daily goal.
class _RoutineList extends StatelessWidget {
  const _RoutineList({required this.store});
  final TrainerStore store;

  @override
  Widget build(BuildContext context) {
    final active = store.activeDayCount > 0;
    final week = _daysThisWeek(store);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Semantics(
          header: true,
          child: Text(tr('Çalışma düzenin', 'Your routine'), style: TT.section),
        ),
        const SizedBox(height: 6),
        if (active) ...[
          _RoutineRow(
            key: const Key('streak_badge'),
            icon: Ic.flame,
            title: tr('Seri', 'Streak'),
            value: '${store.streak}',
            unit: tr('gün', store.streak == 1 ? 'day' : 'days'),
            semantics: tr(
              '${store.streak} günlük seri',
              '${store.streak}-day streak',
            ),
            onTap: () => Navigator.of(context).push(
              MaterialPageRoute<void>(builder: (_) => const StreakScreen()),
            ),
          ),
          _RoutineRow(
            key: const Key('week_chip'),
            icon: Ic.calendarCheck,
            title: tr('Bu hafta', 'This week'),
            value: '$week',
            unit: tr('gün', week == 1 ? 'day' : 'days'),
            semantics: tr(
              'Bu hafta $week gün çalıştın',
              week == 1
                  ? 'You practised 1 day this week'
                  : 'You practised $week days this week',
            ),
          ),
        ],
        _RoutineRow(
          key: const Key('week_plan_link'),
          icon: Ic.calendarDays,
          title: tr('7 günlük plan', '7-day plan'),
          semantics: tr('7 günlük planı gör', 'See the 7-day plan'),
          onTap: () => Navigator.of(context).push(
            MaterialPageRoute<void>(builder: (_) => const WeekPlanScreen()),
          ),
        ),
        if (active) ...[
          const SizedBox(height: 16),
          DailyGoalCard(store: store),
        ],
      ],
    );
  }
}

/// One plain row of the routine list: icon, name, a value and a chevron
/// when it opens something.
class _RoutineRow extends StatelessWidget {
  const _RoutineRow({
    super.key,
    required this.icon,
    required this.title,
    required this.semantics,
    this.value,
    this.unit,
    this.onTap,
  });
  final IconData icon;
  final String title;
  final String semantics;
  final String? value;
  final String? unit;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) => Semantics(
    button: onTap != null,
    label: semantics,
    excludeSemantics: true,
    // A screen reader activates the node itself: excludeSemantics drops
    // the inner tap (dogfood 2026-12-07).
    onTap: onTap,
    child: InkWell(
      borderRadius: BorderRadius.circular(12),
      onTap: onTap == null
          ? null
          : () {
              tapHaptic(context);
              onTap!();
            },
      child: Container(
        constraints: const BoxConstraints(minHeight: 56),
        decoration: BoxDecoration(
          border: Border(bottom: BorderSide(color: TC.line)),
        ),
        padding: const EdgeInsets.symmetric(vertical: 10),
        child: Row(
          children: [
            Icon(icon, size: 20, color: TC.ink),
            const SizedBox(width: 14),
            Expanded(child: Text(title, style: TT.title)),
            if (value != null) ...[
              Text(value!, style: TT.title.copyWith(color: TC.primary)),
              if (unit != null) ...[
                const SizedBox(width: 4),
                Text(unit!, style: TT.small),
              ],
            ],
            if (onTap != null) ...[
              const SizedBox(width: 6),
              Icon(Ic.chevronRight, size: 18, color: TC.muted),
            ],
          ],
        ),
      ),
    ),
  );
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
        hairline: false,
        radius: 20,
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
            label: Text(tr('${label(m)} · $m dk', '${label(m)} · $m min')),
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
