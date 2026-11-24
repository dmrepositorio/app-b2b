import 'dart:convert';
import 'dart:typed_data';

import 'package:app_jspecas/core/data/datasources/rest_client.dart';
import 'package:app_jspecas/core/errors/exceptions.dart';
import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';

class _StubAdapter implements HttpClientAdapter {
  final int statusCode;
  final String body;

  _StubAdapter(this.statusCode, this.body);

  @override
  Future<ResponseBody> fetch(
    RequestOptions options,
    Stream<Uint8List>? requestStream,
    Future<void>? cancelFuture,
  ) async {
    return ResponseBody.fromString(
      body,
      statusCode,
      headers: {
        Headers.contentTypeHeader: ['application/json'],
      },
    );
  }

  @override
  void close({bool force = false}) {}
}

void main() {
  test('404 sem campo status lança ServerException em vez de TypeError',
      () async {
    final dio = Dio(BaseOptions(baseUrl: 'https://example.test'));
    dio.httpClientAdapter = _StubAdapter(
      404,
      jsonEncode({
        'statusCode': 404,
        'message': 'Cannot GET /api/address/uf',
        'error': 'Not Found',
      }),
    );

    final client = RestClientImpl(client: dio);

    await expectLater(
      client.get('/address/uf'),
      throwsA(
        isA<ServerException>()
            .having((e) => e.statusCode, 'statusCode', 404)
            .having((e) => e.message, 'message', 'Not Found'),
      ),
    );
  });

  test('500 com status string lança ServerException em vez de TypeError',
      () async {
    final dio = Dio(BaseOptions(baseUrl: 'https://example.test'));
    dio.httpClientAdapter = _StubAdapter(
      500,
      jsonEncode({
        'status': 'exception',
        'error': 'Falha interna',
      }),
    );

    final client = RestClientImpl(client: dio);

    await expectLater(
      client.get('/qualquer'),
      throwsA(
        isA<ServerException>()
            .having((e) => e.statusCode, 'statusCode', 500)
            .having((e) => e.message, 'message', 'Falha interna'),
      ),
    );
  });
}
