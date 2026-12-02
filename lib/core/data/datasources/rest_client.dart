// Dart imports:

// Dart imports:
import 'dart:convert';
import 'dart:developer';
import 'dart:io';

// Package imports:
import 'package:dio/dio.dart';

// Project imports:
import 'package:app_jspecas/core/errors/exceptions.dart';

// Project imports:
class ApiResponse {
  final String status;
  final dynamic data;
  final String? traceId;
  final bool show;
  final String? error;

  ApiResponse({
    required this.status,
    required this.data,
    this.error,
    this.show = true,
    required this.traceId,
  });
}

abstract class RestClient {
  Future<dynamic> get(
    String path, {
    Map<String, dynamic>? queryParameters,
    Map<String, dynamic>? headers,
  });

  Future<dynamic> post(
    String path, {
    Map<String, dynamic>? queryParameters,
    Map<String, dynamic>? headers,
    dynamic body,
  });

  Future<dynamic> put(
    String path, {
    Map<String, dynamic>? queryParameters,
    Map<String, dynamic>? headers,
    dynamic body,
  });

  Future<dynamic> patch(
    String path, {
    Map<String, dynamic>? queryParameters,
    Map<String, dynamic>? headers,
    dynamic body,
  });

  Future<dynamic> delete(
    String path, {
    Map<String, dynamic>? queryParameters,
    Map<String, dynamic>? headers,
  });

  Future<void> download(
    String path, {
    Map<String, dynamic>? queryParameters,
    Map<String, dynamic>? headers,
    required String savePath,
  });

  Future<Response<List<int>>> downloadList(
    String path, {
    Map<String, dynamic>? queryParameters,
    Map<String, dynamic>? headers,
  });
}

class RestClientImpl implements RestClient {
  static final _versaoApi = RegExp(r'^v\d+$', caseSensitive: false);
  static final _temDigito = RegExp(r'\d');

  late final Dio client;

  RestClientImpl({
    required this.client,
  });

  /// Formata método e caminho da requisição para diagnóstico, sem query string,
  /// host, credenciais, identificadores dinâmicos nem dado pessoal.
  static String formatarRota(String method, String rawPath) {
    final metodo = method.trim().toUpperCase();
    final semQueryOuFrag = rawPath.split('?').first.split('#').first;
    final uri = Uri.tryParse(semQueryOuFrag);
    final apenasCaminho = uri != null
        ? uri.path
        : (semQueryOuFrag.contains('://')
            ? '/${semQueryOuFrag.split('://').last.split('/').skip(1).join('/')}'
            : semQueryOuFrag);

    final segmentos = apenasCaminho.split('/').where((s) => s.isNotEmpty);
    final limpos = <String>[];
    for (final segmento in segmentos) {
      final ehVersao = _versaoApi.hasMatch(segmento);
      final ehSensivel = !ehVersao &&
          (_temDigito.hasMatch(segmento) ||
              segmento.contains('@') ||
              segmento.contains('%'));
      if (ehSensivel) {
        if (limpos.isEmpty || limpos.last != ':id') {
          limpos.add(':id');
        }
      } else {
        limpos.add(segmento);
      }
    }

    final caminho = limpos.isEmpty ? '/' : '/${limpos.join('/')}';
    return metodo.isEmpty ? caminho : '$metodo $caminho';
  }

  @override
  Future<dynamic> get(
    String path, {
    Map<String, dynamic>? queryParameters,
    Map<String, dynamic>? headers,
  }) async {
    return _handleRequest(
      method: 'GET',
      path: path,
      request: () async {
        return await client.get(
          path,
          queryParameters: queryParameters,
          options: headers != null
              ? Options(
                  headers: headers,
                )
              : null,
        );
      },
    );
  }

  @override
  Future<dynamic> post(
    String path, {
    Map<String, dynamic>? queryParameters,
    Map<String, dynamic>? headers,
    body,
  }) async {
    return _handleRequest(
      method: 'POST',
      path: path,
      request: () async {
        return await client.post(
          path,
          queryParameters: queryParameters,
          data: body,
          options: headers != null
              ? Options(
                  headers: headers,
                )
              : null,
        );
      },
    );
  }

  @override
  Future<dynamic> patch(
    String path, {
    Map<String, dynamic>? queryParameters,
    Map<String, dynamic>? headers,
    body,
  }) async {
    return _handleRequest(
      method: 'PATCH',
      path: path,
      request: () async {
        return await client.patch(
          path,
          queryParameters: queryParameters,
          data: body,
          options: headers != null ? Options(headers: headers) : null,
        );
      },
    );
  }

  @override
  Future<dynamic> delete(
    String path, {
    Map<String, dynamic>? queryParameters,
    Map<String, dynamic>? headers,
  }) async {
    return _handleRequest(
      method: 'DELETE',
      path: path,
      request: () async {
        return await client.delete(
          path,
          queryParameters: queryParameters,
        );
      },
    );
  }

  @override
  Future<dynamic> put(
    String path, {
    Map<String, dynamic>? queryParameters,
    Map<String, dynamic>? headers,
    body,
  }) async {
    return _handleRequest(
      method: 'PUT',
      path: path,
      request: () async {
        return await client.put(
          path,
          queryParameters: queryParameters,
          data: body,
          options: headers != null
              ? Options(
                  headers: headers,
                )
              : null,
        );
      },
    );
  }

  Future<dynamic> _handleRequest({
    required String method,
    required String path,
    required Future<Response<dynamic>> Function() request,
    bool isDownload = false,
  }) async {
    final rota = formatarRota(method, path);
    try {
      final response = await request();

      dynamic formattedResponse;

      if (response.data is String) {
        try {
          if ([
                200,
                201,
                202,
                203,
                204,
              ].contains(response.statusCode) &&
              response.data == "") {
            return null;
          }

          formattedResponse = jsonDecode(response.data);
        } on FormatException {
          log('Got format exception, trying to format response...');
          formattedResponse = jsonDecode('${response.data}}');

          if (formattedResponse == null) {
            log('Failed to format response');
            log('Response', error: response.data);
            rethrow;
          } else {
            log('Response formatted successfully!');
          }
        }
      }

      if (isDownload && (response.data is! String)) {
        return null;
      }

      final apiResponse = ApiResponse(
        status: formattedResponse?['status'] == 'exception'
            ? '500'
            : (formattedResponse?['status']?.toString() ??
                '${response.statusCode ?? 500}'),
        data: formattedResponse?['data'],
        error: formattedResponse?['error'] != null
            ? _handleError(formattedResponse?['error'])
            : formattedResponse?['message']?.toString(),
        show: formattedResponse?['show'] is bool
            ? formattedResponse['show'] as bool
            : true,
        traceId: formattedResponse?['trace_id']?.toString(),
      );

      if (response.statusCode != 200 && response.statusCode != 230) {
        switch (response.statusCode) {
          case 400:
            throw ServerException(
              statusCode: response.statusCode ?? 0,
              title: 'Erro no servidor',
              message: apiResponse.error ?? 'Erro desconhecido',
              show: apiResponse.show,
              traceId: apiResponse.traceId,
              path: rota,
            );
          case 401:
            throw ServerException(
              statusCode: response.statusCode ?? 0,
              title: 'Não autorizado',
              message: apiResponse.error ??
                  'Sessão indisponível ou expirada, faça login novamente',
              show: apiResponse.show,
              traceId: apiResponse.traceId,
              path: rota,
            );
          // 403 não é erro nem sessão vencida: é permissão que o gestor não
          // liberou no painel. Sem este caso a tela dizia só "Erro", e o
          // vendedor ligava para o suporte achando que o app tinha quebrado.
          case 403:
            throw ServerException(
              statusCode: response.statusCode ?? 0,
              title: 'Acesso não liberado',
              message: apiResponse.error ??
                  'Seu acesso não inclui esta tela. Fale com o administrador.',
              show: true,
              traceId: apiResponse.traceId,
              path: rota,
            );
          default:
            throw ServerException(
              statusCode: response.statusCode ?? 0,
              title: 'Erro',
              message: apiResponse.error ?? 'Erro desconhecido',
              show: apiResponse.show,
              traceId: apiResponse.traceId,
              path: rota,
            );
        }
      }

      if (apiResponse.status != 'success') {
        throw ServerException(
          statusCode: response.statusCode ?? 0,
          title: 'Erro',
          message: apiResponse.error ?? 'Erro desconhecido',
          show: apiResponse.show,
          traceId: apiResponse.traceId,
          path: rota,
        );
      }

      if (apiResponse.data == null) {
        throw ServerException(
          statusCode: response.statusCode ?? 0,
          title: 'Erro',
          message: 'Não foi possível obter os dados',
          show: false,
          path: rota,
        );
      }

      return apiResponse.data;
    } on DioException catch (e) {
      if (e.type == DioExceptionType.unknown) {
        final error = e.error as Exception;
        final stackTrace = e.stackTrace;
        log('Error', error: error);
        log('StackTrace', error: stackTrace);
      }

      if (e.type == DioExceptionType.connectionTimeout ||
          e.type == DioExceptionType.receiveTimeout ||
          e.type == DioExceptionType.sendTimeout ||
          e.type == DioExceptionType.connectionError ||
          e.type == DioExceptionType.cancel) {
        throw ServerException(
          statusCode: e.response?.statusCode ?? 0,
          title: 'Erro de conexão',
          message: 'Tempo de conexão excedido',
          path: rota,
        );
      }
      if (e.response == null) {
        throw ServerException(
          statusCode: e.response?.statusCode ?? 0,
          title: 'Erro de conexão',
          message: e.message ??
              'A conexão caiu antes do envio terminar. Tente de novo.',
          path: rota,
        );
      }

      final raw = e.response?.data;
      Map<String, dynamic> payload = <String, dynamic>{};
      if (raw is Map<String, dynamic>) {
        payload = raw;
      } else if (raw is Map) {
        payload = Map<String, dynamic>.from(raw);
      } else if (raw is String && raw.isNotEmpty) {
        try {
          final decoded = jsonDecode(raw);
          if (decoded is Map<String, dynamic>) {
            payload = decoded;
          } else if (decoded is Map) {
            payload = Map<String, dynamic>.from(decoded);
          }
        } catch (_) {}
      }

      final rawStatus = payload['status'] ?? e.response?.statusCode;
      final errorResponse = ApiResponse(
        status: rawStatus?.toString() ?? '500',
        data: payload['data'],
        error: payload['error'] != null
            ? _handleError(payload['error'])
            : payload['message']?.toString() ??
                (raw is String && raw.isNotEmpty
                    ? raw
                    : e.message ?? 'Erro desconhecido'),
        show: payload['show'] is bool ? payload['show'] as bool : true,
        traceId: payload['trace_id']?.toString(),
      );

      throw ServerException(
        statusCode: e.response?.statusCode ?? 0,
        title: 'Erro de conexão',
        message: errorResponse.error ?? 'Erro desconhecido',
        show: errorResponse.show,
        traceId: errorResponse.traceId,
        path: rota,
      );
    } on HttpException catch (e) {
      throw ServerException(
        statusCode: 500,
        title: 'Erro de conexão',
        message: e.message,
        path: rota,
      );
    } on Exception catch (e) {
      if (e is ServerException) {
        rethrow;
      }

      throw Exception(e);
    }
  }

  String _handleError(dynamic error) {
    if (error is Map<String, dynamic>) {
      for (var key in error.keys) {
        if (error[key] is List) {
          return error[key].join('\n');
        } else if (error[key] is Map<String, dynamic>) {
          return _handleError(error[key]);
        } else {
          return error[key].toString();
        }
      }
    }
    return error.toString();
  }

  @override
  Future<void> download(
    String path, {
    Map<String, dynamic>? queryParameters,
    Map<String, dynamic>? headers,
    required String savePath,
  }) async {
    return _handleRequest(
      method: 'GET',
      path: path,
      isDownload: true,
      request: () {
        return client.download(
          path,
          savePath,
          queryParameters: queryParameters,
          options: headers != null
              ? Options(
                  headers: headers,
                )
              : null,
        );
      },
    );
  }

  @override
  Future<Response<List<int>>> downloadList(
    String path, {
    Map<String, dynamic>? queryParameters,
    Map<String, dynamic>? headers,
  }) async {
    Response<List<int>> response = await client.get(
      path,
      queryParameters: queryParameters,
      options: Options(responseType: ResponseType.bytes),
    );
    return response;
  }
}
