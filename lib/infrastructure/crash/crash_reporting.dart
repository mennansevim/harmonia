import 'package:flutter/foundation.dart';
import 'package:sentry_flutter/sentry_flutter.dart';

/// Sentry crash reports, set up like Rotori's: on only when the build is
/// given a DSN, otherwise a complete no-op. No user id is attached (minors
/// use the app without an account), and the SDK starts with default PII,
/// screenshots, the UI tree and tap breadcrumbs off. Network breadcrumbs are
/// dropped so no server URL or query reaches the report.
///
///   flutter build ipa --dart-define=SENTRY_DSN=https://…
///     --dart-define=SENTRY_ENVIRONMENT=production
///     --dart-define=SENTRY_TRACES_SAMPLE_RATE=0
class CrashReporting {
  const CrashReporting._();

  static const dsn = String.fromEnvironment('SENTRY_DSN');
  static const environment = String.fromEnvironment('SENTRY_ENVIRONMENT');
  static const _traces = String.fromEnvironment('SENTRY_TRACES_SAMPLE_RATE');

  static bool get configured => dsn.isNotEmpty;

  /// The sample rate from the build, clamped to 0–1; 0 when unset or bad.
  static double get tracesSampleRate =>
      (double.tryParse(_traces) ?? 0).clamp(0, 1).toDouble();

  /// Options shared by the app and the tests.
  @visibleForTesting
  static void configure(SentryFlutterOptions options, {String? dsnOverride}) {
    options
      ..dsn = dsnOverride ?? dsn
      ..environment = environment.isNotEmpty
          ? environment
          : (kReleaseMode ? 'production' : 'development')
      ..sendDefaultPii = false
      ..attachScreenshot = false
      // ignore: experimental_member_use
      ..attachViewHierarchy = false
      ..enableUserInteractionBreadcrumbs = false
      ..tracesSampleRate = tracesSampleRate
      ..beforeBreadcrumb = dropNetworkBreadcrumb
      ..beforeSend = (event, hint) => stripUser(event);
  }

  /// Network breadcrumbs carry URLs; they never leave the device.
  @visibleForTesting
  static Breadcrumb? dropNetworkBreadcrumb(Breadcrumb? b, Hint hint) =>
      b == null || b.category == 'http' || b.type == 'http' ? null : b;

  /// Belt and braces: no user or request on any event.
  @visibleForTesting
  static SentryEvent stripUser(SentryEvent event) {
    event.user = null;
    event.request = null;
    return event;
  }

  /// Runs [app] under Sentry when configured; otherwise just runs it.
  static Future<void> run(Future<void> Function() app) async {
    if (!configured) return app();
    await SentryFlutter.init(configure, appRunner: app);
  }

  /// Reports a caught error; silent when Sentry is off. Never throws.
  static Future<void> capture(Object error, StackTrace? stack) async {
    if (!configured) return;
    try {
      await Sentry.captureException(error, stackTrace: stack);
    } on Object {
      // Reporting never stops the app.
    }
  }
}
