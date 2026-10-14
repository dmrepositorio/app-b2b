import 'package:app_jspecas/core/domain/usecases/usecase.dart';
import 'package:app_jspecas/core/errors/failures.dart';
import 'package:app_jspecas/modules/order/domain/entities/order_item.dart';
import 'package:app_jspecas/modules/order/domain/repositories/order_repository.dart';
import 'package:dartz/dartz.dart';

class UpsertActiveOrderItems
    extends UseCase<void, UpsertActiveOrderItemsParams> {
  final OrderRepository repository;

  UpsertActiveOrderItems({required this.repository});

  @override
  Future<Either<Failure, void>> call(UpsertActiveOrderItemsParams params) {
    return repository.upsertActiveOrderItems(
      orderItems: params.orderItems,
    );
  }
}

class UpsertActiveOrderItemsParams {
  final List<OrderItem> orderItems;

  UpsertActiveOrderItemsParams({required this.orderItems});
}
