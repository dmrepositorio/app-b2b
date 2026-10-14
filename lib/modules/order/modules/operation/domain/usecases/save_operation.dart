// Package imports:
import 'package:dartz/dartz.dart';

// Project imports:
import 'package:app_jspecas/core/domain/usecases/usecase.dart';
import 'package:app_jspecas/core/errors/failures.dart';
import 'package:app_jspecas/modules/order/modules/operation/domain/entities/operation.dart';
import 'package:app_jspecas/modules/order/modules/operation/domain/repositories/operation_repository.dart';

class SaveOperation extends UseCase<void, SaveOperationParams> {
  final OperationRepository repository;

  SaveOperation({required this.repository});

  @override
  Future<Either<Failure, void>> call(SaveOperationParams params) async {
    return await repository.saveOperation(operation: params.operation);
  }
}

class SaveOperationParams {
  final Operation operation;

  SaveOperationParams({required this.operation});
}
