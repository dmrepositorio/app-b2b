// Dart imports:
import 'dart:developer';

// Flutter imports:
import 'package:flutter/material.dart';

// Package imports:
import 'package:bloc/bloc.dart';

// Project imports:
import 'package:app_jspecas/core/domain/usecases/usecase.dart';
import 'package:app_jspecas/core/utils/helpers.dart';
import 'package:app_jspecas/modules/home/presentation/bloc/home_state.dart';
import 'package:app_jspecas/modules/princing_table/domain/entities/pricing_table.dart';
import 'package:app_jspecas/modules/princing_table/domain/usecases/get_cached_pricing_table.dart';
import 'package:app_jspecas/modules/product/domain/entities/product.dart';
import 'package:app_jspecas/modules/product/domain/usecases/search_category_products.dart';

class HomeCubit extends Cubit<HomeState> {
  // ignore: unused_field
  late final SearchCategoryProducts _searchCategoryProducts;
  late final GetCachedPricingTable _getCachedPricingTable;

  final List<Product> _primeProducts = [];
  final List<Product> _comfortProducts = [];

  late final ScrollController _scrollController;
  HomeCubit({
    required SearchCategoryProducts searchCategoryProducts,
    required GetCachedPricingTable getCachedPricingTable,
    required ScrollController scrollController,
  }) : super(
          HomeInitial(),
        ) {
    _searchCategoryProducts = searchCategoryProducts;
    _getCachedPricingTable = getCachedPricingTable;
    _scrollController = scrollController;
  }

  List<Product> get primeProducts => _primeProducts;
  List<Product> get comfortProducts => _comfortProducts;

  ScrollController get scrollController => _scrollController;

  Future<void> loadAllProducts() async {
    log('loadAllProducts');
    emit(HomeLoading());

    final primeProducts = await loadProducts(categoryId: '1001000');

    final comfortProducts = await loadProducts(categoryId: '1002000');

    _primeProducts.clear();
    _primeProducts.addAll(primeProducts);
    _comfortProducts.clear();
    _comfortProducts.addAll(comfortProducts);

    emit(
      HomeLoaded(
        primeProducts: primeProducts,
        comfortProducts: comfortProducts,
      ),
    );
  }

  PricingTable loadPricingTable() {
    final result = _getCachedPricingTable(NoParams());
    late PricingTable pricingTable;
    result.fold((failure) {
      emit(
        HomeError(
          title: Helpers.mapFailureToTitle(failure),
          message: Helpers.mapFailureToMessage(failure),
        ),
      );
    }, (pricingTableResult) {
      pricingTable = pricingTableResult;
    });

    return pricingTable;
  }

  Future<List<Product>> loadProducts({
    String? categoryId,
    String? initialCategory,
    String? finalCategory,
  }) async {
    emit(HomeLoading());

    // final pricingTable = loadPricingTable();

    List<Product> products = [];

    // final result = await _searchCategoryProducts(
    //   SearchCategoryProductsParams(
    //     categoryId: categoryId,
    //     page: 0,
    //     pricingTableId: pricingTable.id,
    //     pricingTableNumber: pricingTable.number,
    //   ),
    // );
    // result.fold((failure) {
    //   emit(
    //     HomeError(
    //       title: Helpers.mapFailureToTitle(failure),
    //       message: Helpers.mapFailureToMessage(failure),
    //     ),
    //   );
    // }, (productsResult) {
    //   products = productsResult;
    // });

    emit(
      HomeLoaded(
        primeProducts: const [],
        comfortProducts: const [],
      ),
    );

    return products;
  }

  Future<void> clearData() async {
    emit(HomeLoading());
    emit(
      HomeInitial(),
    );
  }
}
