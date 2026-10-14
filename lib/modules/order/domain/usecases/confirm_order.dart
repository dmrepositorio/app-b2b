// Package imports:
import 'package:dartz/dartz.dart';

// Project imports:
import 'package:app_jspecas/core/domain/usecases/usecase.dart';
import 'package:app_jspecas/core/errors/failures.dart';
import 'package:app_jspecas/modules/order/domain/entities/order_result.dart';
import 'package:app_jspecas/modules/order/domain/repositories/order_repository.dart';

class ConfirmOrder extends UseCase<OrderResult, ConfirmOrderParams> {
  final OrderRepository repository;

  ConfirmOrder({required this.repository});

  @override
  Future<Either<Failure, OrderResult>> call(ConfirmOrderParams params) async {
    return await repository.confirmOrder(orderId: params.orderId);
  }
}

class ConfirmOrderParams {
  final int orderId;

  ConfirmOrderParams({required this.orderId});
}
