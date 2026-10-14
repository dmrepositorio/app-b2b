// Project imports:
import 'package:app_jspecas/core/config/dependecy_injection.dart';
import 'package:app_jspecas/modules/menu/presentation/bloc/menu_cubit.dart';

class MenuDependencyInjection extends DependencyInjection {
  @override
  Future<void> inject() async {
    // * Repositories
    // * DataSources
    // * UseCases
    // * Cubits
    getIt.registerSingleton<MenuCubit>(
      MenuCubit(
        getUser: getIt(),
        signOut: getIt(),
        remoteConfig: getIt(),
        getRemoteConfigStream: getIt(),
      ),
    );
  }
}
