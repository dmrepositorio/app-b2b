// Package imports:
import 'package:app_jspecas/modules/order/domain/entities/simulate_order_shipping.dart';
import 'package:dartz/dartz.dart';

// Project imports:
import 'package:app_jspecas/core/domain/usecases/usecase.dart';
import 'package:app_jspecas/core/errors/failures.dart';
import 'package:app_jspecas/modules/order/domain/repositories/order_repository.dart';

class GenerateShippingOrder
    extends UseCase<List<SimulateOrderShipping>, GenerateShippingOrderParams> {
  final OrderRepository repository;

  GenerateShippingOrder({required this.repository});

  @override
  Future<Either<Failure, List<SimulateOrderShipping>>> call(
    GenerateShippingOrderParams params,
  ) async {
    return repository.generateShippingOrder(
      orderId: params.orderId,
    );
  }
}

class GenerateShippingOrderParams {
  final num orderId;

  GenerateShippingOrderParams({
    required this.orderId,
  });
}
