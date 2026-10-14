// Package imports:
import 'package:app_jspecas/modules/product/domain/entities/product_listing.dart';
import 'package:equatable/equatable.dart';

// Project imports:
import 'package:app_jspecas/core/errors/failures.dart';
import 'package:app_jspecas/modules/category/domain/entities/category.dart';

abstract class SearchResultState extends Equatable {}

class SearchResultInitial extends SearchResultState {
  @override
  List<Object> get props => [];
}

class SearchResultLoading extends SearchResultState {
  final List<ProductListing> oldProducts;
  final bool isFirstFetch;
  final bool isLoadingPrice;

  SearchResultLoading({
    required this.oldProducts,
    this.isFirstFetch = false,
    this.isLoadingPrice = false,
  });
  @override
  List<Object> get props => [oldProducts, isFirstFetch, isLoadingPrice];
}

class SearchResultLoaded extends SearchResultState {
  final List<ProductListing> products;
  final bool hasReachedMax;

  SearchResultLoaded({
    required this.products,
    required this.hasReachedMax,
  });

  SearchResultLoaded copyWith({
    List<ProductListing>? products,
    bool? hasReachedMax,
    List<Category>? categoryTree,
  }) {
    return SearchResultLoaded(
      products: products ?? this.products,
      hasReachedMax: hasReachedMax ?? this.hasReachedMax,
    );
  }

  @override
  List<Object?> get props => [
        products,
        hasReachedMax,
      ];
}

class SearchResultError extends SearchResultState implements BaseStateError {
  @override
  final String title;

  @override
  final String message;

  SearchResultError({
    required this.title,
    required this.message,
  });

  @override
  List<Object> get props => [title, message];
}

class SearchResultEmpty extends SearchResultState {
  @override
  List<Object> get props => [];
}

class SearchResultWarning extends SearchResultState {
  final String message;

  SearchResultWarning({
    required this.message,
  });

  @override
  List<Object> get props => [message];
}
