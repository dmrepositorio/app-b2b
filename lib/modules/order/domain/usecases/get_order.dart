// Package imports:
import 'package:dartz/dartz.dart' show Either;

// Project imports:
import 'package:app_jspecas/core/domain/usecases/usecase.dart';
import 'package:app_jspecas/core/errors/failures.dart';
import 'package:app_jspecas/modules/order/domain/entities/order.dart';
import 'package:app_jspecas/modules/order/domain/repositories/order_repository.dart';

class GetOrder extends UseCase<Order, GetOrderParams> {
  final OrderRepository repository;

  GetOrder({required this.repository});

  @override
  Future<Either<Failure, Order>> call(GetOrderParams params) async {
    return await repository.getOrder(
      id: params.id,
      pricingTableId: params.pricingTableId,
      companyId: params.companyId,
    );
  }
}

class GetOrderParams {
  final int id;
  final int pricingTableId;
  final int companyId;

  GetOrderParams({
    required this.id,
    required this.pricingTableId,
    required this.companyId,
  });
}
