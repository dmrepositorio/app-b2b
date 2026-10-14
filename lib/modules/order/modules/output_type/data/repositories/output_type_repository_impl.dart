// Package imports:
import 'package:dartz/dartz.dart';

// Project imports:
import 'package:app_jspecas/core/errors/exceptions.dart';
import 'package:app_jspecas/core/errors/failures.dart';
import 'package:app_jspecas/modules/order/modules/output_type/data/datasources/output_type_remote_datasource.dart';
import 'package:app_jspecas/modules/order/modules/output_type/domain/entities/output_type.dart';
import 'package:app_jspecas/modules/order/modules/output_type/domain/repositories/output_type_repository.dart';

class OutputTypeRepositoryuImpl implements OutputTypeRepository {
  final OutputTypeRemoteDatasource outputTypeRemoteDatasource;

  OutputTypeRepositoryuImpl({
    required this.outputTypeRemoteDatasource,
  });

  @override
  Future<Either<Failure, List<OutputType>>> getOutputTypes() async {
    try {
      final outputTypes = await outputTypeRemoteDatasource.getOutputTypes();
      return Right(outputTypes);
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
