import 'dart:convert';

import 'package:app_jspecas/core/config/dependecy_injection.dart';
import 'package:app_jspecas/core/data/datasources/local_client.dart';
import 'package:app_jspecas/modules/favorite/data/datasources/favorite_remote_datasource.dart';
import 'package:app_jspecas/modules/product/data/models/product_model.dart';

abstract interface class FavoriteLocalDatasource {
  bool isProductInFavorites({
    required String userId,
    required String productId,
  });

  Future<void> addProductToFavorites({
    required String userId,
    required ProductModel product,
    bool updateRemote = true,
  });

  List<ProductModel> getFavorites();

  Future<void> clearFavorites({
    required String userId,
  });
}

class FavoriteLocalDatasourceImpl implements FavoriteLocalDatasource {
  final LocalClient localClient;

  final String wishListKey = 'WISH_LIST';

  FavoriteLocalDatasourceImpl({required this.localClient});

  @override
  List<ProductModel> getFavorites() {
    final wishList = localClient.getValue<String>(key: wishListKey);

    if (wishList == null || jsonDecode(wishList).isEmpty) {
      return [];
    }

    final List<dynamic> list = jsonDecode(wishList);

    return list.map((e) => ProductModel.fromJson(json: jsonDecode(e))).toList();
  }

  @override
  bool isProductInFavorites({
    required String userId,
    required String productId,
  }) {
    final wishList = localClient.getValue<String>(key: wishListKey);

    if (wishList == null) {
      return false;
    }

    final List<dynamic> list = jsonDecode(wishList);

    return list.any((element) {
      final product = ProductModel.fromJson(json: jsonDecode(element));
      return product.realId == productId;
    });
  }

  @override
  Future<void> addProductToFavorites({
    required String userId,
    required ProductModel product,
    bool updateRemote = true,
  }) async {
    final json = jsonEncode(product.toJson());

    final wishList = localClient.getValue<String>(key: wishListKey);

    if (wishList == null) {
      await localClient.setValue<String>(
        key: wishListKey,
        value: jsonEncode([json]),
      );
    } else {
      final List<dynamic> list = jsonDecode(wishList);
      final productToAdd = ProductModel.fromJson(json: jsonDecode(json));

      if (list.any((element) {
        final product = ProductModel.fromJson(json: jsonDecode(element));
        return product.realId == productToAdd.realId;
      })) {
        list.removeWhere((element) {
          final product = ProductModel.fromJson(json: jsonDecode(element));
          return product.realId == productToAdd.realId;
        });
      } else {
        list.add(json);
      }
      if (updateRemote) {
        getIt<FavoriteRemoteDatasource>().updateRemoteFavorites(
          userId: userId,
          products: list
              .map((e) => ProductModel.fromJson(json: jsonDecode(e)))
              .toList(),
        );
      }

      await localClient.setValue<String>(
        key: wishListKey,
        value: jsonEncode(list),
      );
    }
  }

  @override
  Future<void> clearFavorites({required String userId}) async {
    await localClient.deleteValue(key: wishListKey);
  }
}
