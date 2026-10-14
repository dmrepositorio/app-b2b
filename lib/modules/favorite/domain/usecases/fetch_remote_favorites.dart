import 'package:app_jspecas/core/domain/usecases/usecase.dart';
import 'package:app_jspecas/core/errors/failures.dart';
import 'package:app_jspecas/modules/favorite/domain/repositories/favorite_repository.dart';
import 'package:app_jspecas/modules/product/domain/entities/product.dart';
import 'package:dartz/dartz.dart';

class FetchRemoteFavorites
    extends UseCase<List<Product>, FetchRemoteFavoritesParams> {
  final FavoriteRepository repository;

  FetchRemoteFavorites({
    required this.repository,
  });

  @override
  Future<Either<Failure, List<Product>>> call(
      FetchRemoteFavoritesParams params) async {
    return await repository.fetchRemoteFavorites(
      userId: params.userId,
    );
  }
}

class FetchRemoteFavoritesParams {
  final String userId;

  FetchRemoteFavoritesParams({
    required this.userId,
  });
}
