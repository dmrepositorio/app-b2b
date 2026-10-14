import 'package:app_jspecas/core/domain/usecases/usecase.dart';
import 'package:app_jspecas/core/errors/failures.dart';
import 'package:app_jspecas/modules/product/domain/entities/product_listing.dart';
import 'package:app_jspecas/modules/product/domain/repositories/product_repository.dart';
import 'package:dartz/dartz.dart';

class SearchProductsByPromotions
    extends UseCase<List<ProductListing>, SearchProductsByPromotionsParams> {
  final ProductRepository repository;

  SearchProductsByPromotions({required this.repository});

  @override
  Future<Either<Failure, List<ProductListing>>> call(
      SearchProductsByPromotionsParams params) async {
    return await repository.searchProductsByPromotions(
      promotionIds: params.promotionIds,
    );
  }
}

class SearchProductsByPromotionsParams {
  final List<String> promotionIds;

  SearchProductsByPromotionsParams({
    required this.promotionIds,
  });
}
