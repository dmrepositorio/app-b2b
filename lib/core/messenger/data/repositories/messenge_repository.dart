// Package imports:
import 'package:app_jspecas/core/messenger/data/datasources/messenger_remote_datasource.dart';
import 'package:app_jspecas/core/messenger/domain/entities/messenge_send.dart';
import 'package:app_jspecas/core/messenger/domain/repositories/messenger_repository.dart';
import 'package:dartz/dartz.dart';

// Project imports:
import 'package:app_jspecas/core/errors/exceptions.dart';
import 'package:app_jspecas/core/errors/failures.dart';

class MessengeRepositoryImpl implements MessengerRepository {
  final MessengerRemoteDatasource remoteDataSource;

  MessengeRepositoryImpl({
    required this.remoteDataSource,
  });

  @override
  Future<Either<Failure, void>> sendMessenge(
      MessengeSending messengeSending) async {
    try {
      final messageStatus =
          await remoteDataSource.sendMessenge(messengeSending);

      return Right(messageStatus);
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
