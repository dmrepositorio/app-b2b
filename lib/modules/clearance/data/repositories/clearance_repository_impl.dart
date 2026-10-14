// Package imports:
import 'package:dartz/dartz.dart';

// Project imports:
import 'package:app_jspecas/core/errors/exceptions.dart';
import 'package:app_jspecas/core/errors/failures.dart';
import 'package:app_jspecas/modules/clearance/data/datasources/clearance_remote_datasource.dart';
import 'package:app_jspecas/modules/clearance/domain/entities/clearance.dart';
import 'package:app_jspecas/modules/clearance/domain/repositories/clearance_repository.dart';

class ClearanceRepositoryImpl implements ClearanceRepository {
  final ClearanceRemoteDataSource clearanceRemoteDataSource;

  ClearanceRepositoryImpl({required this.clearanceRemoteDataSource});

  @override
  Future<Either<Failure, List<Clearance>>> getClearancesByOrderId(
      {required num orderId}) async {
    try {
      final clearances = await clearanceRemoteDataSource.getClearancesByOrderId(
        orderId: orderId,
      );

      return Right(clearances);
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
