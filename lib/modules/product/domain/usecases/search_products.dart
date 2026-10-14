// Package imports:
import 'package:dartz/dartz.dart';

// Project imports:
import 'package:app_jspecas/core/domain/usecases/usecase.dart';
import 'package:app_jspecas/core/errors/failures.dart';
import 'package:app_jspecas/core/presentation/bloc/search_bar/search_bar_cubit.dart';
import 'package:app_jspecas/modules/product/domain/entities/product.dart';
import 'package:app_jspecas/modules/product/domain/repositories/product_repository.dart';

enum SortType { asc, desc }

extension SearchProductsExtension on SortType {
  String get value {
    switch (this) {
      case SortType.asc:
        return 'asc';
      case SortType.desc:
        return 'desc';
    }
  }
}

class SearchProducts extends UseCase<List<Product>, SearchProductsParams> {
  final ProductRepository repository;

  SearchProducts({required this.repository});

  @override
  Future<Either<Failure, List<Product>>> call(
      SearchProductsParams params) async {
    return await repository.searchProducts(
      query: params.query,
      categoryIds: params.categoryIds,
      category: params.category,
      brandId: params.brandId,
      promotionIds: params.promotionIds,
      promotionCompany: params.promotionCompany,
      sortType: params.sortType,
      page: params.page,
      companyId: params.companyId,
      pricingTableId: params.pricingTableId,
      pricingTableNumber: params.pricingTableNumber,
      searchFilterType: params.filterType,
      imageFilter: params.imageFilter,
    );
  }
}

class SearchProductsParams {
  final String? query;
  final List<String>? categoryIds;
  final String? category;
  final String? brandId;
  final String? promotionIds;
  final String? promotionCompany;
  final SortType? sortType;
  final int page;
  final String companyId;
  final String pricingTableId;
  final String pricingTableNumber;
  final SearchFilterType filterType;
  final bool imageFilter;

  SearchProductsParams({
    required this.page,
    required this.companyId,
    required this.pricingTableId,
    required this.pricingTableNumber,
    required this.filterType,
    this.sortType,
    this.query,
    this.categoryIds,
    this.imageFilter = false,
    this.category,
    this.brandId,
    this.promotionIds,
    this.promotionCompany,
  });
}
