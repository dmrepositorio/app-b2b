import 'package:app_jspecas/core/domain/usecases/usecase.dart';
import 'package:app_jspecas/core/errors/failures.dart';
import 'package:app_jspecas/modules/order/domain/entities/order.dart';
import 'package:app_jspecas/modules/order/domain/repositories/order_repository.dart';
import 'package:dartz/dartz.dart' show Either;

class UpdateOrderNegotiationType
    extends UseCase<Order, UpdateOrderNegotiationTypeParams> {
  final OrderRepository repository;

  UpdateOrderNegotiationType({required this.repository});

  @override
  Future<Either<Failure, Order>> call(
      UpdateOrderNegotiationTypeParams params) async {
    return await repository.updateOrderNegotiationType(
      orderId: params.orderId,
      negotiationTypeId: params.negotiationTypeId,
    );
  }
}

class UpdateOrderNegotiationTypeParams {
  final num orderId;
  final num negotiationTypeId;

  UpdateOrderNegotiationTypeParams({
    required this.orderId,
    required this.negotiationTypeId,
  });
}
