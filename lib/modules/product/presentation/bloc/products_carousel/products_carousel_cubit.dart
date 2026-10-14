import 'dart:developer';

import 'package:app_jspecas/core/config/dependecy_injection.dart';
import 'package:app_jspecas/core/domain/usecases/usecase.dart';
import 'package:app_jspecas/core/presentation/bloc/search_bar/search_bar_cubit.dart';
import 'package:app_jspecas/modules/company/domain/entities/company.dart';
import 'package:app_jspecas/modules/company/domain/usecases/retrieve_company.dart';
import 'package:app_jspecas/modules/menu/presentation/bloc/menu_cubit.dart';
import 'package:app_jspecas/modules/order/presentation/bloc/order_wallet/order_wallet_cubit.dart';
import 'package:app_jspecas/modules/princing_table/domain/entities/pricing_table.dart';
import 'package:app_jspecas/modules/princing_table/domain/usecases/get_cached_pricing_table.dart';

import 'package:app_jspecas/modules/product/domain/usecases/get_similar_products.dart';
import 'package:app_jspecas/modules/product/domain/usecases/search_products.dart';
import 'package:app_jspecas/modules/product/presentation/bloc/products_carousel/products_carousel_state.dart';
import 'package:app_jspecas/modules/product/domain/entities/product.dart';
import 'package:contentful_api/core/model/mapping/mapping_entrys.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

enum TypeCarouselProducts {
  similar,
  products,
}

class ProductsCarouselCubit extends Cubit<ProductsCarouselState> {
  List<Product> _listProducts = [];
  late final GetSimilarProducts _getSimilarProducts;
  late final GetCachedPricingTable _getCachedPricingTable;

  late final RetrieveCompany _retrieveCompany;
  late final SearchProducts _searchProducts;

  List<Product> get listProducts => _listProducts;
  Company? get companyCache =>
      _retrieveCompany(NoParams()).getOrElse(() => null);

  final menuCubit = getIt<MenuCubit>();

  PricingTable? get pricingTable {
    final result = _getCachedPricingTable(NoParams());

    return result.fold((l) => null, (r) => r);
  }

  ProductsCarouselCubit({
    TypeCarouselProducts? typeCarouselProducts = TypeCarouselProducts.similar,
    String? partnumber,
    String? query,
    Promotion? promotion,
    bool loadingOnCreate = true,
  }) : super(ProductsCarouselInitial()) {
    _getSimilarProducts = getIt();
    _retrieveCompany = getIt();
    _getCachedPricingTable = getIt();
    _searchProducts = getIt();

    switch (typeCarouselProducts) {
      case TypeCarouselProducts.similar:
        if (loadingOnCreate) {
          loadSimilarProducts(
            partNumberId: partnumber ?? '',
            query: query,
          );
        }
        break;

      case TypeCarouselProducts.products:
        if (loadingOnCreate) {
          if (promotion != null) {
            loadCarouselProducts(promotion: promotion);
          }
        }
        break;

      default:
    }
  }

  Future<void> loadCarouselProducts({
    required Promotion promotion,
  }) async {
    log(
      'Carousel Products search products: promotion = ${promotion.filterByCompany ? companyCache?.id.toString() : promotion.filterByIds}',
    );

    emit(ProductsCarouselLoading());

    final bool imageFilter = menuCubit.isGoogleTestingAuth();
    const int pageSearch = 1;

    SearchProductsParams? params;

    if (promotion.filterByCompany) {
      params = SearchProductsParams(
        promotionCompany: companyCache?.id.toString(),
        page: pageSearch,
        companyId: companyCache!.id.toString(),
        pricingTableId: pricingTable!.id.toString(),
        pricingTableNumber: pricingTable!.number,
        filterType: SearchFilterType.all,
        imageFilter: imageFilter,
      );
    } else {
      String destination = '';

      for (final id in promotion.filterByIds ?? []) {
        destination += '$id/';
      }

      destination = destination.substring(0, destination.length - 1);

      params = SearchProductsParams(
        promotionIds: destination,
        page: pageSearch,
        companyId: companyCache!.id.toString(),
        pricingTableId: pricingTable!.id.toString(),
        pricingTableNumber: pricingTable!.number,
        filterType: SearchFilterType.all,
        imageFilter: imageFilter,
      );
    }

    final searchResult = await _searchProducts(params);

    searchResult.fold(
      (failure) {
        _listProducts.clear();
      },
      (products) {
        _listProducts = products;
      },
    );

    emit(ProductsCarouselLoaded(listProducts: _listProducts));
  }

  Future<void> loadSimilarProducts({
    required String partNumberId,
    String? query,
  }) async {
    log('Similar search products: partnumber = $partNumberId / query = $query');

    emit(ProductsCarouselLoading());

    _listProducts.clear();

    await getSimilarProduts(partNumberId);

    if (_listProducts.isEmpty && query != null) {
      await getSimilarProduts(query);
    }

    emit(ProductsCarouselLoaded(listProducts: _listProducts));
  }

  Future<void> getSimilarProduts(String value) async {
    final listProducts = await _getSimilarProducts(
      GetSimilarProductsParams(
        partNumber: value,
        companyId: companyCache?.id.toString() ?? '',
        customer:
            getIt<OrderWalletCubit>().activeOrder?.customerId.toString() ?? '',
        pricingTableId: companyCache?.pricingTableId.toString() ?? '',
      ),
    );

    listProducts.fold(
      (failure) {
        _listProducts.clear();
      },
      (produtsSimilar) {
        _listProducts = produtsSimilar;
      },
    );
  }
}
