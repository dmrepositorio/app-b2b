// Dart imports:
import 'dart:convert';

// Project imports:
import 'package:app_jspecas/core/data/datasources/local_client.dart';
import 'package:app_jspecas/core/errors/exceptions.dart';
import 'package:app_jspecas/modules/product/data/models/product_model.dart';
import 'package:app_jspecas/modules/product/data/models/product_search_history_model.dart';

abstract class LocalProductDataSource {
  Future<void> cacheLastProduct({required ProductModel productToCache});

  ProductModel getLastProduct();

  Future<void> cacheProductsByPage({
    required int page,
    required List<ProductModel> productsToCache,
  });

  List<ProductModel> getCachedProductsByPage({required int page});

  List<ProductSearchHistoryModel>? retrieveSearchHistory();

  Future<bool> updateSearchHistory(
      {required List<ProductSearchHistoryModel> productSearchHistoryToUpdate});
}

class LocalProductDataSourceImpl implements LocalProductDataSource {
  final LocalClient localClient;

  final String lastProductKey = 'CACHED_LAST_PRODUCT';
  final String productsByPageKey = 'CACHED_PRODUCTS_BY_PAGE';
  final String searchHistoryKey = 'SEARCH_HISTORY';

  LocalProductDataSourceImpl({required this.localClient});

  @override
  Future<void> cacheLastProduct({required ProductModel productToCache}) async {
    final json = jsonEncode(productToCache.toJson());
    await localClient.setValue<String>(key: lastProductKey, value: json);
  }

  @override
  ProductModel getLastProduct() {
    final json = localClient.getValue<String>(key: lastProductKey);

    if (json == null) {
      throw const CacheException(
        title: 'Erro ao buscar produto',
        message: 'Nenhum produto encontrado',
      );
    }

    return ProductModel.fromJson(
      json: jsonDecode(json),
    );
  }

  @override
  Future<void> cacheProductsByPage(
      {required int page, required List<ProductModel> productsToCache}) {
    final json = jsonEncode(productsToCache.map((e) => e.toJson()).toList());

    return localClient.setValue<String>(
      key: '${productsByPageKey}_$page',
      value: json,
    );
  }

  @override
  List<ProductModel> getCachedProductsByPage({required int page}) {
    // TODO: implement getCachedProductsByPage
    throw UnimplementedError();
  }

  @override
  List<ProductSearchHistoryModel>? retrieveSearchHistory() {
    final json = localClient.getValue<String>(key: searchHistoryKey);

    if (json == null) {
      return null;
    }

    final List<dynamic> list = jsonDecode(json);
    final searchHistory = list
        .where((e) => ProductSearchHistoryModel.ehBuscaDeProduto(e))
        .map((e) => ProductSearchHistoryModel.fromJson(json: e))
        .toList();

    return searchHistory;
  }

  @override
  Future<bool> updateSearchHistory(
      {required List<ProductSearchHistoryModel>
          productSearchHistoryToUpdate}) async {
    final json = jsonEncode(
      productSearchHistoryToUpdate.map((e) => e.toJson()).toList(),
    );

    return await localClient.setValue<String>(
      key: searchHistoryKey,
      value: json,
    );
  }
}
