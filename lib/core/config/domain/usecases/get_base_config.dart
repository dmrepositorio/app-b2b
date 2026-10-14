// Package imports:
import 'package:dartz/dartz.dart';

// Project imports:
import 'package:app_jspecas/core/config/domain/entities/base_config.dart';
import 'package:app_jspecas/core/config/domain/repositories/base_config_repository.dart';
import 'package:app_jspecas/core/domain/usecases/usecase.dart';
import 'package:app_jspecas/core/errors/failures.dart';

class GetBaseConfig extends UseCaseSync<BaseConfig?, NoParams> {
  final BaseConfigRepository repository;

  GetBaseConfig({required this.repository});

  @override
  Either<Failure, BaseConfig?> call(NoParams params) {
    return repository.getBaseConfig();
  }
}
