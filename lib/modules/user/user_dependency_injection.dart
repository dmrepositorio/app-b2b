import 'package:app_jspecas/core/config/dependecy_injection.dart';
import 'package:app_jspecas/modules/user/data/datasources/user_local_datasource.dart';
import 'package:app_jspecas/modules/user/data/repositories/user_repository_impl.dart';
import 'package:app_jspecas/modules/user/domain/repositories/user_repository.dart';
import 'package:app_jspecas/modules/user/domain/usecases/delete_user_preferences.dart';
import 'package:app_jspecas/modules/user/domain/usecases/retrieve_user_preferences.dart';
import 'package:app_jspecas/modules/user/domain/usecases/update_user_preferences.dart';

class UserDependencyInjection implements DependencyInjection {
  @override
  Future<void> inject() async {
    // * Repositories
    getIt.registerLazySingleton<UserRepository>(
      () => UserRepositoryImpl(
        userLocalDataSource: getIt(),
      ),
    );
    // * DataSources
    getIt.registerLazySingleton<UserLocalDataSource>(
      () => UserLocalDataSourceImpl(
        localClient: getIt(),
      ),
    );
    // * UseCases
    getIt.registerLazySingleton<RetrieveUserPreferences>(
      () => RetrieveUserPreferences(
        repository: getIt(),
      ),
    );
    getIt.registerLazySingleton<UpdateUserPreferences>(
      () => UpdateUserPreferences(
        repository: getIt(),
      ),
    );
    getIt.registerLazySingleton<DeleteUserPreferences>(
      () => DeleteUserPreferences(
        repository: getIt(),
      ),
    );
    // * Cubits
  }
}
