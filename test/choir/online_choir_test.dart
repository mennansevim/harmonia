import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:resonia/choir/app/choir_scope.dart';
import 'package:resonia/choir/app/choir_tab.dart';
import 'package:resonia/choir/app/choir_text.dart';
import 'package:resonia/choir/data/choir_bundle.dart';
import 'package:resonia/choir/data/choir_store.dart';
import 'package:resonia/choir/domain/choir.dart';
import 'package:resonia/choir/online/choir_backend.dart';
import 'package:resonia/choir/online/invite_code.dart';
import 'package:resonia/choir/online/online_choir_controller.dart';
import 'package:resonia/choir/online/online_section.dart';
import 'package:resonia/trainer/ui/kit.dart';

import 'support/fake_choir_backend.dart';

class _NoFiles implements ChoirFiles {
  @override
  Future<PickedFile?> pick() async => null;
  @override
  Future<bool> share(String path, {Rect? origin}) async => false;
  @override
  Future<bool> open(String path) async => false;
}

void main() {
  group('invite codes', () {
    test('typed, dashed, lower case and links all normalise', () {
      expect(parseInviteCode('ABCD22AA'), 'ABCD22AA');
      expect(parseInviteCode(' abcd-22aa '), 'ABCD22AA');
      expect(parseInviteCode('vocalart://join/ABCD22AA'), 'ABCD22AA');
      expect(parseInviteCode('https://vocalart.app/j/ABCD22AA'), 'ABCD22AA');
      expect(parseInviteCode(inviteLink('ABCD2345')), 'ABCD2345');
    });

    test('wrong length, look-alike characters and other links are refused', () {
      expect(parseInviteCode('ABCD22A'), isNull);
      expect(parseInviteCode('ABCD22A0'), isNull, reason: '0 is not used');
      expect(parseInviteCode('ABCD22AI'), isNull, reason: 'I is not used');
      expect(parseInviteCode('https://evil.example/x?c=ABCD22AA'), isNull);
      expect(parseInviteCode('mailto://ABCD22AA'), isNull);
    });

    test('reads aloud in two halves', () {
      expect(formatInviteCode('ABCD22AA'), 'ABCD-22AA');
    });

    test('server messages become problems', () {
      expect(
        ChoirBackendException.fromMessage('invite not valid').problem,
        BackendProblem.inviteInvalid,
      );
      expect(
        ChoirBackendException.fromMessage(
          'only the conductor assigns parts',
        ).problem,
        BackendProblem.notAllowed,
      );
      expect(
        ChoirBackendException.fromMessage(
          'Token has expired or is invalid',
        ).problem,
        BackendProblem.wrongCode,
      );
      expect(
        ChoirBackendException.fromMessage('conducts a choir').problem,
        BackendProblem.conductsChoir,
      );
    });
  });

  group('online choir screens', () {
    late Directory tmp;
    late FakeChoirServer server;

    setUp(() async {
      tmp = await Directory.systemTemp.createTemp('online_choir');
      server = FakeChoirServer();
    });
    tearDown(() => tmp.delete(recursive: true));

    /// One phone: the Koro tab with an online controller.
    Future<OnlineChoirController> device(
      WidgetTester tester,
      FakeChoirBackend backend,
    ) async {
      final store = ChoirStore(
        persistence: MemoryChoirPersistence(),
        mediaRoot: () async => tmp,
      );
      await store.load();
      final online = OnlineChoirController(backend, now: () => server.now)
        ..start();
      addTearDown(online.dispose);
      // A fresh phone: nothing left from the previous one's navigator.
      await tester.pumpWidget(const SizedBox());
      await tester.pumpWidget(
        ChoirScope(
          store: store,
          bundles: ChoirBundles(store, () async => tmp),
          files: _NoFiles(),
          newPlayer: () => throw UnimplementedError(),
          newCapture: () => throw UnimplementedError(),
          workDirectory: () async => tmp,
          child: OnlineChoirScope(
            controller: online,
            child: MaterialApp(
              theme: trainerTheme(),
              locale: const Locale('tr'),
              supportedLocales: const [Locale('en'), Locale('tr')],
              localizationsDelegates: GlobalMaterialLocalizations.delegates,
              home: const Scaffold(body: ChoirTab()),
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();
      return online;
    }

    Future<void> tap(WidgetTester tester, Finder f) async {
      await tester.ensureVisible(f);
      await tester.pumpAndSettle();
      await tester.tap(f);
      await tester.pumpAndSettle();
    }

    testWidgets('sign in with an emailed code', (tester) async {
      final online = await device(tester, FakeChoirBackend(server));
      expect(find.text('Koronla buradan çalış'), findsOneWidget);
      expect(find.byKey(const Key('online_sign_in_setup')), findsOneWidget);

      await tap(tester, find.byKey(const Key('online_sign_in')));
      await tester.enterText(
        find.byKey(const Key('sign_in_email')),
        'sef@koro.org',
      );
      await tester.pump();
      // No code without consent to the privacy notice and the transfer.
      await tap(tester, find.byKey(const Key('sign_in_send')));
      expect(server.sentCodes, isEmpty);
      final opened = <Uri>[];
      online.openUrl = (url) async {
        opened.add(url);
        return true;
      };
      await tap(tester, find.text('Gizlilik politikası ve KVKK metni'));
      expect(opened, [Uri.parse('https://vocalart.app/gizlilik.html')]);
      await tap(tester, find.byKey(const Key('sign_in_consent')));
      await tap(tester, find.byKey(const Key('sign_in_send')));
      expect(server.sentCodes['sef@koro.org'], '123456');

      await tester.enterText(find.byKey(const Key('sign_in_code')), '000000');
      await tester.pump();
      await tap(tester, find.byKey(const Key('sign_in_verify')));
      expect(online.signedIn, isFalse);
      expect(find.text('Kod yanlış ya da süresi dolmuş.'), findsOneWidget);
      await tester.pump(const Duration(seconds: 5));
      await tester.pumpAndSettle();

      await tester.enterText(find.byKey(const Key('sign_in_code')), '123456');
      await tester.pump();
      await tap(tester, find.byKey(const Key('sign_in_verify')));
      expect(online.signedIn, isTrue);
      expect(find.byKey(const Key('online_join')), findsOneWidget);
      expect(find.text('sef@koro.org olarak girildi'), findsOneWidget);
    });

    testWidgets('the keyboard alone signs in: return sends, then verifies', (
      tester,
    ) async {
      // AUDIT-06: return did nothing on either field and the code field had
      // to be tapped before typing.
      final online = await device(tester, FakeChoirBackend(server));
      await tap(tester, find.byKey(const Key('online_sign_in')));
      final emailField = find.byKey(const Key('sign_in_email'));
      await tester.enterText(emailField, 'sef@koro.org');
      await tester.pump();

      // Return is not a way around the consent box.
      await tester.testTextInput.receiveAction(TextInputAction.done);
      await tester.pumpAndSettle();
      expect(server.sentCodes, isEmpty);

      await tap(tester, find.byKey(const Key('sign_in_consent')));
      await tester.showKeyboard(emailField);
      await tester.testTextInput.receiveAction(TextInputAction.done);
      await tester.pumpAndSettle();
      expect(server.sentCodes['sef@koro.org'], '123456');

      // The code field already has the keyboard and keeps only digits.
      final codeField = find.byKey(const Key('sign_in_code'));
      expect(tester.widget<TextField>(codeField).autofocus, isTrue);
      await tester.enterText(codeField, '12 34-56');
      await tester.pump();
      expect(tester.widget<TextField>(codeField).controller!.text, '123456');
      await tester.testTextInput.receiveAction(TextInputAction.done);
      await tester.pumpAndSettle();
      expect(online.signedIn, isTrue);
    });

    testWidgets('an unexpected failure is said and reported, never thrown', (
      tester,
    ) async {
      // AUDIT-04: runOnline let anything but a server refusal escape, so the
      // calling screen kept its busy state for good.
      await device(tester, FakeChoirBackend(server));
      final context = tester.element(find.byKey(const Key('online_sign_in')));
      late bool ok;
      await tester.runAsync(() async {
        ok = await runOnline(context, () async => throw StateError('disk'));
      });
      await tester.pump();
      expect(ok, isFalse);
      expect(tester.takeException(), isStateError);
      expect(
        find.text(CT.of(context).backendProblem(BackendProblem.unknown)),
        findsOneWidget,
      );
      await tester.pump(const Duration(seconds: 5));
      await tester.pumpAndSettle();
    });

    testWidgets('conductor sets up a choir and gets an invite code', (
      tester,
    ) async {
      final sef = FakeChoirBackend(server, signedInAs: 'sef');
      await device(tester, sef);

      await tap(tester, find.text('Koro kur'));
      await tester.enterText(
        find.byKey(const Key('online_choir_name')),
        'Ankara Polifonik',
      );
      await tester.enterText(find.byKey(const Key('online_my_name')), 'Mennan');
      await tester.pump();
      await tap(tester, find.byKey(const Key('online_create_confirm')));

      expect(find.text('Ankara Polifonik'), findsWidgets);
      expect(server.choirs.single.conductorId, 'sef');

      await tap(tester, find.byKey(const Key('open_invite')));
      final qr = find.byKey(const Key('invite_qr'));
      expect(qr, findsOneWidget);
      expect(find.text('ABCD-22AA'), findsOneWidget);

      await tap(tester, find.text('Yeni kod oluştur'));
      expect(server.invites.first.revoked, isTrue);
      expect(find.text('ABCD-22BA'), findsOneWidget);
      expect(qr, findsOneWidget);
    });

    testWidgets('opening an expired invite shows a new code and QR', (
      tester,
    ) async {
      final sef = FakeChoirBackend(server, signedInAs: 'sef');
      final choirId = await sef.createChoir('Koro', 'Şef');
      await sef.createInvite(choirId);
      server.now = server.invites.single.expiresAt;
      await device(tester, sef);

      await tap(tester, find.byKey(Key('online_choir_$choirId')));
      await tap(tester, find.byKey(const Key('open_invite')));

      expect(server.invites, hasLength(2));
      expect(find.text('ABCD-22AA'), findsNothing);
      expect(find.text('ABCD-22BA'), findsOneWidget);
      final qr = find.byKey(const Key('invite_qr'));
      expect(qr, findsOneWidget);
    });

    testWidgets(
      'singer asks to join; conductor approves, sets part and leader',
      (tester) async {
        // The conductor's side, set up through the same rules.
        final sef = FakeChoirBackend(server, signedInAs: 'sef');
        final choirId = await sef.createChoir('Koro', 'Şef');
        final code = await sef.createInvite(choirId);

        // Singer's phone.
        final ayse = FakeChoirBackend(server, signedInAs: 'ayse');
        final singer = await device(tester, ayse);
        await tap(tester, find.byKey(const Key('online_join')));

        await tester.enterText(find.byKey(const Key('join_code')), 'WRONG123');
        await tester.pump();
        await tap(tester, find.byKey(const Key('join_find')));
        expect(find.text('Bu bir davet kodu değil.'), findsOneWidget);
        await tester.pump(const Duration(seconds: 5));
        await tester.pumpAndSettle();

        await tester.enterText(
          find.byKey(const Key('join_code')),
          formatInviteCode(code).toLowerCase(),
        );
        await tester.pump();
        await tap(tester, find.byKey(const Key('join_find')));
        expect(find.text('Koro'), findsWidgets);

        await tester.enterText(
          find.byKey(const Key('join_online_name')),
          'Ayşe',
        );
        await tap(tester, find.byKey(const Key('part_chip_soprano')));
        await tap(tester, find.byKey(const Key('join_request')));
        expect(
          find.text('İstek gönderildi. Şef onaylayınca koro burada açılır.'),
          findsOneWidget,
        );
        expect(singer.choirs, isEmpty);
        expect(find.text('Şef onayı bekleniyor'), findsOneWidget);
        // Waiting: nothing of the choir is readable.
        expect(await ayse.members(choirId), isEmpty);

        // Conductor's phone.
        final conductor = await device(tester, sef);
        await tap(tester, find.byKey(Key('online_choir_$choirId')));
        expect(find.text('Soprano istiyor'), findsOneWidget);
        await tap(tester, find.text('Ayşe'));
        await tap(tester, find.byKey(const Key('part_chip_alto')));
        await tap(tester, find.byKey(const Key('decide_approve')));

        expect(server.member(choirId, 'ayse')!.part, ChoirPart.alto);
        expect(find.text('ALTO · 1'), findsOneWidget);

        await tap(tester, find.byKey(const Key('member_ayse')));
        await tap(tester, find.byKey(const Key('member_leader')));
        expect(server.member(choirId, 'ayse')!.leadsPart, isTrue);
        expect(conductor.choir(choirId)!.iConduct, isTrue);

        // Back on the singer's phone the choir is open with her part.
        await device(tester, ayse);
        expect(find.text('Alto · Partisyon şefi'), findsOneWidget);
      },
    );

    testWidgets('a singer cannot run the roster and can leave', (tester) async {
      final sef = FakeChoirBackend(server, signedInAs: 'sef');
      final choirId = await sef.createChoir('Koro', 'Şef');
      final code = await sef.createInvite(choirId);
      final ece = FakeChoirBackend(server, signedInAs: 'ece');
      final request = await ece.requestJoin(code, 'Ece', ChoirPart.tenor);
      await sef.decideJoin(request, approve: true);

      expect(
        () => ece.setSectionLeader(choirId, 'ece', true),
        throwsA(isA<ChoirBackendException>()),
      );
      expect(
        () => ece.createInvite(choirId),
        throwsA(isA<ChoirBackendException>()),
      );

      await device(tester, ece);
      await tap(tester, find.byKey(Key('online_choir_$choirId')));
      expect(find.byKey(const Key('open_invite')), findsNothing);
      await tap(tester, find.text('Korodan ayrıl'));
      await tap(tester, find.byKey(const Key('confirm_yes')));
      expect(server.member(choirId, 'ece'), isNull);
      expect(find.byKey(Key('online_choir_$choirId')), findsNothing);
    });

    testWidgets('a singer deletes their account after confirming', (
      tester,
    ) async {
      final sef = FakeChoirBackend(server, signedInAs: 'sef');
      final choirId = await sef.createChoir('Koro', 'Şef');
      final code = await sef.createInvite(choirId);
      final ece = FakeChoirBackend(server, signedInAs: 'ece');
      final request = await ece.requestJoin(code, 'Ece', ChoirPart.alto);
      await sef.decideJoin(request, approve: true);

      final online = await device(tester, ece);
      expect(find.byKey(Key('online_choir_$choirId')), findsOneWidget);

      // Cancel leaves everything as it was.
      await tap(tester, find.byKey(const Key('online_delete_account')));
      expect(find.textContaining('Bu geri alınamaz'), findsOneWidget);
      await tap(tester, find.text('Vazgeç'));
      expect(server.member(choirId, 'ece'), isNotNull);
      expect(online.signedIn, isTrue);

      await tap(tester, find.byKey(const Key('online_delete_account')));
      await tap(tester, find.byKey(const Key('confirm_delete_account')));
      expect(server.deletedAccounts, {'ece'});
      expect(server.member(choirId, 'ece'), isNull);
      expect(online.signedIn, isFalse);
      expect(find.text('Hesabın silindi.'), findsOneWidget);
      expect(find.byKey(const Key('online_sign_in')), findsOneWidget);
    });

    testWidgets('a conductor is told to delete the choir first', (
      tester,
    ) async {
      final sef = FakeChoirBackend(server, signedInAs: 'sef');
      final choirId = await sef.createChoir('Koro', 'Şef');
      final online = await device(tester, sef);

      await tap(tester, find.byKey(const Key('online_delete_account')));
      await tap(tester, find.byKey(const Key('confirm_delete_account')));
      expect(
        find.text(
          'Şefi olduğun koro duruyor. Önce koroyu sil, sonra hesabını silebilirsin.',
        ),
        findsOneWidget,
      );
      expect(server.deletedAccounts, isEmpty);
      expect(online.signedIn, isTrue);
      await tester.pump(const Duration(seconds: 5));
      await tester.pumpAndSettle();

      await sef.deleteChoir(choirId);
      await online.refresh();
      await tester.pumpAndSettle();
      await tap(tester, find.byKey(const Key('online_delete_account')));
      await tap(tester, find.byKey(const Key('confirm_delete_account')));
      expect(server.deletedAccounts, {'sef'});
    });

    testWidgets('no connection is said plainly and can be retried', (
      tester,
    ) async {
      final backend = FakeChoirBackend(server, signedInAs: 'sef')
        ..offline = true;
      final online = await device(tester, backend);
      expect(online.problem, BackendProblem.offline);
      expect(
        find.text('Bağlantı yok. İnternetini kontrol edip yeniden dene.'),
        findsOneWidget,
      );
      backend.offline = false;
      await tap(tester, find.text('Yeniden dene'));
      expect(online.problem, isNull);
    });
  });
}
