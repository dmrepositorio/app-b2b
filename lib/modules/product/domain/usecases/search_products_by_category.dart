import 'package:app_jspecas/core/domain/usecases/usecase.dart';
import 'package:app_jspecas/core/errors/failures.dart';
import 'package:app_jspecas/modules/product/domain/entities/product_listing.dart';
import 'package:app_jspecas/modules/product/domain/repositories/product_repository.dart';
import 'package:dartz/dartz.dart';

class SearchProductsByCategory
    extends UseCase<List<ProductListing>, SearchProductsByCategoryParams> {
  final ProductRepository repository;

  SearchProductsByCategory({required this.repository});

  @override
  Future<Either<Failure, List<ProductListing>>> call(
      SearchProductsByCategoryParams params) async {
    return await repository.searchProductsByCategory(
      categoryId: params.categoryId,
    );
  }
}

class SearchProductsByCategoryParams {
  final String categoryId;

  SearchProductsByCategoryParams({
    required this.categoryId,
  });
}
