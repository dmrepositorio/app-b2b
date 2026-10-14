// Package imports:
import 'package:dartz/dartz.dart';

// Project imports:
import 'package:app_jspecas/core/domain/usecases/usecase.dart';
import 'package:app_jspecas/core/errors/failures.dart';
import 'package:app_jspecas/modules/order/domain/repositories/order_repository.dart';

class DeleteOrder extends UseCase<void, DeleteOrderParams> {
  final OrderRepository repository;

  DeleteOrder({required this.repository});

  @override
  Future<Either<Failure, void>> call(DeleteOrderParams params) async {
    return await repository.deleteOrder(
      orderId: params.orderId,
      operationType: params.operationType,
    );
  }
}

class DeleteOrderParams {
  final int orderId;
  final int operationType;

  DeleteOrderParams({
    required this.orderId,
    required this.operationType,
  });
}
