// Project imports:
import 'package:app_jspecas/core/config/dependecy_injection.dart';
import 'package:app_jspecas/modules/order/modules/operation/data/datasources/operation_local_datasource.dart';
import 'package:app_jspecas/modules/order/modules/operation/data/datasources/operation_remote_datasource.dart';
import 'package:app_jspecas/modules/order/modules/operation/data/repositories/operation_repository_impl.dart';
import 'package:app_jspecas/modules/order/modules/operation/domain/repositories/operation_repository.dart';
import 'package:app_jspecas/modules/order/modules/operation/domain/usecases/get_operations.dart';
import 'package:app_jspecas/modules/order/modules/operation/domain/usecases/retrieve_operation.dart';
import 'package:app_jspecas/modules/order/modules/operation/domain/usecases/save_operation.dart';

class OperationDependencyInjection extends DependencyInjection {
  @override
  Future<void> inject() async {
    // * Repositories
    getIt.registerLazySingleton<OperationRepository>(
      () => OperationRepositoryImpl(
        localDataSource: getIt(),
        remoteDataSource: getIt(),
      ),
    );
    // * DataSources
    getIt.registerLazySingleton<OperationLocalDataSource>(
      () => OperationLocalDataSourceImpl(
        localClient: getIt(),
      ),
    );
    getIt.registerLazySingleton<OperationRemoteDataSource>(
      () => OperationRemoteDataSourceImpl(
        restClient: getIt(),
      ),
    );
    // * UseCases
    getIt.registerLazySingleton<GetOperations>(
      () => GetOperations(
        repository: getIt(),
      ),
    );
    getIt.registerLazySingleton<SaveOperation>(
      () => SaveOperation(
        repository: getIt(),
      ),
    );
    getIt.registerLazySingleton<RetrieveOperation>(
      () => RetrieveOperation(
        repository: getIt(),
      ),
    );
    // * Cubits
  }
}
