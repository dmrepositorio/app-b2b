// Flutter imports:
import 'package:flutter/material.dart';

// Project imports:
import 'package:app_jspecas/core/config/dependecy_injection.dart';
import 'package:app_jspecas/modules/region/data/datasources/local_region_datasource.dart';
import 'package:app_jspecas/modules/region/data/datasources/remote_region_datasource.dart';
import 'package:app_jspecas/modules/region/data/repositories/region_repository_impl.dart';
import 'package:app_jspecas/modules/region/domain/repositories/region_repository.dart';
import 'package:app_jspecas/modules/region/domain/usecases/get_cached_region.dart';
import 'package:app_jspecas/modules/region/domain/usecases/get_regions.dart';
import 'package:app_jspecas/modules/region/domain/usecases/save_region.dart';
import 'package:app_jspecas/modules/region/presentation/bloc/region_selector/region_selector_cubit.dart';

class RegionDependencyInjection extends DependencyInjection {
  @override
  Future<void> inject() async {
    //* Repositories
    getIt.registerLazySingleton<RegionRepository>(
      () => RegionRepositoryImpl(
        remoteRegionDataSource: getIt(),
        localRegionDataSource: getIt(),
      ),
    );

    //* Data Sources
    getIt.registerLazySingleton<RemoteRegionDataSource>(
      () => RemoteRegionDataSourceImpl(
        restClient: getIt(),
      ),
    );

    getIt.registerLazySingleton<LocalRegionDataSource>(
      () => LocalRegionDataSourceImpl(
        localClient: getIt(),
      ),
    );

    //* Use Cases
    getIt.registerLazySingleton<GetRegions>(
      () => GetRegions(
        repository: getIt(),
      ),
    );

    getIt.registerLazySingleton<SaveRegion>(
      () => SaveRegion(
        repository: getIt(),
      ),
    );

    getIt.registerLazySingleton<GetCachedRegion>(
      () => GetCachedRegion(
        repository: getIt(),
      ),
    );
    //* Cubits

    getIt.registerFactory<RegionSelectorCubit>(
      () => RegionSelectorCubit(
        getCachedRegion: getIt(),
        saveRegion: getIt(),
        getRegions: getIt(),
        getPricingTable: getIt(),
        savePricingTable: getIt(),
        scrollController: ScrollController(),
      ),
    );
  }
}
