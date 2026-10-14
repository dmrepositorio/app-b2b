// Flutter imports:
import 'package:app_jspecas/core/presentation/bloc/search_bar/search_bar_cubit.dart';
import 'package:app_jspecas/modules/product/domain/usecases/get_products_prices.dart';
import 'package:app_jspecas/modules/product/domain/usecases/search_products_by_brand.dart';
import 'package:app_jspecas/modules/product/domain/usecases/search_products_by_category.dart';
import 'package:app_jspecas/modules/product/domain/usecases/get_product_applications_vehicle.dart';
import 'package:app_jspecas/modules/product/domain/usecases/get_product_last_price.dart';
import 'package:app_jspecas/modules/product/domain/usecases/search_products_by_license_plate.dart';
import 'package:app_jspecas/modules/product/domain/usecases/get_similar_products.dart';
import 'package:app_jspecas/modules/product/domain/usecases/search_products_by_promotions.dart';
import 'package:app_jspecas/modules/product/domain/usecases/search_products_by_vehicle.dart';
import 'package:app_jspecas/modules/product/domain/usecases/search_products_v2.dart';
import 'package:app_jspecas/modules/product/presentation/bloc/products_carousel/products_carousel_cubit.dart';
import 'package:flutter/material.dart';

// Package imports:
import 'package:carousel_slider/carousel_controller.dart';

// Project imports:
import 'package:app_jspecas/core/config/dependecy_injection.dart';
import 'package:app_jspecas/modules/product/data/datasources/local_product_datasouce.dart';
import 'package:app_jspecas/modules/product/data/datasources/remote_product_datasource.dart';
import 'package:app_jspecas/modules/product/data/repositories/product_repository_impl.dart';
import 'package:app_jspecas/modules/product/domain/repositories/product_repository.dart';
import 'package:app_jspecas/modules/product/domain/usecases/get_part_number_history_by_id.dart';
import 'package:app_jspecas/modules/product/domain/usecases/get_product_by_id.dart';
import 'package:app_jspecas/modules/product/domain/usecases/get_product_storage_availability_by_id.dart';
import 'package:app_jspecas/modules/product/domain/usecases/retrieve_search_history.dart';
import 'package:app_jspecas/modules/product/domain/usecases/search_category_products.dart';
import 'package:app_jspecas/modules/product/domain/usecases/search_products.dart';
import 'package:app_jspecas/modules/product/domain/usecases/update_search_history.dart';
import 'package:app_jspecas/modules/product/presentation/bloc/product_details/product_details_cubit.dart';
import 'presentation/bloc/search_result/search_result_cubit.dart';

class ProductDependecyInjection implements DependencyInjection {
  @override
  Future<void> inject() async {
    //* Repositories
    getIt.registerLazySingleton<ProductRepository>(() => ProductRepositoryImpl(
          remoteDataSource: getIt(),
          localDataSource: getIt(),
          companyLocalDataSource: getIt(),
          localPricingTableDataSource: getIt(),
          orderLocalDataSource: getIt(),
        ));

    //* Data Sources
    getIt.registerLazySingleton<RemoteProductDataSource>(
      () => RemoteProductDataSourceImpl(
        restClient: getIt(),
      ),
    );

    getIt.registerSingleton<LocalProductDataSource>(
      LocalProductDataSourceImpl(
        localClient: getIt(),
      ),
    );

    //* Use Cases
    getIt.registerLazySingleton(
      () => SearchProducts(repository: getIt()),
    );
    getIt.registerLazySingleton<SearchCategoryProducts>(
      () => SearchCategoryProducts(
        repository: getIt(),
      ),
    );
    getIt.registerLazySingleton<GetProductById>(
      () => GetProductById(
        repository: getIt(),
      ),
    );
    getIt.registerLazySingleton<GetPartNumberHistoryById>(
      () => GetPartNumberHistoryById(
        repository: getIt(),
      ),
    );
    getIt.registerLazySingleton<GetProductStorageAvailabilityById>(
      () => GetProductStorageAvailabilityById(
        repository: getIt(),
      ),
    );
    getIt.registerLazySingleton<RetrieveSearchHistory>(
      () => RetrieveSearchHistory(
        repository: getIt(),
      ),
    );
    getIt.registerLazySingleton<UpdateSearchHistory>(
      () => UpdateSearchHistory(
        repository: getIt(),
      ),
    );
    getIt.registerLazySingleton<SearchProductsByLicensePlate>(
      () => SearchProductsByLicensePlate(
        repository: getIt(),
      ),
    );

    getIt.registerLazySingleton<GetSimilarProducts>(
      () => GetSimilarProducts(
        repository: getIt(),
      ),
    );
    getIt.registerLazySingleton<SearchProductsV2>(
      () => SearchProductsV2(
        repository: getIt(),
      ),
    );
    getIt.registerLazySingleton<GetProductsPrices>(
      () => GetProductsPrices(
        repository: getIt(),
      ),
    );
    getIt.registerLazySingleton<SearchProductsByCategory>(
      () => SearchProductsByCategory(
        repository: getIt(),
      ),
    );
    getIt.registerLazySingleton<SearchProductsByBrand>(
      () => SearchProductsByBrand(
        repository: getIt(),
      ),
    );
    getIt.registerLazySingleton<SearchProductsByPromotions>(
      () => SearchProductsByPromotions(
        repository: getIt(),
      ),
    );
    getIt.registerLazySingleton<SearchProductsByVehicle>(
      () => SearchProductsByVehicle(
        repository: getIt(),
      ),
    );
    getIt.registerLazySingleton<GetProductLastPrice>(
      () => GetProductLastPrice(
        repository: getIt(),
      ),
    );

    getIt.registerLazySingleton<GetProductApplicationsVehicle>(
      () => GetProductApplicationsVehicle(
        repository: getIt(),
      ),
    );

    //* Cubits
    getIt.registerLazySingleton<SearchBarCubit>(
      () => SearchBarCubit(
        animatedSearchBarFocusNode: getIt(),
        controller: getIt(),
        retrieveSearchHistory: getIt(),
        updateSearchHistory: getIt(),
        getVehicleLines: getIt(),
        getVehicleBrands: getIt(),
        getVehicleModels: getIt(),
        getVehicleNames: getIt(),
        getVehicleYears: getIt(),
        dropdownController: getIt(),
        dropdownLink: LayerLink(),
        listKey: GlobalKey<AnimatedListState>(),
        searchResultFocusNode: FocusNode(),
        webSearchBarFocusNode: FocusNode(),
        lineController: TextEditingController(),
        brandController: TextEditingController(),
        nameController: TextEditingController(),
        modelController: TextEditingController(),
        yearController: TextEditingController(),
        vehicleSearchFormKey: GlobalKey<FormState>(),
      ),
    );
    getIt.registerLazySingleton<SearchResultCubit>(
      () => SearchResultCubit(
        searchProductsV2: getIt(),
        searchProductsByLicensePlate: getIt(),
        searchProductsByVehicle: getIt(),
        searchProductsByCategory: getIt(),
        searchProductsByBrand: getIt(),
        searchProductsByPromotions: getIt(),
        getProductsPrices: getIt(),
        retrieveCompany: getIt(),
        getCachedPricingTable: getIt(),
        getCategory: getIt(),
        getBrand: getIt(),
        filterSearchController: TextEditingController(),
        dataTableKey: GlobalKey<PaginatedDataTableState>(),
      ),
    );

    getIt.registerLazySingleton<ProductDetailsCubit>(
      () => ProductDetailsCubit(
        upsertOrderItem: getIt(),
        getPartNumberHistoryById: getIt(),
        getProductStorageAvailabilityById: getIt(),
        retrieveCompany: getIt(),
        getProductById: getIt(),
        controller: TextEditingController(),
        discountController: TextEditingController(),
        carouselController: CarouselSliderController(),
        formKey: GlobalKey<FormState>(),
        getProductLastPrice: getIt(),
        getProductApplications: getIt(),
        retrieveActiveOrder: getIt(),
        retrieveActiveOrderItems: getIt(),
        upsertActiveOrderItems: getIt(),
      ),
    );

    getIt.registerFactory<ProductsCarouselCubit>(
      () => ProductsCarouselCubit(),
    );
  }
}
