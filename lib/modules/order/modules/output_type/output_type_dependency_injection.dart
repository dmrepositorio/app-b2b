// Project imports:
import 'package:app_jspecas/core/config/dependecy_injection.dart';
import 'package:app_jspecas/modules/order/modules/output_type/data/datasources/output_type_remote_datasource.dart';
import 'package:app_jspecas/modules/order/modules/output_type/data/repositories/output_type_repository_impl.dart';
import 'package:app_jspecas/modules/order/modules/output_type/domain/repositories/output_type_repository.dart';
import 'package:app_jspecas/modules/order/modules/output_type/domain/usecases/get_output_types.dart';

class OutputTypeDependencyInjection implements DependencyInjection {
  @override
  Future<void> inject() async {
    // * Repositories
    getIt.registerLazySingleton<OutputTypeRepository>(
      () => OutputTypeRepositoryuImpl(
        outputTypeRemoteDatasource: getIt(),
      ),
    );
    // * DataSources
    getIt.registerLazySingleton<OutputTypeRemoteDatasource>(
      () => OutputTypeRemoteDatasourceImpl(
        restClient: getIt(),
      ),
    );
    // * UseCases
    getIt.registerLazySingleton<GetOutputTypes>(
      () => GetOutputTypes(
        repository: getIt(),
      ),
    );
    // * Cubits
  }
}
