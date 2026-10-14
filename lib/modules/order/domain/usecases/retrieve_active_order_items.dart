import 'package:app_jspecas/core/domain/usecases/usecase.dart';
import 'package:app_jspecas/core/errors/failures.dart';
import 'package:app_jspecas/modules/order/domain/entities/order_item.dart';
import 'package:app_jspecas/modules/order/domain/repositories/order_repository.dart';
import 'package:dartz/dartz.dart';

class RetrieveActiveOrderItems extends UseCaseSync<List<OrderItem>, NoParams> {
  final OrderRepository repository;

  RetrieveActiveOrderItems({required this.repository});

  @override
  Either<Failure, List<OrderItem>> call(NoParams params) {
    return repository.retrieveActiveOrderItems();
  }
}
