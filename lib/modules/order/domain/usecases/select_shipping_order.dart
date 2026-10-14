// Package imports:
import 'package:dartz/dartz.dart';

// Project imports:
import 'package:app_jspecas/core/domain/usecases/usecase.dart';
import 'package:app_jspecas/core/errors/failures.dart';
import 'package:app_jspecas/modules/order/domain/repositories/order_repository.dart';

class SelectShippingOrder extends UseCase<void, SelectShippingOrderParams> {
  final OrderRepository repository;

  SelectShippingOrder({required this.repository});

  @override
  Future<Either<Failure, void>> call(
    SelectShippingOrderParams params,
  ) async {
    return repository.selectShippingOrder(
      orderId: params.orderId,
      simulateId: params.simulateId,
    );
  }
}

class SelectShippingOrderParams {
  final num orderId;
  final num simulateId;

  SelectShippingOrderParams({
    required this.orderId,
    required this.simulateId,
  });
}
