// Package imports:
import 'package:dartz/dartz.dart';

// Project imports:
import 'package:app_jspecas/core/domain/usecases/usecase.dart';
import 'package:app_jspecas/core/errors/failures.dart';
import 'package:app_jspecas/modules/order/modules/operation/domain/entities/operation.dart';
import 'package:app_jspecas/modules/order/modules/operation/domain/repositories/operation_repository.dart';

class GetOperations extends UseCase<List<Operation>, NoParams> {
  final OperationRepository repository;

  GetOperations({required this.repository});

  @override
  Future<Either<Failure, List<Operation>>> call(NoParams params) async {
    return await repository.getOperations();
  }
}
