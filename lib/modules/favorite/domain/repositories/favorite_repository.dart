import 'package:app_jspecas/core/errors/failures.dart';
import 'package:app_jspecas/modules/product/domain/entities/product.dart';
import 'package:dartz/dartz.dart';

abstract interface class FavoriteRepository {
  Either<Failure, bool> isProductInFavorites({
    required String userId,
    required String productId,
  });

  Either<Failure, List<Product>> getFavorites({
    required String userId,
  });

  Future<Either<Failure, void>> addProductToFavorites({
    required String userId,
    required Product product,
    bool updateRemote = true,
  });

  Future<Either<Failure, void>> updateRemoteFavorites({
    required String userId,
    required List<Product> products,
  });

  Future<Either<Failure, List<Product>>> fetchRemoteFavorites({
    required String userId,
  });

  Future<Either<Failure, void>> clearFavorites({
    required String userId,
  });
}
