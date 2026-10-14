// Package imports:
import 'package:dio/dio.dart';

// Project imports:
import 'package:app_jspecas/core/config/dependecy_injection.dart';
import 'package:app_jspecas/modules/auth/data/datasources/local_auth_datasource.dart';

class AuthorizationHeaderInterceptor extends Interceptor {
  /// Rotas que rodam antes de existir sessão. O login está aqui porque é ele
  /// quem devolve o token; as de cadastro e recuperação de senha porque quem
  /// as usa ainda não tem conta ou não consegue entrar.
  List<String> nonAuthRoutes = [
    '/gateway/login',
    '/gateway/token',
    '/message',
    '/user',
  ];

  @override
  Future<void> onRequest(
      RequestOptions options, RequestInterceptorHandler handler) async {
    if (options.headers.containsKey('Authorization')) {
      return handler.next(options);
    }

    if (nonAuthRoutes.any((rota) => options.path.startsWith(rota))) {
      return handler.next(options);
    }

    final localAuthDatasource = getIt<LocalAuthDatasource>();
    final localAccessToken = localAuthDatasource.retrieveAccessToken();
    final token = localAccessToken?.accessToken;

    // Sem token, segue sem o cabeçalho. Mandar 'Bearer null' faria a API
    // responder "sessão expirada" em vez de "faça login", e o app mostraria a
    // mensagem errada para quem nunca entrou.
    if (token == null || token.isEmpty) {
      return handler.next(options);
    }

    return handler.next(
      options.copyWith(
        headers: {
          ...options.headers,
          'Authorization': 'Bearer $token',
        },
      ),
    );
  }
}
