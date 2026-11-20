import 'dart:typed_data';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:resonia/trainer/domain/music.dart';
import 'package:resonia/trainer/koro/range_result_share.dart';

void main() {
  final verifiedLink = RangeAppLinkEvidence(
    url: 'https://voice.example/range',
    verification: RangeAppLinkVerification.verified,
    associationReference: 'aasa+assetlinks:2026-11-19',
  );

  test('snapshot accepts only an ordered range and bounded match score', () {
    final result = RangeShareSnapshot(
      lowMidi: 53,
      highMidi: 69,
      matchScore: 73,
    );
    expect(result.semitones, 16);
    expect(
      () => RangeShareSnapshot(lowMidi: 69, highMidi: 53, matchScore: 73),
      throwsArgumentError,
    );
    expect(
      () => RangeShareSnapshot(lowMidi: 53, highMidi: 69, matchScore: 101),
      throwsArgumentError,
    );
  });

  test('share text is minimized and makes no type or percentile claim', () {
    final text = rangeShareText(
      RangeShareSnapshot(lowMidi: 53, highMidi: 69, matchScore: 73),
      NoteNotation.solfege,
    );
    expect(text, contains('Fa3 – La4'));
    expect(text, contains('16 yarım ses'));
    expect(text, contains('ses tipi değildir'));
    expect(text, isNot(contains('%')));
    expect(text, isNot(contains('73')));
    expect(text, isNot(contains('https://')));
  });

  test('only strict externally verified range links are publishable', () {
    expect(
      verifiedLink.publishableUri,
      Uri.parse('https://voice.example/range'),
    );
    expect(
      RangeAppLinkEvidence(
        url: 'https://voice.example/range',
        verification: RangeAppLinkVerification.unverified,
      ).publishableUri,
      isNull,
    );
    for (final url in [
      'http://voice.example/range',
      'https://voice.example/other',
      'https://voice.example/range?result=73',
      'https://voice.example/range#result',
    ]) {
      expect(
        () => RangeAppLinkEvidence(
          url: url,
          verification: RangeAppLinkVerification.verified,
          associationReference: 'aasa+assetlinks:fixture',
        ),
        throwsArgumentError,
      );
    }
    expect(
      () => RangeAppLinkEvidence(
        url: 'https://voice.example/range',
        verification: RangeAppLinkVerification.verified,
      ),
      throwsArgumentError,
    );
    expect(
      resolveRangeAppLinkConfiguration(
        url: 'https://voice.example/range',
        associationVerified: true,
        associationReference: 'aasa+assetlinks:fixture',
      )?.publishableUri,
      Uri.parse('https://voice.example/range'),
    );
    expect(
      resolveRangeAppLinkConfiguration(
        url: 'https://voice.example/range?result=73',
        associationVerified: true,
        associationReference: 'aasa+assetlinks:fixture',
      ),
      isNull,
    );
    expect(
      resolveRangeAppLinkConfiguration(
        url: '',
        associationVerified: false,
        associationReference: '',
      ),
      isNull,
    );
  });

  testWidgets('9:16 preview sends nothing until the explicit share action', (
    tester,
  ) async {
    final sent = <(String, Uint8List?)>[];
    var requested = 0;
    debugRangeCardSharer = (text, png) async => sent.add((text, png));
    addTearDown(() => debugRangeCardSharer = null);

    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: RangeResultShareSheet(
            result: RangeShareSnapshot(
              lowMidi: 53,
              highMidi: 69,
              matchScore: 73,
            ),
            notation: NoteNotation.solfege,
            onShareRequested: () => requested++,
            appLink: verifiedLink,
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(sent, isEmpty);
    expect(requested, 0);
    final card = tester.getSize(find.byKey(const Key('range_public_card')));
    expect(card.width / card.height, closeTo(9 / 16, 0.001));
    expect(find.text('Fa3 – La4'), findsOneWidget);
    expect(find.textContaining('eşleme göstergesi 73/100'), findsOneWidget);
    expect(find.textContaining('ses tipi veya yetenek değil'), findsOneWidget);
    expect(find.byKey(const Key('range_public_qr')), findsOneWidget);
    expect(find.textContaining('Yüzdelik gösterilmez'), findsOneWidget);

    await tester.runAsync(() async {
      await tester.tap(find.byKey(const Key('range_public_share')));
      await Future<void>.delayed(const Duration(milliseconds: 150));
    });
    await tester.pumpAndSettle();
    expect(sent, hasLength(1));
    expect(requested, 1);
    expect(sent.single.$1, contains('ses tipi değildir'));
    expect(sent.single.$1, contains('https://voice.example/range'));
  });

  testWidgets('unverified link never appears in the card or share payload', (
    tester,
  ) async {
    final sent = <String>[];
    debugRangeCardSharer = (text, png) async => sent.add(text);
    addTearDown(() => debugRangeCardSharer = null);

    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: RangeResultShareSheet(
            result: RangeShareSnapshot(
              lowMidi: 53,
              highMidi: 69,
              matchScore: 73,
            ),
            notation: NoteNotation.solfege,
            appLink: RangeAppLinkEvidence(
              url: 'https://unverified.example/range',
              verification: RangeAppLinkVerification.unverified,
            ),
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.byKey(const Key('range_public_qr')), findsNothing);
    await tester.runAsync(() async {
      await tester.tap(find.byKey(const Key('range_public_share')));
      await Future<void>.delayed(const Duration(milliseconds: 150));
    });
    await tester.pumpAndSettle();
    expect(sent, hasLength(1));
    expect(sent.single, isNot(contains('unverified.example')));
  });
}
