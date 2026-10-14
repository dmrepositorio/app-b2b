// Package imports:
import 'package:dartz/dartz.dart';

// Project imports:
import 'package:app_jspecas/core/domain/usecases/usecase.dart';
import 'package:app_jspecas/core/errors/failures.dart';
import 'package:app_jspecas/modules/clearance/domain/entities/clearance.dart';
import 'package:app_jspecas/modules/order/domain/entities/order_item.dart';
import 'package:app_jspecas/modules/order/domain/entities/order_item_result.dart';
import 'package:app_jspecas/modules/order/domain/repositories/order_repository.dart';

class UpsertOrderItem extends UseCase<Either<List<Clearance>, OrderItemResult>,
    UpsertOrderItemParams> {
  final OrderRepository repository;

  UpsertOrderItem({required this.repository});

  @override
  Future<Either<Failure, Either<List<Clearance>, OrderItemResult>>> call(
    UpsertOrderItemParams params,
  ) async {
    return await repository.upsertOrderItem(
      orderItem: params.orderItem,
      status: params.status,
    );
  }
}

class UpsertOrderItemParams {
  final OrderItem orderItem;
  String? status;

  UpsertOrderItemParams({
    required this.orderItem,
    this.status,
  });
}
