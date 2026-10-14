import 'package:app_jspecas/core/domain/usecases/usecase.dart';
import 'package:app_jspecas/core/errors/failures.dart';
import 'package:app_jspecas/modules/favorite/domain/repositories/favorite_repository.dart';
import 'package:dartz/dartz.dart';

class IsProductInFavorites
    extends UseCaseSync<bool, IsProductInFavoritesParams> {
  final FavoriteRepository repository;

  IsProductInFavorites({
    required this.repository,
  });

  @override
  Either<Failure, bool> call(IsProductInFavoritesParams params) {
    return repository.isProductInFavorites(
      userId: params.userId,
      productId: params.productId,
    );
  }
}

class IsProductInFavoritesParams {
  final String userId;
  final String productId;

  IsProductInFavoritesParams({
    required this.userId,
    required this.productId,
  });
}
