// Package imports:
import 'package:dartz/dartz.dart';

// Project imports:
import 'package:app_jspecas/core/domain/usecases/usecase.dart';
import 'package:app_jspecas/core/errors/failures.dart';
import 'package:app_jspecas/modules/order/modules/operation/domain/entities/operation.dart';
import 'package:app_jspecas/modules/order/modules/operation/domain/repositories/operation_repository.dart';

class RetrieveOperation extends UseCaseSync<Operation?, NoParams> {
  final OperationRepository repository;

  RetrieveOperation({required this.repository});

  @override
  Either<Failure, Operation?> call(NoParams params) {
    return repository.retrieveOperation();
  }
}
