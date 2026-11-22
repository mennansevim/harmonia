// Paywall where locked content is tapped (Rotori's premium sheet pattern)
// plus the menu entry, and Sentry set up like Rotori's: no DSN, no-op; no
// user, request or network breadcrumb ever leaves the device.
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:resonia/application/coach_service.dart';
import 'package:resonia/domain/analytics/product_event.dart';
import 'package:resonia/domain/coach/coach_contract.dart';
import 'package:resonia/infrastructure/crash/crash_reporting.dart';
import 'package:resonia/trainer/domain/pro_plan.dart';
import 'package:resonia/trainer/domain/trainers.dart';
import 'package:resonia/trainer/settings/membership_screen.dart';
import 'package:resonia/trainer/settings/premium_sheet.dart';
import 'package:resonia/trainer/stats/stats_tab.dart';
import 'package:sentry_flutter/sentry_flutter.dart';

import 'trainer_app_test.dart' show app, memoryStore, settle;

class _NoCall implements CoachGateway {
  @override
  Future<Object?> complete(CoachInput input, {required String locale}) =>
      throw StateError('locked coach must not call');
}

Future<void> _boot(WidgetTester tester, Widget root) async {
  final view = tester.view;
  view.physicalSize = const Size(1170, 2532);
  view.devicePixelRatio = 3;
  addTearDown(view.reset);
  await tester.pumpWidget(root);
  await settle(tester);
}

void main() {
  group('paywall', () {
    test('the tapped feature leads, every benefit once', () {
      final list = premiumBenefitsFor(ProFeature.mockExam);
      expect(list.first, ProFeature.mockExam);
      expect(list.toSet(), hasLength(list.length));
      expect(list.toSet(), premiumBenefits.toSet());
      expect(premiumBenefitsFor(null), premiumBenefits);
    });

    test('locks follow the gate; levels clamp to the free ones', () async {
      final s = memoryStore({'onboardingDone': true, 'setupDone': true});
      await s.load();
      s.proGate = false;
      expect(s.isFeatureLocked(ProFeature.mockExam), isFalse);
      expect(s.playableMelodyLevel, ProPlan.melodyLevels - 1);
      expect(s.playableRhythmLevel, ProPlan.rhythmLevels - 1);
      s.proGate = true;
      expect(s.isFeatureLocked(ProFeature.mockExam), isTrue);
      expect(s.isFeatureLocked(ProFeature.coach), isTrue);
      expect(s.playableMelodyLevel, ProPlan.freeMelodyLevels - 1);
      expect(s.playableRhythmLevel, ProPlan.freeRhythmLevels - 1);
      expect(
        s.isFeatureLocked(ProFeature.melodyEcho, level: 0),
        isFalse,
        reason: 'free levels never lock',
      );
    });

    test('the funnel event carries only feature and source', () {
      ProductEvent ok(Map<String, Object?> p) => ProductEvent(
        name: ProductEventName.paywallViewed,
        sessionId: '0123456789abcdef',
        occurredAt: DateTime.utc(2026, 11, 22),
        properties: p,
      );
      expect(ok({'feature': 'coach', 'source': 'progress_coach'}), isNotNull);
      expect(ok({'feature': null, 'source': 'settings'}), isNotNull);
      expect(
        () => ok({'feature': 'everything', 'source': 'x'}),
        throwsArgumentError,
      );
      expect(
        () => ok({'feature': 'coach', 'source': 'x', 'user': 'a'}),
        throwsArgumentError,
      );
    });

    testWidgets('the sheet lists the lead first and opens the plans', (
      tester,
    ) async {
      final s = memoryStore({'onboardingDone': true, 'setupDone': true});
      await s.load();
      await _boot(tester, app(s));
      final ctx = tester.element(find.byType(Navigator).first);
      showPremiumSheet(ctx, lead: ProFeature.coach, source: 'test');
      await settle(tester);
      expect(find.byKey(const Key('premium_sheet')), findsOneWidget);
      final first = tester.getTopLeft(
        find.byKey(const Key('premium_benefit_coach')),
      );
      final lesson = tester.getTopLeft(
        find.byKey(const Key('premium_benefit_lessonPath')),
      );
      expect(first.dy, lessThan(lesson.dy));
      await tester.tap(find.byKey(const Key('premium_sheet_plans')));
      await settle(tester, 1000);
      expect(find.byType(MembershipScreen), findsOneWidget);
    });

    testWidgets('a locked coach asks nothing and offers Premium', (
      tester,
    ) async {
      final s = memoryStore({'onboardingDone': true, 'setupDone': true});
      await s.load();
      s.proGate = true;
      for (var i = 0; i < 10; i++) {
        s.recordAnswer(TrainerKind.chord, 'maj', i < 6);
      }
      await _boot(tester, app(s, coach: CoachService(gateway: _NoCall())));
      tester
          .state<NavigatorState>(find.byType(Navigator).first)
          .push(
            MaterialPageRoute<void>(
              builder: (_) => const Scaffold(body: StatsTab()),
            ),
          );
      await settle(tester, 1000);
      await tester.scrollUntilVisible(
        find.byKey(const Key('progress_coach_premium')),
        200,
        scrollable: find.byType(Scrollable).first,
      );
      expect(find.byKey(const Key('progress_coach_own')), findsOneWidget);
      await tester.ensureVisible(
        find.byKey(const Key('progress_coach_premium')),
      );
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(const Key('progress_coach_premium')));
      await settle(tester);
      expect(find.byKey(const Key('premium_sheet')), findsOneWidget);
    });
  });

  group('crash reporting', () {
    test('without a DSN Sentry stays off', () {
      expect(CrashReporting.configured, isFalse);
      expect(CrashReporting.tracesSampleRate, 0);
    });

    test('options keep PII, screenshots, UI tree and taps off', () {
      final o = SentryFlutterOptions();
      CrashReporting.configure(
        o,
        dsnOverride: 'https://k@o0.ingest.sentry.io/0',
      );
      expect(o.sendDefaultPii, isFalse);
      expect(o.attachScreenshot, isFalse);
      // ignore: experimental_member_use
      expect(o.attachViewHierarchy, isFalse);
      expect(o.enableUserInteractionBreadcrumbs, isFalse);
      expect(o.tracesSampleRate, 0);
    });

    test('network breadcrumbs and user data never leave', () {
      final hint = Hint();
      expect(
        CrashReporting.dropNetworkBreadcrumb(
          Breadcrumb(category: 'http', message: 'GET /x'),
          hint,
        ),
        isNull,
      );
      final nav = Breadcrumb(category: 'navigation', message: 'route');
      expect(CrashReporting.dropNetworkBreadcrumb(nav, hint), same(nav));
      final e = SentryEvent(
        user: SentryUser(id: 'u1', email: 'a@b.c'),
      );
      expect(CrashReporting.stripUser(e).user, isNull);
    });
  });
}
