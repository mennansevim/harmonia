import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import 'app/error_handling.dart';
import 'application/error_log.dart';
import 'choir/online/online_choir_controller.dart';
import 'infrastructure/crash/crash_reporting.dart';
import 'infrastructure/purchases/revenuecat_observer.dart';
import 'trainer/app/trainer_app.dart';
import 'trainer/ui/thinking_orb.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  registerThinkingOrbsLicense();
  final errors = LocalErrorLog();
  // The local log first: Sentry (when the build has a DSN) chains onto these
  // handlers, so both see every framework and platform error.
  installGlobalErrorHandlers(errors);
  await CrashReporting.run(() async {
    // The online choir exists only in builds given a server (ADR-041).
    if (OnlineConfig.enabled) {
      try {
        await Supabase.initialize(
          url: OnlineConfig.url,
          publishableKey: OnlineConfig.key,
        );
        final auth = Supabase.instance.client.auth;
        await RevenueCatObserver.start(
          currentUserId: auth.currentUser?.id,
          userChanges: auth.onAuthStateChange.map((s) => s.session?.user.id),
        );
      } catch (error, stack) {
        // Without this the exception ended main() before runApp and the app
        // stayed on the launch screen. Practice needs no server.
        OnlineConfig.startFailed = true;
        errors.record(error, stack, ErrorOrigin.platform);
        await CrashReporting.capture(error, stack);
      }
    }
    runApp(const TrainerApp());
  });
}
