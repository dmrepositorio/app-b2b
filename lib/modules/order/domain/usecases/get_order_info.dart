// Package imports:
import 'package:dartz/dartz.dart';

// Project imports:
import 'package:app_jspecas/core/domain/usecases/usecase.dart';
import 'package:app_jspecas/core/errors/failures.dart';
import 'package:app_jspecas/modules/order/domain/entities/order_info.dart';
import 'package:app_jspecas/modules/order/domain/repositories/order_repository.dart';

class GetOrderInfo extends UseCase<OrderInfo, GetOrderInfoParams> {
  final OrderRepository repository;

  GetOrderInfo({required this.repository});

  @override
  Future<Either<Failure, OrderInfo>> call(GetOrderInfoParams params) async {
    return repository.getOrderInfo(
      operationTypeId: params.operationTypeId,
    );
  }
}

class GetOrderInfoParams {
  final num operationTypeId;

  GetOrderInfoParams({
    required this.operationTypeId,
  });
}
