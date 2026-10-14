import 'dart:async';

import 'package:app_jspecas/core/config/dependecy_injection.dart';
import 'package:app_jspecas/modules/favorite/data/datasources/favorite_local_datasource.dart';
import 'package:app_jspecas/modules/favorite/data/datasources/favorite_remote_datasource.dart';
import 'package:app_jspecas/modules/favorite/data/repositories/favorite_repository_impl.dart';
import 'package:app_jspecas/modules/favorite/domain/repositories/favorite_repository.dart';
import 'package:app_jspecas/modules/favorite/domain/usecases/add_product_to_favorites.dart';
import 'package:app_jspecas/modules/favorite/domain/usecases/clear_favorites.dart';
import 'package:app_jspecas/modules/favorite/domain/usecases/fetch_remote_favorites.dart';
import 'package:app_jspecas/modules/favorite/domain/usecases/get_favorites.dart';
import 'package:app_jspecas/modules/favorite/domain/usecases/is_product_in_favorites.dart';
import 'package:app_jspecas/modules/favorite/domain/usecases/update_remote_favorites.dart';
import 'package:app_jspecas/modules/favorite/presentation/bloc/favorite_cubit.dart';

class FavoriteDependencyInjection implements DependencyInjection {
  @override
  Future<void> inject() async {
    // * Repositories
    getIt.registerLazySingleton<FavoriteRepository>(
      () => FavoriteRepositoryImpl(
        localDataSource: getIt(),
        remoteDataSource: getIt(),
      ),
    );
    // * DataSources
    getIt.registerSingleton<FavoriteRemoteDatasource>(
      FavoriteRemoteDatasourceImpl(
        firebaseDataSource: getIt(),
      ),
    );
    getIt.registerSingleton<FavoriteLocalDatasource>(
      FavoriteLocalDatasourceImpl(
        localClient: getIt(),
      ),
    );

    // * UseCases
    getIt.registerLazySingleton<IsProductInFavorites>(
      () => IsProductInFavorites(
        repository: getIt(),
      ),
    );
    getIt.registerLazySingleton<AddProductToFavorites>(
      () => AddProductToFavorites(
        repository: getIt(),
      ),
    );
    getIt.registerLazySingleton<FetchRemoteFavorites>(
      () => FetchRemoteFavorites(
        repository: getIt(),
      ),
    );
    getIt.registerLazySingleton<GetFavorites>(
      () => GetFavorites(
        repository: getIt(),
      ),
    );
    getIt.registerLazySingleton<UpdateRemoteFavorites>(
      () => UpdateRemoteFavorites(
        repository: getIt(),
      ),
    );
    getIt.registerLazySingleton<ClearFavorites>(
      () => ClearFavorites(
        repository: getIt(),
      ),
    );
    // * Cubits
    getIt.registerLazySingleton<FavoriteCubit>(
      () => FavoriteCubit(
        fetchRemoteFavorites: getIt(),
        updateRemoteFavorites: getIt(),
        getFavorites: getIt(),
        addProductToFavorites: getIt(),
        isProductInFavorites: getIt(),
        clearFavorites: getIt(),
      ),
    );
  }
}
