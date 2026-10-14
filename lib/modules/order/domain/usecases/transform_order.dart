import 'package:app_jspecas/core/domain/usecases/usecase.dart';
import 'package:app_jspecas/core/errors/failures.dart';
import 'package:app_jspecas/modules/order/domain/entities/order.dart';
import 'package:app_jspecas/modules/order/domain/repositories/order_repository.dart';
import 'package:dartz/dartz.dart' show Either;

class TransformOrder extends UseCase<num, TransformOrderParams> {
  final OrderRepository repository;

  TransformOrder({required this.repository});

  @override
  Future<Either<Failure, num>> call(TransformOrderParams params) async {
    return await repository.transformOrder(
      order: params.order,
      allowPartial: params.allowPartial,
      confirm: params.confirm,
    );
  }
}

class TransformOrderParams {
  final Order order;
  final bool allowPartial;
  final bool confirm;

  TransformOrderParams({
    required this.order,
    required this.allowPartial,
    required this.confirm,
  });
}
