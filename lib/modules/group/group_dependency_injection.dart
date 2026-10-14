// Project imports:
import 'package:app_jspecas/core/config/dependecy_injection.dart';
import 'package:app_jspecas/modules/group/data/datasources/local_group_datasource.dart';
import 'package:app_jspecas/modules/group/data/datasources/remote_group_datasource.dart';
import 'package:app_jspecas/modules/group/data/repositories/group_repository_impl.dart';
import 'package:app_jspecas/modules/group/domain/repositories/group_repository.dart';
import 'package:app_jspecas/modules/group/domain/usecases/get_groups.dart';
import 'package:app_jspecas/modules/group/presentation/bloc/group_section/group_section_cubit.dart';

class GroupDependencyInjection extends DependencyInjection {
  @override
  Future<void> inject() async {
    //* Repositories
    getIt.registerLazySingleton<GroupRepository>(
      () => GroupRepositoryImpl(
        localDataSource: getIt(),
        remoteDataSource: getIt(),
      ),
    );

    //* Data Sources
    getIt.registerLazySingleton<RemoteGroupDataSource>(
      () => RemoteGroupDataSourceImpl(
        restClient: getIt(),
      ),
    );

    getIt.registerLazySingleton<LocalGroupDataSource>(
      () => LocalGroupDataSourceImpl(
        localClient: getIt(),
      ),
    );
    //* Use Cases
    getIt.registerLazySingleton<GetGroups>(
      () => GetGroups(
        repository: getIt(),
      ),
    );
    //* Cubits
    getIt.registerFactory<GroupSectionCubit>(
      () => GroupSectionCubit(
        getGroups: getIt(),
      ),
    );
  }
}
