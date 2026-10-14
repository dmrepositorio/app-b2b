// Package imports:
import 'package:dartz/dartz.dart';

// Project imports:
import 'package:app_jspecas/core/domain/usecases/usecase.dart';
import 'package:app_jspecas/core/errors/failures.dart';
import 'package:app_jspecas/modules/order/modules/negotiation/domain/entities/negotiation.dart';
import 'package:app_jspecas/modules/order/modules/negotiation/domain/repositories/negotiation_repository.dart';

class GetNegotiationsByOperationType
    extends UseCase<List<Negotiation>, GetNegotiationsByOperationTypeParams> {
  final NegotiationRepository repository;

  GetNegotiationsByOperationType({required this.repository});

  @override
  Future<Either<Failure, List<Negotiation>>> call(
      GetNegotiationsByOperationTypeParams params) async {
    return await repository.getNegotiationsByOperationType(
      operationTypeId: params.operationTypeId,
    );
  }
}

class GetNegotiationsByOperationTypeParams {
  final num operationTypeId;

  GetNegotiationsByOperationTypeParams({
    required this.operationTypeId,
  });
}
