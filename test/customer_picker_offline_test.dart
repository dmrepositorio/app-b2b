// Dart imports:
import 'dart:async';
import 'dart:io';

// Flutter imports:
import 'package:flutter/material.dart';

// Package imports:
import 'package:flutter_test/flutter_test.dart';
import 'package:path/path.dart' as p;
import 'package:sqflite/sqflite.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart'
    show databaseFactoryFfi, sqfliteFfiInit;

// Project imports:
import 'package:app_jspecas/core/config/dependecy_injection.dart';
import 'package:app_jspecas/core/data/datasources/rest_client.dart';
import 'package:app_jspecas/core/errors/exceptions.dart';
import 'package:app_jspecas/modules/customer/presentation/widgets/customer_picker.dart';
import 'package:app_jspecas/modules/stock/data/datasources/catalog_local_datasource.dart';
import 'customers_page_test.dart' show FakeRestClient;

/// Exatamente o que o RestClientImpl lança quando não há rede (sem resposta).
const _semRede = ServerException(
  statusCode: 0,
  title: 'Erro de conexão',
  message: 'Tempo de conexão excedido',
);

/// API que nunca responde: sinal fraco, o Dio só desistiria em 60 s.
class _ApiParada extends FakeRestClient {
  @override
  Future<dynamic> get(String path,
      {Map<String, dynamic>? queryParameters,
      Map<String, dynamic>? headers}) {
    calls.add('GET $path');
    return Completer<dynamic>().future;
  }
}

void main() {
  late String caminho;

  setUpAll(() async {
    sqfliteFfiInit();
    databaseFactory = databaseFactoryFfi;
    // Pasta só deste arquivo: o teste do estoque usa o mesmo `catalogo.db` e
    // os arquivos de teste rodam em paralelo.
    final pasta = await Directory.systemTemp.createTemp('picker_offline');
    await databaseFactory.setDatabasesPath(pasta.path);
    caminho = p.join(pasta.path, 'catalogo.db');
  });

  setUp(() => databaseFactory.deleteDatabase(caminho));
  tearDown(() async {
    if (getIt.isRegistered<RestClient>()) getIt.unregister<RestClient>();
    await databaseFactory.deleteDatabase(caminho);
  });

  /// Carteira baixada pela carga do catálogo (aba Produtos).
  Future<void> baixarCarteira() => CatalogLocalDatasource().salvarClientes([
        {
          'codparc': 21270,
          'nomeparc': 'Auto Eletrica Centroeste',
          'cgc_cpf': '00194945000191',
        },
      ]);

  /// O SQLite do teste roda em outro isolate: deixa o tempo real correr para
  /// as consultas voltarem e redesenha.
  Future<void> assentar(WidgetTester tester) async {
    for (var i = 0; i < 5; i++) {
      await tester.runAsync(
          () => Future<void>.delayed(const Duration(milliseconds: 100)));
      await tester.pump();
    }
  }

  Future<void> abrir(WidgetTester tester, RestClient client) async {
    if (getIt.isRegistered<RestClient>()) getIt.unregister<RestClient>();
    getIt.registerSingleton<RestClient>(client);
    await tester.pumpWidget(const MaterialApp(
      home: Scaffold(body: CustomerPicker(sellerId: 49)),
    ));
    await assentar(tester);
  }

  testWidgets('sem rede e com carteira baixada, lista a carteira do aparelho',
      (tester) async {
    await tester.runAsync(baixarCarteira);

    await abrir(tester, FakeRestClient(throwOnGet: _semRede));

    expect(find.text('Auto Eletrica Centroeste'), findsOneWidget);
    expect(find.text('Sem conexão · carteira baixada no aparelho'),
        findsOneWidget);
    expect(find.text('Tempo de conexão excedido'), findsNothing);
  });

  testWidgets('sem rede e sem carteira, orienta a baixar o catálogo',
      (tester) async {
    await abrir(tester, FakeRestClient(throwOnGet: _semRede));

    expect(find.textContaining('Baixe o catálogo na aba Produtos'),
        findsOneWidget);
    expect(find.text('Tempo de conexão excedido'), findsNothing);
  });

  testWidgets('erro real do servidor (5xx) continua mostrando o erro',
      (tester) async {
    await tester.runAsync(baixarCarteira);

    // O RestClientImpl também põe o título 'Erro de conexão' em resposta 5xx;
    // o que separa é ter status HTTP.
    await abrir(
      tester,
      FakeRestClient(
        throwOnGet: const ServerException(
          statusCode: 500,
          title: 'Erro de conexão',
          message: 'Falha ao consultar o ERP',
        ),
      ),
    );

    expect(find.text('Falha ao consultar o ERP'), findsOneWidget);
    expect(find.text('Auto Eletrica Centroeste'), findsNothing);
    expect(find.text('Sem conexão · carteira baixada no aparelho'),
        findsNothing);
  });

  testWidgets('com rede, lista da API (online-first)', (tester) async {
    await tester.runAsync(baixarCarteira);

    final client = FakeRestClient(getResponses: {
      '/customers/lista': {
        'items': [
          {'codparc': 38131, 'nomeparc': 'Cliente Da Api'},
        ],
        'total': 1,
        'pagina': 1,
        'limit': 50,
        'total_paginas': 1,
      },
    });
    await abrir(tester, client);

    expect(find.text('Cliente Da Api'), findsOneWidget);
    expect(find.text('Auto Eletrica Centroeste'), findsNothing);
    expect(find.text('Sem conexão · carteira baixada no aparelho'),
        findsNothing);
    expect(client.calls.single, contains('GET /customers/lista'));
  });

  testWidgets('sinal fraco com carteira: não espera o timeout do Dio',
      (tester) async {
    await tester.runAsync(baixarCarteira);

    await abrir(tester, _ApiParada());
    expect(find.text('Auto Eletrica Centroeste'), findsNothing);

    await tester.pump(const Duration(seconds: 11));
    await assentar(tester);

    expect(find.text('Auto Eletrica Centroeste'), findsOneWidget);
    expect(find.text('Sem conexão · carteira baixada no aparelho'),
        findsOneWidget);
  });

  testWidgets('exibe dica com cidade, busca cidade na API e trata lista vazia',
      (tester) async {
    final client = FakeRestClient(getResponses: {
      '/customers/lista': {
        'items': [],
        'total': 0,
        'pagina': 1,
        'limit': 50,
        'total_paginas': 1,
      },
    });
    await abrir(tester, client);

    final field = tester.widget<TextField>(find.byType(TextField));
    expect(
      field.decoration?.hintText,
      'Nome/Razão Social, CPF/CNPJ ou cidade',
    );

    await tester.enterText(find.byType(TextField), 'Goiânia');
    await tester.testTextInput.receiveAction(TextInputAction.search);
    await assentar(tester);

    expect(client.calls.last, contains('GET /customers/lista'));
    expect(client.calls.last, contains('search: Goiânia'));
    expect(find.text('Nenhum cliente encontrado.'), findsOneWidget);
  });
}
