// Project imports:
import 'package:app_jspecas/core/config/dependecy_injection.dart';
import 'package:app_jspecas/modules/clearance/data/datasources/clearance_remote_datasource.dart';
import 'package:app_jspecas/modules/clearance/data/repositories/clearance_repository_impl.dart';
import 'package:app_jspecas/modules/clearance/domain/repositories/clearance_repository.dart';
import 'package:app_jspecas/modules/clearance/domain/usecases/get_clearances_by_order_id.dart';

class ClearanceDependencyInjection implements DependencyInjection {
  @override
  Future<void> inject() async {
    // * Repositories
    getIt.registerLazySingleton<ClearanceRepository>(
      () => ClearanceRepositoryImpl(
        clearanceRemoteDataSource: getIt(),
      ),
    );
    // * DataSources
    getIt.registerLazySingleton<ClearanceRemoteDataSource>(
      () => ClearanceRemoteDataSourceImpl(
        restClient: getIt(),
      ),
    );
    // * UseCases
    getIt.registerLazySingleton<GetClearancesByOrderId>(
      () => GetClearancesByOrderId(
        repository: getIt(),
      ),
    );
    // * Cubits
  }
}
