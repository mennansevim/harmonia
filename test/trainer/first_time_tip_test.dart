// User decision 2026-11-22: an exercise's how-to shows once, in a
// "Biliyor musunuz?" box; privacy and scoring rules stay every time.
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:resonia/domain/lang.dart';
import 'package:resonia/trainer/koro/range_test.dart';

import 'trainer_app_test.dart' show app, memoryStore, settle;

void main() {
  final lang = Lang.en;
  tearDown(() => Lang.en = lang);

  testWidgets('the range how-to box shows on the first visit only', (
    tester,
  ) async {
    Lang.en = false;
    final view = tester.view;
    view.physicalSize = const Size(1170, 2532);
    view.devicePixelRatio = 3;
    addTearDown(view.reset);
    final store = memoryStore({'onboardingDone': true, 'setupDone': true});
    await store.load();
    await tester.pumpWidget(app(store));
    await settle(tester);
    final nav = tester.state<NavigatorState>(find.byType(Navigator).first);

    Future<void> open() async {
      nav.push(
        MaterialPageRoute<void>(builder: (_) => const RangeTestScreen()),
      );
      await settle(tester);
    }

    await open();
    expect(find.byKey(const Key('tip_range')), findsOneWidget);
    expect(find.text('Biliyor musunuz?'), findsOneWidget);
    expect(store.tipSeen('tip:range'), isTrue);
    nav.pop();
    await settle(tester);

    await open();
    expect(find.byKey(const Key('tip_range')), findsNothing);
    // The privacy line is not a tip: it stays.
    expect(find.textContaining('Kayıtlar cihazından çıkmaz'), findsOneWidget);
  });
}
