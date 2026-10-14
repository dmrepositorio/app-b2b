// Package imports:
import 'package:dartz/dartz.dart';

// Project imports:
import 'package:app_jspecas/core/domain/usecases/usecase.dart';
import 'package:app_jspecas/core/errors/failures.dart';
import 'package:app_jspecas/modules/product/domain/entities/product.dart';
import 'package:app_jspecas/modules/product/domain/repositories/product_repository.dart';

class GetSimilarProducts
    extends UseCase<List<Product>, GetSimilarProductsParams> {
  final ProductRepository repository;

  GetSimilarProducts({required this.repository});

  @override
  Future<Either<Failure, List<Product>>> call(
    GetSimilarProductsParams params,
  ) async {
    return await repository.getSimilarProducts(
      partNumber: params.partNumber,
      companyId: params.companyId,
      customer: params.customer,
      pricingTableId: params.pricingTableId,
    );
  }
}

class GetSimilarProductsParams {
  final String partNumber;
  final String companyId;
  final String customer;
  final String pricingTableId;

  GetSimilarProductsParams({
    required this.partNumber,
    required this.companyId,
    required this.customer,
    required this.pricingTableId,
  });
}
