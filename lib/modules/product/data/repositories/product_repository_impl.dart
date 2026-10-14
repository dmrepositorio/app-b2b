// Package imports:
import 'package:app_jspecas/modules/order/data/datasources/order_local_datasource.dart';
import 'package:app_jspecas/modules/product/domain/entities/product_listing.dart';
import 'package:app_jspecas/modules/product/domain/entities/product_price.dart';
import 'package:app_jspecas/modules/product/domain/entities/product_last_price.dart';
import 'package:app_jspecas/modules/vehicle/domain/entities/product_vehicle_application.dart';
import 'package:app_jspecas/modules/product/domain/entities/product_vehicle_list.dart';
import 'package:dartz/dartz.dart';

// Project imports:
import 'package:app_jspecas/core/errors/exceptions.dart';
import 'package:app_jspecas/core/errors/failures.dart';
import 'package:app_jspecas/core/presentation/bloc/search_bar/search_bar_cubit.dart';
import 'package:app_jspecas/modules/company/data/datasources/company_local_datasource.dart';
import 'package:app_jspecas/modules/princing_table/data/datasources/local_pricing_table_datasource.dart';
import 'package:app_jspecas/modules/product/data/datasources/local_product_datasouce.dart';
import 'package:app_jspecas/modules/product/data/datasources/remote_product_datasource.dart';
import 'package:app_jspecas/modules/product/data/models/product_search_history_model.dart';
import 'package:app_jspecas/modules/product/domain/entities/part_number_history.dart';
import 'package:app_jspecas/modules/product/domain/entities/product.dart';
import 'package:app_jspecas/modules/product/domain/entities/product_search_history.dart';
import 'package:app_jspecas/modules/product/domain/entities/product_storage_availability.dart';
import 'package:app_jspecas/modules/product/domain/repositories/product_repository.dart';
import 'package:app_jspecas/modules/product/domain/usecases/search_products.dart';

class ProductRepositoryImpl implements ProductRepository {
  final RemoteProductDataSource remoteDataSource;
  final LocalProductDataSource localDataSource;
  final OrderLocalDataSource orderLocalDataSource;

  final CompanyLocalDataSource companyLocalDataSource;
  final LocalPricingTableDataSource localPricingTableDataSource;

  ProductRepositoryImpl({
    required this.remoteDataSource,
    required this.localDataSource,
    required this.orderLocalDataSource,
    required this.companyLocalDataSource,
    required this.localPricingTableDataSource,
  });

  @override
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
  }) async {
    try {
      final activeOrder = orderLocalDataSource.retrieveActiveOrder();

      final products = await remoteDataSource.searchProducts(
        query: query,
        page: page,
        categoryIds: categoryIds,
        category: category,
        brandId: brandId,
        promotionIds: promotionIds,
        promotionCompany: promotionCompany,
        sortType: sortType,
        companyId: companyId,
        pricingTableId: pricingTableId,
        pricingTableNumber: pricingTableNumber,
        searchFilterType: searchFilterType,
        customerId: activeOrder?.customerId.toString(),
        orderId: activeOrder?.id.toString(),
        imageFilter: imageFilter,
      );

      return Right(products);
    } on ServerException catch (e) {
      return Left(
        ServerFailure(
          statusCode: e.statusCode,
          title: e.title,
          message: e.message,
          show: e.show,
          traceId: e.traceId,
        ),
      );
    } on Exception catch (e) {
      return Left(
        UnexpectedFailure(
          message: e.toString(),
        ),
      );
    }
  }

  @override
  Future<Either<Failure, List<Product>>> searchCategoryProducts({
    String? categoryId,
    required int page,
    required String companyId,
    required String pricingTableId,
    required String pricingTableNumber,
  }) async {
    try {
      final products = await remoteDataSource.searchCategoryProducts(
        categoryId: categoryId,
        page: page,
        companyId: companyId,
        pricingTableId: pricingTableId,
        pricingTableNumber: pricingTableNumber,
      );

      return Right(products);
    } on ServerException catch (e) {
      return Left(
        ServerFailure(
          statusCode: e.statusCode,
          title: e.title,
          message: e.message,
          show: e.show,
          traceId: e.traceId,
        ),
      );
    } on CacheException catch (e) {
      return Left(
        CacheFailure(
          title: e.title,
          message: e.message,
        ),
      );
    } on Exception catch (e) {
      return Left(
        UnexpectedFailure(
          message: e.toString(),
        ),
      );
    }
  }

  @override
  Either<Failure, List<ProductSearchHistory>?> retrieveSearchHistory() {
    try {
      final searchHistory = localDataSource.retrieveSearchHistory();

      return Right(searchHistory);
    } on CacheException catch (e) {
      return Left(
        CacheFailure(
          title: e.title,
          message: e.message,
        ),
      );
    } on Exception catch (e) {
      return Left(
        UnexpectedFailure(
          message: e.toString(),
        ),
      );
    }
  }

  @override
  Future<Either<Failure, void>> updateSearchHistory(
      {required List<ProductSearchHistory> productSearchHistory}) async {
    try {
      final updateSearchHistoryResult =
          await localDataSource.updateSearchHistory(
        productSearchHistoryToUpdate: productSearchHistory
            .map((e) => ProductSearchHistoryModel.fromEntity(e))
            .toList(),
      );

      if (updateSearchHistoryResult) {
        return const Right(null);
      } else {
        return Left(
          CacheFailure(
            title: 'Erro ao atualizar o histórico de busca',
            message: 'Não foi possível atualizar o histórico de busca',
          ),
        );
      }
    } on CacheException catch (e) {
      return Left(
        CacheFailure(
          title: e.title,
          message: e.message,
        ),
      );
    } on Exception catch (e) {
      return Left(
        UnexpectedFailure(
          message: e.toString(),
        ),
      );
    }
  }

  @override
  Future<Either<Failure, List<PartNumberHistory>>> getPartNumberHistoryById(
      {required String productId}) async {
    try {
      final partNumberHistory =
          await remoteDataSource.getPartNumberHistoryById(productId: productId);

      return Right(partNumberHistory);
    } on ServerException catch (e) {
      return Left(
        ServerFailure(
          statusCode: e.statusCode,
          title: e.title,
          message: e.message,
          show: e.show,
          traceId: e.traceId,
        ),
      );
    } on Exception catch (e) {
      return Left(
        UnexpectedFailure(
          message: e.toString(),
        ),
      );
    }
  }

  @override
  Future<Either<Failure, ProductStorageAvailability>>
      getProductStorageAvailabilityById({required String productId}) async {
    try {
      final productStorageAvailability = await remoteDataSource
          .getProductStorageAvailabilityById(productId: productId);

      return Right(productStorageAvailability);
    } on ServerException catch (e) {
      return Left(
        ServerFailure(
          statusCode: e.statusCode,
          title: e.title,
          message: e.message,
          show: e.show,
          traceId: e.traceId,
        ),
      );
    } on Exception catch (e) {
      return Left(
        UnexpectedFailure(
          message: e.toString(),
        ),
      );
    }
  }

  @override
  Future<Either<Failure, Product>> getProductById({
    required String productId,
    required ProductOrigin productOrigin,
  }) async {
    try {
      final company = companyLocalDataSource.getCompany();
      final pricingTable = localPricingTableDataSource.getPricingTable();
      final activeOrder = orderLocalDataSource.retrieveActiveOrder();

      if (company?.id == null) {
        return Left(
          UnexpectedFailure(
            message: 'Empresa não encontrada',
          ),
        );
      }

      if (pricingTable.id == 0) {
        return Left(
          UnexpectedFailure(
            message: 'Tabela de preços não encontrada',
          ),
        );
      }

      final product = await remoteDataSource.getProductById(
        id: productId,
        productOrigin: productOrigin,
        companyId: company!.id.toString(),
        pricingTableId: pricingTable.id.toString(),
        pricingTableNumber: pricingTable.number,
        customerId: activeOrder?.customerId.toString(),
        orderId: activeOrder?.id.toString(),
        negotiationId: activeOrder?.negotiation?.negotiationId.toString(),
      );

      return Right(product);
    } on ServerException catch (e) {
      return Left(
        ServerFailure(
          statusCode: e.statusCode,
          title: e.title,
          message: e.message,
          show: e.show,
          traceId: e.traceId,
        ),
      );
    } on Exception catch (e) {
      return Left(
        UnexpectedFailure(
          message: e.toString(),
        ),
      );
    }
  }

  @override
  Future<Either<Failure, ProductVehicleList>> searchProductsByLicensePlate({
    required String licensePlate,
  }) async {
    try {
      final productVehicleList =
          await remoteDataSource.searchProductsByLicensePlate(
        licensePlate: licensePlate,
        companyId: companyLocalDataSource.getCompany()!.id.toString(),
      );

      return Right(productVehicleList);
    } on ServerException catch (e) {
      return Left(
        ServerFailure(
          statusCode: e.statusCode,
          title: e.title,
          message: e.message,
          show: e.show,
          traceId: e.traceId,
        ),
      );
    } on Exception catch (e) {
      return Left(
        UnexpectedFailure(
          message: e.toString(),
        ),
      );
    }
  }

  @override
  Future<Either<Failure, List<Product>>> getSimilarProducts({
    required String partNumber,
    required String companyId,
    required String customer,
    required String pricingTableId,
  }) async {
    try {
      final activeOrder = orderLocalDataSource.retrieveActiveOrder();
      if (activeOrder == null) {
        return Left(
          UnexpectedFailure(
            message: 'Pedido não encontrado',
          ),
        );
      }
      final products = await remoteDataSource.getSimilarProducts(
        partNumber: partNumber,
        companyId: companyId,
        customer: customer,
        pricingTableId: pricingTableId,
        orderId: activeOrder.id.toString(),
        negotiationId: activeOrder.negotiation!.negotiationId.toString(),
      );

      return Right(products);
    } on ServerException catch (e) {
      return Left(
        ServerFailure(
          statusCode: e.statusCode,
          title: e.title,
          message: e.message,
          show: e.show,
          traceId: e.traceId,
        ),
      );
    } on CacheException catch (e) {
      return Left(
        CacheFailure(
          title: e.title,
          message: e.message,
        ),
      );
    } on Exception catch (e) {
      return Left(
        UnexpectedFailure(
          message: e.toString(),
        ),
      );
    }
  }

  @override
  Future<Either<Failure, List<ProductListing>>> searchProductsV2({
    required String query,
    SearchProductListingType type = SearchProductListingType.name,
  }) async {
    try {
      final result = await remoteDataSource.searchProductsV2(
        query: query,
        searchProductListingType: type,
        companyId: companyLocalDataSource.getCompany()!.id.toString(),
      );

      return Right(result);
    } on ServerException catch (e) {
      return Left(
        ServerFailure(
          statusCode: e.statusCode,
          title: e.title,
          message: e.message,
          show: e.show,
          traceId: e.traceId,
        ),
      );
    } on Exception catch (e) {
      return Left(
        UnexpectedFailure(
          message: e.toString(),
        ),
      );
    }
  }

  @override
  Future<Either<Failure, List<ProductPrice>>> getProductsPrices(
      {required List<String> productIds}) async {
    try {
      final activeOrder = orderLocalDataSource.retrieveActiveOrder();
      if (activeOrder == null) {
        return Left(
          UnexpectedFailure(
            message: 'Pedido não encontrado',
          ),
        );
      }

      final result = await remoteDataSource.getProductsPrices(
        productIds: productIds,
        customerId: activeOrder.customerId.toString(),
        orderId: activeOrder.id.toString(),
        negotiationId: activeOrder.negotiation!.negotiationId.toString(),
      );

      return Right(result);
    } on ServerException catch (e) {
      return Left(
        ServerFailure(
          statusCode: e.statusCode,
          title: e.title,
          message: e.message,
          show: e.show,
          traceId: e.traceId,
        ),
      );
    } on Exception catch (e) {
      return Left(
        UnexpectedFailure(
          message: e.toString(),
        ),
      );
    }
  }

  @override
  Future<Either<Failure, List<ProductListing>>> searchProductsByVehicle({
    required VehicleDTO vehicleSpecs,
  }) async {
    try {
      final result = await remoteDataSource.searchProductsByVehicle(
        vehicleSpecs: vehicleSpecs,
        companyId: companyLocalDataSource.getCompany()!.id.toString(),
      );

      return Right(result);
    } on ServerException catch (e) {
      return Left(
        ServerFailure(
          statusCode: 500,
          title: e.title,
          message: e.message,
        ),
      );
    } on CacheException catch (e) {
      return Left(
        CacheFailure(
          title: e.title,
          message: e.message,
        ),
      );
    } on Exception catch (e) {
      return Left(
        UnexpectedFailure(
          message: e.toString(),
        ),
      );
    }
  }

  @override
  Future<Either<Failure, List<ProductListing>>> searchProductsByBrand({
    required String brandId,
  }) async {
    try {
      final result = await remoteDataSource.searchProductsByBrand(
        brandId: brandId,
        companyId: companyLocalDataSource.getCompany()!.id.toString(),
      );

      return Right(result);
    } on ServerException catch (e) {
      return Left(
        ServerFailure(
          statusCode: 500,
          title: e.title,
          message: e.message,
        ),
      );
    } on CacheException catch (e) {
      return Left(
        CacheFailure(
          title: e.title,
          message: e.message,
        ),
      );
    } on Exception catch (e) {
      return Left(
        UnexpectedFailure(
          message: e.toString(),
        ),
      );
    }
  }

  @override
  Future<Either<Failure, List<ProductListing>>> searchProductsByCategory({
    required String categoryId,
  }) async {
    try {
      final result = await remoteDataSource.searchProductsByCategory(
        categoryId: categoryId,
        companyId: companyLocalDataSource.getCompany()!.id.toString(),
      );

      return Right(result);
    } on ServerException catch (e) {
      return Left(
        ServerFailure(
          statusCode: 500,
          title: e.title,
          message: e.message,
        ),
      );
    } on CacheException catch (e) {
      return Left(
        CacheFailure(
          title: e.title,
          message: e.message,
        ),
      );
    } on Exception catch (e) {
      return Left(
        UnexpectedFailure(
          message: e.toString(),
        ),
      );
    }
  }

  @override
  Future<Either<Failure, List<ProductListing>>> searchProductsByPromotions({
    required List<String> promotionIds,
  }) async {
    try {
      final result = await remoteDataSource.searchProductsByPromotions(
        promotionIds: promotionIds,
        companyId: companyLocalDataSource.getCompany()!.id.toString(),
      );

      return Right(result);
    } on ServerException catch (e) {
      return Left(
        ServerFailure(
          statusCode: 500,
          title: e.title,
          message: e.message,
        ),
      );
    } on CacheException catch (e) {
      return Left(
        CacheFailure(
          title: e.title,
          message: e.message,
        ),
      );
    } on Exception catch (e) {
      return Left(
        UnexpectedFailure(
          message: e.toString(),
        ),
      );
    }
  }

  @override
  Future<Either<Failure, ProductLastPrice>> getLastPriceProduct({
    required String productId,
    required String customerId,
  }) async {
    try {
      final products = await remoteDataSource.getLastPriceProduct(
        productId: productId,
        customerId: customerId,
      );

      return Right(products);
    } on ServerException catch (e) {
      return Left(
        ServerFailure(
          statusCode: e.statusCode,
          title: e.title,
          message: e.message,
          show: e.show,
          traceId: e.traceId,
        ),
      );
    } on CacheException catch (e) {
      return Left(
        CacheFailure(
          title: e.title,
          message: e.message,
        ),
      );
    } on Exception catch (e) {
      return Left(
        UnexpectedFailure(
          message: e.toString(),
        ),
      );
    }
  }

  @override
  Future<Either<Failure, List<ProductVehicleApplication>>>
      getProductApplications({
    required String partNumber,
  }) async {
    try {
      final vehicles =
          await remoteDataSource.getProductApplications(partNumber: partNumber);

      return Right(vehicles);
    } on ServerException catch (e) {
      return Left(
        ServerFailure(
          statusCode: e.statusCode,
          title: e.title,
          message: e.message,
          show: e.show,
          traceId: e.traceId,
        ),
      );
    } on CacheException catch (e) {
      return Left(
        CacheFailure(
          title: e.title,
          message: e.message,
        ),
      );
    } on Exception catch (e) {
      return Left(
        UnexpectedFailure(
          message: e.toString(),
        ),
      );
    }
  }
}
