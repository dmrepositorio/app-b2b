import 'dart:async';

import 'package:app_jspecas/core/firebase/data/datasources/firebase_datasource.dart';
import 'package:app_jspecas/modules/product/data/models/product_model.dart';

abstract interface class FavoriteRemoteDatasource {
  Future<void> updateRemoteFavorites({
    required String userId,
    required List<ProductModel> products,
  });

  Future<List<ProductModel>> fetchRemoteFavorites({
    required String userId,
  });
}

class FavoriteRemoteDatasourceImpl extends FavoriteRemoteDatasource {
  final FirebaseDataSource firebaseDataSource;
  late Timer timer;

  FavoriteRemoteDatasourceImpl({
    required this.firebaseDataSource,
  });

  @override
  Future<void> updateRemoteFavorites({
    required String userId,
    required List<ProductModel> products,
  }) async {
    final firestore = firebaseDataSource.firebaseFirestore;
    final wishList = products.map((e) => e.toJson()).toList();

    await firestore.collection('users').doc(userId).set({
      'wishList': wishList,
    });
  }

  @override
  Future<List<ProductModel>> fetchRemoteFavorites(
      {required String userId}) async {
    final firestore = firebaseDataSource.firebaseFirestore;
    final response = await firestore.collection('users').doc(userId).get();

    if (response.exists) {
      final data = response.data() as Map<String, dynamic>;
      final wishList = data['wishList'] as List;

      return wishList
          .map<ProductModel>((e) => ProductModel.fromJson(json: e))
          .toList();
    }

    return [];
  }
}
