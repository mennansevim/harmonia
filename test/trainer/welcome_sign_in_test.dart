// AUTH-01: the first screen asks for an account (Apple on iOS, Google in
// the browser and email code everywhere) with the mascot as hero, and still lets practice start
// without one. Sign-in reuses the CONSENT-01 age gate and KVKK consent.
import 'dart:io';
import 'dart:ui' as ui;

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:resonia/application/account_consent_controller.dart';
import 'package:resonia/application/practice_preferences.dart';
import 'package:resonia/application/practice_reminder.dart';
import 'package:resonia/application/result_history.dart';
import 'package:resonia/choir/data/choir_store.dart';
import 'package:resonia/choir/online/choir_backend.dart';
import 'package:resonia/choir/online/online_choir_controller.dart';
import 'package:resonia/domain/lang.dart';
import 'package:resonia/infrastructure/audio/orphan_audio_cleaner.dart';
import 'package:resonia/trainer/app/trainer_app.dart';
import 'package:resonia/trainer/audio/trainer_audio.dart';
import 'package:resonia/trainer/state/trainer_store.dart';

import '../choir/support/fake_choir_backend.dart';
import '../choir/support/fake_consent_backend.dart';
import '../support/tour_fonts.dart';
import 'trainer_app_test.dart'
    show memoryStore, passWelcomeWords, settle, tapKey;

/// Opt-in pictures of the welcome: `--dart-define=TOUR_DIR=<absolute dir>`.
const _dir = String.fromEnvironment('TOUR_DIR');

void main() {
  final year = DateTime.now().toUtc().year;

  setUp(() {
    Lang.use('tr');
    final binding = TestWidgetsFlutterBinding.ensureInitialized();
    binding.platformDispatcher.views.first.physicalSize = const Size(
      1170,
      2532,
    );
    binding.platformDispatcher.views.first.devicePixelRatio = 3;
    binding.platformDispatcher.localesTestValue = const [Locale('tr', 'TR')];
  });

  Widget appWith(
    TrainerStore store, {
    OnlineChoirController? online,
    AccountConsentController? consent,
  }) => TrainerApp(
    store: store,
    online: online,
    consent: consent,
    audio: TrainerAudio.silent(),
    reminders: PracticeReminderCoordinator(
      preferences: InMemoryPracticePreferences(),
      platform: UnavailablePracticeReminderPlatform(),
    ),
    history: InMemoryResultHistory(),
    choir: ChoirStore(
      persistence: MemoryChoirPersistence(),
      mediaRoot: () async => Directory.systemTemp,
    ),
    purgeTempAudio: () async => const OrphanCleanupReport(),
    liveAudio: false,
    startupCleanup: () async {},
  );

  Future<(TrainerStore, FakeChoirBackend)> open(
    WidgetTester tester, {
    bool server = true,
  }) async {
    final store = memoryStore();
    await store.load();
    final backend = FakeChoirBackend(FakeChoirServer());
    OnlineChoirController? online;
    AccountConsentController? consent;
    if (server) {
      online = OnlineChoirController(backend)..start();
      addTearDown(online.dispose);
      consent = AccountConsentController(
        FakeConsentBackend(),
        userId: () => backend.userId,
        userChanges: backend.userChanges,
      )..start();
      addTearDown(consent.dispose);
    }
    await tester.pumpWidget(appWith(store, online: online, consent: consent));
    await settle(tester);
    await passWelcomeWords(tester);
    return (store, backend);
  }

  // LOGIN-01: the welcome is the sign-in page even without a server; the
  // sign-ins say "soon" until the backend is wired, starting still works.
  testWidgets('without a server the login page shows, sign-ins say soon', (
    tester,
  ) async {
    debugDefaultTargetPlatformOverride = TargetPlatform.iOS;
    try {
      final (store, _) = await open(tester, server: false);
      expect(find.byKey(const Key('ob_welcome_hero')), findsOneWidget);
      expect(find.bySemanticsLabel('Vocalart'), findsOneWidget);
      expect(find.byKey(const Key('ob_apple')), findsOneWidget);
      expect(find.byKey(const Key('ob_google')), findsOneWidget);
      expect(find.byKey(const Key('ob_email')), findsOneWidget);
      expect(find.text('Hesapsız başla'), findsOneWidget);

      await tapKey(tester, 'ob_email');
      expect(find.textContaining('Hesapla giriş yakında'), findsOneWidget);
      expect(find.byKey(const Key('sign_in_consent')), findsNothing);

      await tapKey(tester, 'get_started');
      expect(find.byKey(const Key('ob_listen_play')), findsOneWidget);
      expect(store.answers['obStep'], 'listen');
    } finally {
      debugDefaultTargetPlatformOverride = null;
    }
  });

  testWidgets('Google opens the browser after the age step and consent, '
      'the return link signs in and setup goes on', (tester) async {
    final (store, backend) = await open(tester);
    await tapKey(tester, 'ob_google');
    // CONSENT-01: the age comes before any account is opened.
    expect(find.byKey(const Key('sign_in_google')), findsNothing);
    await tapKey(tester, 'birth_year_${year - 30}');
    await tapKey(tester, 'birth_year_continue');

    // No browser without the KVKK consent.
    await tapKey(tester, 'sign_in_google');
    expect(backend.googleCalls, 0);
    await tapKey(tester, 'sign_in_consent');
    await tapKey(tester, 'sign_in_google');
    expect(backend.googleCalls, 1);
    // The browser is open: still signed out, the page says to finish there.
    expect(backend.userId, isNull);
    expect(find.textContaining('Girişi tarayıcıda tamamla'), findsOneWidget);

    // The return link reopens the app with a session.
    backend.finishGoogle('ada@gmail.com');
    await settle(tester, 400);
    expect(backend.userId, 'google:ada@gmail.com');
    expect(find.byKey(const Key('ob_welcome_hero')), findsOneWidget);
    await settle(tester, 1500);
    expect(find.byKey(const Key('sign_in_google')), findsNothing);
    expect(find.byKey(const Key('ob_listen_play')), findsOneWidget);
    expect(store.username, isEmpty);
  });

  testWidgets('Google in-app sheet signs in and setup goes on', (tester) async {
    final (_, backend) = await open(tester);
    backend.googleAnswer = GoogleSignInOutcome.signedIn;
    await tapKey(tester, 'ob_google');
    await tapKey(tester, 'birth_year_${year - 30}');
    await tapKey(tester, 'birth_year_continue');
    await tapKey(tester, 'sign_in_consent');
    await tapKey(tester, 'sign_in_google', settleMs: 400);
    expect(backend.googleCalls, 1);
    expect(backend.userId, 'google:ada@gmail.com');
    await settle(tester, 1500);
    expect(find.byKey(const Key('ob_listen_play')), findsOneWidget);
  });

  testWidgets('closing the Google sheet signs no one in and stays put', (
    tester,
  ) async {
    final (_, backend) = await open(tester);
    backend.googleAnswer = GoogleSignInOutcome.canceled;
    await tapKey(tester, 'ob_google');
    await tapKey(tester, 'birth_year_${year - 30}');
    await tapKey(tester, 'birth_year_continue');
    await tapKey(tester, 'sign_in_consent');
    await tapKey(tester, 'sign_in_google');
    expect(backend.googleCalls, 1);
    expect(backend.userId, isNull);
    expect(find.byKey(const Key('sign_in_google')), findsOneWidget);
    expect(find.textContaining('Girişi tarayıcıda tamamla'), findsNothing);
    expect(find.textContaining('açılamadı'), findsNothing);
  });

  testWidgets('Google: no browser says so and stays put', (tester) async {
    final (_, backend) = await open(tester);
    backend.googleAnswer = GoogleSignInOutcome.notOpened;
    await tapKey(tester, 'ob_google');
    await tapKey(tester, 'birth_year_${year - 30}');
    await tapKey(tester, 'birth_year_continue');
    await tapKey(tester, 'sign_in_consent');
    await tapKey(tester, 'sign_in_google');
    expect(backend.googleCalls, 1);
    expect(find.textContaining('Google girişi açılamadı'), findsOneWidget);
    expect(find.byKey(const Key('sign_in_google')), findsOneWidget);
    expect(backend.userId, isNull);
  });

  testWidgets('Android: email sign-in, no Apple, skipping still works', (
    tester,
  ) async {
    debugDefaultTargetPlatformOverride = TargetPlatform.android;
    try {
      final (store, _) = await open(tester);
      expect(find.byKey(const Key('ob_email')), findsOneWidget);
      expect(find.byKey(const Key('ob_apple')), findsNothing);
      expect(find.text('Hesapsız başla'), findsOneWidget);

      await tapKey(tester, 'get_started');
      expect(find.byKey(const Key('ob_listen_play')), findsOneWidget);
      expect(store.answers['obStep'], 'listen');
    } finally {
      debugDefaultTargetPlatformOverride = null;
    }
  });

  testWidgets('iOS: Apple after the age step and consent, then setup goes on', (
    tester,
  ) async {
    debugDefaultTargetPlatformOverride = TargetPlatform.iOS;
    try {
      final (store, backend) = await open(tester);
      await tapKey(tester, 'ob_apple');
      // CONSENT-01: the age comes before any account is opened.
      expect(find.byKey(const Key('sign_in_apple')), findsNothing);
      await tapKey(tester, 'birth_year_${year - 30}');
      await tapKey(tester, 'birth_year_continue');

      // No Apple sheet without the KVKK consent.
      await tapKey(tester, 'sign_in_apple');
      expect(backend.appleCalls, 0);
      await tapKey(tester, 'sign_in_consent');
      await tapKey(tester, 'sign_in_apple', settleMs: 400);
      expect(backend.appleCalls, 1);
      expect(backend.userId, isNotNull);
      // The name Apple shared fills the name step; the bird cheers first.
      expect(store.username, 'Ada');
      expect(find.byKey(const Key('ob_welcome_hero')), findsOneWidget);
      await settle(tester, 1500);
      expect(find.byKey(const Key('ob_listen_play')), findsOneWidget);
    } finally {
      debugDefaultTargetPlatformOverride = null;
    }
  });

  testWidgets('closing the Apple sheet signs no one in and stays put', (
    tester,
  ) async {
    debugDefaultTargetPlatformOverride = TargetPlatform.iOS;
    try {
      final (store, backend) = await open(tester);
      backend.appleAnswer = null;
      await tapKey(tester, 'ob_apple');
      await tapKey(tester, 'birth_year_${year - 30}');
      await tapKey(tester, 'birth_year_continue');
      await tapKey(tester, 'sign_in_consent');
      await tapKey(tester, 'sign_in_apple');
      expect(backend.appleCalls, 1);
      expect(backend.userId, isNull);
      expect(find.byKey(const Key('sign_in_apple')), findsOneWidget);
      expect(store.username, isEmpty);
    } finally {
      debugDefaultTargetPlatformOverride = null;
    }
  });

  testWidgets('welcome pictures', skip: _dir.isEmpty, (tester) async {
    await tester.runAsync(loadTourFonts);
    for (final (name, platform, server) in [
      ('welcome_ios', TargetPlatform.iOS, true),
      ('welcome_android', TargetPlatform.android, true),
      ('welcome_offline', TargetPlatform.iOS, false),
    ]) {
      debugDefaultTargetPlatformOverride = platform;
      final boundary = GlobalKey();
      final store = memoryStore();
      await store.load();
      final backend = FakeChoirBackend(FakeChoirServer());
      final online = server ? (OnlineChoirController(backend)..start()) : null;
      await tester.pumpWidget(
        RepaintBoundary(
          key: boundary,
          child: appWith(store, online: online),
        ),
      );
      for (var i = 0; i < 20; i++) {
        await tester.pump(const Duration(milliseconds: 100));
        await tester.runAsync(
          () => Future<void>.delayed(const Duration(milliseconds: 20)),
        );
      }
      final render =
          boundary.currentContext!.findRenderObject()! as RenderRepaintBoundary;
      await tester.runAsync(() async {
        final image = await render.toImage(pixelRatio: 1.5);
        final png = await image.toByteData(format: ui.ImageByteFormat.png);
        File('$_dir/$name.png').writeAsBytesSync(png!.buffer.asUint8List());
      });
      await tester.pumpWidget(const SizedBox());
      online?.dispose();
      debugDefaultTargetPlatformOverride = null;
    }
  });
}
