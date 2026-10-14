// Flutter imports:
import 'package:app_jspecas/modules/home/modules/content/data/datasources/home_content_remote_data_source.dart';
import 'package:app_jspecas/modules/home/modules/content/data/repositories/home_content_repository_impl.dart';
import 'package:app_jspecas/modules/home/modules/content/domain/repositories/home_content_repository.dart';
import 'package:app_jspecas/modules/home/modules/content/domain/usecases/get_home_content_components.dart';
import 'package:app_jspecas/modules/home/modules/content/presentation/bloc/home_content_cubit.dart';
import 'package:flutter/material.dart';

// Project imports:
import 'package:app_jspecas/core/config/dependecy_injection.dart';
import 'package:app_jspecas/modules/home/presentation/bloc/home_cubit.dart';

class HomeDependencyInjection extends DependencyInjection {
  @override
  Future<void> inject() async {
    //* Repositories
    getIt.registerLazySingleton<HomeContentRepository>(
      () => HomeContentRepositoryImpl(
        homeContentRemoteDataSource: getIt(),
      ),
    );
    //* Data Sources
    getIt.registerLazySingleton<HomeContentRemoteDataSource>(
      () => HomeContentRemoteDataSourceImpl(),
    );
    //* Use Cases
    getIt.registerLazySingleton<GetHomeContentComponents>(
      () => GetHomeContentComponents(
        repository: getIt(),
      ),
    );
    //* Cubits
    getIt.registerLazySingleton<HomeCubit>(
      () => HomeCubit(
        searchCategoryProducts: getIt(),
        getCachedPricingTable: getIt(),
        scrollController: ScrollController(),
      ),
    );
    getIt.registerLazySingleton<HomeContentCubit>(
      () => HomeContentCubit(
        retrieveCompany: getIt(),
        getHomeContentComponents: getIt(),
      ),
    );
  }
}
