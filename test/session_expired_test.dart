import 'package:app_jspecas/core/config/dependecy_injection.dart';
import 'package:app_jspecas/core/config/dio/interceptors/session_expired_interceptor.dart';
import 'package:app_jspecas/core/routes/app_routes.dart';
import 'package:app_jspecas/modules/auth/data/datasources/local_auth_datasource.dart';
import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';

class _FakeLocalAuth implements LocalAuthDatasource {
  var tokenApagado = false;

  @override
  Future<bool> deleteAccessToken() async => tokenApagado = true;

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

class _Handler extends ResponseInterceptorHandler {}

void main() {
  late _FakeLocalAuth local;
  late GoRouter router;

  Future<void> montar(WidgetTester tester) async {
    await getIt.reset();
    local = _FakeLocalAuth();
    router = GoRouter(
      initialLocation: '/clientes?busca=abc',
      routes: [
        GoRoute(
          name: AppRoutes.signIn.name,
          path: AppRoutes.signIn.path,
          builder: (_, __) => const Text('login'),
        ),
        GoRoute(path: '/clientes', builder: (_, __) => const Text('clientes')),
      ],
    );
    getIt.registerSingleton<LocalAuthDatasource>(local);
    getIt.registerSingleton<GoRouter>(router);
    await tester.pumpWidget(MaterialApp.router(routerConfig: router));
  }

  Response resposta(int status, {String path = '/customers', bool token = true}) =>
      Response(
        statusCode: status,
        requestOptions: RequestOptions(
          path: path,
          headers: token ? {'Authorization': 'Bearer x'} : {},
        ),
      );

  testWidgets('401 com token apaga o token e vai ao login guardando a rota',
      (tester) async {
    await montar(tester);

    await SessionExpiredInterceptor().onResponse(resposta(401), _Handler());
    await tester.pumpAndSettle();

    expect(local.tokenApagado, isTrue);
    final uri = router.routerDelegate.currentConfiguration.uri;
    expect(uri.path, AppRoutes.signIn.path);
    expect(uri.queryParameters['voltar'], '/clientes?busca=abc');
  });

  testWidgets('401 sem token (ou do próprio login) não mexe na sessão',
      (tester) async {
    await montar(tester);

    await SessionExpiredInterceptor()
        .onResponse(resposta(401, token: false), _Handler());
    await SessionExpiredInterceptor()
        .onResponse(resposta(401, path: '/gateway/login?type=seller'), _Handler());
    await SessionExpiredInterceptor().onResponse(resposta(403), _Handler());
    await tester.pumpAndSettle();

    expect(local.tokenApagado, isFalse);
    expect(router.routerDelegate.currentConfiguration.uri.path, '/clientes');
  });
}
