// Package imports:
import 'package:dartz/dartz.dart';

// Project imports:
import 'package:app_jspecas/core/domain/usecases/usecase.dart';
import 'package:app_jspecas/core/errors/failures.dart';
import 'package:app_jspecas/modules/order/domain/repositories/order_repository.dart';
import 'package:app_jspecas/modules/order/presentation/bloc/order_wallet/order_wallet_state.dart';

class RetrieveOrderStage extends UseCaseSync<OrderWalletStage?, NoParams> {
  final OrderRepository repository;

  RetrieveOrderStage({required this.repository});

  @override
  Either<Failure, OrderWalletStage?> call(NoParams params) {
    return repository.retrieveOrderStage();
  }
}
