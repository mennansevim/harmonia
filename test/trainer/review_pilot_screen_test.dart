import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:resonia/domain/lang.dart';
import 'package:resonia/infrastructure/storage/file_review_pilot_log.dart';
import 'package:resonia/trainer/settings/review_pilot_screen.dart';

class _Log extends FileReviewPilotLog {
  _Log() : super(() => throw StateError('No native IO in widget test'));

  var state = ReviewPilotStatus.notEnrolled;
  var exports = 0, withdrawals = 0;

  @override
  Future<ReviewPilotStatus> statusAt(DateTime at) async => state;

  @override
  Future<void> enroll({
    required bool confirmed,
    required String participantCode,
    required DateTime at,
  }) async {
    expect(confirmed, isTrue);
    expect(participantCode, 'pilot_01');
    state = ReviewPilotStatus.collecting;
  }

  @override
  Future<String> exportJson({
    required bool confirmed,
    required DateTime at,
  }) async {
    expect(confirmed, isTrue);
    exports++;
    return '{"schemaVersion":1}';
  }

  @override
  Future<void> revoke() async {
    withdrawals++;
    state = ReviewPilotStatus.notEnrolled;
  }
}

void main() {
  testWidgets('pending withdrawal offers cleanup but not export', (
    tester,
  ) async {
    Lang.use('en');
    addTearDown(() => Lang.use('tr'));
    final log = _Log()..state = ReviewPilotStatus.cleanupRequired;
    await tester.pumpWidget(
      MaterialApp(
        home: ReviewPilotScreen(log: log, clock: DateTime.now),
      ),
    );
    await tester.pumpAndSettle();
    expect(
      find.text('Logging is blocked. Retry deleting the local log.'),
      findsOneWidget,
    );
    expect(find.text('Export JSON'), findsNothing);
    expect(find.text('Withdraw and delete'), findsOneWidget);
  });

  testWidgets('enrollment, JSON disclosure and deletion require confirmation', (
    tester,
  ) async {
    Lang.use('en');
    addTearDown(() => Lang.use('tr'));
    final log = _Log();
    await tester.pumpWidget(
      MaterialApp(
        home: ReviewPilotScreen(log: log, clock: DateTime.now),
      ),
    );
    await tester.pumpAndSettle();
    Future<void> tap(String text) async {
      final finder = find.text(text);
      await tester.ensureVisible(finder);
      await tester.tap(finder);
      await tester.pumpAndSettle();
    }

    expect(find.text('Export JSON'), findsNothing);
    await tester.enterText(
      find.byKey(const Key('review_pilot_code')),
      'pilot_01',
    );
    await tap('Join');
    await tap('Cancel');
    expect(log.state, ReviewPilotStatus.notEnrolled);
    await tap('Join');
    await tap('Allow');
    expect(log.state, ReviewPilotStatus.collecting);
    await tap('Export JSON');
    await tap('Cancel');
    expect(log.exports, 0);
    await tap('Export JSON');
    await tap('Show JSON');
    expect(find.byKey(const Key('review_pilot_json')), findsOneWidget);
    expect(log.exports, 1);
    await tap('Close');
    await tap('Withdraw and delete');
    await tap('Cancel');
    expect(log.withdrawals, 0);
    await tap('Withdraw and delete');
    await tap('Withdraw permission');
    expect(log.withdrawals, 1);
    expect(find.byKey(const Key('review_pilot_json')), findsNothing);
    expect(find.text('Export JSON'), findsNothing);
  });
}
