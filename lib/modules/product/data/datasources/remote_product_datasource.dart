// Project imports:
import 'package:app_jspecas/core/data/datasources/rest_client.dart';
import 'package:app_jspecas/core/presentation/bloc/search_bar/search_bar_cubit.dart';
import 'package:app_jspecas/modules/product/data/models/part_number_history_model.dart';
import 'package:app_jspecas/modules/product/data/models/product_listing_model.dart';
import 'package:app_jspecas/modules/product/data/models/product_last_price_model.dart';
import 'package:app_jspecas/modules/product/data/models/product_model.dart';
import 'package:app_jspecas/modules/product/data/models/product_price_model.dart';
import 'package:app_jspecas/modules/product/data/models/product_storage_availability_model.dart';
import 'package:app_jspecas/modules/vehicle/data/models/product_vehicle_application_model.dart';
import 'package:app_jspecas/modules/product/data/models/product_vehicle_list_model.dart';
import 'package:app_jspecas/modules/product/domain/entities/product.dart';
import 'package:app_jspecas/modules/product/domain/entities/product_listing.dart';
import 'package:app_jspecas/modules/product/domain/usecases/search_products.dart';

abstract class RemoteProductDataSource {
  Future<List<ProductModel>> searchProducts({
    required int page,
    String? query,
    List<String>? categoryIds,
    String? category,
    String? brandId,
    String? promotionIds,
    String? promotionCompany,
    SortType? sortType,
    required String companyId,
    required String pricingTableId,
    required String pricingTableNumber,
    required SearchFilterType searchFilterType,
    String? customerId,
    String? orderId,
    bool imageFilter = false,
  });

  Future<ProductModel> getProductById({
    required String id,
    required String companyId,
    required String pricingTableId,
    required String pricingTableNumber,
    String? negotiationId,
    required ProductOrigin productOrigin,
    String? customerId,
    String? orderId,
  });

  Future<List<ProductModel>> searchGroupProducts({
    required String groupId,
    required int page,
    required String companyId,
    required String pricingTableId,
    required String pricingTableNumber,
  });

  Future<List<ProductModel>> searchCategoryProducts({
    String? categoryId,
    required int page,
    required String companyId,
    required String pricingTableId,
    required String pricingTableNumber,
  });

  Future<List<PartNumberHistoryModel>> getPartNumberHistoryById({
    required String productId,
  });

  Future<ProductStorageAvailabilityModel> getProductStorageAvailabilityById({
    required String productId,
  });

  Future<ProductVehicleListModel> searchProductsByLicensePlate({
    required String licensePlate,
    required String companyId,
  });

  Future<List<ProductModel>> getSimilarProducts({
    required String partNumber,
    required String companyId,
    required String customer,
    required String pricingTableId,
    String? orderId,
    String? negotiationId,
  });

  Future<List<ProductListingModel>> searchProductsV2({
    required String query,
    required SearchProductListingType searchProductListingType,
    required String companyId,
  });

  Future<List<ProductPriceModel>> getProductsPrices({
    required List<String> productIds,
    required String customerId,
    required String orderId,
    required String negotiationId,
  });

  Future<List<ProductListingModel>> searchProductsByVehicle({
    required VehicleDTO vehicleSpecs,
    required String companyId,
  });

  Future<List<ProductListingModel>> searchProductsByCategory({
    required String categoryId,
    required String companyId,
  });

  Future<List<ProductListingModel>> searchProductsByBrand({
    required String brandId,
    required String companyId,
  });

  Future<List<ProductListingModel>> searchProductsByPromotions({
    required List<String> promotionIds,
    required String companyId,
  });

  Future<ProductLastPriceModel> getLastPriceProduct({
    required String productId,
    required String customerId,
  });

  Future<List<ProductVehicleApplicationModel>> getProductApplications({
    required String partNumber,
  });
}

class RemoteProductDataSourceImpl implements RemoteProductDataSource {
  final RestClient restClient;

  RemoteProductDataSourceImpl({
    required this.restClient,
  });

  @override
  Future<List<ProductModel>> searchProducts({
    required int page,
    String? query,
    List<String>? categoryIds,
    String? category,
    String? brandId,
    String? promotionIds,
    String? promotionCompany,
    SortType? sortType,
    required String companyId,
    required String pricingTableId,
    required String pricingTableNumber,
    required SearchFilterType searchFilterType,
    String? customerId,
    String? orderId,
    bool imageFilter = false,
  }) async {
    try {
      Map<String, dynamic> queryParameters = {
        'nutab': pricingTableNumber,
        'companyId': companyId,
        'table': pricingTableId,
        'page': page,
        'filter': searchFilterType.value,
      };

      if (query != null && query.isNotEmpty) {
        queryParameters['search'] = query;
      }

      if (categoryIds != null && categoryIds.isNotEmpty) {
        for (var categoryId in categoryIds) {
          queryParameters['category[]'] = categoryId;
        }
      }

      if (category != null && category.isNotEmpty) {
        queryParameters['category'] = category;
      }

      if (brandId != null && brandId.isNotEmpty) {
        queryParameters['brand'] = brandId;
      }

      if (promotionIds != null && promotionIds.isNotEmpty) {
        queryParameters['promotionIds'] = promotionIds;
      }

      if (promotionCompany != null && promotionCompany.isNotEmpty) {
        queryParameters['promotionCompanyId'] = promotionCompany;
      }

      if (sortType != null) {
        queryParameters['sort'] = sortType == SortType.asc ? 'asc' : 'desc';
      }

      if (imageFilter) {
        queryParameters['imageFilter'] = imageFilter ? 1 : 0;
      }

      if (customerId != null) {
        queryParameters['customerId'] = customerId;
      }

      if (orderId != null) {
        queryParameters['orderId'] = orderId;
      }

      final response = await restClient.get(
        '/products',
        queryParameters: queryParameters,
      );

      if (response is Map<String, dynamic>) {
        final product = [ProductModel.fromJson(json: response)];

        return product;
      }

      if (response is List) {
        final products = response
            .map<ProductModel>((e) => ProductModel.fromJson(json: e))
            .toList();

        return products;
      }

      return [];
    } on Exception catch (_) {
      rethrow;
    }
  }

  @override
  Future<ProductModel> getProductById({
    required String id,
    required String companyId,
    required String pricingTableId,
    required String pricingTableNumber,
    String? negotiationId,
    required ProductOrigin productOrigin,
    String? customerId,
    String? orderId,
  }) async {
    final queryParameters = {
      'company': companyId,
      'table': pricingTableId,
      'customer': customerId,
      'order': orderId,
      'origin': productOrigin.value,
      'negotiation': negotiationId,
    };

    final response = await restClient.get(
      '/v2/products/$id',
      queryParameters: queryParameters,
    );

    return ProductModel.fromJson(json: response);
  }

  @override
  Future<List<ProductModel>> searchGroupProducts({
    required String groupId,
    required int page,
    required String companyId,
    required String pricingTableId,
    required String pricingTableNumber,
  }) {
    final queryParameters = {
      'group': groupId,
      'nutab': pricingTableNumber,
      'companyId': companyId,
      'table': pricingTableId,
      'page': page,
    };

    return restClient
        .get(
      '/products',
      queryParameters: queryParameters,
    )
        .then((response) {
      if (response is Map<String, dynamic>) {
        return [ProductModel.fromJson(json: response)];
      }

      if (response is List) {
        final products = response
            .map<ProductModel>((e) => ProductModel.fromJson(json: e))
            .toList();

        return products;
      }

      return [];
    });
  }

  @override
  Future<List<ProductModel>> searchCategoryProducts({
    String? categoryId,
    required int page,
    required String companyId,
    required String pricingTableId,
    required String pricingTableNumber,
  }) async {
    Map<String, dynamic> queryParameters = {
      'companyId': companyId,
      'nutab': pricingTableNumber,
      'table': pricingTableId,
      'page': page,
    };

    final response = await restClient.get(
      '/category/$categoryId/products',
      queryParameters: queryParameters,
    );

    if (response is Map<String, dynamic>) {
      return [ProductModel.fromJson(json: response)];
    }

    if (response is List) {
      return response
          .map<ProductModel>((e) => ProductModel.fromJson(json: e))
          .toList();
    }

    return [];
  }

  @override
  Future<List<PartNumberHistoryModel>> getPartNumberHistoryById(
      {required String productId}) async {
    final response = await restClient.get('/products/$productId/history');

    if (response is List) {
      return response
          .map<PartNumberHistoryModel>(
              (e) => PartNumberHistoryModel.fromJson(json: e))
          .toList();
    }

    return [];
  }

  @override
  Future<ProductStorageAvailabilityModel> getProductStorageAvailabilityById(
      {required String productId}) async {
    final response = await restClient.get('/v2/products/$productId/stock');

    return ProductStorageAvailabilityModel.fromJson(json: response);
  }

  @override
  Future<List<ProductModel>> getSimilarProducts({
    required String partNumber,
    required String companyId,
    required String customer,
    required String pricingTableId,
    String? orderId,
    String? negotiationId,
  }) {
    final queryParameters = {
      'table': pricingTableId,
      'company': companyId,
      'customer': customer,
      'part_number': partNumber,
      'order': orderId,
      'negotiation': negotiationId,
    };

    return restClient
        .get(
      '/v2/products/similar',
      queryParameters: queryParameters,
    )
        .then((response) {
      if (response is Map<String, dynamic>) {
        return [ProductModel.fromJson(json: response)];
      }

      if (response is List) {
        final products = response
            .map<ProductModel>((e) => ProductModel.fromJson(json: e))
            .toList();

        return products;
      }

      return [];
    });
  }

  @override
  Future<ProductVehicleListModel> searchProductsByLicensePlate({
    required String licensePlate,
    required String companyId,
  }) async {
    final queryParameters = {
      'plate': licensePlate,
      'company': companyId,
      'by': 'plate',
    };

    final response = await restClient.get(
      '/v2/products/vehicle',
      queryParameters: queryParameters,
    );

    return ProductVehicleListModel.fromJson(json: response);
  }

  @override
  Future<List<ProductListingModel>> searchProductsV2({
    required String query,
    required SearchProductListingType searchProductListingType,
    required String companyId,
  }) async {
    final queryParameters = {
      'search': query,
      'type': searchProductListingType.value,
      'company': companyId
    };

    final response = await restClient.get(
      '/v2/products',
      queryParameters: queryParameters,
    );

    if (response is List) {
      return response
          .map<ProductListingModel>(
              (e) => ProductListingModel.fromJson(json: e))
          .toList();
    }

    return [];
  }

  @override
  Future<List<ProductPriceModel>> getProductsPrices({
    required List<String> productIds,
    required String customerId,
    required String orderId,
    required String negotiationId,
  }) async {
    final queryParameters = {
      'customer': customerId,
      'order': orderId,
      'products': productIds.join(','),
      'negotiation': negotiationId,
    };

    final response = await restClient.get(
      '/v2/products/prices',
      queryParameters: queryParameters,
    );

    if (response is List) {
      return response
          .map<ProductPriceModel>((e) => ProductPriceModel.fromJson(json: e))
          .toList();
    }

    return [];
  }

  @override
  Future<List<ProductListingModel>> searchProductsByVehicle({
    required VehicleDTO vehicleSpecs,
    required String companyId,
    String? query,
  }) async {
    final brandId = vehicleSpecs.brandId;
    final name = vehicleSpecs.name;
    final year = vehicleSpecs.year;
    final model = vehicleSpecs.model;
    final engine = vehicleSpecs.engine;
    final configuration = vehicleSpecs.configuration;

    final queryParameters = {
      'by': 'specs',
      'company': companyId,
      'brand_id': brandId,
      'name': name,
      'year': year,
      'model': model,
      'q': query,
      'engine': engine,
      'configuration': configuration,
    };

    final response = await restClient.get(
      '/v2/products/vehicle',
      queryParameters: queryParameters,
    );

    if (response is List) {
      return response
          .map<ProductListingModel>(
              (e) => ProductListingModel.fromJson(json: e))
          .toList();
    }

    return [];
  }

  @override
  Future<List<ProductListingModel>> searchProductsByCategory({
    required String categoryId,
    required String companyId,
  }) async {
    final queryParameters = {
      'company': companyId,
    };

    final response = await restClient.get(
      '/v2/category/$categoryId/products',
      queryParameters: queryParameters,
    );

    if (response is List) {
      return response
          .map<ProductListingModel>(
              (e) => ProductListingModel.fromJson(json: e))
          .toList();
    }

    return [];
  }

  @override
  Future<List<ProductListingModel>> searchProductsByBrand({
    required String brandId,
    required String companyId,
  }) async {
    final queryParameters = {
      'company': companyId,
    };

    final response = await restClient.get(
      '/v2/brand/$brandId/products',
      queryParameters: queryParameters,
    );

    if (response is List) {
      return response
          .map<ProductListingModel>(
              (e) => ProductListingModel.fromJson(json: e))
          .toList();
    }

    return [];
  }

  @override
  Future<List<ProductListingModel>> searchProductsByPromotions({
    required List<String> promotionIds,
    required String companyId,
  }) async {
    final queryParameters = {
      'company': companyId,
      'promotions': promotionIds.join(','),
    };

    final response = await restClient.get(
      '/v2/promotion/products',
      queryParameters: queryParameters,
    );

    if (response is List) {
      return response
          .map<ProductListingModel>(
              (e) => ProductListingModel.fromJson(json: e))
          .toList();
    }

    return [];
  }

  @override
  Future<ProductLastPriceModel> getLastPriceProduct({
    required String productId,
    required String customerId,
  }) async {
    final queryParameters = {
      'product_id': productId,
      'customer_id': customerId,
    };

    final response = await restClient.get(
      '/products/last-product',
      queryParameters: queryParameters,
    );

    return ProductLastPriceModel.fromJson(response);
  }

  @override
  Future<List<ProductVehicleApplicationModel>> getProductApplications({
    required String partNumber,
  }) async {
    final response = await restClient.get(
      '/vehicle/from-partnumber/$partNumber',
    );

    return (response as List)
        .map((json) => ProductVehicleApplicationModel.fromJson(json))
        .toList();
  }
}
