// CONSENT-01 screens: the age step before the e-mail code, the under-13
// block, a minor's parent e-mail and status refresh, and the choir gate.
import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:resonia/application/account_consent_controller.dart';
import 'package:resonia/choir/online/choir_backend.dart';
import 'package:resonia/choir/online/consent_screens.dart';
import 'package:resonia/choir/online/online_choir_controller.dart';
import 'package:resonia/choir/online/online_join.dart';
import 'package:resonia/choir/online/online_section.dart';
import 'package:resonia/domain/account_consent.dart';
import 'package:resonia/domain/lang.dart';
import 'package:resonia/trainer/ui/kit.dart';

import 'support/fake_choir_backend.dart';
import 'support/fake_consent_backend.dart';

void main() {
  final year = DateTime.now().toUtc().year;
  late FakeChoirServer server;
  late FakeChoirBackend backend;
  late FakeConsentBackend consentServer;

  setUp(() {
    Lang.use('tr');
    server = FakeChoirServer();
    backend = FakeChoirBackend(server);
    consentServer = FakeConsentBackend();
  });

  Future<AccountConsentController> open(
    WidgetTester tester,
    Widget home,
  ) async {
    tester.view.physicalSize = const Size(1200, 2600);
    tester.view.devicePixelRatio = 2;
    addTearDown(tester.view.reset);
    final online = OnlineChoirController(backend)..start();
    addTearDown(online.dispose);
    final consent = AccountConsentController(
      consentServer,
      userId: () => backend.userId,
      userChanges: backend.userChanges,
    )..start();
    addTearDown(consent.dispose);
    await tester.pumpWidget(
      OnlineChoirScope(
        controller: online,
        child: AccountConsentScope(
          controller: consent,
          child: MaterialApp(
            theme: trainerTheme(),
            locale: const Locale('tr'),
            supportedLocales: const [Locale('en'), Locale('tr')],
            localizationsDelegates: GlobalMaterialLocalizations.delegates,
            home: Scaffold(
              body: Builder(
                builder: (context) => Center(
                  child: TextButton(
                    key: const Key('go'),
                    onPressed: () => Navigator.of(
                      context,
                    ).push(MaterialPageRoute<void>(builder: (_) => home)),
                    child: const Text('go'),
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
    await tester.tap(find.byKey(const Key('go')));
    await tester.pumpAndSettle();
    return consent;
  }

  Future<void> tap(WidgetTester tester, Finder f) async {
    await tester.ensureVisible(f);
    await tester.pumpAndSettle();
    await tester.tap(f);
    await tester.pumpAndSettle();
  }

  Future<void> pickYear(WidgetTester tester, int y) async {
    await tap(tester, find.byKey(Key('birth_year_$y')));
    await tap(tester, find.byKey(const Key('birth_year_continue')));
  }

  Future<void> emailCode(WidgetTester tester) async {
    await tester.enterText(
      find.byKey(const Key('sign_in_email')),
      'genc@ornek.org',
    );
    await tester.pump();
    await tap(tester, find.byKey(const Key('sign_in_consent')));
    await tap(tester, find.byKey(const Key('sign_in_send')));
    await tester.enterText(find.byKey(const Key('sign_in_code')), '123456');
    await tester.pump();
    await tap(tester, find.byKey(const Key('sign_in_verify')));
  }

  testWidgets('12 years old: kind block, no e-mail, no change-year button', (
    tester,
  ) async {
    await open(tester, const SignInScreen());
    expect(find.byKey(const Key('sign_in_email')), findsNothing);

    await pickYear(tester, year - 12);

    expect(find.byKey(const Key('under_age_block')), findsOneWidget);
    expect(find.textContaining('hesapsız pratik serbest'), findsOneWidget);
    expect(find.byKey(const Key('birth_year_picker')), findsNothing);
    expect(server.sentCodes, isEmpty);
    expect(consentServer.declared, isEmpty);

    // Coming back in this run still shows the block, not the question.
    await tap(tester, find.byKey(const Key('under_age_back')));
    await tap(tester, find.byKey(const Key('go')));
    expect(find.byKey(const Key('under_age_block')), findsOneWidget);
  });

  testWidgets('18: year, e-mail code, signed in and back, nothing more', (
    tester,
  ) async {
    await open(tester, const SignInScreen());
    await pickYear(tester, year - 18);
    await emailCode(tester);

    expect(backend.userId, isNotNull);
    expect(consentServer.declared, [year - 18]);
    expect(find.byKey(const Key('go')), findsOneWidget);
    expect(find.byType(ParentConsentScreen), findsNothing);
  });

  testWidgets('13: the parent step follows sign-in; pending → confirmed', (
    tester,
  ) async {
    final consent = await open(tester, const SignInScreen());
    await pickYear(tester, year - 13);
    await emailCode(tester);

    expect(consentServer.declared, [year - 13]);
    expect(find.byType(ParentConsentScreen), findsOneWidget);
    expect(consent.gate, ConsentGate.needsParent);

    await tester.enterText(
      find.byKey(const Key('consent_parent_email')),
      'veli@ornek.org',
    );
    await tester.pump();
    await tap(tester, find.byKey(const Key('consent_send')));

    expect(consentServer.sends.single.$1, 'veli@ornek.org');
    expect(find.byKey(const Key('consent_pending')), findsOneWidget);
    expect(find.textContaining('v***@o***.org'), findsOneWidget);
    expect(find.textContaining('sn sonra yeniden gönder'), findsOneWidget);

    consentServer.confirm();
    await tap(tester, find.byKey(const Key('consent_refresh')));
    expect(find.byKey(const Key('consent_confirmed')), findsOneWidget);
    expect(consent.gate, ConsentGate.allowed);
    // Let the resend countdown run out.
    await tester.pump(const Duration(seconds: 61));
    await tester.pumpAndSettle();
  });

  testWidgets('17: send errors are shown in words; 429 counts down', (
    tester,
  ) async {
    await open(tester, const SignInScreen());
    await pickYear(tester, year - 17);
    await emailCode(tester);

    consentServer.sendError = const ConsentException(
      'parent_email_same_as_account',
    );
    await tester.enterText(
      find.byKey(const Key('consent_parent_email')),
      'genc@ornek.org',
    );
    await tester.pump();
    await tap(tester, find.byKey(const Key('consent_send')));
    expect(
      find.text(consentErrorText('parent_email_same_as_account', tr)),
      findsOneWidget,
    );

    consentServer.sendError = const ConsentException(
      'rate_limited',
      retryAfterSeconds: 30,
    );
    await tap(tester, find.byKey(const Key('consent_send')));
    expect(find.textContaining('30 sn'), findsWidgets);
    final send = tester.widget<BigButton>(
      find.byKey(const Key('consent_send')),
    );
    expect(send.onPressed, isNull);
    await tester.pump(const Duration(seconds: 31));
    await tester.pumpAndSettle();
  });

  testWidgets('an older account without a year: asked at the gate, '
      '16 goes on to the parent step', (tester) async {
    server.sentCodes['eski@ornek.org'] = '123456';
    await backend.verifyEmailCode('eski@ornek.org', '123456');
    await open(
      tester,
      const Scaffold(body: SingleChildScrollView(child: OnlineChoirSection())),
    );
    expect(find.text('Doğum yılını gir'), findsOneWidget);

    await tap(tester, find.byKey(const Key('online_join')));
    expect(find.byType(BirthYearScreen), findsOneWidget);
    await pickYear(tester, year - 16);

    expect(consentServer.declared, [year - 16]);
    expect(find.byType(ParentConsentScreen), findsOneWidget);
  });

  testWidgets('an older account declaring under 13 is signed out, never '
      'deleted', (tester) async {
    server.sentCodes['kucuk@ornek.org'] = '123456';
    await backend.verifyEmailCode('kucuk@ornek.org', '123456');
    await open(tester, const BirthYearScreen());

    await pickYear(tester, year - 11);

    expect(consentServer.declared, isEmpty);
    expect(backend.userId, isNull);
    // A mis-tapped year must not wipe the account (and a choir with it).
    expect(server.deletedAccounts, isEmpty);
    expect(find.byKey(const Key('under_age_block')), findsOneWidget);
  });

  testWidgets('choir join is gated for a minor waiting for a parent', (
    tester,
  ) async {
    consentServer.current = FakeConsentBackend.minor(sent: true);
    server.sentCodes['genc@ornek.org'] = '123456';
    await backend.verifyEmailCode('genc@ornek.org', '123456');
    await open(
      tester,
      const Scaffold(body: SingleChildScrollView(child: OnlineChoirSection())),
    );

    expect(find.byKey(const Key('consent_gate')), findsOneWidget);
    await tap(tester, find.byKey(const Key('online_join')));

    expect(find.byType(JoinChoirScreen), findsNothing);
    expect(find.byType(ParentConsentScreen), findsOneWidget);
    expect(find.byKey(const Key('consent_pending')), findsOneWidget);
  });

  testWidgets('choir join opens for an adult', (tester) async {
    consentServer.current = const AccountConsent(
      status: ConsentStatus.notRequired,
      ageBand: AgeBand.adult,
    );
    server.sentCodes['a@ornek.org'] = '123456';
    await backend.verifyEmailCode('a@ornek.org', '123456');
    await open(
      tester,
      const Scaffold(body: SingleChildScrollView(child: OnlineChoirSection())),
    );

    expect(find.byKey(const Key('consent_gate')), findsNothing);
    await tap(tester, find.byKey(const Key('online_join')));
    expect(find.byType(JoinChoirScreen), findsOneWidget);
  });

  testWidgets('a server refusal still reads as a consent message', (
    tester,
  ) async {
    await open(tester, const Scaffold(body: SizedBox(key: Key('here'))));
    final context = tester.element(find.byKey(const Key('here')));
    final ok = await runOnline(
      context,
      () async =>
          throw ChoirBackendException.fromMessage('parental_consent_required'),
    );
    await tester.pump();
    expect(ok, isFalse);
    expect(find.textContaining('velinin onayı'), findsOneWidget);
    await tester.pump(const Duration(seconds: 5));
    await tester.pumpAndSettle();
  });
}
