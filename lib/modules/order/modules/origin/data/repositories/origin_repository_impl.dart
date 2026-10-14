// Package imports:
import 'package:dartz/dartz.dart';

// Project imports:
import 'package:app_jspecas/core/errors/exceptions.dart';
import 'package:app_jspecas/core/errors/failures.dart';
import 'package:app_jspecas/modules/order/modules/origin/data/datasources/origin_local_datasource.dart';
import 'package:app_jspecas/modules/order/modules/origin/data/datasources/origin_remote_datasource.dart';
import 'package:app_jspecas/modules/order/modules/origin/data/models/origin_model.dart';
import 'package:app_jspecas/modules/order/modules/origin/domain/entities/origin.dart';
import 'package:app_jspecas/modules/order/modules/origin/domain/repositories/origin_repository.dart';

class OriginRepositoryImpl extends OriginRepository {
  final OriginLocalDataSource localDataSource;
  final OriginRemoteDataSource remoteDataSource;

  OriginRepositoryImpl({
    required this.localDataSource,
    required this.remoteDataSource,
  });

  @override
  Future<Either<Failure, List<Origin>>> getOrigins() async {
    try {
      final remoteOrigins = await remoteDataSource.getOrigins();

      return Right(remoteOrigins);
    } on ServerException catch (e) {
      return Left(
        ServerFailure(
          statusCode: e.statusCode,
          title: e.title,
          message: e.message,
          show: e.show,
          traceId: e.traceId,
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
  Either<Failure, Origin?> retrieveOrigin() {
    try {
      final origin = localDataSource.getOrigin();

      return Right(origin);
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
  Future<Either<Failure, void>> saveOrigin({required Origin origin}) async {
    try {
      final saveOriginResult = await localDataSource.saveOrigin(
        origin: OriginModel.fromEntity(origin: origin),
      );

      if (!saveOriginResult) {
        return Left(
          CacheFailure(
            title: 'Erro ao salvar natureza',
            message: 'Nenhuma natureza foi salva',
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
