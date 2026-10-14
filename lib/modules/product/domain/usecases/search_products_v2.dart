import 'package:app_jspecas/core/domain/usecases/usecase.dart';
import 'package:app_jspecas/core/errors/failures.dart';
import 'package:app_jspecas/modules/product/domain/entities/product_listing.dart';
import 'package:app_jspecas/modules/product/domain/repositories/product_repository.dart';
import 'package:dartz/dartz.dart';

class SearchProductsV2
    extends UseCase<List<ProductListing>, SearchProductsV2Params> {
  final ProductRepository repository;

  SearchProductsV2({required this.repository});

  @override
  Future<Either<Failure, List<ProductListing>>> call(
      SearchProductsV2Params params) async {
    return await repository.searchProductsV2(
      query: params.query,
      type: params.type,
    );
  }
}

class SearchProductsV2Params {
  final String query;
  final SearchProductListingType type;

  SearchProductsV2Params({
    required this.query,
    this.type = SearchProductListingType.name,
  });
}
