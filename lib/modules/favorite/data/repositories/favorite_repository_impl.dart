import 'package:app_jspecas/core/errors/exceptions.dart';
import 'package:app_jspecas/core/errors/failures.dart';
import 'package:app_jspecas/modules/favorite/data/datasources/favorite_local_datasource.dart';
import 'package:app_jspecas/modules/favorite/data/datasources/favorite_remote_datasource.dart';
import 'package:app_jspecas/modules/favorite/domain/repositories/favorite_repository.dart';
import 'package:app_jspecas/modules/product/data/models/product_model.dart';
import 'package:app_jspecas/modules/product/domain/entities/product.dart';
import 'package:dartz/dartz.dart';

class FavoriteRepositoryImpl implements FavoriteRepository {
  final FavoriteLocalDatasource localDataSource;
  final FavoriteRemoteDatasource remoteDataSource;

  FavoriteRepositoryImpl({
    required this.localDataSource,
    required this.remoteDataSource,
  });

  @override
  Either<Failure, bool> isProductInFavorites({
    required String userId,
    required String productId,
  }) {
    try {
      final isProductInWishListResult = localDataSource.isProductInFavorites(
        userId: userId,
        productId: productId,
      );

      return Right(isProductInWishListResult);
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
  Future<Either<Failure, void>> addProductToFavorites({
    required String userId,
    required Product product,
    bool updateRemote = true,
  }) async {
    try {
      final productToAdd = ProductModel.fromEntity(product).copyWith(
        price: null,
      );
      final addProductToWishListResult =
          await localDataSource.addProductToFavorites(
        userId: userId,
        updateRemote: updateRemote,
        product: productToAdd,
      );
      return Right(addProductToWishListResult);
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
  Future<Either<Failure, void>> updateRemoteFavorites({
    required String userId,
    required List<Product> products,
  }) async {
    try {
      final updateRemoteWishListResult =
          await remoteDataSource.updateRemoteFavorites(
        userId: userId,
        products: products.map((e) => ProductModel.fromEntity(e)).toList(),
      );

      return Right(updateRemoteWishListResult);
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
  Future<Either<Failure, List<Product>>> fetchRemoteFavorites(
      {required String userId}) async {
    try {
      final products = await remoteDataSource.fetchRemoteFavorites(
        userId: userId,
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
  Either<Failure, List<Product>> getFavorites({
    required String userId,
  }) {
    try {
      final favorites = localDataSource.getFavorites();
      return Right(favorites);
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
  Future<Either<Failure, void>> clearFavorites({
    required String userId,
  }) async {
    try {
      final clearFavoritesResult = await localDataSource.clearFavorites(
        userId: userId,
      );
      return Right(clearFavoritesResult);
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
}
