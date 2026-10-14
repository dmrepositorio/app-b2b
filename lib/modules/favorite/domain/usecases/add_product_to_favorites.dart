import 'package:app_jspecas/core/domain/usecases/usecase.dart';
import 'package:app_jspecas/core/errors/failures.dart';
import 'package:app_jspecas/modules/favorite/domain/repositories/favorite_repository.dart';
import 'package:app_jspecas/modules/product/domain/entities/product.dart';
import 'package:dartz/dartz.dart';

class AddProductToFavorites extends UseCase<void, AddProductToFavoritesParams> {
  final FavoriteRepository repository;

  AddProductToFavorites({
    required this.repository,
  });

  @override
  Future<Either<Failure, void>> call(AddProductToFavoritesParams params) async {
    return await repository.addProductToFavorites(
      userId: params.userId,
      product: params.product,
      updateRemote: params.updateRemote,
    );
  }
}

class AddProductToFavoritesParams {
  final String userId;
  final Product product;
  final bool updateRemote;

  AddProductToFavoritesParams({
    required this.userId,
    required this.product,
    this.updateRemote = true,
  });
}
