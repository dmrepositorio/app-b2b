import 'package:app_jspecas/core/domain/usecases/usecase.dart';
import 'package:app_jspecas/core/errors/failures.dart';
import 'package:app_jspecas/modules/product/domain/entities/product_price.dart';
import 'package:app_jspecas/modules/product/domain/repositories/product_repository.dart';
import 'package:dartz/dartz.dart';

class GetProductsPrices
    extends UseCase<List<ProductPrice>, GetProductsPricesParams> {
  final ProductRepository repository;

  GetProductsPrices({required this.repository});

  @override
  Future<Either<Failure, List<ProductPrice>>> call(
      GetProductsPricesParams params) async {
    return await repository.getProductsPrices(
      productIds: params.productIds,
    );
  }
}

class GetProductsPricesParams {
  final List<String> productIds;

  GetProductsPricesParams({
    required this.productIds,
  });
}
