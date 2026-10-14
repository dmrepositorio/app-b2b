// Package imports:
import 'package:dartz/dartz.dart';

// Project imports:
import 'package:app_jspecas/core/config/domain/entities/base_config.dart';
import 'package:app_jspecas/core/errors/failures.dart';

abstract interface class BaseConfigRepository {
  Either<Failure, BaseConfig?> getBaseConfig();
  Future<Either<Failure, void>> setFirstAccess({
    required bool isFirstAccess,
  });
}
