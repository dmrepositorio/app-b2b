// Package imports:
import 'package:dartz/dartz.dart';

// Project imports:
import 'package:app_jspecas/core/domain/usecases/usecase.dart';
import 'package:app_jspecas/core/errors/failures.dart';
import 'package:app_jspecas/modules/product/domain/entities/product.dart';
import 'package:app_jspecas/modules/product/domain/repositories/product_repository.dart';

class SearchCategoryProducts
    extends UseCase<List<Product>, SearchCategoryProductsParams> {
  final ProductRepository repository;

  SearchCategoryProducts({required this.repository});

  @override
  Future<Either<Failure, List<Product>>> call(
      SearchCategoryProductsParams params) async {
    return await repository.searchCategoryProducts(
      categoryId: params.categoryId,
      page: params.page,
      companyId: params.companyId,
      pricingTableId: params.pricingTableId,
      pricingTableNumber: params.pricingTableNumber,
    );
  }
}

class SearchCategoryProductsParams {
  final String? categoryId;
  final int page;
  final String companyId;
  final String pricingTableId;
  final String pricingTableNumber;

  SearchCategoryProductsParams({
    this.categoryId,
    required this.page,
    required this.companyId,
    required this.pricingTableId,
    required this.pricingTableNumber,
  });
}
