// Dart imports:
import 'dart:async';
import 'dart:developer';

// Flutter imports:
import 'package:app_jspecas/core/config/dependecy_injection.dart';
import 'package:app_jspecas/modules/category/domain/entities/category.dart';
import 'package:app_jspecas/modules/category/domain/usecases/get_category.dart';
import 'package:app_jspecas/modules/favorite/presentation/bloc/favorite_cubit.dart';
import 'package:app_jspecas/modules/menu/presentation/bloc/menu_cubit.dart';
import 'package:app_jspecas/modules/brand/domain/entities/brand.dart';
import 'package:app_jspecas/modules/brand/domain/usecases/get_brand.dart';
import 'package:app_jspecas/modules/order/presentation/bloc/order_wallet/order_wallet_cubit.dart';
import 'package:app_jspecas/modules/product/data/models/product_listing_model.dart';
import 'package:app_jspecas/modules/product/data/models/product_price_model.dart';
import 'package:app_jspecas/modules/product/domain/entities/product_listing.dart';
import 'package:app_jspecas/modules/product/domain/entities/product_price.dart';
import 'package:app_jspecas/modules/product/domain/entities/product_vehicle_list.dart';
import 'package:app_jspecas/modules/product/domain/usecases/get_products_prices.dart';
import 'package:app_jspecas/modules/product/domain/usecases/search_products_by_brand.dart';
import 'package:app_jspecas/modules/product/domain/usecases/search_products_by_category.dart';
import 'package:app_jspecas/modules/product/domain/usecases/search_products_by_license_plate.dart';
import 'package:app_jspecas/modules/product/domain/usecases/search_products_by_promotions.dart';
import 'package:app_jspecas/modules/product/domain/usecases/search_products_by_vehicle.dart';
import 'package:app_jspecas/modules/product/domain/usecases/search_products_v2.dart';
import 'package:app_jspecas/modules/product/presentation/widgets/product_list_filter/product_filter_modal.dart';
import 'package:app_jspecas/modules/product/presentation/widgets/product_list_sort/product_sort_modal.dart';
import 'package:collection/collection.dart';
import 'package:flutter/material.dart';

// Package imports:
import 'package:bloc/bloc.dart';

// Project imports:
import 'package:app_jspecas/core/domain/usecases/usecase.dart';
import 'package:app_jspecas/core/presentation/bloc/search_bar/search_bar_cubit.dart';
import 'package:app_jspecas/core/utils/helpers.dart';
import 'package:app_jspecas/modules/company/domain/entities/company.dart';
import 'package:app_jspecas/modules/company/domain/usecases/retrieve_company.dart';
import 'package:app_jspecas/modules/princing_table/domain/entities/pricing_table.dart';
import 'package:app_jspecas/modules/princing_table/domain/usecases/get_cached_pricing_table.dart';
import 'package:app_jspecas/modules/product/domain/entities/product.dart';
import 'package:app_jspecas/modules/product/presentation/bloc/search_result/search_result_states.dart';

enum QueryType {
  query,
  category,
  brand,
  promotions,
  companyPromotions,
}

extension QueryTypeExtension on QueryType {
  String get value {
    switch (this) {
      case QueryType.query:
        return 'query';
      case QueryType.category:
        return 'category';
      case QueryType.brand:
        return 'brand';
      case QueryType.promotions:
        return 'promotions';
      case QueryType.companyPromotions:
        return 'company_promotions';
    }
  }
}

enum ProductSearchType {
  all,
  licensePlate,
  vehicle,
  // partNumber,
}

extension ProductSearchTypeExtension on ProductSearchType {
  String get value {
    switch (this) {
      case ProductSearchType.all:
        return 'all';
      case ProductSearchType.licensePlate:
        return 'license_plate';
      case ProductSearchType.vehicle:
        return 'vehicle';
      // case ProductSearchType.partNumber:
      //   return 'part_number';
      default:
        return 'all';
    }
  }

  String get label {
    switch (this) {
      case ProductSearchType.all:
        return 'Busca Geral';
      case ProductSearchType.licensePlate:
        return 'Placa';
      case ProductSearchType.vehicle:
        return 'Veículo';
      // case ProductSearchType.partNumber:
      //   return 'Número de peça';
      default:
        return 'Busca Geral';
    }
  }

  IconData get icon {
    switch (this) {
      case ProductSearchType.all:
        return Icons.search;
      case ProductSearchType.licensePlate:
        return Icons.money;
      case ProductSearchType.vehicle:
        return Icons.directions_car;
      // case ProductSearchType.partNumber:
      //   return Icons.build;
      default:
        return Icons.search;
    }
  }
}

enum VehicleSearchType {
  licensePlate,
  specs,
}

class SearchResultCubit extends Cubit<SearchResultState> {
  late final SearchProductsV2 _searchProductsV2;
  late final SearchProductsByLicensePlate _searchProductsByLicensePlate;
  late final SearchProductsByVehicle _searchProductsByVehicle;
  late final SearchProductsByCategory _searchProductsByCategory;
  late final SearchProductsByBrand _searchProductsByBrand;
  late final SearchProductsByPromotions _searchProductsByPromotions;

  late final GetProductsPrices _getProductsPrices;

  late final GetCategory _getCategory;

  late final GetCachedPricingTable _getCachedPricingTable;
  late final RetrieveCompany _retrieveCompany;
  late final GetBrand _getBrand;

  final triggerFetchDistanceFromBottom = 400.0;

  int _page = 0;
  int _pageSize = 10;
  int _sortColumnIndex = 0;
  bool _sortAscending = true;

  final menuCubit = getIt<MenuCubit>();

  String _lastSearchedTerm = '';
  QueryType _lastSearchType = QueryType.query;
  String? _redirectValue;

  late final TextEditingController _filterSearchController;
  late final GlobalKey<PaginatedDataTableState> _dataTableKey;

  bool containsError = false;

  final List<ProductListing> _productListings = [];
  final List<ProductListing> _pagedProductListings = [];
  final List<ProductListing> _filteredProductListings = [];
  final List<ProductListing> _allProductsPagedListings = [];
  final List<ProductPrice> _productPrices = [];
  final List<Map<String, int>> productsQuantities = [];

  int _lastPriceindex = 0;
  final List<ProductFilterItem> _selectedProductFilters = [];
  String? _filterTerm;
  ProductSortOpton? _sortOption;

  Category? _categorySearch;
  Brand? _brandSearch;
  ProductVehicleList? _vehicleProducts;

  late final ScrollController _scrollController;

  SearchResultCubit({
    required SearchProductsV2 searchProductsV2,
    required SearchProductsByLicensePlate searchProductsByLicensePlate,
    required SearchProductsByVehicle searchProductsByVehicle,
    required SearchProductsByCategory searchProductsByCategory,
    required SearchProductsByBrand searchProductsByBrand,
    required SearchProductsByPromotions searchProductsByPromotions,
    required GetProductsPrices getProductsPrices,
    required GetCachedPricingTable getCachedPricingTable,
    required RetrieveCompany retrieveCompany,
    required GetCategory getCategory,
    required GetBrand getBrand,
    required TextEditingController filterSearchController,
    required GlobalKey<PaginatedDataTableState> dataTableKey,
  }) : super(
          SearchResultInitial(),
        ) {
    _searchProductsV2 = searchProductsV2;
    _searchProductsByLicensePlate = searchProductsByLicensePlate;
    _searchProductsByVehicle = searchProductsByVehicle;
    _searchProductsByCategory = searchProductsByCategory;
    _searchProductsByBrand = searchProductsByBrand;
    _searchProductsByPromotions = searchProductsByPromotions;
    _getProductsPrices = getProductsPrices;
    _getCachedPricingTable = getCachedPricingTable;
    _retrieveCompany = retrieveCompany;
    _getCategory = getCategory;
    _getBrand = getBrand;
    _filterSearchController = filterSearchController;
    _dataTableKey = dataTableKey;
  }

  int get page => _page;
  int get pageSize => _pageSize;
  String get lastSearchedTerm => _lastSearchedTerm;
  QueryType get lastSearchType => _lastSearchType;

  Category? get getCategorySearch => _categorySearch;
  Brand? get getBrandSearch => _brandSearch;
  ProductVehicleList? get vehicleProducts => _vehicleProducts;
  List<ProductListing> get productListings => _productListings;
  List<ProductListing> get filteredProductListings =>
      _filteredProductListings.isEmpty
          ? _productListings
          : _filteredProductListings;
  List<ProductListing> get pagedProductListings => _pagedProductListings;
  List<ProductListing> get allPagedProductListings =>
      _allProductsPagedListings.isEmpty
          ? _productListings
          : _allProductsPagedListings;
  int get totalProductCount => _productListings.length;

  List<ProductFilterItem> get selectedProductFilters => _selectedProductFilters;

  String? get filterTerm => _filterTerm;
  ProductSortOpton? get sortOption => _sortOption;

  bool get hasFilters =>
      _selectedProductFilters.isNotEmpty || _filterTerm != null;

  bool get hasExtraInfo => _categorySearch != null || _brandSearch != null;

  TextEditingController get filterSearchController => _filterSearchController;
  GlobalKey<PaginatedDataTableState> get dataTableKey => _dataTableKey;

  int get sortColumnIndex => _sortColumnIndex;
  bool get sortAscending => _sortAscending;

  List<ProductFilterItem> get productFilters {
    final List<ProductFilterItem> filters = [];

    for (final product in _productListings) {
      filters.add(
        ProductFilterItem<Category>(
          value: product.category,
          amount: (_filteredProductListings.isEmpty
                  ? allPagedProductListings
                  : filteredProductListings)
              .where((element) =>
                  element.category.description == product.category.description)
              .length,
          selected: _selectedProductFilters.firstWhereOrNull((element) =>
                  element.value.description == product.category.description) !=
              null,
          specificFilterType: SpecificFilterType.category,
        ),
      );

      filters.add(
        ProductFilterItem<Brand>(
          value: product.brand,
          amount: (_filteredProductListings.isEmpty
                  ? allPagedProductListings
                  : filteredProductListings)
              .where((element) =>
                  element.brand.description == product.brand.description)
              .length,
          selected: _selectedProductFilters.firstWhereOrNull(
                (element) =>
                    element.value.description == product.brand.description,
              ) !=
              null,
          specificFilterType: SpecificFilterType.brand,
        ),
      );

      filters.add(
        ProductFilterItem<Category>(
          value: product.categorySource,
          amount: (_filteredProductListings.isEmpty
                  ? allPagedProductListings
                  : filteredProductListings)
              .where((element) =>
                  element.categorySource.description ==
                  product.categorySource.description)
              .length,
          selected: _selectedProductFilters.firstWhereOrNull(
                (element) =>
                    element.value.description ==
                        product.categorySource.description ||
                    product.category.parentId == product.categorySource.id,
              ) !=
              null,
          specificFilterType: SpecificFilterType.categorySouce,
        ),
      );
    }

    return filters;
  }

  List<Category> get categoriesSources {
    //remove duplicates
    List<Category> categoriesSourcesListing = productFilters
        .where(
          (category) =>
              category.specificFilterType == SpecificFilterType.categorySouce,
        )
        .map((item) => item.value)
        .whereType<Category>()
        .toSet()
        .toList();

    categoriesSourcesListing.removeWhere(
      (categorySource) {
        return _filteredProductListings.isEmpty
            ? false
            : _filteredProductListings
                .where(
                  (element) =>
                      element.categorySource.description ==
                      categorySource.description,
                )
                .isEmpty;
      },
    );

    categoriesSourcesListing.removeWhere(
      (categorySource) {
        return _allProductsPagedListings.isEmpty
            ? false
            : _allProductsPagedListings
                .where(
                  (element) =>
                      element.categorySource.description ==
                      categorySource.description,
                )
                .isEmpty;
      },
    );

    return categoriesSourcesListing;
  }

  List<Category> get categories {
    //remove duplicates
    List<Category> categoriesListing = productFilters
        .where(
          (category) =>
              category.specificFilterType == SpecificFilterType.category,
        )
        .map((item) => item.value)
        .whereType<Category>()
        .toSet()
        .toList();

    categoriesListing.removeWhere(
      (category) {
        return _filteredProductListings.isEmpty
            ? false
            : _filteredProductListings
                .where(
                  (element) =>
                      element.category.description == category.description,
                )
                .isEmpty;
      },
    );

    categoriesListing.removeWhere(
      (category) {
        return _allProductsPagedListings.isEmpty
            ? false
            : _allProductsPagedListings
                .where(
                  (element) =>
                      element.category.description == category.description,
                )
                .isEmpty;
      },
    );

    return categoriesListing;
  }

  List<Brand> get brands {
    //remove duplicates
    List<Brand> brandsListing = productFilters
        .where(
          (category) => category.specificFilterType == SpecificFilterType.brand,
        )
        .map((item) => item.value)
        .whereType<Brand>()
        .toSet()
        .toList();

    brandsListing.removeWhere(
      (brands) {
        return _filteredProductListings.isEmpty
            ? false
            : _filteredProductListings
                .where(
                  (element) => element.brand.description == brands.description,
                )
                .isEmpty;
      },
    );

    brandsListing.removeWhere(
      (brands) {
        return _allProductsPagedListings.isEmpty
            ? false
            : _allProductsPagedListings
                .where(
                  (element) => element.brand.description == brands.description,
                )
                .isEmpty;
      },
    );

    return brandsListing;
  }

  PricingTable? get pricingTable {
    final result = _getCachedPricingTable(NoParams());

    return result.fold((l) => null, (r) => r);
  }

  Company? get company =>
      _retrieveCompany(NoParams()).fold((l) => null, (r) => r);

  @override
  Future<void> close() {
    _scrollController.dispose();

    return super.close();
  }

  bool _hasReachedMax(SearchResultLoaded state) => state.hasReachedMax;

  void setLastSearchType(QueryType type) {
    _lastSearchType = type;
  }

  void infiniteScrolling(ScrollController scrollController,
      {ProductSearchType productSearchType = ProductSearchType.all}) {
    if (scrollController.position.pixels >=
            (scrollController.position.maxScrollExtent -
                triggerFetchDistanceFromBottom) &&
        state is! SearchResultLoading) {
      if (state is SearchResultLoaded &&
          _hasReachedMax(state as SearchResultLoaded)) {
        return;
      }

      loadNextPage();
    }
  }

  void toggleFilter(ProductFilterItem item) {
    emit(
      SearchResultLoading(
        isFirstFetch: false,
        oldProducts: _pagedProductListings,
        isLoadingPrice: false,
      ),
    );
    final index = _selectedProductFilters.indexWhere(
      (element) => element.value == item.value,
    );

    if (index != -1) {
      _selectedProductFilters.removeAt(index);
    } else {
      _selectedProductFilters.add(item);
    }

    log('selected filters: ${_selectedProductFilters.length}');

    for (final filter in _selectedProductFilters) {
      log('selected filter: ${filter.value}');
    }

    _sortOption = null;

    if (_selectedProductFilters.isEmpty) {
      _page = 0;
      _pagedProductListings.clear();
      _pagedProductListings.addAll(_productListings.take(_pageSize));
      _allProductsPagedListings.clear();
      _allProductsPagedListings.addAll(_productListings);
      updatePrices();
    } else {
      applyFilters();
    }
  }

  void toggleFilterV2(ProductFilterItem item) async {
    final index = _selectedProductFilters.indexWhere(
      (element) => element.value == item.value,
    );

    if (index != -1) {
      _selectedProductFilters.removeAt(index);
    } else {
      _selectedProductFilters.add(item);
    }

    log('selected filters: ${_selectedProductFilters.length}');

    for (final filter in _selectedProductFilters) {
      log('selected filter: ${filter.value}');
    }

    _sortOption = null;

    final List<ProductListing> filteredProducts = [];

    final List<String> categoryDescriptions = [];
    final List<String> categorySourceDescriptions = [];
    final List<String> brandDescriptions = [];

    for (final filter in _selectedProductFilters) {
      if (filter.specificFilterType == SpecificFilterType.category) {
        categoryDescriptions.add(filter.value.description.toString());
      }
      if (filter.specificFilterType == SpecificFilterType.categorySouce) {
        categorySourceDescriptions.add(filter.value.description.toString());
      }
      if (filter.value is Brand) {
        brandDescriptions.add(filter.value.description.toString());
      }
    }

    for (final product in _productListings) {
      if ((categorySourceDescriptions.isEmpty
              ? true
              : categorySourceDescriptions
                  .contains(product.categorySource.description.toString())) &&
          (categoryDescriptions.isEmpty
              ? true
              : categoryDescriptions
                  .contains(product.category.description.toString())) &&
          (brandDescriptions.isEmpty
              ? true
              : brandDescriptions
                  .contains(product.brand.description.toString()))) {
        filteredProducts.add(product);
      }
    }

    _filteredProductListings.clear();
    _filteredProductListings.addAll(filteredProducts);

    _filterTerm = null;
    _filterSearchController.clear();

    // if (_filterTerm != null) {
    //   final filteredByTerm = _filteredProductListings
    //       .where((element) =>
    //           element.name.toLowerCase().contains(_filterTerm!.toLowerCase()) ||
    //           element.partNumber != null &&
    //               element.partNumber!
    //                   .toLowerCase()
    //                   .contains(_filterTerm!.toLowerCase()) ||
    //           element.supplierReference != null &&
    //               element.supplierReference!
    //                   .toLowerCase()
    //                   .contains(_filterTerm!.toLowerCase()))
    //       .toList();

    //   _filteredProductListings.clear();
    //   _filteredProductListings.addAll(filteredByTerm);
    // }

    _dataTableKey.currentState?.pageTo(0);

    emit(
      SearchResultLoading(
        isFirstFetch: false,
        oldProducts: _filteredProductListings,
        isLoadingPrice: false,
      ),
    );
  }

  List<ProductListing> applySelectedFilters(
      {required List<ProductListing> productsToFilter}) {
    final List<ProductListing> filteredProducts = [];
    final Set<String> addedProductIds = {};

    final List<String> categoryDescriptions = [];
    final List<String> categorySourceDescriptions = [];
    final List<String> brandDescriptions = [];

    for (final filter in _selectedProductFilters) {
      if (filter.specificFilterType == SpecificFilterType.category) {
        categoryDescriptions.add(filter.value.description.toString());
      }
      if (filter.specificFilterType == SpecificFilterType.categorySouce) {
        categorySourceDescriptions.add(filter.value.description.toString());
      }
      if (filter.value is Brand) {
        brandDescriptions.add(filter.value.description.toString());
      }
    }

    for (final product in productsToFilter) {
      if (categoryDescriptions
              .contains(product.category.description.toString()) ||
          brandDescriptions.contains(product.brand.description.toString())) {
        if (!addedProductIds.contains(product.id)) {
          filteredProducts.add(product);
          addedProductIds.add(product.id);
        }
      }

      if ((categorySourceDescriptions.isEmpty
              ? true
              : categorySourceDescriptions
                  .contains(product.categorySource.description.toString())) &&
          (categoryDescriptions.isEmpty
              ? true
              : categoryDescriptions
                  .contains(product.category.description.toString())) &&
          (brandDescriptions.isEmpty
              ? true
              : brandDescriptions
                  .contains(product.brand.description.toString()))) {
        if (!addedProductIds.contains(product.id)) {
          filteredProducts.add(product);
          addedProductIds.add(product.id);
        }
      }

      if (_filterTerm != null) {
        if (product.name.toLowerCase().contains(_filterTerm!.toLowerCase())) {
          if (!addedProductIds.contains(product.id)) {
            filteredProducts.add(product);
            addedProductIds.add(product.id);
          }
        }
        if (product.partNumber != null &&
            product.partNumber!
                .toLowerCase()
                .contains(_filterTerm!.toLowerCase())) {
          if (!addedProductIds.contains(product.id)) {
            filteredProducts.add(product);
            addedProductIds.add(product.id);
          }
        }

        if (product.supplierReference != null &&
            product.supplierReference!
                .toLowerCase()
                .contains(_filterTerm!.toLowerCase())) {
          if (!addedProductIds.contains(product.id)) {
            filteredProducts.add(product);
            addedProductIds.add(product.id);
          }
        }
      }
    }

    return filteredProducts;
  }

  void setFilterTerm(String? term, {bool paginated = false}) {
    if (paginated) {
      emit(
        SearchResultLoading(
          isFirstFetch: false,
          oldProducts: filteredProductListings,
          isLoadingPrice: true,
        ),
      );
      _filterTerm = term;

      if (term == null || term.isEmpty) {
        _page = 0;
        _filterTerm = null;
        final List<ProductListing> productsToFilter = _productListings;
        if (_selectedProductFilters.isNotEmpty) {
          final List<ProductListing> filteredProductListings =
              applySelectedFilters(productsToFilter: productsToFilter);
          _filteredProductListings.clear();
          _filteredProductListings.addAll(filteredProductListings);
        } else {
          _filteredProductListings.clear();
          _filteredProductListings.addAll(_productListings);
        }

        emit(
          SearchResultLoaded(
            products: _filteredProductListings,
            hasReachedMax: false,
          ),
        );
        return;
      }

      final List<ProductListing> productsFilteredByTerm =
          filteredProductListings
              .where((element) =>
                  element.name.toLowerCase().contains(term.toLowerCase()) ||
                  element.partNumber != null &&
                      element.partNumber!
                          .toLowerCase()
                          .contains(term.toLowerCase()) ||
                  element.supplierReference != null &&
                      element.supplierReference!
                          .toLowerCase()
                          .contains(term.toLowerCase()))
              .toList();

      if (productsFilteredByTerm.isEmpty) {
        final filteredProducts =
            applySelectedFilters(productsToFilter: _productListings);
        emit(
          SearchResultLoaded(
            products: filteredProducts,
            hasReachedMax: false,
          ),
        );
        return;
      }

      if (_selectedProductFilters.isNotEmpty) {
        final List<ProductListing> filteredProductListings =
            applySelectedFilters(productsToFilter: productsFilteredByTerm);
        _filteredProductListings.clear();
        _filteredProductListings.addAll(filteredProductListings);
      } else {
        _filteredProductListings.clear();
        _filteredProductListings.addAll(productsFilteredByTerm);
      }

      emit(
        SearchResultLoading(
          oldProducts: _filteredProductListings,
          isFirstFetch: false,
          isLoadingPrice: true,
        ),
      );

      paginateProducts(products: _filteredProductListings);
    } else {
      emit(
        SearchResultLoading(
          isFirstFetch: false,
          oldProducts: _pagedProductListings,
          isLoadingPrice: false,
        ),
      );
      _filterTerm = term;

      if (term == null || term.isEmpty) {
        _page = 0;
        _filterTerm = null;
        _pagedProductListings.clear();
        _pagedProductListings.addAll(_productListings.take(_pageSize));
        updatePrices();
      } else {
        applyFilters();
      }
    }
  }

  void changePageSize(int size) {
    emit(
      SearchResultLoading(
        isFirstFetch: false,
        oldProducts: filteredProductListings,
        isLoadingPrice: false,
      ),
    );
    _pageSize = size;
    _dataTableKey.currentState?.pageTo(0);
    emit(
      SearchResultLoaded(
        products: filteredProductListings,
        hasReachedMax: false,
      ),
    );
  }

  void updateProductQuantities(ProductListing product, int quantity) {
    final index = productsQuantities.indexWhere(
      (element) => element.keys.first == product.id,
    );

    if (index != -1) {
      productsQuantities[index][product.id] = quantity;
    } else {
      productsQuantities.add({product.id: quantity});
    }
  }

  int getProductQuantity(String productId) {
    final index = productsQuantities.indexWhere(
      (element) => element.keys.first == productId,
    );

    if (index != -1) {
      return productsQuantities[index][productId]!;
    }

    return 0;
  }

  void sortTable(ProductSortOpton option) {
    emit(
      SearchResultLoading(
        isFirstFetch: false,
        oldProducts: filteredProductListings,
        isLoadingPrice: false,
      ),
    );

    if (_sortOption == option) {
      switch (option) {
        case ProductSortOpton.nameAsc:
          _sortOption = ProductSortOpton.nameDesc;
          break;
        case ProductSortOpton.nameDesc:
          _sortOption = ProductSortOpton.nameAsc;
          break;
        case ProductSortOpton.stockAsc:
          _sortOption = ProductSortOpton.stockDesc;
          break;
        case ProductSortOpton.stockDesc:
          _sortOption = ProductSortOpton.stockAsc;
          break;
        default:
          _sortOption = null;
          break;
      }
    } else {
      _sortOption = option;
    }

    // _sortOption = option;

    if (_sortOption == ProductSortOpton.nameAsc) {
      _sortColumnIndex = 0;
      filteredProductListings.sort(
        (a, b) => a.name.compareTo(b.name),
      );
      _sortAscending = true;
    } else if (_sortOption == ProductSortOpton.nameDesc) {
      _sortColumnIndex = 0;
      filteredProductListings.sort(
        (a, b) => b.name.compareTo(a.name),
      );
      _sortAscending = false;
    } else if (_sortOption == ProductSortOpton.stockAsc) {
      _sortColumnIndex = 3;
      filteredProductListings.sort(
        (a, b) => a.stock.compareTo(b.stock),
      );
      _sortAscending = false;
    } else if (_sortOption == ProductSortOpton.stockDesc) {
      _sortColumnIndex = 3;
      filteredProductListings.sort(
        (a, b) => b.stock.compareTo(a.stock),
      );
      _sortAscending = true;
    }

    emit(
      SearchResultLoaded(
        products: filteredProductListings,
        hasReachedMax: false,
      ),
    );
  }

  void applyFilters() async {
    emit(
      SearchResultLoading(
          isFirstFetch: false,
          oldProducts: _pagedProductListings,
          isLoadingPrice: false),
    );

    final List<ProductListing> filteredProducts = [];

    final List<String> categoryDescriptions = [];
    final List<String> categorySourceDescriptions = [];

    final List<String> brandDescriptions = [];

    for (final filter in _selectedProductFilters) {
      if (filter.specificFilterType == SpecificFilterType.category) {
        categoryDescriptions.add(filter.value.description.toString());
      }
      if (filter.specificFilterType == SpecificFilterType.categorySouce) {
        categorySourceDescriptions.add(filter.value.description.toString());
      }
      if (filter.value is Brand) {
        brandDescriptions.add(filter.value.description.toString());
      }
    }

    for (final product in _productListings) {
      if ((categorySourceDescriptions.isEmpty
              ? true
              : categorySourceDescriptions
                  .contains(product.categorySource.description.toString())) &&
          (categoryDescriptions.isEmpty
              ? true
              : categoryDescriptions
                  .contains(product.category.description.toString())) &&
          (brandDescriptions.isEmpty
              ? true
              : brandDescriptions
                  .contains(product.brand.description.toString()))) {
        filteredProducts.add(product);
      }

      if (_filterTerm != null) {
        if (product.name.toLowerCase().contains(_filterTerm!.toLowerCase())) {
          filteredProducts.add(product);
        }
        if (product.partNumber != null &&
            product.partNumber!
                .toLowerCase()
                .contains(_filterTerm!.toLowerCase())) {
          filteredProducts.add(product);
        }

        if (product.supplierReference != null &&
            product.supplierReference!
                .toLowerCase()
                .contains(_filterTerm!.toLowerCase())) {
          filteredProducts.add(product);
        }
      }
    }

    _pagedProductListings.clear();

    _pagedProductListings.addAll(filteredProducts.take(_pageSize));

    _allProductsPagedListings.clear();

    _allProductsPagedListings.addAll(filteredProducts);

    updatePrices();

    await fetchPrices();

    updatePrices();
  }

  Future<void> fetchPrices() async {
    final productsToFetchPrices = _pagedProductListings
        .where((element) => element.price == null)
        .toList();

    List<ProductPrice>? prices;
    if (productsToFetchPrices.isNotEmpty) {
      prices = await getPrices(productsToFetchPrices);
    }

    if (prices != null) {
      _productPrices.addAll(prices);
    }
  }

  void clearFilters({bool paginated = false}) {
    if (paginated) {
      emit(
        SearchResultLoading(
          isFirstFetch: false,
          oldProducts: filteredProductListings,
          isLoadingPrice: false,
        ),
      );

      _filterTerm = null;
      _selectedProductFilters.clear();
      _filteredProductListings.clear();
      _pagedProductListings.clear();
      _allProductsPagedListings.clear();
      _filterSearchController.clear();

      emit(
        SearchResultLoaded(
          products: _productListings,
          hasReachedMax: false,
        ),
      );
    } else {
      emit(
        SearchResultLoading(
          isFirstFetch: false,
          oldProducts: _pagedProductListings,
          isLoadingPrice: false,
        ),
      );
      _page = 0;
      _filterTerm = null;
      _selectedProductFilters.clear();
      _pagedProductListings.clear();
      _allProductsPagedListings.clear();
      _pagedProductListings.addAll(_productListings.take(_pageSize));

      updatePrices();
    }
  }

  void sortProducts(ProductSortOpton option) async {
    emit(
      SearchResultLoading(
        isFirstFetch: false,
        oldProducts: _pagedProductListings,
        isLoadingPrice: false,
      ),
    );

    if (_sortOption == option) {
      _sortOption = null;
      _pagedProductListings.clear();
      _pagedProductListings.addAll(_productListings.take(_pageSize));
      await fetchPrices();
      updatePrices();
      return;
    }

    _sortOption = option;

    if (option == ProductSortOpton.nameAsc) {
      _productListings.sort(
        (a, b) => a.name.compareTo(b.name),
      );
    } else if (option == ProductSortOpton.nameDesc) {
      _productListings.sort(
        (a, b) => b.name.compareTo(a.name),
      );
    } else if (option == ProductSortOpton.stockAsc) {
      _productListings.sort(
        (a, b) => a.stock.compareTo(b.stock),
      );
    } else if (option == ProductSortOpton.stockDesc) {
      _productListings.sort(
        (a, b) => b.stock.compareTo(a.stock),
      );
    } else if (option == ProductSortOpton.brandAsc) {
      _productListings.sort(
        (a, b) => a.brand.description!.compareTo(b.brand.description!),
      );
    } else if (option == ProductSortOpton.brandDesc) {
      _productListings.sort(
        (a, b) => b.brand.description!.compareTo(a.brand.description!),
      );
    } else if (option == ProductSortOpton.promotion) {
      _productListings.sort(
        (a, b) => a.promotion != null
            ? -1
            : b.promotion != null
                ? 1
                : 0,
      );
    }
    _pagedProductListings.clear();
    _pagedProductListings.addAll(_productListings.take(_pageSize));
    await fetchPrices();
    updatePrices();
  }

  void loadNextPage() async {
    if (_pagedProductListings.length <= _productListings.length) {
      //search the prices of each page
      final List<String> productIds = [];

      //check if the search has filters
      if (hasFilters) {
        final categoryIds = _selectedProductFilters
            .where((element) => element.value is Category)
            .map((e) => e.value.id.toString())
            .toList();

        final brandIds = _selectedProductFilters
            .where((element) => element.value is Brand)
            .map((e) => e.value.id.toString())
            .toList();

        for (final product in _productListings
            .where((element) =>
                categoryIds.contains(element.category.id.toString()) ||
                brandIds.contains(element.brand.id.toString()))
            .skip(_pagedProductListings.length)
            .take(_pageSize)
            .toList()) {
          productIds.add(product.id.toString());
        }
      } else {
        for (final product in _productListings
            .skip(_lastPriceindex)
            .take(_pageSize)
            .toList()) {
          productIds.add(product.id.toString());
        }
      }

      //add the next 20 products to the paged list or if it has filters, add the filtered products
      if (hasFilters) {
        _pagedProductListings.addAll(
          _productListings
              .where((element) => productIds.contains(element.id.toString()))
              .toList(),
        );
      } else {
        _pagedProductListings.addAll(
          _productListings.skip(_lastPriceindex).take(_pageSize).toList(),
        );
      }

      //emit the new list
      emit(
        SearchResultLoaded(
          products: _pagedProductListings,
          hasReachedMax: false,
        ),
      );

      //only fetch the prices of the products that don't have a price yet
      late List<ProductListing> productsToFetchPrices;

      if (hasFilters) {
        productsToFetchPrices = _productListings
            .where((element) => productIds.contains(element.id.toString()))
            .toList();
      } else {
        productsToFetchPrices =
            _productListings.skip(_lastPriceindex).take(_pageSize).toList();
      }

      log('Taking ${productsToFetchPrices.length} products to fetch prices');

      final List<ProductPrice> prices = await getPrices(productsToFetchPrices);

      _productPrices.addAll(prices);

      for (int i = 0; i < _productPrices.length; i++) {
        final price = _productPrices[i];
        log('[$i] - ${price.productId} - price: ${price.priceValue}');
      }

      _lastPriceindex = _productPrices.length;

      _page++;
      updatePrices();
    }
  }

  void updatePrices({List<ProductListing>? products}) {
    final productsWithPrices = (products ?? _pagedProductListings).map(
      (product) {
        if (product.origin == ProductOrigin.fraga) {
          return ProductListingModel.fromEntity(productListing: product)
              .copyWith(
            price: ProductPriceModel(
              priceValue: 0,
              productId: 0,
              negotiationPrice: 0,
            ),
          );
        }
        final price = _productPrices.firstWhereOrNull(
          (element) => element.productId.toString() == product.id,
        );

        if (price != null) {
          return ProductListingModel.fromEntity(productListing: product)
              .copyWith(
            price: ProductPriceModel.fromEntity(productPrice: price),
          );
        }
      },
    ).toList();

    // Update the existing list, if the price is already there just update it
    for (final product in productsWithPrices) {
      final index = (products ?? _pagedProductListings)
          .indexWhere((element) => element.id == product?.id);
      if (index != -1) {
        (products ?? _pagedProductListings)[index] = product!;
      }

      final productListingsIndex =
          _productListings.indexWhere((element) => element.id == product?.id);

      if (productListingsIndex != -1) {
        _productListings[productListingsIndex] = product!;
      }
    }

    log('Paged products: ${(products ?? _pagedProductListings).length} - current page: $_page');

    bool hasReachedMax = false;

    //if it contains filters, the max is the filtered list
    if (hasFilters) {
      final categoryIds = _selectedProductFilters
          .where((element) => element.value is Category)
          .map((e) => e.value.id.toString())
          .toList();

      final brandIds = _selectedProductFilters
          .where((element) => element.value is Brand)
          .map((e) => e.value.id.toString())
          .toList();
      hasReachedMax = (products ?? _pagedProductListings).length >=
          _productListings
              .where((element) =>
                  categoryIds.contains(element.category.id.toString()) ||
                  brandIds.contains(element.brand.id.toString()))
              .length;
    } else {
      if (_page == 0) {
        hasReachedMax = (products ?? _pagedProductListings).length >=
            _productListings.length;
      } else {
        hasReachedMax = ((_page + 1) * _pageSize) >= _productListings.length;
      }
    }

    _lastPriceindex = (products ?? _pagedProductListings).length;

    emit(
      SearchResultLoaded(
        products: (products ?? _pagedProductListings),
        hasReachedMax: hasReachedMax,
      ),
    );
  }

  Future<List<ProductPrice>> getPrices(
    List<ProductListing> products, {
    bool? apply = false,
  }) async {
    emit(SearchResultLoading(
      isFirstFetch: false,
      oldProducts: _pagedProductListings,
      isLoadingPrice: true,
    ));

    if (!getIt<OrderWalletCubit>().hasValidActiveOrder) {
      return [];
    }

    final List<String> productIds = [];
    for (final product in _pagedProductListings) {
      if (product.price != null) {
        continue;
      }
      if (product.origin == ProductOrigin.fraga) {
        continue;
      }
      productIds.add(product.id.toString());
    }

    log('products to fetch prices: ${productIds.length}');
    if (productIds.isEmpty) {
      return [];
    }

    final result = await _getProductsPrices(
      GetProductsPricesParams(productIds: productIds),
    );

    return result.fold(
      (failure) {
        emit(SearchResultError(
          title: Helpers.mapFailureToTitle(failure),
          message: Helpers.mapFailureToMessage(failure),
        ));
        return [];
      },
      (prices) {
        if (apply!) {
          _productPrices.addAll(prices);
          updatePrices(products: _pagedProductListings);
        }

        return prices;
      },
    );
  }

  Future<void> paginateProducts({
    required List<ProductListing> products,
  }) async {
    emit(SearchResultLoading(
      isFirstFetch: false,
      oldProducts: filteredProductListings,
      isLoadingPrice: true,
    ));

    if (!getIt<OrderWalletCubit>().hasValidActiveOrder) {
      emit(SearchResultLoaded(
        products: filteredProductListings,
        hasReachedMax: false,
      ));
      return;
    }

    final List<String> productIds = [];
    for (final product in products) {
      if (product.price != null) {
        continue;
      }
      productIds.add(product.id.toString());
    }

    log('products to fetch prices: ${productIds.length}');

    if (productIds.isEmpty) {
      emit(SearchResultLoaded(
        products: _pagedProductListings,
        hasReachedMax: false,
      ));
      return;
    }

    final result = await _getProductsPrices(
      GetProductsPricesParams(productIds: productIds),
    );

    result.fold(
      (failure) {
        emit(SearchResultError(
          title: Helpers.mapFailureToTitle(failure),
          message: Helpers.mapFailureToMessage(failure),
        ));
      },
      (prices) {
        _productPrices.addAll(prices);
      },
    );

    final productsWithPrices = products.map(
      (product) {
        if (product.origin == ProductOrigin.fraga) {
          return ProductListingModel.fromEntity(productListing: product)
              .copyWith(
            price: ProductPriceModel(
              priceValue: 0,
              productId: 0,
              negotiationPrice: 0,
            ),
          );
        }
        final price = _productPrices.firstWhereOrNull(
          (element) => element.productId.toString() == product.id,
        );

        if (price != null) {
          return ProductListingModel.fromEntity(productListing: product)
              .copyWith(
            price: ProductPriceModel.fromEntity(productPrice: price),
          );
        }
      },
    ).toList();

    // Update the existing list, if the price is already there just update it
    for (final product in productsWithPrices) {
      final index = products.indexWhere((element) => element.id == product?.id);
      if (index != -1) {
        products[index] = product!;
      }

      final productListingsIndex =
          _productListings.indexWhere((element) => element.id == product?.id);

      if (productListingsIndex != -1) {
        _productListings[productListingsIndex] = product!;
      }
      if (_filteredProductListings.isNotEmpty) {
        final filteredIndex = _filteredProductListings
            .indexWhere((element) => element.id == product?.id);
        if (filteredIndex != -1) {
          _filteredProductListings[filteredIndex] = product!;
        }
      }
    }

    log('Paged products: ${products.length} - current page: $_page');

    emit(
      SearchResultLoaded(
        products: products,
        hasReachedMax: false,
      ),
    );
  }

  Future<void> searchProductsV2({
    required String query,
    SearchProductListingType? type,
    QueryType? queryType,
    bool autoFetch = false,
    bool isRedirect = false,
  }) async {
    if (!isRedirect) {
      _updateSearchBar(query);
    }

    if (queryType == null) {
      setLastSearchType(QueryType.query);
    } else {
      setLastSearchType(queryType);
    }

    if (!autoFetch) {
      _pagedProductListings.clear();
      _productListings.clear();
      _filteredProductListings.clear();
      _productPrices.clear();
      _selectedProductFilters.clear();
      _lastPriceindex = 0;
      _page = 0;
      _vehicleProducts = null;
      // setLastSearchType(QueryType.query);
    }

    getIt<FavoriteCubit>().fetchRemoteFavorites();
    emit(
      SearchResultLoading(
        isFirstFetch: _page == 0,
        oldProducts: _pagedProductListings,
      ),
    );

    final products = await _fetchProducts(
      query: query,
      type: type ?? getIt<SearchBarCubit>().searchFilterType,
    );

    await _setSearchedProducts(
      lastQuery: query,
      products: products,
    );
  }

  Future<void> _setSearchedProducts({
    required String lastQuery,
    required List<ProductListing> products,
  }) async {
    if (products.isEmpty &&
        (state is! SearchResultError || state is SearchResultLoaded)) {
      emit(
        SearchResultEmpty(),
      );
      return;
    }
    _lastSearchedTerm = lastQuery;
    _pagedProductListings.clear();
    _pagedProductListings.addAll(products.take(_pageSize));

    _productListings.clear();
    _productListings.addAll(products);

    productsQuantities.clear();
    productsQuantities.addAll(
      List.generate(
        productListings.length,
        (index) => {
          productListings[index].id: 1,
        },
      ),
    );

    emit(
      SearchResultLoaded(
        products: _pagedProductListings.take(_pageSize).toList(),
        hasReachedMax: false,
      ),
    );
    final prices = await getPrices(_productListings.take(_pageSize).toList());

    _productPrices.addAll(prices);

    for (int i = 0; i < _productPrices.length; i++) {
      final price = _productPrices[i];
      log('[$i] - ${price.productId} - price: ${price.priceValue}');
    }
    _lastPriceindex = _pagedProductListings.length;
    updatePrices();
  }

  void _updateSearchBar(String query) {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      getIt<SearchBarCubit>().setInitialQuery(query);
      getIt<SearchBarCubit>().addSearchHistory(query: query);
    });
  }

  Future<void> fetchCategory({required String categoryId}) async {
    final result =
        await _getCategory(GetCategoryParams(categoryId: categoryId));

    result.fold((failure) {
      log('Error in find category');
    }, (category) {
      _categorySearch = category;
    });
  }

  Future<void> fetchBrand({required String brandId}) async {
    final result = await _getBrand(GetBrandParams(brandId: brandId));

    result.fold((failure) {
      log('Error in find Brand');
    }, (brand) {
      _brandSearch = brand;
    });
  }

  Future<(Category? category, Brand? brand)> fetchCategoryOrBrand({
    String? categoryId,
    String? brandId,
  }) async {
    log('fetching category or brand');
    if (categoryId == null && brandId == null) {
      return (null, null);
    }

    if (getCategorySearch != null) {
      return (getCategorySearch, null);
    }

    if (getBrandSearch != null) {
      return (null, getBrandSearch);
    }

    assert((categoryId != null && brandId == null) ||
        (categoryId == null && brandId != null));

    Category? category;
    Brand? brand;

    if (categoryId != null) {
      final categoryResult =
          await _getCategory(GetCategoryParams(categoryId: categoryId));

      categoryResult.fold((failure) {
        log('Error in find category');
      }, (categoryResult) {
        category = categoryResult;
        _categorySearch = category;
      });
    }

    if (brandId != null) {
      final brandResult = await _getBrand(GetBrandParams(brandId: brandId));

      brandResult.fold((failure) {
        log('Error in find Brand');
      }, (brandResult) {
        brand = brandResult;
        _brandSearch = brand;
      });
    }

    return (category, brand);
  }

  void clearExtraSearchFilters() {
    _categorySearch = null;
    _brandSearch = null;
  }

  bool isValidExtraFilters() {
    return (getCategorySearch != null || getBrandSearch != null);
  }

  Future<void> searchProductsByLicensePlate({
    required String licensePlate,
    bool autoFetch = false,
  }) async {
    getIt<SearchBarCubit>().setProductSearchType(
      ProductSearchType.licensePlate,
    );
    _updateSearchBar(licensePlate);
    if (!autoFetch) {
      _vehicleProducts = null;
      _pagedProductListings.clear();
      _productListings.clear();
      _productPrices.clear();
      _selectedProductFilters.clear();
      _lastPriceindex = 0;
      _page = 0;
      _filteredProductListings.clear();
      _filterTerm = null;
      _filterSearchController.clear();
      setLastSearchType(QueryType.query);
    }
    emit(
      SearchResultLoading(
        isFirstFetch: _page == 0,
        oldProducts: _pagedProductListings,
      ),
    );

    final result = await _searchProductsByLicensePlate(
      SearchProductsByLicensePlateParams(
        licensePlate: licensePlate.replaceAll('-', '').replaceAll(' ', ''),
      ),
    );

    result.fold(
      (failure) {
        emit(
          SearchResultError(
            title: Helpers.mapFailureToTitle(failure),
            message: Helpers.mapFailureToMessage(failure),
          ),
        );
      },
      (vehicleProducts) async {
        _vehicleProducts = vehicleProducts;

        await _setSearchedProducts(
          lastQuery: licensePlate,
          products: vehicleProducts.products,
        );
      },
    );
  }

  Future<void> searchProductsByVehicle({VehicleDTO? vehicleSpecs}) async {
    final vehicle = vehicleSpecs ?? getIt<SearchBarCubit>().vehicleDTO;

    if (!vehicle.hasValidUrl) {
      return;
    }

    getIt<SearchBarCubit>().setProductSearchType(
      ProductSearchType.vehicle,
      vehicleDTO: vehicle,
      initFields: false,
    );

    _updateSearchBar(vehicle.queryName);

    _vehicleProducts = null;
    _pagedProductListings.clear();
    _productListings.clear();
    _productPrices.clear();
    _selectedProductFilters.clear();
    _lastPriceindex = 0;
    _page = 0;
    setLastSearchType(QueryType.query);

    emit(
      SearchResultLoading(
        isFirstFetch: _page == 0,
        oldProducts: _pagedProductListings,
      ),
    );

    final result = await _searchProductsByVehicle(
      SearchProductsByVehicleParams(
        vehicleSpecs: vehicle,
      ),
    );

    result.fold(
      (failure) {
        emit(
          SearchResultError(
            title: Helpers.mapFailureToTitle(failure),
            message: Helpers.mapFailureToMessage(failure),
          ),
        );
      },
      (products) async {
        _productListings.clear();
        _productListings.addAll(products);

        await _setSearchedProducts(
          lastQuery: vehicle.queryName,
          products: products,
        );
      },
    );
  }

  void setRedirectValue(String? value) {
    _redirectValue = value;
  }

  Future<List<ProductListing>> _fetchProducts({
    required String query,
    required SearchProductListingType type,
  }) async {
    List<ProductListing>? productsToFetch;
    log('fetching products with queryType: $_lastSearchType');

    switch (_lastSearchType) {
      case QueryType.query:
        final result = await _searchProductsV2(
          SearchProductsV2Params(
            query: query,
            type: type,
          ),
        );

        result.fold(
          (failure) {
            emit(SearchResultError(
              title: Helpers.mapFailureToTitle(failure),
              message: Helpers.mapFailureToMessage(failure),
            ));
          },
          (products) {
            productsToFetch = products;
          },
        );
        break;
      case QueryType.category:
        if (_redirectValue == null) {
          return [];
        }
        final result = await _searchProductsByCategory(
          SearchProductsByCategoryParams(
            categoryId: _redirectValue!,
          ),
        );

        result.fold(
          (failure) {
            emit(SearchResultError(
              title: Helpers.mapFailureToTitle(failure),
              message: Helpers.mapFailureToMessage(failure),
            ));
          },
          (products) {
            productsToFetch = products;
          },
        );
        break;
      case QueryType.brand:
        if (_redirectValue == null) {
          return [];
        }
        final result = await _searchProductsByBrand(
          SearchProductsByBrandParams(
            brandId: _redirectValue!,
          ),
        );
        result.fold(
          (failure) {
            emit(SearchResultError(
              title: Helpers.mapFailureToTitle(failure),
              message: Helpers.mapFailureToMessage(failure),
            ));
          },
          (products) {
            productsToFetch = products;
          },
        );
        break;
      case QueryType.promotions:
        if (_redirectValue == null) {
          return [];
        }
        final result = await _searchProductsByPromotions(
          SearchProductsByPromotionsParams(
            promotionIds: _redirectValue!.split(','),
          ),
        );

        result.fold(
          (failure) {
            emit(SearchResultError(
              title: Helpers.mapFailureToTitle(failure),
              message: Helpers.mapFailureToMessage(failure),
            ));
          },
          (products) {
            productsToFetch = products;
          },
        );
        break;
      case QueryType.companyPromotions:
        if (_redirectValue == null) {
          return [];
        }
        final result = await _searchProductsByPromotions(
          SearchProductsByPromotionsParams(
            promotionIds: [],
          ),
        );

        result.fold(
          (failure) {
            emit(SearchResultError(
              title: Helpers.mapFailureToTitle(failure),
              message: Helpers.mapFailureToMessage(failure),
            ));
          },
          (products) {
            productsToFetch = products;
          },
        );
        break;
      default:
        final result = await _searchProductsV2(
          SearchProductsV2Params(
            query: _lastSearchedTerm,
            type: getIt<SearchBarCubit>().searchFilterType,
          ),
        );

        result.fold(
          (failure) {
            emit(SearchResultError(
              title: Helpers.mapFailureToTitle(failure),
              message: Helpers.mapFailureToMessage(failure),
            ));
          },
          (products) {
            productsToFetch = products;
          },
        );
        break;
    }

    if (productsToFetch == null) {
      return [];
    }

    return productsToFetch!;
  }
}
