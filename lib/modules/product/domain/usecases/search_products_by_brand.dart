import 'package:app_jspecas/core/domain/usecases/usecase.dart';
import 'package:app_jspecas/core/errors/failures.dart';
import 'package:app_jspecas/modules/product/domain/entities/product_listing.dart';
import 'package:app_jspecas/modules/product/domain/repositories/product_repository.dart';
import 'package:dartz/dartz.dart';

class SearchProductsByBrand
    extends UseCase<List<ProductListing>, SearchProductsByBrandParams> {
  final ProductRepository repository;

  SearchProductsByBrand({required this.repository});

  @override
  Future<Either<Failure, List<ProductListing>>> call(
      SearchProductsByBrandParams params) async {
    return await repository.searchProductsByBrand(
      brandId: params.brandId,
    );
  }
}

class SearchProductsByBrandParams {
  final String brandId;

  SearchProductsByBrandParams({
    required this.brandId,
  });
}
