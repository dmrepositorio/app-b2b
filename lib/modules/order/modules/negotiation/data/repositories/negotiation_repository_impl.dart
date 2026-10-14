// Package imports:
import 'package:dartz/dartz.dart';

// Project imports:
import 'package:app_jspecas/core/errors/exceptions.dart';
import 'package:app_jspecas/core/errors/failures.dart';
import 'package:app_jspecas/modules/order/modules/negotiation/data/datasources/negotiation_local_datasource.dart';
import 'package:app_jspecas/modules/order/modules/negotiation/data/datasources/negotiation_remote_datasource.dart';
import 'package:app_jspecas/modules/order/modules/negotiation/data/models/negotiation_model.dart';
import 'package:app_jspecas/modules/order/modules/negotiation/domain/entities/negotiation.dart';
import 'package:app_jspecas/modules/order/modules/negotiation/domain/repositories/negotiation_repository.dart';

class NegotiationRepositoryImpl implements NegotiationRepository {
  final NegotiationLocalDataSource localDataSource;
  final NegotiationRemoteDataSource remoteDataSource;

  NegotiationRepositoryImpl({
    required this.localDataSource,
    required this.remoteDataSource,
  });

  @override
  Future<Either<Failure, List<Negotiation>>> getNegotiations() async {
    try {
      final remoteNegotiations = await remoteDataSource.getNegotiations();

      return Right(remoteNegotiations);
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
  Either<Failure, Negotiation?> retrieveNegotiation() {
    try {
      final localNegotiation = localDataSource.getNegotiation();

      return Right(localNegotiation);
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
  Future<Either<Failure, Negotiation>> saveNegotiation(
      {required Negotiation negotiation}) async {
    try {
      final saveNegotiationResult = await localDataSource.saveNegotiation(
        negotiation: NegotiationModel.fromEntity(
          entity: negotiation,
        ),
      );

      if (!saveNegotiationResult) {
        return Left(
          CacheFailure(
            title: 'Erro ao salvar negociação',
            message: 'Nenhuma negociação foi salva',
          ),
        );
      }

      return Right(negotiation);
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
  Future<Either<Failure, List<Negotiation>>> getNegotiationsByOperationType(
      {required num operationTypeId}) async {
    try {
      final remoteNegotiations = await remoteDataSource
          .getNegotiationsByOperationType(operationTypeId: operationTypeId);

      return Right(remoteNegotiations);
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
}
