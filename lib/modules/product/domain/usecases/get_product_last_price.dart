// Package imports:
import 'package:app_jspecas/modules/product/domain/entities/product_last_price.dart';
import 'package:dartz/dartz.dart';

// Project imports:
import 'package:app_jspecas/core/domain/usecases/usecase.dart';
import 'package:app_jspecas/core/errors/failures.dart';
import 'package:app_jspecas/modules/product/domain/repositories/product_repository.dart';

class GetProductLastPrice
    extends UseCase<ProductLastPrice, GetProductLastPriceParams> {
  final ProductRepository repository;

  GetProductLastPrice({required this.repository});

  @override
  Future<Either<Failure, ProductLastPrice>> call(
    GetProductLastPriceParams params,
  ) async {
    return await repository.getLastPriceProduct(
      productId: params.productId,
      customerId: params.customerId,
    );
  }
}

class GetProductLastPriceParams {
  final String productId;

  final String customerId;

  GetProductLastPriceParams({
    required this.productId,
    required this.customerId,
  });
}
