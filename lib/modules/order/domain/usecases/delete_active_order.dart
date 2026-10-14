// Package imports:
import 'package:dartz/dartz.dart';

// Project imports:
import 'package:app_jspecas/core/domain/usecases/usecase.dart';
import 'package:app_jspecas/core/errors/failures.dart';
import 'package:app_jspecas/modules/order/domain/repositories/order_repository.dart';

class DeleteActiveOrder extends UseCase<void, NoParams> {
  final OrderRepository repository;

  DeleteActiveOrder({required this.repository});

  @override
  Future<Either<Failure, void>> call(NoParams params) async {
    return await repository.deleteActiveOrder();
  }
}
