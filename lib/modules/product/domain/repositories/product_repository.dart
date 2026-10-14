// Package imports:
import 'package:app_jspecas/modules/product/domain/entities/product_listing.dart';
import 'package:app_jspecas/modules/product/domain/entities/product_price.dart';
import 'package:app_jspecas/modules/product/domain/entities/product_last_price.dart';
import 'package:app_jspecas/modules/vehicle/domain/entities/product_vehicle_application.dart';
import 'package:app_jspecas/modules/product/domain/entities/product_vehicle_list.dart';
import 'package:dartz/dartz.dart';

// Project imports:
import 'package:app_jspecas/core/errors/failures.dart';
import 'package:app_jspecas/core/presentation/bloc/search_bar/search_bar_cubit.dart';
import 'package:app_jspecas/modules/product/domain/entities/part_number_history.dart';
import 'package:app_jspecas/modules/product/domain/entities/product.dart';
import 'package:app_jspecas/modules/product/domain/entities/product_search_history.dart';
import 'package:app_jspecas/modules/product/domain/entities/product_storage_availability.dart';
import 'package:app_jspecas/modules/product/domain/usecases/search_products.dart';

abstract interface class ProductRepository {
  Future<Either<Failure, List<Product>>> searchProducts({
    String? query,
    List<String>? categoryIds,
    String? category,
    String? brandId,
    String? promotionIds,
    String? promotionCompany,
    SortType? sortType,
    required int page,
    required String companyId,
    required String pricingTableId,
    required String pricingTableNumber,
    required SearchFilterType searchFilterType,
    bool imageFilter = false,
  });

  Future<Either<Failure, List<Product>>> searchCategoryProducts({
    String? categoryId,
    required int page,
    required String companyId,
    required String pricingTableId,
    required String pricingTableNumber,
  });

  Future<Either<Failure, Product>> getProductById({
    required String productId,
    required ProductOrigin productOrigin,
  });

  Future<Either<Failure, List<PartNumberHistory>>> getPartNumberHistoryById({
    required String productId,
  });

  Future<Either<Failure, ProductStorageAvailability>>
      getProductStorageAvailabilityById({
    required String productId,
  });

  Either<Failure, List<ProductSearchHistory>?> retrieveSearchHistory();

  Future<Either<Failure, void>> updateSearchHistory({
    required List<ProductSearchHistory> productSearchHistory,
  });

  Future<Either<Failure, List<ProductListing>>> searchProductsByVehicle({
    required VehicleDTO vehicleSpecs,
  });

  Future<Either<Failure, ProductVehicleList>> searchProductsByLicensePlate({
    required String licensePlate,
  });

  Future<Either<Failure, List<Product>>> getSimilarProducts({
    required String partNumber,
    required String companyId,
    required String customer,
    required String pricingTableId,
  });

  Future<Either<Failure, List<ProductListing>>> searchProductsV2({
    required String query,
    SearchProductListingType type = SearchProductListingType.name,
  });

  Future<Either<Failure, List<ProductPrice>>> getProductsPrices({
    required List<String> productIds,
  });

  Future<Either<Failure, List<ProductListing>>> searchProductsByCategory({
    required String categoryId,
  });

  Future<Either<Failure, List<ProductListing>>> searchProductsByBrand({
    required String brandId,
  });

  Future<Either<Failure, List<ProductListing>>> searchProductsByPromotions({
    required List<String> promotionIds,
  });

  Future<Either<Failure, ProductLastPrice>> getLastPriceProduct({
    required String productId,
    required String customerId,
  });

  Future<Either<Failure, List<ProductVehicleApplication>>>
      getProductApplications({
    required String partNumber,
  });
}
