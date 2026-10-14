// Package imports:
import 'package:dartz/dartz.dart';

// Project imports:
import 'package:app_jspecas/core/domain/usecases/usecase.dart';
import 'package:app_jspecas/core/errors/failures.dart';
import 'package:app_jspecas/modules/order/domain/entities/active_order.dart';
import 'package:app_jspecas/modules/order/domain/repositories/order_repository.dart';

class SaveActiveOrder extends UseCase<void, SaveActiveOrderParams> {
  SaveActiveOrder({required this.repository});

  final OrderRepository repository;

  @override
  Future<Either<Failure, void>> call(SaveActiveOrderParams params) async {
    return await repository.saveActiveOrder(activeOrder: params.activeOrder);
  }
}

class SaveActiveOrderParams {
  final ActiveOrder activeOrder;
  SaveActiveOrderParams({
    required this.activeOrder,
  });
}
