import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:path_provider/path_provider.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import '../../app/app_services.dart';
import '../../application/account_consent_controller.dart';
import '../../application/coach_service.dart';
import '../../application/practice_reminder.dart';
import '../../application/premium_entitlement.dart';
import '../../application/research_log.dart';
import '../../domain/account_consent.dart' show ConsentGate;
import '../../domain/analytics/product_event.dart';
import '../../application/result_history.dart';
import '../../choir/app/choir_scope.dart';
import '../../choir/audio/audio_codec.dart';
import '../../choir/data/choir_store.dart';
import '../../choir/online/online_choir_controller.dart';
import '../../choir/online/supabase_choir_backend.dart';
import '../../choir/online/supabase_choir_remote.dart';
import '../../infrastructure/account/supabase_consent_backend.dart';
import '../../infrastructure/audio/platform_audio_session.dart';
import '../../infrastructure/crash/crash_reporting.dart';
import '../../application/ranking/ranking_backend.dart'
    show rankingsServerEnabled;
import '../../application/ranking/ranking_controller.dart';
import '../../infrastructure/ranking/supabase_duel_backend.dart';
import '../../infrastructure/ranking/supabase_ranking_backend.dart';
import '../../infrastructure/storage/file_ranking_persistence.dart';
import '../ranking/ranking_scope.dart';
import '../../infrastructure/audio/orphan_audio_cleaner.dart';
import '../../infrastructure/coach/http_coach_gateway.dart';
import '../../infrastructure/notifications/flutter_practice_reminder_platform.dart';
import '../../infrastructure/purchases/purchase_service.dart'
    show storePlatformSupported;
import '../../infrastructure/storage/file_practice_preferences.dart';
import '../../infrastructure/storage/file_kept_takes.dart';
import '../../infrastructure/storage/file_result_history.dart';
import '../../infrastructure/storage/file_review_pilot_log.dart';
import '../../infrastructure/storage/review_pilot_mobile_directory.dart';
import '../domain/kept_takes.dart';
import '../audio/trainer_audio.dart';
import '../../domain/lang.dart';
import '../home/home_shell.dart';
import '../onboarding/onboarding_flow.dart';
import '../state/trainer_store.dart';
import 'reminder_context.dart';
import '../ui/kit.dart';
import 'scope.dart';
import 'store_recovery_screen.dart';

/// Ear-trainer app root: loading → onboarding → tabbed home.
/// Largest system text scale the trainer honours.
const maxTextScale = 2.0;

class TrainerApp extends StatefulWidget {
  const TrainerApp({
    super.key,
    this.store,
    this.audio,
    this.reminders,
    this.history,
    this.liveAudio = true,
    this.startupCleanup,
    this.purgeTempAudio,
    this.choir,
    this.online,
    this.premium,
    this.consent,
    this.research,
    this.coach,
    this.keptTakes,
  });

  /// Device-only store of kept melody-echo takes (P3).
  final KeptTakeStore? keptTakes;
  final TrainerStore? store;
  final TrainerAudio? audio;
  final PracticeReminderCoordinator? reminders;
  final ResultHistoryRepository? history;
  final bool liveAudio;
  final Future<void> Function()? startupCleanup;
  final Future<OrphanCleanupReport> Function()? purgeTempAudio;
  final ChoirStore? choir;

  /// The opt-in research log; a test without one gets a throwaway log.
  final ResearchLog? research;

  /// The online choir (ADR-041). Built from [OnlineConfig] when the app runs
  /// with a server address; null keeps the choir on the device only.
  final OnlineChoirController? online;

  /// Server-verified Premium (PAY-03). Built like [online] on iOS/Android
  /// when the app has a server; null keeps Premium off and unsold.
  final PremiumEntitlement? premium;

  /// Account age and parental consent (CONSENT-01); built with [online].
  final AccountConsentController? consent;

  /// AI progress explanation (F4); built with [online]. Tests inject one.
  final CoachService? coach;

  @override
  State<TrainerApp> createState() => _TrainerAppState();
}

class _TrainerAppState extends State<TrainerApp> with WidgetsBindingObserver {
  // Local QA builds only; ordinary debug and all delivery builds stay off.
  late final FileReviewPilotLog? _reviewPilot =
      kDebugMode &&
          !kIsWeb &&
          const bool.fromEnvironment('REVIEW_PILOT_DEVICE_QA') &&
          widget.store == null &&
          (defaultTargetPlatform == TargetPlatform.iOS ||
              defaultTargetPlatform == TargetPlatform.android)
      ? FileReviewPilotLog(resolveReviewPilotMobileDirectory)
      : null;
  late final TrainerStore _store =
      widget.store ??
      TrainerStore(
        FileTrainerPersistence(),
        reviewPilot: _reviewPilot,
        reportSaveError: (error, stack) =>
            unawaited(CrashReporting.capture(error, stack)),
      );
  late final TrainerAudio _audio = widget.audio ?? TrainerAudio();

  /// Kept takes live on the device only; without live audio (tests,
  /// previews) there is no file store unless one is given.
  late final KeptTakeStore? _keptTakes =
      widget.keptTakes ?? (widget.liveAudio ? FileKeptTakeStore() : null);

  late final ResultHistoryRepository _history =
      widget.history ?? FileResultHistory();
  late final PracticeReminderCoordinator _reminders =
      widget.reminders ??
      PracticeReminderCoordinator(
        preferences: FilePracticePreferences(),
        platform: FlutterPracticeReminderPlatform(),
      );
  // A test that injects its own trainer store gets a throwaway choir store.
  late final ChoirStore _choir =
      widget.choir ??
            ChoirStore(
              persistence: widget.store == null
                  ? FileChoirPersistence()
                  : MemoryChoirPersistence(),
              mediaRoot: widget.store == null
                  ? getApplicationSupportDirectory
                  : getTemporaryDirectory,
            )
        ..codec = widget.store == null ? const PlatformAudioCodec() : null;
  // Only the real app (no injected store) talks to the configured server.
  late final OnlineChoirController? _online =
      widget.online ??
      (widget.store == null && OnlineConfig.enabled
          ? OnlineChoirController(
              SupabaseChoirBackend(Supabase.instance.client),
            )
          : null);
  late final AccountConsentController? _consent =
      widget.consent ??
      (widget.store == null && OnlineConfig.enabled
          ? AccountConsentController(
              SupabaseConsentBackend(Supabase.instance.client),
              userId: () => Supabase.instance.client.auth.currentUser?.id,
              userChanges: Supabase.instance.client.auth.onAuthStateChange.map(
                (s) => s.session?.user.id,
              ),
            )
          : null);
  // Personal bests always (on the device); the shared boards only with a
  // configured server, and only for an account the consent gate allows.
  late final RankingController _ranking = RankingController(
    persistence: widget.store == null
        ? FileRankingPersistence()
        : MemoryRankingPersistence(),
    backend:
        widget.store == null && OnlineConfig.enabled && rankingsServerEnabled
        ? SupabaseRankingBackend(Supabase.instance.client)
        : null,
    duels:
        widget.store == null &&
            OnlineConfig.enabled &&
            rankingsServerEnabled &&
            duelServerEnabled
        ? SupabaseDuelBackend(Supabase.instance.client)
        : null,
    canUseAccount: () => _consent?.gate == ConsentGate.allowed,
    weeklyXp: () {
      final now = _store.now;
      final today = DateTime(now.year, now.month, now.day);
      return (
        monday: today.subtract(Duration(days: today.weekday - 1)),
        xp: _store.weeklyXp(),
      );
    },
  );
  late final PremiumEntitlement? _premium =
      widget.premium ??
      (widget.store == null && OnlineConfig.enabled && storePlatformSupported
          ? PremiumEntitlement.supabase(Supabase.instance.client)
          : null);
  late final CoachService? _coach =
      widget.coach ??
      (widget.store == null && OnlineConfig.enabled
          ? CoachService(
              gateway: GatedCoachGateway(
                HttpCoachGateway(
                  functionsUrl: Uri.parse('${OnlineConfig.url}/functions/v1'),
                  apiKey: OnlineConfig.key,
                  accessToken: () async =>
                      Supabase.instance.client.auth.currentSession?.accessToken,
                ),
                // Only a settled adult account or a minor with a parent's
                // confirmation; signed out never asks.
                allowed: () => _consent?.gate == ConsentGate.allowed,
              ),
            )
          : null);
  late final ResearchLog _research =
      widget.research ??
      ResearchLog(
        widget.store == null
            ? FileResearchPersistence()
            : MemoryResearchPersistence(),
      );
  OnlineMirrorSync? _mirror;
  final _navigator = GlobalKey<NavigatorState>();
  final _cleanup = ValueNotifier<OrphanCleanupReport?>(null);

  @override
  void initState() {
    super.initState();
    final storeReady = _store.loaded ? Future<void>.value() : _store.load();
    storeReady.then((_) => _audio.timbre = _store.timbre);
    // PKG-01: earlier results of exactly a package step's exercise count
    // once (a save from before packages). A history that cannot be read is
    // skipped and tried again on the next start.
    storeReady.then((_) async {
      try {
        final entries = await _history.load();
        if (mounted && _store.loaded) _store.importPackageHistory(entries);
      } catch (_) {}
    });
    if (!_choir.loaded) _choir.load();
    _ranking.load();
    void watch() => _research.observe(_store);
    _store.addListener(watch);
    _unwatch = () => _store.removeListener(watch);
    (_research.loaded ? Future<void>.value() : _research.load()).then((_) {
      _research.record(ProductEventName.appOpened);
    });
    if (_online != null) {
      if (widget.online == null) {
        _choir.remote = SupabaseChoirRemote(
          Supabase.instance.client,
          functionsUrl: '${OnlineConfig.url}/functions/v1',
          apiKey: OnlineConfig.key,
        );
      }
      _mirror = OnlineMirrorSync(_choir, _online);
      _online.start();
    }
    _consent?.start();
    if (_premium != null) {
      _store.attachPremium(_premium);
      _premium.start();
      final consent = _consent;
      if (consent != null) {
        _premium.onConsentRequired = consent.refresh;
        _consentBlocked = _blocks(consent.gate);
        consent.addListener(_consentChanged);
      }
    }
    WidgetsBinding.instance.addObserver(this);
    _day = dayKey(_store.now);
    _language = _store.language;
    _store.addListener(_languageChanged);
    _dark = _store.darkMode;
    TC.use(_dark ? TrainerBrightness.dark : TrainerBrightness.light);
    _store.addListener(_appearanceChanged);
    final sweep =
        widget.startupCleanup ??
        () async => _cleanup.value = await OrphanAudioCleaner(
          getTemporaryDirectory,
        ).run();
    sweep().catchError((Object _) {});
  }

  String? _language;
  VoidCallback? _unwatch;

  /// Local day the screens were last built for.
  late String _day;

  /// Rebuilds the app only when the Settings language changes.
  void _languageChanged() {
    if (_store.language == _language) return;
    // WidgetsApp keeps its cached device locale when `locale` returns to
    // null without calling localeResolutionCallback, so set the wording here.
    final device = WidgetsBinding.instance.platformDispatcher.locales;
    final code =
        _store.language ?? (device.isEmpty ? 'en' : device.first.languageCode);
    Lang.use(code);
    setState(() => _language = _store.language);
  }

  late bool _dark;

  /// Switches the palette when the Settings appearance changes (DESIGN-22).
  /// Tokens are read during build and paint, and many subtrees are const, so
  /// a root setState is not enough: every element is rebuilt and every
  /// render object repainted, in place, keeping routes and state.
  void _appearanceChanged() {
    if (_store.darkMode == _dark) return;
    _dark = _store.darkMode;
    TC.use(_dark ? TrainerBrightness.dark : TrainerBrightness.light);
    if (!mounted) return;
    setState(() {});
    void rebuild(Element e) {
      e.markNeedsBuild();
      e.visitChildren(rebuild);
    }

    (context as Element).visitChildren(rebuild);
    void repaint(RenderObject r) {
      r.markNeedsPaint();
      r.visitChildren(repaint);
    }

    final root = context.findRenderObject();
    if (root != null) repaint(root);
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    _store.removeListener(_languageChanged);
    _store.removeListener(_appearanceChanged);
    _unwatch?.call();
    if (widget.research == null) _research.dispose();
    _audio.dispose();
    _cleanup.dispose();
    _choir.dispose();
    _mirror?.dispose();
    if (widget.online == null) _online?.dispose();
    _consent?.removeListener(_consentChanged);
    _premium?.onConsentRequired = null;
    _store.attachPremium(null);
    if (widget.premium == null) _premium?.dispose();
    if (widget.consent == null) _consent?.dispose();
    super.dispose();
  }

  /// Leaving the app is when the plan is freshest: today's practice, due
  /// cards and choir work are known. Failures leave the old schedule.
  /// Whether the last consent gate seen held account actions back.
  bool _consentBlocked = false;

  static bool _blocks(ConsentGate gate) =>
      gate == ConsentGate.needsBirthYear || gate == ConsentGate.needsParent;

  /// A gate that held a purchase back opened (birth year declared, parent
  /// confirmed): bind what the store account owns (CONSENT-01).
  void _consentChanged() {
    final gate = _consent!.gate;
    if (_consentBlocked && gate == ConsentGate.allowed) {
      unawaited(_premium?.consentAllowed());
    }
    if (gate != ConsentGate.unknown) _consentBlocked = _blocks(gate);
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed) {
      // A parent may have confirmed while the app was in the background.
      _consent?.refresh();
      // Left open overnight: today's steps, the streak and due cards read
      // the clock, and nothing else tells them the day changed.
      final today = dayKey(_store.now);
      if (today != _day) {
        _day = today;
        _store.clockMoved();
      }
      return;
    }
    // A failed load has nothing trustworthy to plan from.
    if (state != AppLifecycleState.paused ||
        !_store.loaded ||
        _store.loadFailed) {
      return;
    }
    replanReminders(
      _store,
      _reminders,
      choir: _choir,
    ).catchError((Object _) {});
  }

  void _onboardingFinished(ObExit exit) {
    _research.onboardingFinished(_store);
    if (exit == ObExit.home) return;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final nav = _navigator.currentState;
      if (nav == null) return;
      if (exit == ObExit.placement) {
        beginPlacement(_store, nav);
      } else {
        beginTodayRoute(_store, nav);
      }
    });
  }

  @override
  Widget build(BuildContext context) => TrainerScope(
    store: _store,
    audio: _audio,
    reminders: _reminders,
    history: _history,
    research: _research,
    reviewPilot: _reviewPilot,
    purgeTempAudio:
        widget.purgeTempAudio ??
        OrphanAudioCleaner(getTemporaryDirectory).purge,
    coach: _coach,
    keptTakes: _keptTakes,
    liveAudio: widget.liveAudio,
    audioSession: PlatformAudioSession.instance,
    child: AppServices(
      history: _history,
      cleanup: _cleanup,
      child: ChoirScope.live(
        store: _choir,
        child: _withOnline(
          MaterialApp(
            title: 'Vocalart',
            debugShowCheckedModeBanner: false,
            navigatorKey: _navigator,
            theme: trainerTheme(),
            themeMode: ThemeMode.light,
            // Settings can pin a language; otherwise Turkish on a Turkish
            // device, English everywhere else.
            locale: _language == null ? null : Locale(_language!),
            supportedLocales: [for (final c in Lang.supported) Locale(c)],
            localizationsDelegates: GlobalMaterialLocalizations.delegates,
            localeResolutionCallback: (locale, _) {
              final code = locale?.languageCode ?? 'en';
              final shown = Lang.supported.contains(code) ? code : 'en';
              Lang.use(shown);
              return Locale(shown);
            },
            // Layouts are audited up to 2x; iOS accessibility sizes reach about
            // 3x, which splits words mid-syllable.
            // Status bar glyphs follow the palette: light on dark.
            builder: (context, child) => AnnotatedRegion<SystemUiOverlayStyle>(
              value: trainerStatusBar(),
              child: MediaQuery.withClampedTextScaling(
                maxScaleFactor: maxTextScale,
                child: child!,
              ),
            ),
            home: ListenableBuilder(
              listenable: _store,
              builder: (context, _) {
                if (!_store.loaded) {
                  // Same plain canvas as the native launch screen (no mascot):
                  // the welcome's word intro is the first thing drawn.
                  return Scaffold(backgroundColor: TC.canvas);
                }
                if (_store.loadFailed) {
                  return StoreRecoveryScreen(
                    store: _store,
                    onLoaded: () => _audio.timbre = _store.timbre,
                  );
                }
                if (!_store.onboardingDone) {
                  return OnboardingFlow(onFinished: _onboardingFinished);
                }
                return const HomeShell();
              },
            ),
          ),
        ),
      ),
    ),
  );

  Widget _withOnline(Widget app) {
    final premium = _premium;
    final consent = _consent;
    final ranked = RankingScope(controller: _ranking, child: app);
    final withConsent = consent == null
        ? ranked
        : AccountConsentScope(controller: consent, child: ranked);
    final withPremium = premium == null
        ? withConsent
        : PremiumScope(entitlement: premium, child: withConsent);
    return _online == null
        ? withPremium
        : OnlineChoirScope(controller: _online, child: withPremium);
  }
}
