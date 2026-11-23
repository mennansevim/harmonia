import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../app/theme/resonia_theme.dart';
import '../app/scope.dart';
import '../audio/ui_sounds.dart';
import '../domain/music.dart';
import '../domain/placement.dart';
import '../domain/trainers.dart';
import '../home/daily_route.dart';
import '../state/trainer_store.dart';
import '../ui/celebration.dart';
import '../ui/kit.dart';
import '../ui/motion.dart';
import '../ui/particle_intro.dart';
import '../../domain/lang.dart';
import '../ui/mascot_catalog.dart';
import '../../choir/online/online_choir_controller.dart';
import '../../choir/online/online_section.dart';

/// How the first run ends (PLACE-01).
enum ObExit { home, range, lesson, placement }

/// Vocalart's short first run (WIDE-01, UX-MOTION-01, PLACE-01): welcome →
/// name → goal → level → daily minutes → range, first session or placement. A guide orb talks the learner
/// through each step; letters, choices and steps answer with short notes.
/// The name is optional and stays on this device. The range hook is offered
/// after setup, but microphone permission remains behind its explicit Start
/// action. The reminder comes later, after the first practice. Choir membership
/// is a context next to the goal, not a goal of its own (ADR-035). The
/// current step is persisted so a killed app resumes there.
class OnboardingFlow extends StatefulWidget {
  const OnboardingFlow({super.key, required this.onFinished});

  /// Called when setup ends with what the learner chose to do next.
  final void Function(ObExit exit) onFinished;
  @override
  State<OnboardingFlow> createState() => _OnboardingFlowState();
}

enum Ob { welcome, name, goal, level, minutes, ready }

/// Where a run saved by an older build resumes. Earlier answers (role,
/// focus, range) are kept; only the position maps onto the shorter flow.
Ob resumeStep(String saved) => switch (saved) {
  'role' || 'mic' || 'part' || 'focus' => Ob.goal,
  'notation' || 'minutes' => Ob.minutes,
  'reminder' => Ob.ready,
  _ => Ob.values.asNameMap()[saved] ?? Ob.welcome,
};

class _OnboardingFlowState extends State<OnboardingFlow> {
  Ob _step = Ob.welcome;
  bool _forward = true;
  bool _ready = false;

  Map<String, Object?> get _answers => TrainerScope.of(context).store.answers;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_ready) return;
    _ready = true;
    final saved = _answers['obStep'];
    if (saved is String) _step = resumeStep(saved);
  }

  void _go(Ob next, {bool forward = true}) {
    final store = TrainerScope.of(context).store;
    store.answers['obStep'] = next.name;
    store.save();
    setState(() {
      _forward = forward;
      _step = next;
    });
  }

  void _next() {
    uiCue(context, UiCue.advance);
    _go(Ob.values[_step.index + 1]);
  }

  void _back() {
    if (_step.index == 0) return;
    uiCue(context, UiCue.back);
    _go(Ob.values[_step.index - 1], forward: false);
  }

  List<String> _list(String key) =>
      (_answers[key] as List?)?.whereType<String>().toList() ?? <String>[];

  void _pickGoal(PracticeGoal goal) {
    final store = TrainerScope.of(context).store;
    // Several goals may be chosen (GOAL-MULTI-01): a tap adds one at the
    // end or takes it out. The order is the weight; the first is the main.
    final goals = goalsFrom(store.answers);
    final adding = !goals.remove(goal);
    if (adding) goals.add(goal);
    uiFeedback(context, adding ? UiCue.select : UiCue.deselect);
    writeGoals(store.answers, goals, day: dayKey(store.now));
    // Rehearsal prep implies a choir; the box stays visible and can be
    // cleared.
    if (adding && goal == PracticeGoal.choir && !store.inChoir) {
      _setChoir(store, true);
    }
    store.save();
    setState(() {});
  }

  /// Choir context, independent of the goal: shows the Koro tab.
  void _setChoir(TrainerStore store, bool on) {
    uiFeedback(context, on ? UiCue.select : UiCue.deselect);
    // Legacy saves hold one string; normalise to a list first.
    final roles = store.roles.toList();
    if (on) {
      roles.add('singer');
    } else {
      roles.removeWhere((r) => r == 'singer' || r == 'conductor');
    }
    store.answers['role'] = roles;
    store.save();
    setState(() {});
  }

  void _pickLevel(ExperienceLevel level) {
    final store = TrainerScope.of(context).store;
    uiFeedback(
      context,
      store.answers['level'] == level.id ? UiCue.tap : UiCue.select,
    );
    store.answers['level'] = level.id;
    store.save();
    setState(() {});
  }

  void _finish(ObExit exit) {
    final store = TrainerScope.of(context).store;
    final goal = PracticeGoalInfo.fromId(store.answers['goal']);
    if (goal == null) {
      // A run resumed from an older build: its focus answer decides, as
      // before.
      final first = TrainerKind.values
          .where((k) => _list('focus').contains(k.id))
          .firstOrNull;
      store.lastTrainer ??= (first ?? TrainerKind.interval).id;
    } else if (goal.lesson != null) {
      // The goal's own lesson; a goal without a ready lesson gets none
      // rather than a silent interval fallback.
      store.lastTrainer ??= goal.lesson!.id;
      if (_list('focus').isEmpty) store.answers['focus'] = [goal.lesson!.id];
    }
    // The reminder is offered on Today after the first session (WIDE-01).
    if (!store.notifications) store.answers['reminderAsked'] = false;
    store.onboardingDone = true;
    store.setupDone = true;
    store.answers.remove('obStep');
    store.save();
    widget.onFinished(exit);
  }

  /// Question steps share a header that stays while their pages slide:
  /// back, progress and the bird asking the question (MASCOT-07).
  bool get _question => _step != Ob.welcome && _step != Ob.ready;

  /// What the bird says on each question step.
  String _guide(TrainerStore store) {
    final name = store.username.trim();
    return switch (_step) {
      Ob.name => tr(
        'Merhaba! Ben ses rehberin. Önce tanışalım.',
        'Hi! I\'m your voice guide. Let\'s meet first.',
      ),
      Ob.goal =>
        name.isEmpty
            ? tr(
                'Bugünkü çalışmanı hedefine göre kuracağım.',
                'I\'ll build today\'s session around your goal.',
              )
            : tr(
                'Tanıştığımıza sevindim, $name! Çalışmanı hedefine göre kuracağım.',
                'Nice to meet you, $name! I\'ll build your session around your goal.',
              ),
      Ob.level => tr(
        'Bildiklerini tekrar ettirmeyeyim; nereden başladığını söyle.',
        'I won\'t make you repeat what you know; tell me where you start.',
      ),
      _ => tr(
        'Az ama her gün, çok ama seyrekten iyidir. Sonra değiştirebilirsin.',
        'A little every day beats a lot now and then. You can change it later.',
      ),
    };
  }

  /// The bird's pose per step: it waves hello, gets to work on the plan,
  /// listens to where the learner is, and cheers the daily habit on.
  MascotState get _pose => switch (_step) {
    Ob.name => MascotState.welcome,
    Ob.goal => MascotState.lessonStart,
    Ob.level => MascotState.listening,
    _ => MascotState.encourage,
  };

  /// The learner's latest answer on this step: a change bumps the bird.
  Object? _reaction(TrainerStore store) => switch (_step) {
    Ob.goal => goalsFrom(store.answers).join(','),
    Ob.level => store.answers['level'],
    Ob.minutes => store.dailyMinutes,
    _ => null,
  };

  @override
  Widget build(BuildContext context) {
    final store = TrainerScope.of(context).store;
    return Scaffold(
      backgroundColor: TC.canvas,
      body: SafeArea(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            if (_question) ...[
              _ObHeader(step: _step, onBack: _back),
              Padding(
                padding: const EdgeInsets.fromLTRB(20, 18, 20, 0),
                child: Entrance(
                  child: MascotSpeaker(
                    key: const Key('ob_speaker'),
                    message: _guide(store),
                    state: _pose,
                    react: _reaction(store),
                  ),
                ),
              ),
            ],
            Expanded(
              child: StepSwitcher(
                forward: _forward,
                child: KeyedSubtree(key: ValueKey(_step), child: _page()),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _page() {
    final store = TrainerScope.of(context).store;
    return switch (_step) {
      Ob.welcome => _Welcome(
        onStart: () {
          // No notation question: Do Re Mi in Turkish, C D E in English.
          // Settings can change it.
          store.notation = Lang.en ? NoteNotation.letter : NoteNotation.solfege;
          _next();
        },
      ),
      Ob.name => _NameStep(
        initial: store.username,
        onDone: (name) {
          store.username = name;
          store.save();
          _next();
        },
      ),
      Ob.goal => _GoalStep(
        goals: goalsFrom(store.answers),
        inChoir: store.inChoir,
        onNext: _next,
        onGoal: _pickGoal,
        onChoir: (on) => _setChoir(store, on),
      ),
      Ob.level => _LevelStep(
        level: ExperienceLevelInfo.fromId(store.answers['level']),
        onNext: _next,
        onLevel: _pickLevel,
      ),
      Ob.minutes => _Frame(
        onNext: _next,
        title: tr(
          'Günde kaç dakika ayırabilirsin?',
          'How many minutes a day can you spare?',
        ),
        // No subtitle: the bird already says why a little daily is better.
        child: Wrap(
          spacing: 10,
          runSpacing: 10,
          children: [
            for (final (i, m) in dailyMinuteChoices.indexed)
              Entrance(
                index: i,
                child: Bump(
                  trigger: store.dailyMinutes == m,
                  child: ChoiceChip(
                    key: Key('minutes_$m'),
                    label: Text(tr('$m dk', '$m min')),
                    selected: store.dailyMinutes == m,
                    showCheckmark: false,
                    labelStyle: TextStyle(
                      fontWeight: FontWeight.w800,
                      fontSize: 16,
                      color: store.dailyMinutes == m ? TC.primary : TC.ink,
                    ),
                    selectedColor: TC.primarySoft,
                    backgroundColor: TC.card,
                    side: BorderSide(color: TC.line),
                    padding: const EdgeInsets.symmetric(
                      horizontal: 14,
                      vertical: 10,
                    ),
                    onSelected: (_) {
                      // More minutes, higher note.
                      uiFeedback(context, UiCue.note(2 + i * 2));
                      store.dailyMinutes = m;
                      store.save();
                      setState(() {});
                    },
                  ),
                ),
              ),
          ],
        ),
      ),
      Ob.ready => _Ready(
        onRange: () => _finish(ObExit.range),
        onBegin: () => _finish(ObExit.lesson),
        onLater: () => _finish(ObExit.home),
        onPlacement: () => _finish(ObExit.placement),
      ),
    };
  }
}

/// Back arrow and step progress above the question steps. It stays while
/// the pages slide; the segment for a step fills as the step arrives.
class _ObHeader extends StatelessWidget {
  const _ObHeader({required this.step, required this.onBack});
  final Ob step;
  final VoidCallback onBack;

  /// Steps between welcome and ready: name, goal, level and minutes.
  static const _count = 4;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.fromLTRB(16, 8, 16, 0),
    child: Row(
      children: [
        BackSquare(onTap: onBack),
        const SizedBox(width: 14),
        for (var i = 0; i < _count; i++)
          Expanded(
            child: Container(
              margin: const EdgeInsets.symmetric(horizontal: 2),
              height: 5,
              clipBehavior: Clip.antiAlias,
              decoration: BoxDecoration(
                color: TC.line,
                borderRadius: BorderRadius.circular(3),
              ),
              child: TweenAnimationBuilder<double>(
                tween: Tween(end: i < step.index ? 1 : 0),
                duration: ResoniaMotion.reduced(context)
                    ? Duration.zero
                    : Motion.step,
                curve: Motion.curve,
                builder: (context, v, _) => FractionallySizedBox(
                  alignment: Alignment.centerLeft,
                  widthFactor: v,
                  child: ColoredBox(color: TC.sun),
                ),
              ),
            ),
          ),
        const SizedBox(width: 10),
        Text('${step.index}/$_count', style: TT.small),
      ],
    ),
  );
}

/// Shared page of a question step: the question the bird asks, the body
/// that arrives in a stagger, and the continue button.
class _Frame extends StatelessWidget {
  const _Frame({
    required this.title,
    required this.child,
    this.subtitle,
    this.onNext,
    this.nextLabel,
  });
  final String title;
  final String? subtitle;
  final Widget child;
  final VoidCallback? onNext;
  final String? nextLabel;

  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    children: [
      Expanded(
        child: ListView(
          padding: const EdgeInsets.fromLTRB(20, 16, 20, 16),
          children: [
            // The bird's question: a large title under its line.
            Entrance(
              child: Text(
                title,
                style: TT.display.copyWith(fontSize: 30, height: 1.2),
              ),
            ),
            if (subtitle != null) ...[
              const SizedBox(height: 6),
              Entrance(index: 1, child: Text(subtitle!, style: TT.body)),
            ],
            const SizedBox(height: 22),
            child,
          ],
        ),
      ),
      Padding(
        padding: const EdgeInsets.fromLTRB(16, 4, 16, 16),
        child: BigButton(
          key: const Key('ob_continue'),
          label: nextLabel ?? tr('Devam', 'Continue'),
          onPressed: onNext,
        ),
      ),
    ],
  );
}

class _Welcome extends StatefulWidget {
  const _Welcome({required this.onStart});
  final VoidCallback onStart;
  @override
  State<_Welcome> createState() => _WelcomeState();
}

class _WelcomeState extends State<_Welcome> {
  // The welcome is silent (user decision 2026-11-20).

  /// INTRO-02: words → (Let's start) the dots fly into the logo → the
  /// sign-in choices rise under it.
  _WelcomeStage _stage = _WelcomeStage.words;

  /// Signed in just now: the icon cheers before the setup goes on.
  bool _cheering = false;

  /// Apple's sheet exists only on iPhone/iPad in this build.
  static bool get _appleAvailable =>
      defaultTargetPlatform == TargetPlatform.iOS;

  /// Opens the account sign-in (birth year, KVKK consent, then email code or
  /// Apple). Signed in on return: the bird cheers and setup goes on.
  Future<void> _signIn(SignInMethod method) async {
    final store = TrainerScope.of(context).store;
    await Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) => SignInScreen(
          method: method,
          onAppleName: (name) {
            // Only a name Apple shares and none typed before; the name step
            // still shows it and can change it.
            if (store.username.trim().isEmpty) {
              store.username = name;
              store.save();
            }
          },
        ),
      ),
    );
    if (!mounted) return;
    final online = OnlineChoirScope.maybeOf(context);
    if (online == null || !online.signedIn) return;
    setState(() => _cheering = true);
    await Future<void>.delayed(const Duration(milliseconds: 900));
    if (mounted) widget.onStart();
  }

  /// INTRO-02: one cloud of dots spells the words below in turn; after
  /// "Let's start" it flies into the app icon above the wordmark. No mascot.
  Widget _hero() => Semantics(
    header: true,
    label: 'Vocalart',
    excludeSemantics: true,
    child: ParticleIntro(
      key: const Key('ob_welcome_hero'),
      words: _words,
      toLogo: _stage != _WelcomeStage.words,
      cheering: _cheering,
      onRevealed: (_) {
        if (mounted && _stage == _WelcomeStage.logo) {
          setState(() => _stage = _WelcomeStage.login);
        }
      },
    ),
  );

  static List<String> get _words => Lang.en
      ? const [
          'Listen',
          'Feel',
          'Discover',
          'Hum',
          'Breathe',
          'Harmony',
          'Rhythm',
          'Melody',
          'Timbre',
          'Echo',
        ]
      : const [
          'Dinle',
          'Hisset',
          'Keşfet',
          'Mırıldan',
          'Nefes',
          'Armoni',
          'Ritim',
          'Melodi',
          'Tını',
          'Yankı',
        ];

  void _letsGo() {
    if (_stage != _WelcomeStage.words) return;
    uiFeedback(context, UiCue.select);
    setState(() => _stage = _WelcomeStage.logo);
  }

  /// LOGIN-01: no account backend in this build (or Google, not wired yet):
  /// say so instead of opening a sign-in that cannot finish.
  void _soon() {
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          content: Text(
            tr(
              'Hesapla giriş yakında. Şimdilik hesapsız başlayabilirsin.',
              'Sign-in is coming soon. You can start without an account.',
            ),
          ),
        ),
      );
  }

  /// LOGIN-01: the welcome is the sign-in page. Apple (iOS), Google and
  /// email, then starting without an account. Without a server every
  /// sign-in says "soon"; Google always does until it is wired.
  List<Widget> _loginActions(OnlineChoirController? online) => [
    if (_appleAvailable) ...[
      Entrance(
        index: 3,
        child: AppleSignInButton(
          key: const Key('ob_apple'),
          label: tr('Apple ile devam et', 'Continue with Apple'),
          onPressed: online == null ? _soon : () => _signIn(SignInMethod.apple),
        ),
      ),
      const SizedBox(height: 10),
    ],
    Entrance(
      index: 4,
      child: GoogleSignInButton(
        key: const Key('ob_google'),
        label: tr('Google ile devam et', 'Continue with Google'),
        onPressed: _soon,
      ),
    ),
    const SizedBox(height: 10),
    Entrance(
      index: 5,
      child: BigButton(
        key: const Key('ob_email'),
        label: tr('E-postayla devam et', 'Continue with email'),
        icon: Ic.mail,
        color: TC.card,
        onPressed: online == null ? _soon : () => _signIn(SignInMethod.email),
      ),
    ),
    const SizedBox(height: 14),
    Entrance(
      index: 6,
      child: Row(
        children: [
          Expanded(child: Divider(color: TC.line)),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 12),
            child: Text(tr('veya', 'or'), style: TT.small),
          ),
          Expanded(child: Divider(color: TC.line)),
        ],
      ),
    ),
    Entrance(
      index: 7,
      child: Center(
        child: TextLink(
          tr('Hesapsız başla', 'Start without an account'),
          key: const Key('get_started'),
          onTap: widget.onStart,
        ),
      ),
    ),
    Text(
      tr(
        'Pratik hesapsız da çalışır; koro ve Premium hesap ister.',
        'Practice works without an account; choir and Premium need one.',
      ),
      textAlign: TextAlign.center,
      style: TT.small,
    ),
  ];

  @override
  Widget build(BuildContext context) {
    final online = OnlineChoirScope.maybeOf(context);
    final signedIn = online?.signedIn ?? false;
    return FitOrScroll(
      child: Padding(
        padding: const EdgeInsets.fromLTRB(24, 8, 24, 16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            const Align(
              alignment: Alignment.centerRight,
              child: _LanguagePick(),
            ),
            // The words fill the screen; once the logo is up the sign-in
            // choices grow under it and the logo glides up with them.
            Expanded(child: _hero()),
            const SizedBox(height: 12),
            AnimatedSize(
              duration: const Duration(milliseconds: 420),
              curve: Curves.easeOutCubic,
              alignment: Alignment.bottomCenter,
              child: _panel(online, signedIn),
            ),
          ],
        ),
      ),
    );
  }

  Widget _panel(OnlineChoirController? online, bool signedIn) {
    if (_stage != _WelcomeStage.login) {
      // While the dots fly the button stays in place (faded), so the hero
      // keeps its size until the logo is up.
      return AnimatedOpacity(
        opacity: _stage == _WelcomeStage.words ? 1 : 0,
        duration: const Duration(milliseconds: 220),
        child: IgnorePointer(
          ignoring: _stage != _WelcomeStage.words,
          child: Entrance(
            index: 2,
            child: BigButton(
              key: const Key('ob_lets_go'),
              label: tr('Hadi başlayalım', "Let's get started"),
              color: TC.sun,
              chevron: true,
              onPressed: _letsGo,
            ),
          ),
        ),
      );
    }
    return Column(
      key: const Key('ob_login_panel'),
      crossAxisAlignment: CrossAxisAlignment.stretch,
      mainAxisSize: MainAxisSize.min,
      children: [
        Entrance(
          index: 2,
          child: Text(
            tr(
              'Kulağını ve sesini her gün geliştir',
              'Grow your ear and voice every day',
            ),
            textAlign: TextAlign.center,
            style: TT.title.copyWith(color: TC.body),
          ),
        ),
        const SizedBox(height: 20),
        ..._actions(online, signedIn),
      ],
    );
  }

  List<Widget> _actions(OnlineChoirController? online, bool signedIn) => [
    if (!signedIn)
      ..._loginActions(online)
    else ...[
      BigButton(
        key: const Key('get_started'),
        label: tr('Devam', 'Continue'),
        color: TC.sun,
        chevron: true,
        onPressed: _cheering ? null : widget.onStart,
      ),
      const SizedBox(height: 8),
      Text(
        tr('Hesabınla girildi', 'Signed in to your account'),
        textAlign: TextAlign.center,
        style: TT.small,
      ),
    ],
  ];
}

enum _WelcomeStage { words, logo, login }

/// Language at the very first screen: Türkçe or English. The choice is the
/// same setting as in Settings (null there means the device's language),
/// and the note naming chosen at "Get started" follows it.
class _LanguagePick extends StatelessWidget {
  const _LanguagePick();

  @override
  Widget build(BuildContext context) {
    final store = TrainerScope.of(context).store;
    final current = store.language ?? (Lang.en ? 'en' : 'tr');
    return Semantics(
      label: tr('Dil', 'Language'),
      container: true,
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          for (final (code, label) in const [
            ('tr', 'Türkçe'),
            ('en', 'English'),
          ])
            Padding(
              padding: const EdgeInsets.only(left: 6),
              child: ChoiceChip(
                key: Key('lang_$code'),
                label: Text(label),
                selected: current == code,
                showCheckmark: false,
                labelStyle: TextStyle(
                  fontWeight: FontWeight.w700,
                  color: current == code ? TC.primary : TC.ink,
                ),
                selectedColor: TC.primarySoft,
                backgroundColor: TC.card,
                side: BorderSide(color: TC.line),
                onSelected: (_) {
                  if (store.language == code) return;
                  uiFeedback(context, UiCue.select);
                  store.language = code;
                  store.save();
                },
              ),
            ),
        ],
      ),
    );
  }
}

/// Optional first name. Each letter becomes a note tile that pops in with
/// the next note of a pentatonic run, so typing a name plays a little tune.
class _NameStep extends StatefulWidget {
  const _NameStep({required this.initial, required this.onDone});
  final String initial;
  final ValueChanged<String> onDone;

  /// Longest stored name; longer input is cut at the field.
  static const maxLength = 24;

  @override
  State<_NameStep> createState() => _NameStepState();
}

class _NameStepState extends State<_NameStep> {
  late final TextEditingController _text = TextEditingController(
    text: widget.initial,
  );
  late int _letters = _count(widget.initial);

  static int _count(String s) =>
      s.characters.where((c) => c.trim().isNotEmpty).length;

  void _changed(String value) {
    final n = _count(value);
    if (n > _letters) uiCue(context, UiCue.note(n - 1));
    setState(() => _letters = n);
  }

  void _done() => widget.onDone(_text.text.trim());

  @override
  void dispose() {
    _text.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final empty = _text.text.trim().isEmpty;
    return _Frame(
      onNext: _done,
      nextLabel: empty ? tr('Şimdilik atla', 'Skip for now') : null,
      title: tr('Sana nasıl seslenelim?', 'What should we call you?'),
      subtitle: tr(
        'İstersen boş bırak. Adın yalnız bu cihazda kalır.',
        'You can leave it empty. Your name stays on this device.',
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Entrance(
            index: 2,
            child: TextField(
              key: const Key('ob_name'),
              controller: _text,
              autofocus: false,
              textCapitalization: TextCapitalization.words,
              textInputAction: TextInputAction.done,
              autocorrect: false,
              enableSuggestions: false,
              inputFormatters: [
                LengthLimitingTextInputFormatter(_NameStep.maxLength),
              ],
              style: TT.title.copyWith(fontSize: 18),
              decoration: InputDecoration(
                labelText: tr('Adın', 'First name'),
                filled: true,
                fillColor: TC.card,
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(14),
                  borderSide: BorderSide(color: TC.line),
                ),
                enabledBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(14),
                  borderSide: BorderSide(color: TC.line),
                ),
                focusedBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(14),
                  borderSide: BorderSide(color: TC.primary, width: 2),
                ),
              ),
              onChanged: _changed,
              onSubmitted: (_) => _done(),
            ),
          ),
          const SizedBox(height: 18),
          LetterTiles(text: _text.text),
        ],
      ),
    );
  }
}

class _GoalStep extends StatelessWidget {
  const _GoalStep({
    required this.goals,
    required this.inChoir,
    required this.onNext,
    required this.onGoal,
    required this.onChoir,
  });

  /// Chosen goals in the order they were picked; the first is the main one.
  final List<PracticeGoal> goals;
  final bool inChoir;
  final VoidCallback onNext;
  final ValueChanged<PracticeGoal> onGoal;
  final ValueChanged<bool> onChoir;

  /// "Main goal" / "2nd goal" for a chosen goal; null when not chosen.
  String? _rank(PracticeGoal g) {
    final i = goals.indexOf(g);
    if (i < 0) return null;
    return i == 0
        ? tr('Ana hedef', 'Main goal')
        : tr('${i + 1}. hedef', 'Goal ${i + 1}');
  }

  static IconData _icon(PracticeGoal g) => switch (g) {
    PracticeGoal.beginner => Ic.sprout,
    PracticeGoal.ear => Ic.ear,
    PracticeGoal.voice => Ic.mic,
    PracticeGoal.choir => Ic.users,
    PracticeGoal.stage => Ic.speech,
    PracticeGoal.exam => Ic.graduationCap,
  };

  @override
  Widget build(BuildContext context) => _Frame(
    onNext: goals.isEmpty ? null : onNext,
    title: tr('Ne için çalışıyorsun?', 'What are you practising for?'),
    subtitle: tr(
      'Birden fazla seçebilirsin. İlk seçtiğin ana hedef olur ve günlerin '
          'çoğu ona ayrılır. Ayarlar\'dan değiştirebilirsin.',
      'You can pick more than one. The first you pick is your main goal and '
          'gets most of your days. You can change it in Settings.',
    ),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        for (final (i, g) in practiceGoalChoices.indexed)
          Padding(
            padding: const EdgeInsets.only(bottom: 10),
            child: Entrance(
              index: 2 + i,
              child: Bump(
                trigger: goals.contains(g),
                child: AppCard(
                  lift: false,
                  key: Key('goal_${g.id}'),
                  padding: const EdgeInsets.symmetric(
                    horizontal: 14,
                    vertical: 12,
                  ),
                  border: goals.contains(g) ? TC.primary : null,
                  color: goals.contains(g) ? TC.primarySoft : TC.card,
                  onTap: () => onGoal(g),
                  // Merged into the card's node, so screen readers say
                  // which goals are chosen and which one is the main.
                  child: Semantics(
                    checked: goals.contains(g),
                    hint: _rank(g),
                    child: Row(
                      children: [
                        Icon(_icon(g), color: TC.primary),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(g.title, style: TT.title),
                              const SizedBox(height: 2),
                              Text(g.subtitle, style: TT.small),
                            ],
                          ),
                        ),
                        AnimatedSwitcher(
                          duration: const Duration(milliseconds: 220),
                          transitionBuilder: (child, anim) => ScaleTransition(
                            scale: CurvedAnimation(
                              parent: anim,
                              curve: Motion.spring,
                            ),
                            child: child,
                          ),
                          child: goals.contains(g)
                              ? _RankBadge(
                                  key: ValueKey(goals.indexOf(g)),
                                  index: goals.indexOf(g),
                                )
                              : Icon(
                                  Ic.square,
                                  key: ValueKey(-1),
                                  color: TC.faint,
                                ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
          ),
        const SizedBox(height: 6),
        Entrance(
          index: 2 + PracticeGoal.values.length,
          child: AppCard(
            lift: false,
            key: const Key('ob_choir'),
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
            onTap: () => onChoir(!inChoir),
            child: Semantics(
              checked: inChoir,
              child: Row(
                children: [
                  Icon(
                    inChoir ? Ic.squareCheck : Ic.square,
                    color: inChoir ? TC.primary : TC.faint,
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          tr(
                            'Bir korodayım ya da koro yönetiyorum',
                            'I sing in or lead a choir',
                          ),
                          style: TT.title,
                        ),
                        const SizedBox(height: 2),
                        Text(
                          tr(
                            'Koro ödevleri için ayrı bir sekme açılır',
                            'A separate tab opens for choir assignments',
                          ),
                          style: TT.small,
                        ),
                      ],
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

/// A chosen goal's place in the order: "Ana" for the main one, then 2, 3…
class _RankBadge extends StatelessWidget {
  const _RankBadge({super.key, required this.index});
  final int index;

  @override
  Widget build(BuildContext context) => Container(
    constraints: const BoxConstraints(minWidth: 26),
    padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
    decoration: BoxDecoration(
      color: TC.sun,
      borderRadius: BorderRadius.circular(999),
    ),
    child: Text(
      index == 0 ? tr('Ana', 'Main') : '${index + 1}',
      textAlign: TextAlign.center,
      style: TT.small.copyWith(color: TC.onSun, fontWeight: FontWeight.w700),
    ),
  );
}

/// Where the learner starts (PLACE-01). Separate from the goal; it only
/// decides whether a placement test is offered.
class _LevelStep extends StatelessWidget {
  const _LevelStep({
    required this.level,
    required this.onNext,
    required this.onLevel,
  });
  final ExperienceLevel? level;
  final VoidCallback onNext;
  final ValueChanged<ExperienceLevel> onLevel;

  static IconData _icon(ExperienceLevel l) => switch (l) {
    ExperienceLevel.beginner => Ic.sprout,
    ExperienceLevel.some => Ic.music2,
    ExperienceLevel.experienced => Ic.graduationCap,
  };

  @override
  Widget build(BuildContext context) => _Frame(
    onNext: level == null ? null : onNext,
    title: tr('Müzikte neredesin?', 'Where are you in music?'),
    subtitle: tr(
      'Biliyorsan kısa bir testle ileri atlarsın. Ayarlar\'dan '
          'değiştirebilirsin.',
      'If you know some already, a short test moves you ahead. You can '
          'change it in Settings.',
    ),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        for (final (i, l) in ExperienceLevel.values.indexed)
          Padding(
            padding: const EdgeInsets.only(bottom: 10),
            child: Entrance(
              index: 2 + i,
              child: Bump(
                trigger: l == level,
                child: AppCard(
                  lift: false,
                  key: Key('level_${l.id}'),
                  padding: const EdgeInsets.symmetric(
                    horizontal: 14,
                    vertical: 12,
                  ),
                  border: l == level ? TC.primary : null,
                  color: l == level ? TC.primarySoft : TC.card,
                  onTap: () => onLevel(l),
                  child: Semantics(
                    selected: l == level,
                    inMutuallyExclusiveGroup: true,
                    child: Row(
                      children: [
                        Icon(_icon(l), color: TC.primary),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(l.title, style: TT.title),
                              const SizedBox(height: 2),
                              Text(l.subtitle, style: TT.small),
                            ],
                          ),
                        ),
                        Icon(
                          l == level ? Ic.circleDot : Ic.circle,
                          color: l == level ? TC.primary : TC.faint,
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
          ),
      ],
    ),
  );
}

class _Ready extends StatefulWidget {
  const _Ready({
    required this.onRange,
    required this.onBegin,
    required this.onLater,
    required this.onPlacement,
  });
  final VoidCallback onRange;
  final VoidCallback onBegin;
  final VoidCallback onLater;
  final VoidCallback onPlacement;
  @override
  State<_Ready> createState() => _ReadyState();
}

class _ReadyState extends State<_Ready> {
  bool _cheered = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_cheered) return;
    _cheered = true;
    // Setup really finished here: the one celebration of the first run.
    uiCue(context, UiCue.success);
  }

  @override
  Widget build(BuildContext context) {
    final store = TrainerScope.of(context).store;
    final name = store.username.trim();
    final route = store.route;
    final goal = route.goal;
    final focus =
        (store.answers['focus'] as List?)?.whereType<String>().toList() ??
        const <String>[];
    final trainer = goal != null
        ? goal.lesson
        : TrainerKind.values.where((k) => focus.contains(k.id)).firstOrNull ??
              TrainerKind.interval;
    final level = ExperienceLevelInfo.fromId(store.answers['level']);
    final placement = trainer != null && (level?.offersPlacement ?? false);
    final rows = [
      if (goal != null)
        (
          Ic.target,
          route.goals.length > 1
              ? tr('Hedefler', 'Goals')
              : tr('Hedef', 'Goal'),
          [for (final g in route.goals) g.title].join(' · '),
        ),
      if (level != null) (Ic.signal, tr('Seviye', 'Level'), level.title),
      if (route.breath)
        (
          Ic.wind,
          tr('İlk adım', 'First step'),
          tr(
            'Nefes rehberi · ${route.breathSeconds ~/ 60} dk, mikrofonsuz',
            'Breath guide · ${route.breathSeconds ~/ 60} min, no microphone',
          ),
        ),
      if (trainer != null)
        (trainerIcon(trainer), tr('Ders', 'Lesson'), trainer.title),
      if (route.echoStep != null)
        (
          Ic.repeat,
          tr('Tekrar', 'Echo'),
          tr(
            'Melodi yankısı ile alkışla ritim dönüşümlü; taslak ölçüm',
            'Melody echo and clap the rhythm in turn; draft measurement',
          ),
        ),
      if (route.voiceStep)
        (
          Ic.audioLines,
          tr('Ses', 'Voice'),
          tr(
            'Rotanın sonunda isteğe bağlı bir ses adımı',
            'An optional voice step at the end of the route',
          ),
        ),
      (
        Ic.timer,
        tr('Günlük', 'Daily'),
        tr('${store.dailyMinutes} dakika', '${store.dailyMinutes} minutes'),
      ),
      if (store.inChoir)
        (
          Ic.users,
          tr('Koro', 'Choir'),
          tr(
            'Ödevlerin Koro sekmesinde',
            'Your assignments are in the Choir tab',
          ),
        ),
    ];
    final pending = goal?.pendingContent;
    return Stack(
      children: [
        FitOrScroll(
          child: Padding(
            padding: const EdgeInsets.fromLTRB(20, 24, 20, 16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                // MASCOT-07: the bird that asked the questions hands over
                // the plan, large and centred.
                if (mascotEnabled(context)) ...[
                  const Center(
                    child: PopIn(
                      child: MascotView(
                        MascotState.progress,
                        key: Key('ob_ready_bird'),
                        size: 112,
                        badge: true,
                      ),
                    ),
                  ),
                  const SizedBox(height: 10),
                ],
                Row(
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.center,
                        children: [
                          Entrance(
                            index: 1,
                            child: Text(
                              name.isEmpty
                                  ? tr('HAZIR', 'READY')
                                  : trCaps(
                                      tr(
                                        'Hazırsın, $name!',
                                        'You\'re all set, $name!',
                                      ),
                                    ),
                              key: const Key('ob_ready_caps'),
                              textAlign: TextAlign.center,
                              style: TT.caps,
                            ),
                          ),
                          const SizedBox(height: 4),
                          Entrance(
                            index: 2,
                            child: Text(
                              tr('Planın kuruldu', 'Your plan is ready'),
                              textAlign: TextAlign.center,
                              style: TT.serifTitle,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 18),
                AppCard(
                  child: Column(
                    children: [
                      for (final (i, (icon, label, value)) in rows.indexed)
                        Entrance(
                          index: 3 + i,
                          child: Padding(
                            padding: const EdgeInsets.symmetric(vertical: 8),
                            child: Row(
                              children: [
                                Icon(icon, color: TC.primary),
                                const SizedBox(width: 12),
                                SizedBox(
                                  width: 70,
                                  child: Text(label, style: TT.small),
                                ),
                                Expanded(child: Text(value, style: TT.title)),
                              ],
                            ),
                          ),
                        ),
                    ],
                  ),
                ),
                if (pending != null) ...[
                  const SizedBox(height: 10),
                  Text(pending, key: const Key('ob_pending'), style: TT.small),
                ],
                const SizedBox(height: 10),
                Text(
                  tr(
                    'Mikrofon izni yalnız sesli bir adımı açınca istenir.',
                    'Microphone access is asked only when you open a voice step.',
                  ),
                  style: TT.small,
                ),
                const SizedBox(height: 16),
                const Spacer(),
                BigButton(
                  key: const Key('ob_range'),
                  label: tr('Ses aralığını bul', 'Find your vocal range'),
                  icon: Ic.mic,
                  onPressed: widget.onRange,
                ),
                if (placement)
                  Center(
                    child: TextLink(
                      level == ExperienceLevel.experienced
                          ? tr('Seviyemi bul', 'Find my level')
                          : tr(
                              'Önce kısa seviye testi',
                              'Take a short placement first',
                            ),
                      key: const Key('ob_placement'),
                      onTap: widget.onPlacement,
                    ),
                  ),
                Center(
                  child: TextLink(
                    tr('İlk çalışmaya başla', 'Start the first session'),
                    key: const Key('today_session_begin'),
                    onTap: widget.onBegin,
                  ),
                ),
                Center(
                  child: TextLink(
                    tr('Ana sayfaya git', 'Go to home'),
                    onTap: widget.onLater,
                  ),
                ),
              ],
            ),
          ),
        ),
        // Decorative burst over the plan; ignores touches.
        const Positioned.fill(
          child: IgnorePointer(
            child: Celebration(tier: CelebrationTier.lesson, seed: 5),
          ),
        ),
      ],
    );
  }
}
