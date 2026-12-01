// Flutter imports:
import 'dart:async';

import 'package:app_jspecas/core/config/environment_config.dart';
import 'package:flutter/material.dart';

// Package imports:
import 'package:firebase_core/firebase_core.dart';

// Project imports:
import 'package:app_jspecas/app.dart';
import 'package:app_jspecas/core/sentry_log/sentry_event_filter.dart';
import 'package:app_jspecas/firebase_options.dart';
import 'package:app_jspecas/injection_container.dart';
import 'package:sentry_flutter/sentry_flutter.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  print('BOOT');
  runApp(AppBoot(
    flavor: AppFlavor.production,
    boot: () async {
      await Firebase.initializeApp(
        options: DefaultFirebaseOptions.currentPlatform,
      );
      await injectDependecies();
    },
  ));
  // Sentry nativo segura a main thread e o primeiro frame não sai.
  // O vídeo precisa pintar antes. 8s cobre a splash de 6s.
  Future<void>.delayed(const Duration(seconds: 8), _startSentry);
}

Future<void> _startSentry() async {
  try {
    await SentryFlutter.init(
      (options) {
        options.dsn = EnvironmentConfig.getSentryConnectDsn;
        options.environment = AppFlavor.production.name;
        options.tracesSampleRate = 0.3;
        options.debug = false;
        options.diagnosticLevel = SentryLevel.error;
        options.sendDefaultPii = true;
        options.beforeSend = filterSentryEvent;
      },
    ).timeout(const Duration(seconds: 2));
  } catch (error) {
    debugPrint('sentry: $error');
  }
}
