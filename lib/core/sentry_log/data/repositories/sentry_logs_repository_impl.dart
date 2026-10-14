// Package imports:
import 'package:app_jspecas/core/sentry_log/data/datasources/sentry_logs_datasouce.dart';
import 'package:app_jspecas/core/sentry_log/domain/repositories/sentry_logs_repository.dart';
import 'package:app_jspecas/modules/auth/domain/entities/user.dart';
import 'package:dartz/dartz.dart';

// Project imports:
import 'package:app_jspecas/core/errors/failures.dart';

class SentryLogsRepositoryImpl implements SentryLogsRepository {
  final SentryLogsDatasouce sentryLogsDatasouce;

  SentryLogsRepositoryImpl({required this.sentryLogsDatasouce});

  @override
  Future<Either<Failure, void>> setUser({required User? user}) async {
    try {
      await sentryLogsDatasouce.setUser(user: user);

      return const Right(null);
    } catch (e) {
      return Left(
        FirebaseFailure(
          title: 'Erro ao buscar configurações',
          message: e.toString(),
        ),
      );
    }
  }
}
