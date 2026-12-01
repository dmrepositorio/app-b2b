import 'dart:convert';
import 'dart:io';
import 'dart:typed_data';

import 'package:app_jspecas/core/data/datasources/rest_client.dart';
import 'package:app_jspecas/core/errors/exceptions.dart';
import 'package:app_jspecas/core/sentry_log/sentry_event_filter.dart';
import 'package:dio/dio.dart';
import 'package:equatable/equatable.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sentry_flutter/sentry_flutter.dart';

class _StubAdapter implements HttpClientAdapter {
  final Future<ResponseBody> Function(RequestOptions options) handler;

  _StubAdapter(this.handler);

  @override
  Future<ResponseBody> fetch(
    RequestOptions options,
    Stream<Uint8List>? requestStream,
    Future<void>? cancelFuture,
  ) =>
      handler(options);

  @override
  void close({bool force = false}) {}
}

class _RecordingTransport implements Transport {
  final List<Map<String, dynamic>> sentEvents = [];

  @override
  Future<SentryId?> send(SentryEnvelope envelope) async {
    for (final item in envelope.items) {
      if (item.header.type == 'event') {
        final bytes = await item.dataFactory();
        final decoded =
            jsonDecode(utf8.decode(bytes)) as Map<String, dynamic>;
        sentEvents.add(decoded);
      }
    }
    return envelope.header.eventId ?? SentryId.newId();
  }
}

SentryClient _criarSentryClient(_RecordingTransport transport) {
  final options = SentryOptions(dsn: 'https://public@example.test/1')
    ..beforeSend = filterSentryEvent
    ..transport = transport;
  return SentryClient(options);
}

void main() {
  group('ServerException.toString e sanitização de rota', () {
    test('toString traz statusCode e rota mesmo com stringify desligado (release)',
        () async {
      final anterior = EquatableConfig.stringify;
      EquatableConfig.stringify = false;
      addTearDown(() => EquatableConfig.stringify = anterior);

      final dio = Dio(BaseOptions(baseUrl: 'https://example.test'));
      dio.httpClientAdapter = _StubAdapter(
        (_) async => ResponseBody.fromString(
          jsonEncode({'status': 'exception', 'error': 'Indisponível'}),
          503,
          headers: {
            Headers.contentTypeHeader: ['application/json'],
          },
        ),
      );
      final client = RestClientImpl(client: dio);

      late ServerException capturada;
      try {
        await client.get('/sync/estoque');
        fail('Deveria lançar ServerException');
      } on ServerException catch (e) {
        capturada = e;
      }

      final texto = capturada.toString();
      expect(texto, contains('statusCode: 503'));
      expect(texto, contains('rota: GET /sync/estoque'));
      expect(texto, isNot('ServerException'));
    });

    test('toString sem path continua legível e não inclui corpo nem dado pessoal',
        () {
      const exception = ServerException(
        statusCode: 500,
        title: 'Erro no servidor',
        message: 'CPF 123.456.789-00 inválido; body={"secret":"abc"}',
      );

      final texto = exception.toString();
      expect(texto, 'ServerException(statusCode: 500, title: Erro no servidor)');
      expect(texto, isNot(contains('123.456.789-00')));
      expect(texto, isNot(contains('secret')));
    });

    test('formatarRota remove query string, host, IDs e dados pessoais', () {
      expect(
        RestClientImpl.formatarRota('get', '/sync/estoque?codemp=1&token=xyz'),
        'GET /sync/estoque',
      );
      expect(
        RestClientImpl.formatarRota('GET', '/customers/98765/enderecos'),
        'GET /customers/:id/enderecos',
      );
      expect(
        RestClientImpl.formatarRota('GET', '/customers/seller/42'),
        'GET /customers/seller/:id',
      );
      expect(
        RestClientImpl.formatarRota('GET', '/v2/products/12345/stock'),
        'GET /v2/products/:id/stock',
      );
      expect(
        RestClientImpl.formatarRota('GET', '/user/exists/12345678000199'),
        'GET /user/exists/:id',
      );
      expect(
        RestClientImpl.formatarRota('GET', '/user/exists/12.345.678/0001-99'),
        'GET /user/exists/:id',
      );
      expect(
        RestClientImpl.formatarRota('GET', '/customers/cep/01310-100'),
        'GET /customers/cep/:id',
      );
      expect(
        RestClientImpl.formatarRota('GET', '/plate/ABC1D23'),
        'GET /plate/:id',
      );
      expect(
        RestClientImpl.formatarRota(
          'POST',
          'https://user:pass@api.example.test/orders/550e8400-e29b-41d4-a716-446655440000/confirmar?token=abc',
        ),
        'POST /orders/:id/confirmar',
      );
      expect(
        RestClientImpl.formatarRota('GET', '/users/cliente@empresa.com'),
        'GET /users/:id',
      );
    });
  });

  group('Filtro do Sentry com Dio simulado', () {
    for (final caso in [
      (nome: 'connectionError', tipo: DioExceptionType.connectionError),
      (nome: 'connectionTimeout', tipo: DioExceptionType.connectionTimeout),
      (nome: 'receiveTimeout', tipo: DioExceptionType.receiveTimeout),
    ]) {
      test(
          'falha de rede (${caso.nome}) vira ServerException(statusCode: 0) e NÃO vai ao Sentry',
          () async {
        final dio = Dio(BaseOptions(baseUrl: 'https://example.test'));
        dio.httpClientAdapter = _StubAdapter((options) async {
          throw DioException(
            requestOptions: options,
            type: caso.tipo,
            message: 'sem rede',
          );
        });
        final client = RestClientImpl(client: dio);
        final transport = _RecordingTransport();
        final sentry = _criarSentryClient(transport);

        late ServerException erro;
        late StackTrace pilha;
        try {
          await client.get(
            '/customers/12345/enderecos',
            queryParameters: {'token': 'segredo'},
          );
          fail('Deveria lançar ServerException');
        } on ServerException catch (e, st) {
          erro = e;
          pilha = st;
        }

        expect(erro.statusCode, 0);
        expect(erro.isNetworkError, isTrue);
        expect(erro.title, 'Erro de conexão');
        expect(erro.message, 'Tempo de conexão excedido');
        expect(erro.path, 'GET /customers/:id/enderecos');

        await sentry.captureException(erro, stackTrace: pilha);

        expect(transport.sentEvents, isEmpty);
      });
    }

    test(
        'queda de conexão sem resposta (DioExceptionType.unknown) vira statusCode 0 e NÃO vai ao Sentry',
        () async {
      final dio = Dio(BaseOptions(baseUrl: 'https://example.test'));
      dio.httpClientAdapter = _StubAdapter((options) async {
        throw DioException(
          requestOptions: options,
          type: DioExceptionType.unknown,
          error: const SocketException('Connection reset by peer'),
        );
      });
      final client = RestClientImpl(client: dio);
      final transport = _RecordingTransport();
      final sentry = _criarSentryClient(transport);

      late ServerException erro;
      late StackTrace pilha;
      try {
        await client.post('/orders');
        fail('Deveria lançar ServerException');
      } on ServerException catch (e, st) {
        erro = e;
        pilha = st;
      }

      expect(erro.statusCode, 0);
      expect(erro.isNetworkError, isTrue);
      expect(erro.path, 'POST /orders');

      await sentry.captureException(erro, stackTrace: pilha);

      expect(transport.sentEvents, isEmpty);
    });

    test(
        'erro 5xx real continua indo ao Sentry como error com o novo toString',
        () async {
      final anterior = EquatableConfig.stringify;
      EquatableConfig.stringify = false;
      addTearDown(() => EquatableConfig.stringify = anterior);

      final dio = Dio(BaseOptions(baseUrl: 'https://example.test'));
      dio.httpClientAdapter = _StubAdapter(
        (_) async => ResponseBody.fromString(
          jsonEncode({
            'status': 'exception',
            'error': 'Falha interna do servidor',
          }),
          503,
          headers: {
            Headers.contentTypeHeader: ['application/json'],
          },
        ),
      );
      final client = RestClientImpl(client: dio);
      final transport = _RecordingTransport();
      final sentry = _criarSentryClient(transport);

      late ServerException erro;
      late StackTrace pilha;
      try {
        await client.get(
          '/orders/998877',
          queryParameters: {'token': 'segredo-nao-pode-vazar'},
        );
        fail('Deveria lançar ServerException');
      } on ServerException catch (e, st) {
        erro = e;
        pilha = st;
      }

      expect(erro.statusCode, 503);
      expect(erro.isNetworkError, isFalse);
      expect(erro.path, 'GET /orders/:id');

      await sentry.captureException(erro, stackTrace: pilha);

      expect(transport.sentEvents, hasLength(1));
      final event = transport.sentEvents.single;
      // No protocolo do Sentry, captureException envia nível `error` (ou omite,
      // pois `error` é o padrão do servidor).
      expect(event['level'], anyOf(isNull, 'error'));
      final exceptions =
          (event['exception'] as Map<String, dynamic>)['values'] as List;
      final sentException = exceptions.first as Map<String, dynamic>;

      expect(sentException['type'], 'ServerException');
      expect(
        sentException['value'],
        'ServerException(statusCode: 503, rota: GET /orders/:id, title: Erro de conexão)',
      );
      expect(sentException['value'], isNot(contains('998877')));
      expect(sentException['value'], isNot(contains('segredo-nao-pode-vazar')));
      expect(sentException['value'], isNot(contains('Falha interna')));
    });

    test('erro 4xx real continua indo ao Sentry com status e rota', () async {
      final dio = Dio(BaseOptions(
        baseUrl: 'https://example.test',
        validateStatus: (status) => status != null && status < 500,
      ));
      dio.httpClientAdapter = _StubAdapter(
        (_) async => ResponseBody.fromString(
          jsonEncode({'status': 'error', 'error': 'Requisição inválida'}),
          400,
          headers: {
            Headers.contentTypeHeader: ['application/json'],
          },
        ),
      );
      final client = RestClientImpl(client: dio);
      final transport = _RecordingTransport();
      final sentry = _criarSentryClient(transport);

      late ServerException erro;
      late StackTrace pilha;
      try {
        await client.post('/checkouts');
        fail('Deveria lançar ServerException');
      } on ServerException catch (e, st) {
        erro = e;
        pilha = st;
      }

      await sentry.captureException(erro, stackTrace: pilha);

      expect(transport.sentEvents, hasLength(1));
      final event = transport.sentEvents.single;
      // No protocolo do Sentry, captureException envia nível `error` (ou omite,
      // pois `error` é o padrão do servidor).
      expect(event['level'], anyOf(isNull, 'error'));
      final exceptions =
          (event['exception'] as Map<String, dynamic>)['values'] as List;
      final sentException = exceptions.first as Map<String, dynamic>;
      expect(
        sentException['value'],
        'ServerException(statusCode: 400, rota: POST /checkouts, title: Erro no servidor)',
      );
    });

    test(
        'filterSentryEvent descarta ServerException de rede em event.exceptions e mantém demais erros',
        () {
      const rede = ServerException(
        statusCode: 0,
        title: 'Erro de conexão',
        message: 'Tempo de conexão excedido',
        path: 'GET /sync/estoque',
      );
      final eventoAninhado = SentryEvent(
        exceptions: [
          SentryException(
            type: 'ServerException',
            value: rede.toString(),
            throwable: rede,
          ),
        ],
      );
      expect(filterSentryEvent(eventoAninhado, Hint()), isNull);

      final outroErro = SentryEvent(throwable: const FormatException('boom'));
      expect(filterSentryEvent(outroErro, Hint()), same(outroErro));
    });
  });
}
