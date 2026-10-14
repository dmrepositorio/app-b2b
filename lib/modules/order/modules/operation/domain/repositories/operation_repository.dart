// Package imports:
import 'package:dartz/dartz.dart';

// Project imports:
import 'package:app_jspecas/core/errors/failures.dart';
import 'package:app_jspecas/modules/order/modules/operation/domain/entities/operation.dart';

abstract class OperationRepository {
  Future<Either<Failure, List<Operation>>> getOperations();
  Future<Either<Failure, void>> saveOperation({required Operation operation});
  Either<Failure, Operation?> retrieveOperation();
}
