// Package imports:
import 'package:app_jspecas/core/sentry_log/data/datasources/sentry_logs_datasouce.dart';
import 'package:app_jspecas/core/sentry_log/data/repositories/sentry_logs_repository_impl.dart';
import 'package:app_jspecas/core/sentry_log/domain/repositories/sentry_logs_repository.dart';
import 'package:app_jspecas/core/sentry_log/domain/usecases/set_user_sentry.dart';

// Project imports:
import 'package:app_jspecas/core/config/dependecy_injection.dart';

class SentryLogsDependencyInjection implements DependencyInjection {
  @override
  Future<void> inject() async {
    // * Repositories
    getIt.registerLazySingleton<SentryLogsRepository>(
      () => SentryLogsRepositoryImpl(
        sentryLogsDatasouce: getIt(),
      ),
    );
    // * DataSources
    getIt.registerLazySingleton<SentryLogsDatasouce>(
      () => SentryLogsDatasouceImpl(),
    );
    // * UseCases
    getIt.registerLazySingleton<SetUserSentry>(
      () => SetUserSentry(
        repository: getIt(),
      ),
    );
    // * Cubits
  }
}
