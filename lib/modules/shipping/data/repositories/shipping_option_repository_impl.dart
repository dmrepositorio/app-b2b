// Package imports:
import 'package:dartz/dartz.dart';

// Project imports:
import 'package:app_jspecas/core/errors/exceptions.dart';
import 'package:app_jspecas/core/errors/failures.dart';
import 'package:app_jspecas/modules/shipping/data/datasources/shipping_option/shipping_option_local_datasource.dart';
import 'package:app_jspecas/modules/shipping/data/datasources/shipping_option/shipping_option_remote_datasource.dart';
import 'package:app_jspecas/modules/shipping/data/models/shipping_option_model.dart';
import 'package:app_jspecas/modules/shipping/domain/entities/shipping_option.dart';
import 'package:app_jspecas/modules/shipping/domain/repositories/shipping_option_repository.dart';

class ShippingOptionRepositoryImpl implements ShippingOptionRepository {
  final ShippingOptionLocalDataSource localDataSource;
  final ShippingOptionRemoteDataSource remoteDataSource;

  ShippingOptionRepositoryImpl({
    required this.localDataSource,
    required this.remoteDataSource,
  });

  @override
  Future<Either<Failure, List<ShippingOption>>> getShippingOptions() async {
    try {
      final remoteShippingOptions = await remoteDataSource.getShippingOptions();

      return Right(remoteShippingOptions);
    } on ServerException catch (e) {
      return Left(
        ServerFailure(
          title: e.title,
          statusCode: e.statusCode,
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
  Either<Failure, ShippingOption?> retrieveShippingOption() {
    try {
      final shippingOption = localDataSource.getShippingOption();

      return Right(shippingOption);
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
  Future<Either<Failure, void>> saveShippingOption(
      {required ShippingOption shippingOption}) async {
    try {
      final savedShippingOption = await localDataSource.cacheShippingOption(
        shippingOptionToCache:
            ShippingOptionModel.fromEntity(entity: shippingOption),
      );

      if (!savedShippingOption) {
        return Left(
          CacheFailure(
            title: 'Erro ao salvar opção de frete',
            message: 'Nenhuma opção de frete encontrada',
          ),
        );
      }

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

  @override
  Future<Either<Failure, void>> deleteShippingOption() async {
    try {
      final result = await localDataSource.deleteShippingOption();

      if (!result) {
        return Left(
          CacheFailure(
            title: 'Erro Local',
            message: 'Não foi possível apagar a opção de frete',
          ),
        );
      }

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
