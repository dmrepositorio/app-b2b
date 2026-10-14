import 'package:app_jspecas/core/domain/usecases/usecase.dart';
import 'package:app_jspecas/core/errors/failures.dart';
import 'package:app_jspecas/modules/favorite/domain/repositories/favorite_repository.dart';
import 'package:dartz/dartz.dart';

class ClearFavorites extends UseCase<void, ClearFavoritesParams> {
  final FavoriteRepository repository;

  ClearFavorites({required this.repository});

  @override
  Future<Either<Failure, void>> call(ClearFavoritesParams params) {
    return repository.clearFavorites(userId: params.userId);
  }
}

class ClearFavoritesParams {
  final String userId;

  ClearFavoritesParams({
    required this.userId,
  });
}
