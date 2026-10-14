// Project imports:
import 'package:app_jspecas/core/config/dependecy_injection.dart';
import 'package:app_jspecas/modules/category/data/datasources/category_local_datasource.dart';
import 'package:app_jspecas/modules/category/data/datasources/category_remote_datasource.dart';
import 'package:app_jspecas/modules/category/data/repositories/category_repository.dart';
import 'package:app_jspecas/modules/category/domain/repositories/category_repository.dart';
import 'package:app_jspecas/modules/category/domain/usecases/get_category.dart';

class CategoryDependencyInjection extends DependencyInjection {
  @override
  Future<void> inject() async {
    // * Repositories
    getIt.registerFactory<CategoryRepository>(
      () => CategoryRepositoryImpl(
        remoteDataSource: getIt(),
        localDataSource: getIt(),
      ),
    );
    // * DataSources
    getIt.registerLazySingleton<CategoryRemoteDataSource>(
      () => CategoryRemoteDataSourceImpl(
        restClient: getIt(),
      ),
    );
    getIt.registerLazySingleton<CategoryLocalDataSource>(
      () => CategoryLocalDataSourceImpl(
        localClient: getIt(),
      ),
    );
    // * UseCases
    getIt.registerLazySingleton<GetCategory>(
      () => GetCategory(
        repository: getIt(),
      ),
    );
    // * Cubits
  }
}
