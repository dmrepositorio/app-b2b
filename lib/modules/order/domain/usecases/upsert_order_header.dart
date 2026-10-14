// Package imports:

// Package imports:
import 'package:app_jspecas/modules/order/presentation/bloc/order_wallet/order_wallet_state.dart';
import 'package:dartz/dartz.dart' show Either;

// Project imports:
import 'package:app_jspecas/core/domain/usecases/usecase.dart';
import 'package:app_jspecas/core/errors/failures.dart';
import 'package:app_jspecas/modules/order/domain/entities/order_header.dart';
import 'package:app_jspecas/modules/order/domain/repositories/order_repository.dart';

class UpsertOrderHeader extends UseCase<int, UpsertOrderHeaderParams> {
  UpsertOrderHeader({required this.repository});

  final OrderRepository repository;

  @override
  Future<Either<Failure, int>> call(UpsertOrderHeaderParams params) async {
    return await repository.upsertOrderHeader(
      orderHeader: params.orderHeader,
      status: params.status,
      digitalOrigin: params.digitalOrigin,
      platform: params.platform,
      stage: params.stage,
    );
  }
}

class UpsertOrderHeaderParams {
  final OrderHeader orderHeader;
  String? status;
  String? digitalOrigin;
  String? platform;
  final OrderWalletStage stage;

  UpsertOrderHeaderParams({
    required this.orderHeader,
    this.status,
    this.digitalOrigin,
    this.platform,
    required this.stage,
  });
}
