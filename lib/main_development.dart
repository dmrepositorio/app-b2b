// Flutter imports:
import 'package:app_jspecas/core/config/environment_config.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';

// Package imports:
import 'package:firebase_core/firebase_core.dart';

// Project imports:
import 'package:app_jspecas/app.dart';
import 'package:app_jspecas/core/sentry_log/sentry_event_filter.dart';
import 'package:app_jspecas/firebase_options_dev.dart';
import 'package:app_jspecas/injection_container.dart';
import 'package:sentry_flutter/sentry_flutter.dart';

void main() async {
  if (kDebugMode) {
    WidgetsFlutterBinding.ensureInitialized();

    await Firebase.initializeApp(
      options: DefaultFirebaseOptions.currentPlatform,
    );

    await injectDependecies();

    runApp(const App(
      flavor: AppFlavor.staging,
    ));
    return;
  }

  SentryFlutter.init(
    (options) {
      options.dsn = EnvironmentConfig.getSentryConnectDsn;
      options.environment = AppFlavor.development.name;
      options.tracesSampleRate = 1.0;
      options.debug = true;
      options.diagnosticLevel = SentryLevel.debug;
      options.sendDefaultPii = true;
      options.beforeSend = filterSentryEvent;
    },
    appRunner: () async {
      WidgetsFlutterBinding.ensureInitialized();

      await Firebase.initializeApp(
        options: DefaultFirebaseOptions.currentPlatform,
      );

      await injectDependecies();

      runApp(const App(
        flavor: AppFlavor.development,
      ));
    },
  );
}
