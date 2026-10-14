import 'package:app_jspecas/core/config/dependecy_injection.dart';
import 'package:app_jspecas/core/utils/helpers.dart';
import 'package:app_jspecas/modules/favorite/domain/usecases/add_product_to_favorites.dart';
import 'package:app_jspecas/modules/favorite/domain/usecases/clear_favorites.dart';
import 'package:app_jspecas/modules/favorite/domain/usecases/get_favorites.dart';
import 'package:app_jspecas/modules/favorite/domain/usecases/is_product_in_favorites.dart';
import 'package:app_jspecas/modules/menu/presentation/bloc/menu_cubit.dart';
import 'package:app_jspecas/modules/product/domain/entities/product.dart';
import 'package:app_jspecas/modules/favorite/domain/usecases/fetch_remote_favorites.dart';
import 'package:app_jspecas/modules/favorite/domain/usecases/update_remote_favorites.dart';
import 'package:app_jspecas/modules/favorite/presentation/bloc/favorite_state.dart';
import 'package:bloc/bloc.dart';

class FavoriteCubit extends Cubit<FavoriteState> {
  late final FetchRemoteFavorites _fetchRemoteFavorites;
  late final UpdateRemoteFavorites _updateRemoteFavorites;
  late final GetFavorites _getFavorites;
  late final AddProductToFavorites _addProductToFavorites;
  late final IsProductInFavorites _isProductInFavorites;
  late final ClearFavorites _clearFavorites;

  FavoriteCubit({
    required FetchRemoteFavorites fetchRemoteFavorites,
    required UpdateRemoteFavorites updateRemoteFavorites,
    required GetFavorites getFavorites,
    required AddProductToFavorites addProductToFavorites,
    required IsProductInFavorites isProductInFavorites,
    required ClearFavorites clearFavorites,
  }) : super(FavoriteInitial()) {
    _fetchRemoteFavorites = fetchRemoteFavorites;
    _updateRemoteFavorites = updateRemoteFavorites;
    _getFavorites = getFavorites;
    _addProductToFavorites = addProductToFavorites;
    _isProductInFavorites = isProductInFavorites;
    _clearFavorites = clearFavorites;
  }

  Future<void> fetchRemoteFavorites() async {
    emit(FavoriteLoading());

    final userId = getIt<MenuCubit>().user?.id;

    if (userId == null) {
      emit(FavoriteError(
        message: 'Usuário não encontrado',
      ));
      return;
    }

    await Future.delayed(const Duration(milliseconds: 100));

    final result = _getFavorites(
      GetFavoritesParams(
        userId: userId.toString(),
      ),
    );
    result.fold(
      (failure) => emit(
        FavoriteError(
          message: Helpers.mapFailureToMessage(failure),
        ),
      ),
      (products) async {
        if (products.isEmpty) {
          final remoteResult = await _fetchRemoteFavorites(
            FetchRemoteFavoritesParams(
              userId: userId.toString(),
            ),
          );
          remoteResult.fold(
            (failure) => emit(
              FavoriteError(
                message: Helpers.mapFailureToMessage(failure),
              ),
            ),
            (remoteProducts) {
              if (remoteProducts.isEmpty) {
                emit(FavoriteEmpty());
                return;
              }

              _updateLocalFavorites(
                userId: userId.toString(),
                products: remoteProducts,
              );

              emit(FavoriteLoaded(products: remoteProducts));
            },
          );
          return;
        }
        emit(FavoriteLoaded(
          products: products,
        ));
      },
    );
  }

  Future<void> updateRemoteFavorites({
    required String userId,
    required List<Product> products,
  }) async {
    emit(FavoriteLoading());
    final result = await _updateRemoteFavorites(
      UpdateRemoteFavoritesParams(
        userId: userId,
        products: products,
      ),
    );
    result.fold(
      (failure) => emit(
        FavoriteError(
          message: Helpers.mapFailureToMessage(failure),
        ),
      ),
      (_) => emit(FavoriteInitial()),
    );
  }

  Future<void> _updateLocalFavorites({
    required String userId,
    required List<Product> products,
  }) async {
    for (final product in products) {
      final result = await _addProductToFavorites(
        AddProductToFavoritesParams(
          userId: userId,
          product: product,
          updateRemote: false,
        ),
      );
      result.fold(
        (failure) => null,
        (_) => null,
      );
    }
  }

  Future<void> addProductToWishList({required Product product}) async {
    emit(FavoriteLoading());
    final userId = getIt<MenuCubit>().user?.id;
    final result = await _addProductToFavorites(
      AddProductToFavoritesParams(
        userId: userId.toString(),
        product: product,
      ),
    );

    result.fold(
      (failure) {
        emit(FavoriteError(
          message: Helpers.mapFailureToMessage(failure),
        ));
      },
      (r) async {
        await fetchRemoteFavorites();
      },
    );
  }

  bool isProductInWishList({required String productId}) {
    final userId = getIt<MenuCubit>().user?.id;

    final result = _isProductInFavorites(
      IsProductInFavoritesParams(
        userId: userId.toString(),
        productId: productId,
      ),
    );

    return result.fold((l) => false, (r) => r);
  }

  Future<void> clearFavorites({required String userId}) async {
    emit(FavoriteLoading());
    final result = await _clearFavorites(
      ClearFavoritesParams(
        userId: userId,
      ),
    );
    result.fold(
      (failure) {
        emit(FavoriteError(
          message: Helpers.mapFailureToMessage(failure),
        ));
      },
      (_) async {
        emit(
          FavoriteLoaded(
            products: const [],
          ),
        );
        emit(FavoriteInitial());
      },
    );
  }
}
