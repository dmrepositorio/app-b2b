// Project imports:
import 'package:app_jspecas/core/config/dependecy_injection.dart';
import 'package:app_jspecas/modules/order/modules/origin/data/datasources/origin_local_datasource.dart';
import 'package:app_jspecas/modules/order/modules/origin/data/datasources/origin_remote_datasource.dart';
import 'package:app_jspecas/modules/order/modules/origin/data/repositories/origin_repository_impl.dart';
import 'package:app_jspecas/modules/order/modules/origin/domain/repositories/origin_repository.dart';
import 'package:app_jspecas/modules/order/modules/origin/domain/usecases/get_origins.dart';
import 'package:app_jspecas/modules/order/modules/origin/domain/usecases/retrieve_origin.dart';
import 'package:app_jspecas/modules/order/modules/origin/domain/usecases/save_origin.dart';

class OriginDependencyInjection extends DependencyInjection {
  @override
  Future<void> inject() async {
    // * Repositories
    getIt.registerLazySingleton<OriginRepository>(
      () => OriginRepositoryImpl(
        localDataSource: getIt(),
        remoteDataSource: getIt(),
      ),
    );
    // * DataSources
    getIt.registerLazySingleton<OriginLocalDataSource>(
      () => OriginLocalDataSourceImpl(
        localClient: getIt(),
      ),
    );
    getIt.registerLazySingleton<OriginRemoteDataSource>(
      () => OriginRemoteDataSourceImpl(
        restClient: getIt(),
      ),
    );
    // * UseCases
    getIt.registerLazySingleton<GetOrigins>(
      () => GetOrigins(
        repository: getIt(),
      ),
    );
    getIt.registerLazySingleton<RetrieveOrigin>(
      () => RetrieveOrigin(
        repository: getIt(),
      ),
    );
    getIt.registerLazySingleton<SaveOrigin>(
      () => SaveOrigin(
        repository: getIt(),
      ),
    );
    // * Cubits
  }
}
