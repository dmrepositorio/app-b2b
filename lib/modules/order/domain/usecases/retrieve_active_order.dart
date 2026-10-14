// Package imports:
import 'package:dartz/dartz.dart' show Either;

// Project imports:
import 'package:app_jspecas/core/domain/usecases/usecase.dart';
import 'package:app_jspecas/core/errors/failures.dart';
import 'package:app_jspecas/modules/order/domain/entities/active_order.dart';
import 'package:app_jspecas/modules/order/domain/repositories/order_repository.dart';

class RetrieveActiveOrder extends UseCaseSync<ActiveOrder?, NoParams> {
  RetrieveActiveOrder({required this.repository});

  final OrderRepository repository;

  @override
  Either<Failure, ActiveOrder?> call(NoParams params) {
    return repository.retrieveActiveOrder();
  }
}
