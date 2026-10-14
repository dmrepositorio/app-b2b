// Package imports:
import 'package:dartz/dartz.dart';

// Project imports:
import 'package:app_jspecas/core/domain/usecases/usecase.dart';
import 'package:app_jspecas/core/errors/failures.dart';
import 'package:app_jspecas/modules/clearance/domain/entities/clearance.dart';
import 'package:app_jspecas/modules/clearance/domain/repositories/clearance_repository.dart';

class GetClearancesByOrderId
    extends UseCase<List<Clearance>, GetClearancesByOrderIdParams> {
  final ClearanceRepository repository;

  GetClearancesByOrderId({required this.repository});

  @override
  Future<Either<Failure, List<Clearance>>> call(
    GetClearancesByOrderIdParams params,
  ) async {
    return await repository.getClearancesByOrderId(
      orderId: params.orderId,
    );
  }
}

class GetClearancesByOrderIdParams {
  final num orderId;

  GetClearancesByOrderIdParams({
    required this.orderId,
  });
}
