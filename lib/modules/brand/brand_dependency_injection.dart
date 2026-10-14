// Project imports:
import 'package:app_jspecas/core/config/dependecy_injection.dart';
import 'package:app_jspecas/modules/brand/data/datasources/brand_remote_datasource.dart';
import 'package:app_jspecas/modules/brand/data/repositories/brand_repository.dart';
import 'package:app_jspecas/modules/brand/domain/repositories/brand_repository.dart';
import 'package:app_jspecas/modules/brand/domain/usecases/get_brand.dart';

class BrandDependencyInjection extends DependencyInjection {
  @override
  Future<void> inject() async {
    // * Repositories
    getIt.registerFactory<BrandRepository>(
      () => BrandRepositoryImpl(
        remoteDataSource: getIt(),
      ),
    );
    // * DataSources
    getIt.registerLazySingleton<BrandRemoteDataSource>(
      () => BrandRemoteDataSourceImpl(
        restClient: getIt(),
      ),
    );
    // * UseCases
    getIt.registerLazySingleton<GetBrand>(
      () => GetBrand(
        repository: getIt(),
      ),
    );
    // * Cubits
  }
}
