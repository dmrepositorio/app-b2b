// Package imports:
import 'package:dartz/dartz.dart';

// Project imports:
import 'package:app_jspecas/core/domain/usecases/usecase.dart';
import 'package:app_jspecas/core/errors/failures.dart';
import 'package:app_jspecas/modules/order/domain/repositories/order_repository.dart';

class DeleteOrderItem extends UseCase<void, DeleteOrderItemParams> {
  final OrderRepository repository;

  DeleteOrderItem({required this.repository});

  @override
  Future<Either<Failure, void>> call(DeleteOrderItemParams params) async {
    return await repository.deleteOrderItem(
      orderId: params.orderId,
      sequence: params.sequence,
    );
  }
}

class DeleteOrderItemParams {
  final int orderId;
  final int sequence;

  DeleteOrderItemParams({
    required this.orderId,
    required this.sequence,
  });
}
