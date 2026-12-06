import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:resonia/domain/perception/starter_triad_round.dart';
import 'package:resonia/infrastructure/audio/reviewed_chord_bank_loader.dart';
import 'package:resonia/main_starter_triad_qa.dart';

void main() {
  testWidgets('private launcher requires a tap; missing packet permits retry', (
    tester,
  ) async {
    final calls = <StarterTriadLevel>[];
    await tester.pumpWidget(
      MaterialApp(
        home: StarterTriadQaLauncher(
          openSession: (level) async {
            calls.add(level);
            throw const ChordBankLoadException(
              ChordBankLoadFailure.missingManifest,
              recordingId: 'private-identifier',
            );
          },
        ),
      ),
    );
    expect(calls, isEmpty);
    expect(find.text('Packet unavailable: missingManifest.'), findsNothing);
    await tester.tap(find.text('Open S8'));
    await tester.pumpAndSettle();
    expect(calls, [StarterTriadLevel.s8]);
    expect(find.text('Packet unavailable: missingManifest.'), findsOneWidget);
    expect(find.textContaining('private-identifier'), findsNothing);
    await tester.tap(find.text('Open S9'));
    await tester.pumpAndSettle();
    expect(calls, [StarterTriadLevel.s8, StarterTriadLevel.s9]);
  });
}
