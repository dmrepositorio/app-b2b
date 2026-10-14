// Flutter imports:

// Project imports:
import 'package:app_jspecas/core/config/dependecy_injection.dart';
import 'package:app_jspecas/modules/webview/presentation/bloc/web_view_cubit.dart';

class WebViewDependencyInjection extends DependencyInjection {
  @override
  Future<void> inject() async {
    //* Repositories
    //* Data Sources
    //* Use Cases
    //* Cubits
    getIt.registerLazySingleton<WebViewCubit>(
      () => WebViewCubit(),
    );
  }
}
