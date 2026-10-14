// Package imports:
import 'package:dartz/dartz.dart';

// Project imports:
import 'package:app_jspecas/core/errors/exceptions.dart';
import 'package:app_jspecas/core/errors/failures.dart';
import 'package:app_jspecas/modules/order/modules/operation/data/datasources/operation_local_datasource.dart';
import 'package:app_jspecas/modules/order/modules/operation/data/datasources/operation_remote_datasource.dart';
import 'package:app_jspecas/modules/order/modules/operation/data/models/operation_model.dart';
import 'package:app_jspecas/modules/order/modules/operation/domain/entities/operation.dart';
import 'package:app_jspecas/modules/order/modules/operation/domain/repositories/operation_repository.dart';

class OperationRepositoryImpl implements OperationRepository {
  final OperationLocalDataSource localDataSource;
  final OperationRemoteDataSource remoteDataSource;

  OperationRepositoryImpl({
    required this.localDataSource,
    required this.remoteDataSource,
  });

  @override
  Future<Either<Failure, List<Operation>>> getOperations() async {
    try {
      final remoteOperations = await remoteDataSource.getOperations();

      return Right(remoteOperations);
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
  Either<Failure, Operation?> retrieveOperation() {
    try {
      final localOperation = localDataSource.getOperation();

      return Right(localOperation);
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
  Future<Either<Failure, void>> saveOperation(
      {required Operation operation}) async {
    try {
      final saveOperationResult = await localDataSource.saveOperation(
        operation: OperationModel.fromEntity(operation: operation),
      );

      if (!saveOperationResult) {
        return Left(
          CacheFailure(
            title: 'Erro ao salvar operação',
            message: 'Nenhuma operação foi salva',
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
