// CONSENT-01 client state: age bands, the in-memory consent, cooldowns and
// the error labels, all against an in-memory server.
import 'dart:async';

import 'package:flutter_test/flutter_test.dart';
import 'package:resonia/application/account_consent_controller.dart';
import 'package:resonia/domain/account_consent.dart';
import 'package:resonia/infrastructure/account/supabase_consent_backend.dart';

import '../choir/support/fake_consent_backend.dart';

String _tr(String tr, String en) => tr;

void main() {
  final year = DateTime.now().toUtc().year;
  late FakeConsentBackend server;
  late String? user;
  late StreamController<String?> changes;
  late DateTime now;

  AccountConsentController make() {
    final c = AccountConsentController(
      server,
      userId: () => user,
      userChanges: changes.stream,
      clock: () => now,
    );
    addTearDown(c.dispose);
    return c;
  }

  Future<void> signIn(String id) async {
    user = id;
    changes.add(id);
    await pumpEventQueue();
  }

  setUp(() {
    server = FakeConsentBackend();
    user = null;
    changes = StreamController<String?>.broadcast();
    now = DateTime.now();
  });

  group('age bands at the current year', () {
    test('12 / 13 / 17 / 18', () {
      expect(ageBandFor(year - 12, year), AgeBand.underMinimum);
      expect(ageBandFor(year - 13, year), AgeBand.minor);
      expect(ageBandFor(year - 17, year), AgeBand.minor);
      expect(ageBandFor(year - 18, year), AgeBand.adult);
    });
  });

  test('server answer is parsed', () {
    final c = AccountConsent.fromJson({
      'ageBand': 'minor',
      'birthYear': year - 15,
      'status': 'pending',
      'consentRequired': true,
      'parentEmailMasked': 'v***@g***.com',
      'expiresAt': '2026-11-23T10:00:00Z',
      'lastSentAt': null,
    });
    expect(c.ageBand, AgeBand.minor);
    expect(c.status, ConsentStatus.pending);
    expect(c.allowsAccountActions, isFalse);
    expect(c.expiresAt, DateTime.utc(2026, 11, 23, 10));
    expect(
      AccountConsent.fromJson({'status': 'not_required'}).allowsAccountActions,
      isTrue,
    );
    expect(AccountConsent.fromJson(null).status, ConsentStatus.undeclared);
  });

  test('under 13 before sign-in: blocked, nothing kept or sent', () {
    final c = make()..start();

    expect(c.rememberBirthYear(year - 12), AgeBand.underMinimum);
    expect(c.underAgeBlocked, isTrue);
    expect(c.pendingBirthYear, isNull);
    expect(server.declared, isEmpty);
  });

  test('under 13 after sign-in is refused locally', () async {
    final c = make()..start();
    await signIn('u1');

    await expectLater(
      c.declareBirthYear(year - 10),
      throwsA(isA<ConsentException>()),
    );
    expect(server.declared, isEmpty);
    expect(c.underAgeBlocked, isTrue);
  });

  test('a year chosen before sign-in is declared right after', () async {
    final c = make()..start();
    c.rememberBirthYear(year - 18);
    expect(c.gate, ConsentGate.signedOut);

    await signIn('u1');

    expect(server.declared, [year - 18]);
    expect(c.gate, ConsentGate.allowed);
    expect(c.pendingBirthYear, isNull);
  });

  test('an older account without a year must declare one', () async {
    final c = make()..start();
    await signIn('u1');
    expect(c.gate, ConsentGate.needsBirthYear);
  });

  test(
    'minor: pending until the parent confirms, then refresh opens',
    () async {
      final c = make()..start();
      c.rememberBirthYear(year - 17);
      await signIn('u1');
      expect(c.gate, ConsentGate.needsParent);

      await c.sendParentEmail(' veli@ornek.org ', name: ' ');
      expect(server.sends, [('veli@ornek.org', null)]);
      expect(c.consent!.parentEmailMasked, 'v***@o***.org');
      expect(c.consent!.linkLive(now.toUtc()), isTrue);
      expect(c.resendWaitSeconds, 60);

      now = now.add(const Duration(seconds: 61));
      expect(c.resendWaitSeconds, 0);

      server.confirm();
      expect(c.gate, ConsentGate.needsParent);
      await c.refresh();
      expect(c.gate, ConsentGate.allowed);
    },
  );

  test('429 keeps the server cooldown for the countdown', () async {
    server.current = FakeConsentBackend.minor();
    final c = make()..start();
    await signIn('u1');
    server.sendError = const ConsentException(
      'rate_limited',
      retryAfterSeconds: 42,
    );

    await expectLater(
      c.sendParentEmail('veli@ornek.org'),
      throwsA(isA<ConsentException>()),
    );
    expect(c.resendWaitSeconds, 42);
  });

  test('sign-out drops the consent; the next user starts fresh', () async {
    server.current = FakeConsentBackend.minor(sent: true);
    final c = make()..start();
    await signIn('u1');
    expect(c.consent, isNotNull);

    user = null;
    changes.add(null);
    await pumpEventQueue();
    expect(c.consent, isNull);
    expect(c.gate, ConsentGate.signedOut);
  });

  test('an answer for a previous user is dropped', () async {
    final gate = Completer<void>();
    final slow = _SlowBackend(server, gate);
    final c = AccountConsentController(
      slow,
      userId: () => user,
      userChanges: changes.stream,
    );
    addTearDown(c.dispose);
    c.start();
    await signIn('u1');
    user = null;
    changes.add(null);
    await pumpEventQueue();
    gate.complete();
    await pumpEventQueue();
    expect(c.consent, isNull);
  });

  test(
    'a new account starts its own refresh while the old one waits',
    () async {
      final backend = _ControlledBackend();
      final c = AccountConsentController(
        backend,
        userId: () => user,
        userChanges: changes.stream,
        clock: () => now,
      );
      addTearDown(c.dispose);
      c.start();

      await signIn('u1');
      expect(backend.fetches, hasLength(1));

      user = 'u2';
      changes.add('u2');
      await pumpEventQueue();
      expect(backend.fetches, hasLength(2));

      backend.fetches.last.complete(
        AccountConsent(
          status: ConsentStatus.notRequired,
          ageBand: AgeBand.adult,
          birthYear: year - 20,
        ),
      );
      await pumpEventQueue();
      expect(c.gate, ConsentGate.allowed);

      backend.fetches.first.complete(FakeConsentBackend.minor());
      await pumpEventQueue();
      expect(c.gate, ConsentGate.allowed);
      expect(c.consent!.ageBand, AgeBand.adult);
    },
  );

  test('a parent e-mail reply cannot cross an account switch', () async {
    final backend = _ControlledBackend();
    final c = AccountConsentController(
      backend,
      userId: () => user,
      userChanges: changes.stream,
      clock: () => now,
    );
    addTearDown(c.dispose);
    c.start();

    await signIn('u1');
    backend.fetches.single.complete(FakeConsentBackend.minor());
    await pumpEventQueue();

    final sending = c.sendParentEmail('veli@ornek.org');
    expect(backend.parentRequests, hasLength(1));

    user = 'u2';
    changes.add('u2');
    await pumpEventQueue();
    backend.fetches.last.complete(
      AccountConsent(
        status: ConsentStatus.notRequired,
        ageBand: AgeBand.adult,
        birthYear: year - 20,
      ),
    );
    await pumpEventQueue();

    backend.parentRequests.single.complete(
      ParentConsentSent(
        parentEmailMasked: 'v***@o***.org',
        expiresAt: now.toUtc().add(const Duration(days: 7)),
      ),
    );
    await sending;

    expect(c.gate, ConsentGate.allowed);
    expect(c.consent!.parentEmailMasked, isNull);
    expect(c.resendWaitSeconds, 0);
  });

  group('error labels', () {
    const codes = [
      'birth_year_invalid',
      'under_minimum_age',
      'birth_year_already_set',
      'unauthorized',
      'invalid_json',
      'parent_email_invalid',
      'parent_email_same_as_account',
      'email_not_configured',
      'birth_year_required',
      'consent_not_required',
      'already_confirmed',
      'consent_revoked',
      'rate_limited',
      'email_send_failed',
      kParentalConsentRequired,
      'network',
    ];
    test('every contract code has its own text', () {
      final generic = consentErrorText('something_else', _tr);
      final texts = {for (final c in codes) consentErrorText(c, _tr)};
      expect(texts, hasLength(codes.length));
      expect(texts, isNot(contains(generic)));
      expect(
        consentErrorText('rate_limited', _tr, retryAfterSeconds: 30),
        contains('30'),
      );
    });

    test('parent-consent replies map to codes and waits', () {
      expect(
        parentConsentError(400, {'error': 'parent_email_invalid'}).code,
        'parent_email_invalid',
      );
      final cooldown = parentConsentError(429, {
        'error': 'rate_limited',
        'reason': 'cooldown',
      });
      expect(cooldown.retryAfterSeconds, 60);
      final daily = parentConsentError(429, {
        'error': 'rate_limited',
        'reason': 'daily_limit',
      });
      expect(daily.retryAfterSeconds, isNull);
      expect(
        parentConsentError(429, {
          'error': 'rate_limited',
          'retryAfterSeconds': 12,
        }).retryAfterSeconds,
        12,
      );
      expect(parentConsentError(401, null).code, 'unauthorized');
      expect(parentConsentError(500, 'x').code, 'http_500');
    });
  });
}

class _SlowBackend implements ConsentBackend {
  _SlowBackend(this.inner, this.gate);
  final ConsentBackend inner;
  final Completer<void> gate;

  @override
  Future<AccountConsent> myConsent() async {
    await gate.future;
    return FakeConsentBackend.minor();
  }

  @override
  Future<AccountConsent> declareBirthYear(int year) =>
      inner.declareBirthYear(year);

  @override
  Future<ParentConsentSent> requestParentConsent(
    String parentEmail, {
    String? parentName,
  }) => inner.requestParentConsent(parentEmail, parentName: parentName);
}

class _ControlledBackend implements ConsentBackend {
  final fetches = <Completer<AccountConsent>>[];
  final parentRequests = <Completer<ParentConsentSent>>[];

  @override
  Future<AccountConsent> myConsent() {
    final answer = Completer<AccountConsent>();
    fetches.add(answer);
    return answer.future;
  }

  @override
  Future<AccountConsent> declareBirthYear(int year) =>
      Future.error(const ConsentException('unexpected'));

  @override
  Future<ParentConsentSent> requestParentConsent(
    String parentEmail, {
    String? parentName,
  }) {
    final answer = Completer<ParentConsentSent>();
    parentRequests.add(answer);
    return answer.future;
  }
}
