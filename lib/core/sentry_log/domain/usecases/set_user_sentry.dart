// Package imports:
import 'package:app_jspecas/core/sentry_log/domain/repositories/sentry_logs_repository.dart';
import 'package:dartz/dartz.dart';

// Project imports:
import 'package:app_jspecas/core/domain/usecases/usecase.dart';
import 'package:app_jspecas/core/errors/failures.dart';
import 'package:app_jspecas/modules/auth/domain/entities/user.dart';

class SetUserSentry extends UseCase<void, SetUserSentryParam> {
  final SentryLogsRepository repository;

  SetUserSentry({required this.repository});

  @override
  Future<Either<Failure, void>> call(SetUserSentryParam params) async {
    return await repository.setUser(user: params.user);
  }
}

class SetUserSentryParam {
  final User user;
  SetUserSentryParam({
    required this.user,
  });
}
