// Package imports:
import 'package:dartz/dartz.dart';

// Project imports:
import 'package:app_jspecas/core/domain/usecases/usecase.dart';
import 'package:app_jspecas/core/errors/failures.dart';
import 'package:app_jspecas/modules/order/domain/repositories/order_repository.dart';
import 'package:app_jspecas/modules/order/presentation/bloc/order_wallet/order_wallet_state.dart';

class UpdateOrderStage extends UseCase<void, UpdateOrderStageParams> {
  final OrderRepository repository;

  UpdateOrderStage({required this.repository});

  @override
  Future<Either<Failure, void>> call(UpdateOrderStageParams params) async {
    return await repository.updateOrderStage(stage: params.stage);
  }
}

class UpdateOrderStageParams {
  final OrderWalletStage stage;

  UpdateOrderStageParams({required this.stage});
}
