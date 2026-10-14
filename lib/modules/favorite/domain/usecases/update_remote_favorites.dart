import 'package:app_jspecas/core/domain/usecases/usecase.dart';
import 'package:app_jspecas/core/errors/failures.dart';
import 'package:app_jspecas/modules/favorite/domain/repositories/favorite_repository.dart';
import 'package:app_jspecas/modules/product/domain/entities/product.dart';
import 'package:dartz/dartz.dart';

class UpdateRemoteFavorites extends UseCase<void, UpdateRemoteFavoritesParams> {
  final FavoriteRepository repository;

  UpdateRemoteFavorites({
    required this.repository,
  });

  @override
  Future<Either<Failure, void>> call(UpdateRemoteFavoritesParams params) async {
    return await repository.updateRemoteFavorites(
      userId: params.userId,
      products: params.products,
    );
  }
}

class UpdateRemoteFavoritesParams {
  final String userId;
  final List<Product> products;

  UpdateRemoteFavoritesParams({
    required this.userId,
    required this.products,
  });
}
