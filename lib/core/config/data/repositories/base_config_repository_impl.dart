// Package imports:
import 'package:dartz/dartz.dart';

// Project imports:
import 'package:app_jspecas/core/config/data/datasources/base_config_local_datasource.dart';
import 'package:app_jspecas/core/config/domain/entities/base_config.dart';
import 'package:app_jspecas/core/config/domain/repositories/base_config_repository.dart';
import 'package:app_jspecas/core/errors/exceptions.dart';
import 'package:app_jspecas/core/errors/failures.dart';

class BaseConfigRepositoryImpl implements BaseConfigRepository {
  final BaseConfigLocalDataSource baseConfigLocalDataSource;

  BaseConfigRepositoryImpl({required this.baseConfigLocalDataSource});

  @override
  Either<Failure, BaseConfig?> getBaseConfig() {
    try {
      final baseConfig = baseConfigLocalDataSource.getBaseConfig();
      return Right(baseConfig);
    } on CacheException catch (e) {
      return Left(
        CacheFailure(
          title: e.title,
          message: e.message,
        ),
      );
    } on Exception catch (e) {
      return Left(
        UnexpectedFailure(
          message: e.toString(),
        ),
      );
    }
  }

  @override
  Future<Either<Failure, void>> setFirstAccess(
      {required bool isFirstAccess}) async {
    try {
      await baseConfigLocalDataSource.setFirstAccess(
        isFirstAccess: isFirstAccess,
      );
      return const Right(null);
    } on CacheException catch (e) {
      return Left(
        CacheFailure(
          title: e.title,
          message: e.message,
        ),
      );
    } on Exception catch (e) {
      return Left(
        UnexpectedFailure(
          message: e.toString(),
        ),
      );
    }
  }
}
