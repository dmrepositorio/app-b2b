// Project imports:
import 'package:app_jspecas/core/config/dependecy_injection.dart';
import 'package:app_jspecas/core/messenger/data/datasources/messenger_remote_datasource.dart';
import 'package:app_jspecas/core/messenger/data/repositories/messenge_repository.dart';
import 'package:app_jspecas/core/messenger/domain/repositories/messenger_repository.dart';
import 'package:app_jspecas/core/messenger/domain/usecases/send_messenge.dart';

class MessengerDependencyInjection extends DependencyInjection {
  @override
  Future<void> inject() async {
    // * Repositories
    getIt.registerLazySingleton<MessengerRepository>(
        () => MessengeRepositoryImpl(
              remoteDataSource: getIt(),
            ));
    // * DataSources
    getIt.registerLazySingleton<MessengerRemoteDatasource>(
      () => MessengerRemoteDatasourceImpl(
        restClient: getIt(),
        environmentConfig: getIt(),
      ),
    );
    // * UseCases
    getIt.registerLazySingleton(
      () => SendMessenge(repository: getIt()),
    );
    // * Cubits
  }
}
