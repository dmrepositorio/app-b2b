import 'package:app_jspecas/core/domain/usecases/usecase.dart';
import 'package:app_jspecas/core/errors/failures.dart';
import 'package:app_jspecas/modules/order/domain/entities/order_result.dart';
import 'package:app_jspecas/modules/order/domain/repositories/order_repository.dart';
import 'package:dartz/dartz.dart';

class InitiateExternalUserOrder
    extends UseCase<OrderResult, InitiateExternalUserOrderParams> {
  final OrderRepository repository;

  InitiateExternalUserOrder({
    required this.repository,
  });

  @override
  Future<Either<Failure, OrderResult>> call(
      InitiateExternalUserOrderParams params) {
    return repository.initiateExternalUserOrder(
      sellerId: params.sellerId,
      companyId: params.companyId,
      negotiationCompanyId: params.negotiationCompanyId,
      operationTypeId: params.operationTypeId,
      customerId: params.customerId,
      pricingTableId: params.pricingTableId,
      resultCenterId: params.resultCenterId,
    );
  }
}

class InitiateExternalUserOrderParams {
  final num sellerId;
  final num companyId;
  final num negotiationCompanyId;
  final num operationTypeId;
  final num customerId;
  final num pricingTableId;
  final num resultCenterId;

  InitiateExternalUserOrderParams({
    required this.sellerId,
    required this.companyId,
    required this.negotiationCompanyId,
    required this.operationTypeId,
    required this.customerId,
    required this.pricingTableId,
    required this.resultCenterId,
  });
}
