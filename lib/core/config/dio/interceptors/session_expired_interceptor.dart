// Package imports:
import 'package:dio/dio.dart';
import 'package:go_router/go_router.dart';

// Project imports:
import 'package:app_jspecas/core/config/dependecy_injection.dart';
import 'package:app_jspecas/core/routes/app_routes.dart';
import 'package:app_jspecas/modules/auth/data/datasources/local_auth_datasource.dart';

/// 401 numa chamada que levou token = a sessão caiu no servidor (1h parado,
/// 24h desde o login, ou logout em outro aparelho). Apaga o token e leva para
/// o login, guardando em `voltar` a tela em que o vendedor estava.
///
/// O usuário em cache fica: telas ainda abertas leem dele, e o próximo login
/// sobrescreve.
class SessionExpiredInterceptor extends Interceptor {
  @override
  Future<void> onResponse(
      Response response, ResponseInterceptorHandler handler) async {
    final pedido = response.requestOptions;

    // O login manda `Authorization` próprio e a API ignora; 401 ali não é
    // sessão vencida.
    if (response.statusCode == 401 &&
        pedido.headers.containsKey('Authorization') &&
        !pedido.path.startsWith('/gateway/login')) {
      await getIt<LocalAuthDatasource>().deleteAccessToken();

      final router = getIt<GoRouter>();
      final aqui = router.routerDelegate.currentConfiguration.uri.toString();

      // Várias chamadas da mesma tela voltam 401 juntas: só a primeira navega.
      if (!aqui.startsWith(AppRoutes.signIn.path)) {
        router.goNamed(
          AppRoutes.signIn.name,
          queryParameters: {'voltar': aqui},
        );
      }
    }

    return handler.next(response);
  }
}
