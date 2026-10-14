import 'package:app_jspecas/core/domain/usecases/usecase.dart';
import 'package:app_jspecas/core/errors/failures.dart';
import 'package:app_jspecas/modules/favorite/domain/repositories/favorite_repository.dart';
import 'package:app_jspecas/modules/product/domain/entities/product.dart';
import 'package:dartz/dartz.dart';

class GetFavorites extends UseCaseSync<List<Product>, GetFavoritesParams> {
  final FavoriteRepository repository;

  GetFavorites({
    required this.repository,
  });

  @override
  Either<Failure, List<Product>> call(GetFavoritesParams params) {
    return repository.getFavorites(
      userId: params.userId,
    );
  }
}

class GetFavoritesParams {
  final String userId;

  GetFavoritesParams({
    required this.userId,
  });
}
