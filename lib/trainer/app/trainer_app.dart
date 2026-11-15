import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:path_provider/path_provider.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import '../../app/app_services.dart';
import '../../application/practice_reminder.dart';
import '../../application/research_log.dart';
import '../../domain/analytics/product_event.dart';
import '../../application/result_history.dart';
import '../../choir/app/choir_scope.dart';
import '../../choir/audio/audio_codec.dart';
import '../../choir/data/choir_store.dart';
import '../../choir/online/online_choir_controller.dart';
import '../../choir/online/supabase_choir_backend.dart';
import '../../choir/online/supabase_choir_remote.dart';
import '../../infrastructure/audio/orphan_audio_cleaner.dart';
import '../../infrastructure/notifications/flutter_practice_reminder_platform.dart';
import '../../infrastructure/storage/file_practice_preferences.dart';
import '../../infrastructure/storage/file_result_history.dart';
import '../audio/trainer_audio.dart';
import '../../domain/lang.dart';
import '../home/home_shell.dart';
import '../onboarding/onboarding_flow.dart';
import '../state/trainer_store.dart';
import 'launch_splash.dart';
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
    this.research,
    this.launchSplash,
  });

  /// The "Did you know?" launch screen. Defaults to on in the real app and
  /// off when a test injects its own store.
  final bool? launchSplash;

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

  @override
  State<TrainerApp> createState() => _TrainerAppState();
}

class _TrainerAppState extends State<TrainerApp> with WidgetsBindingObserver {
  late final TrainerStore _store =
      widget.store ?? TrainerStore(FileTrainerPersistence());
  late final TrainerAudio _audio = widget.audio ?? TrainerAudio();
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
    if (!_store.loaded) {
      _store.load().then((_) => _audio.timbre = _store.timbre);
    } else {
      _audio.timbre = _store.timbre;
    }
    if (!_choir.loaded) _choir.load();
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
    WidgetsBinding.instance.addObserver(this);
    _day = dayKey(_store.now);
    _language = _store.language;
    _store.addListener(_languageChanged);
    final sweep =
        widget.startupCleanup ??
        () async => _cleanup.value = await OrphanAudioCleaner(
          getTemporaryDirectory,
        ).run();
    sweep().catchError((Object _) {});
  }

  String? _language;
  VoidCallback? _unwatch;
  late bool _splash = widget.launchSplash ?? widget.store == null;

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

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    _store.removeListener(_languageChanged);
    _unwatch?.call();
    if (widget.research == null) _research.dispose();
    _audio.dispose();
    _cleanup.dispose();
    _choir.dispose();
    _mirror?.dispose();
    if (widget.online == null) _online?.dispose();
    super.dispose();
  }

  /// Leaving the app is when the plan is freshest: today's practice, due
  /// cards and choir work are known. Failures leave the old schedule.
  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed) {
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
    purgeTempAudio:
        widget.purgeTempAudio ??
        OrphanAudioCleaner(getTemporaryDirectory).purge,
    liveAudio: widget.liveAudio,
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
            builder: (context, child) => MediaQuery.withClampedTextScaling(
              maxScaleFactor: maxTextScale,
              child: child!,
            ),
            home: ListenableBuilder(
              listenable: _store,
              builder: (context, _) {
                if (_splash) {
                  return LaunchSplash(
                    onDone: () => setState(() => _splash = false),
                  );
                }
                if (!_store.loaded) {
                  // Same cream as the native launch screen: no white flash
                  // between the two.
                  return const Scaffold(
                    backgroundColor: TC.canvas,
                    body: Center(
                      child: TrainerBadge(
                        color: TC.primary,
                        icon: Ic.music2,
                        size: 84,
                      ),
                    ),
                  );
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

  Widget _withOnline(Widget app) =>
      _online == null ? app : OnlineChoirScope(controller: _online, child: app);
}
