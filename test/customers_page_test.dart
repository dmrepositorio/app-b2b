// TEMPORARIO — verificacao das telas de cliente. Pode apagar.
import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:app_jspecas/core/config/dependecy_injection.dart';
import 'package:app_jspecas/core/data/datasources/rest_client.dart';
import 'package:app_jspecas/core/errors/exceptions.dart';
import 'package:app_jspecas/modules/customer/data/datasources/customer_b2b_datasource.dart';
import 'package:app_jspecas/modules/customer/presentation/pages/customer_detail_page.dart';
import 'package:app_jspecas/modules/customer/presentation/pages/customer_form_page.dart';
import 'package:app_jspecas/modules/customer/presentation/pages/customers_list_page.dart';

import 'flow_shot.dart';

/// RestClient falso: devolve o que o teste mandar, no mesmo formato que o
/// RestClientImpl entrega depois de desembrulhar o envelope da API.
class FakeRestClient implements RestClient {
  final Map<String, dynamic> getResponses;
  final dynamic postResponse;
  final dynamic putResponse;
  final Object? throwOnGet;
  final Object? throwOnPost;
  final List<String> calls = [];

  /// Corpos enviados em PUT, por rota — para conferir o que foi gravado.
  final Map<String, dynamic> putBodies = {};

  FakeRestClient({
    this.getResponses = const {},
    this.postResponse,
    this.putResponse,
    this.throwOnGet,
    this.throwOnPost,
  });

  @override
  Future<dynamic> get(String path,
      {Map<String, dynamic>? queryParameters,
      Map<String, dynamic>? headers}) async {
    calls.add('GET $path ${queryParameters ?? ''}'.trim());
    if (throwOnGet != null) throw throwOnGet!;
    if (!getResponses.containsKey(path)) {
      throw const ServerException(
          statusCode: 404, title: 'Erro', message: 'Cliente não encontrado');
    }
    return getResponses[path];
  }

  @override
  Future<dynamic> post(String path,
      {Map<String, dynamic>? queryParameters,
      Map<String, dynamic>? headers,
      dynamic body}) async {
    calls.add('POST $path ${body ?? ''}'.trim());
    if (throwOnPost != null) throw throwOnPost!;
    return postResponse;
  }

  @override
  Future<dynamic> put(String path,
      {Map<String, dynamic>? queryParameters,
      Map<String, dynamic>? headers,
      dynamic body}) async {
    calls.add('PUT $path');
    putBodies[path] = body;
    return putResponse;
  }

  @override
  Future<dynamic> patch(String path,
          {Map<String, dynamic>? queryParameters,
          Map<String, dynamic>? headers,
          dynamic body}) async =>
      throw UnimplementedError();

  @override
  Future<dynamic> delete(String path,
          {Map<String, dynamic>? queryParameters,
          Map<String, dynamic>? headers}) async =>
      throw UnimplementedError();

  @override
  Future<void> download(String path,
          {Map<String, dynamic>? queryParameters,
          Map<String, dynamic>? headers,
          required String savePath}) async =>
      throw UnimplementedError();

  @override
  Future<Response<List<int>>> downloadList(String path,
          {Map<String, dynamic>? queryParameters,
          Map<String, dynamic>? headers}) async =>
      throw UnimplementedError();
}

/// Viewport alto para o formulario inteiro caber sem rolar — o Flutter nao
/// renderiza o que esta fora da tela, e ai os finders nao acham nada.
void useTallViewport(WidgetTester tester) {
  tester.view.physicalSize = const Size(1000, 2400);
  tester.view.devicePixelRatio = 1.0;
  addTearDown(tester.view.reset);
}

Map<String, dynamic> customerJson({
  int codparc = 21270,
  String nome = 'Auto Eletrica Centroeste',
  String doc = '00194945000191',
}) =>
    {
      'codparc': codparc,
      'nomeparc': nome,
      'razaosocial': 'GARUZI E GARUZI LTDA - ME',
      'cgc_cpf': doc,
      'email': 'alsgaruzi@gmail.com',
      'telefone': '6436561409',
      'codvend': 9,
      'endereco': {'cep': '75813000'},
    };

/// Resposta de GET /customers/{codparc}: endereço com os nomes resolvidos.
Map<String, dynamic> detailJson({
  int codparc = 21270,
  String nome = 'Auto Eletrica Centroeste',
  String email = 'alsgaruzi@gmail.com',
}) =>
    {
      'codparc': codparc,
      'nomeparc': nome,
      'razaosocial': 'GARUZI E GARUZI LTDA - ME',
      'cgc_cpf': '00194945000191',
      'email': email,
      'telefone': '6436561409',
      'tippessoa': 'J',
      'ativo': true,
      'codvend': 9,
      'endereco': {
        'cep': '75813000',
        'codcid': 56,
        'codend': 433247,
        'codbai': 989,
        'numend': '27',
        'complemento': 'QD.08 LT.F ESQ C/ RUA 12',
        'logradouro': 'ATALIBA RIBEIRO',
        'bairro': 'CENTRO',
        'cidade': 'Cacu',
        'uf': 'GO',
      },
    };

void register(FakeRestClient client) {
  if (getIt.isRegistered<RestClient>()) {
    getIt.unregister<RestClient>();
  }
  getIt.registerSingleton<RestClient>(client);
}

Map<String, dynamic> listaPageJson(
  List<Map<String, dynamic>> items, {
  int? total,
  int pagina = 1,
  int limit = 50,
  int totalPaginas = 1,
}) =>
    {
      'items': items,
      'total': total ?? items.length,
      'pagina': pagina,
      'limit': limit,
      'total_paginas': totalPaginas,
    };

void main() {
  tearDown(() {
    if (getIt.isRegistered<RestClient>()) getIt.unregister<RestClient>();
  });

  group('lista de clientes', () {
    testWidgets('carrega a carteira paginada e mostra o total real',
        (tester) async {
      final client = FakeRestClient(getResponses: {
        '/customers/lista': listaPageJson(
          [
            customerJson(),
            customerJson(
                codparc: 584, nome: 'Satelite Norte', doc: '01031060000134'),
          ],
          total: 1092,
          totalPaginas: 22,
        ),
      });
      register(client);

      await tester.pumpWidget(const MaterialApp(
        home: CustomersListPage(sellerId: 49),
      ));
      await tester.pumpAndSettle();

      expect(client.calls.first, contains('/customers/lista'));
      expect(client.calls.first, contains('ativo: todos'));
      expect(find.text('1.092 na carteira'), findsOneWidget);
      expect(find.text('Auto Eletrica Centroeste'), findsOneWidget);
      expect(find.text('Satelite Norte'), findsOneWidget);
      // CNPJ formatado com máscara.
      expect(find.textContaining('00.194.945/0001-91'), findsOneWidget);
      expect(tester.takeException(), isNull);
      await saveFlowShot(tester, 'clientes');
    });

    testWidgets('tem o botao + para adicionar', (tester) async {
      register(FakeRestClient(getResponses: {
        '/customers/lista': listaPageJson([]),
      }));

      await tester.pumpWidget(const MaterialApp(
        home: CustomersListPage(sellerId: 49),
      ));
      await tester.pumpAndSettle();

      expect(find.byType(FloatingActionButton), findsOneWidget);
      expect(find.byIcon(Icons.person_add_alt_rounded), findsOneWidget);
    });

    testWidgets('busca chama /customers/lista com o termo', (tester) async {
      final client = FakeRestClient(getResponses: {
        '/customers/lista': listaPageJson([customerJson()]),
      });
      register(client);

      await tester.pumpWidget(const MaterialApp(
        home: CustomersListPage(sellerId: 49),
      ));
      await tester.pumpAndSettle();

      await tester.enterText(find.byType(TextField), 'SATELITE');
      await tester.testTextInput.receiveAction(TextInputAction.search);
      await tester.pumpAndSettle();

      expect(client.calls.last, contains('/customers/lista'));
      expect(client.calls.last, contains('search: SATELITE'));
      expect(find.text('Auto Eletrica Centroeste'), findsOneWidget);
    });

    testWidgets('dica da busca informa cidade e cidade sem cliente mostra vazio',
        (tester) async {
      final client = FakeRestClient(getResponses: {
        '/customers/lista': listaPageJson([]),
      });
      register(client);

      await tester.pumpWidget(const MaterialApp(
        home: CustomersListPage(sellerId: 49),
      ));
      await tester.pumpAndSettle();

      expect(
        find.text('Nome/Razão Social, CPF/CNPJ ou cidade'),
        findsOneWidget,
      );

      await tester.enterText(find.byType(TextField), 'Anápolis');
      await tester.testTextInput.receiveAction(TextInputAction.search);
      await tester.pumpAndSettle();

      expect(client.calls.last, contains('/customers/lista'));
      expect(client.calls.last, contains('search: Anápolis'));
      expect(find.text('Nenhum cliente encontrado.'), findsOneWidget);
      expect(tester.takeException(), isNull);
    });

    testWidgets('filtro envia parametro para a API em vez de filtrar só 50 locais',
        (tester) async {
      final client = FakeRestClient(getResponses: {
        '/customers/lista': listaPageJson([customerJson()]),
      });
      register(client);

      await tester.pumpWidget(const MaterialApp(
        home: CustomersListPage(sellerId: 49),
      ));
      await tester.pumpAndSettle();

      await tester.tap(find.text('Inativos'));
      await tester.pumpAndSettle();

      expect(client.calls.last, contains('ativo: N'));
    });

    testWidgets('404 da API vira mensagem na tela', (tester) async {
      register(FakeRestClient(
        getResponses: const {},
        throwOnGet: const ServerException(
            statusCode: 404, title: 'Erro', message: 'Cliente não encontrado'),
      ));

      await tester.pumpWidget(const MaterialApp(
        home: CustomersListPage(sellerId: 49),
      ));
      await tester.pumpAndSettle();

      expect(find.text('Cliente não encontrado'), findsOneWidget);
      expect(tester.takeException(), isNull);
    });
  });

  group('abrir o cliente', () {
    testWidgets('tocar no cliente abre o detalhe', (tester) async {
      final client = FakeRestClient(getResponses: {
        '/customers/lista': listaPageJson([customerJson()]),
        '/customers/21270': detailJson(),
      });
      register(client);

      await tester.pumpWidget(const MaterialApp(
        home: CustomersListPage(sellerId: 49),
      ));
      await tester.pumpAndSettle();

      await tester.tap(find.text('Auto Eletrica Centroeste'));
      await tester.pumpAndSettle();

      expect(client.calls.last, contains('/customers/21270'));
      expect(find.text('Cliente'), findsOneWidget);
    });

    testWidgets('detalhe mostra dados e endereco por extenso', (tester) async {
      register(FakeRestClient(getResponses: {'/customers/21270': detailJson()}));

      await tester.pumpWidget(const MaterialApp(
        home: CustomerDetailPage(codparc: 21270),
      ));
      await tester.pumpAndSettle();

      expect(find.text('Auto Eletrica Centroeste'), findsOneWidget);
      expect(find.text('#21270'), findsOneWidget);
      expect(find.text('GARUZI E GARUZI LTDA - ME'), findsOneWidget);
      // Mascaras aplicadas.
      expect(find.text('00.194.945/0001-91'), findsOneWidget);
      expect(find.text('(64) 3656-1409'), findsOneWidget);
      expect(find.text('75813-000'), findsOneWidget);
      // Nomes vindos do detalhe, nao as chaves.
      expect(find.text('ATALIBA RIBEIRO'), findsOneWidget);
      expect(find.text('CENTRO'), findsOneWidget);
      expect(find.text('Cacu/GO'), findsOneWidget);
      expect(tester.takeException(), isNull);
    });

    testWidgets('404 no detalhe vira mensagem', (tester) async {
      register(FakeRestClient(
        throwOnGet: const ServerException(
            statusCode: 404, title: 'Erro', message: 'Cliente não encontrado'),
      ));

      await tester.pumpWidget(const MaterialApp(
        home: CustomerDetailPage(codparc: 999),
      ));
      await tester.pumpAndSettle();

      expect(find.text('Cliente não encontrado'), findsOneWidget);
      expect(tester.takeException(), isNull);
    });
  });

  group('editar o cliente', () {
    testWidgets('abre preenchido e com o documento travado', (tester) async {
      useTallViewport(tester);
      register(FakeRestClient());

      await tester.pumpWidget(MaterialApp(
        home: CustomerFormPage(
          customer: B2bCustomer.fromJson(detailJson()),
        ),
      ));
      await tester.pumpAndSettle();

      expect(find.text('Editar cliente'), findsOneWidget);
      expect(find.text('Salvar alterações'), findsOneWidget);

      // Campos vieram do cliente.
      expect(find.text('Auto Eletrica Centroeste'), findsOneWidget);
      expect(find.text('alsgaruzi@gmail.com'), findsOneWidget);
      expect(find.text('27'), findsOneWidget);

      // CNPJ nao editavel: a API recusa alteracao de identidade fiscal.
      final doc = tester.widget<TextField>(find.descendant(
        of: find.widgetWithText(TextFormField, 'CNPJ'),
        matching: find.byType(TextField),
      ));
      expect(doc.readOnly, isTrue);
      expect(find.text('Não pode ser alterado'), findsOneWidget);

      // E o seletor Juridica/Fisica tambem fica travado.
      final segmented = tester.widget<SegmentedButton<String>>(
        find.byType(SegmentedButton<String>),
      );
      expect(segmented.onSelectionChanged, isNull);
    });

    testWidgets('salva sem mandar o CEP quando o endereco nao mudou',
        (tester) async {
      useTallViewport(tester);
      final client = FakeRestClient(putResponse: detailJson());
      register(client);

      await tester.pumpWidget(MaterialApp(
        home: CustomerFormPage(
          customer: B2bCustomer.fromJson(detailJson()),
        ),
      ));
      await tester.pumpAndSettle();

      await tester.enterText(
          find.widgetWithText(TextFormField, 'E-mail'), 'novo@social.com');
      await tester.tap(find.text('Salvar alterações'));
      await tester.pumpAndSettle();

      final body = client.putBodies['/customers/21270'] as Map<String, dynamic>;
      expect(body['email'], 'novo@social.com');
      // CEP intocado nao entra no PUT — nada de remapear endereco a toa.
      expect(body.containsKey('postal_code'), isFalse);
      // Identidade fiscal nunca vai no corpo.
      expect(body.containsKey('document'), isFalse);
      expect(body.containsKey('person_type'), isFalse);
    });

    testWidgets('manda o CEP quando o endereco muda', (tester) async {
      useTallViewport(tester);
      final client = FakeRestClient(
        getResponses: {
          '/customers/cep/75800000': {
            'cep': '75800000',
            'codend': 1,
            'codbai': 2,
            'codcid': 3,
            'logradouro': 'RUA NOVA',
            'bairro': 'JARDIM',
            'cidade': 'Jatai',
            'uf': 'GO',
          },
        },
        putResponse: detailJson(),
      );
      register(client);

      await tester.pumpWidget(MaterialApp(
        home: CustomerFormPage(
          customer: B2bCustomer.fromJson(detailJson()),
        ),
      ));
      await tester.pumpAndSettle();

      await tester.enterText(
          find.widgetWithText(TextFormField, 'CEP'), '75800000');
      await tester.pumpAndSettle();

      expect(find.textContaining('RUA NOVA'), findsOneWidget);

      await tester.tap(find.text('Salvar alterações'));
      await tester.pumpAndSettle();

      final body = client.putBodies['/customers/21270'] as Map<String, dynamic>;
      expect(body['postal_code'], '75800000');
    });

    testWidgets('erro da API aparece na tela', (tester) async {
      useTallViewport(tester);
      register(FakeRestClient(
        throwOnPost: null,
        putResponse: null,
      ));

      await tester.pumpWidget(MaterialApp(
        home: CustomerFormPage(
          customer: B2bCustomer.fromJson(detailJson()),
        ),
      ));
      await tester.pumpAndSettle();

      // putResponse null => B2bCustomer.fromJson estoura => mensagem generica.
      await tester.tap(find.text('Salvar alterações'));
      await tester.pumpAndSettle();

      expect(find.text('Não foi possível salvar as alterações.'),
          findsOneWidget);
    });
  });

  group('inscricao estadual', () {
    testWidgets('isento marcado por padrao e manda ISENTO', (tester) async {
      useTallViewport(tester);
      final client = FakeRestClient(
        getResponses: {
          '/customers/cep/13054353': {
            'cep': '13054353',
            'codend': 11396,
            'codbai': 6939,
            'codcid': 527,
            'logradouro': 'QUATRO',
            'bairro': 'JARDIM SANTOS DUMONT II',
            'cidade': 'Campinas',
            'uf': 'SP',
          },
        },
        postResponse: customerJson(),
      );
      register(client);

      await tester.pumpWidget(const MaterialApp(
        home: CustomerFormPage(sellerId: 49),
      ));
      await tester.pumpAndSettle();

      expect(find.text('Isento de inscrição estadual'), findsOneWidget);
      // Marcado por padrao: o campo de numero nem aparece.
      expect(find.widgetWithText(TextFormField, 'Inscrição estadual'),
          findsNothing);

      await tester.enterText(
          find.widgetWithText(TextFormField, 'CNPJ'), '00194945000191');
      await tester.enterText(
          find.widgetWithText(TextFormField, 'Nome fantasia'), 'Teste');
      await tester.enterText(
          find.widgetWithText(TextFormField, 'CEP'), '13054353');
      await tester.pumpAndSettle();

      await tester.tap(find.text('Cadastrar cliente'));
      await tester.pumpAndSettle();

      final post = client.calls.firstWhere((c) => c.startsWith('POST'));
      expect(post, contains('state_registration: ISENTO'));
    });

    testWidgets('desmarcar isento exige o numero', (tester) async {
      useTallViewport(tester);
      register(FakeRestClient());

      await tester.pumpWidget(const MaterialApp(
        home: CustomerFormPage(sellerId: 49),
      ));
      await tester.pumpAndSettle();

      await tester.tap(find.byType(Checkbox));
      await tester.pumpAndSettle();

      expect(find.widgetWithText(TextFormField, 'Inscrição estadual'),
          findsOneWidget);

      await tester.tap(find.text('Cadastrar cliente'));
      await tester.pumpAndSettle();

      expect(find.text('Informe a inscrição ou marque isento'), findsOneWidget);
    });

    testWidgets('cliente com IE real abre com o campo preenchido',
        (tester) async {
      useTallViewport(tester);
      register(FakeRestClient());

      final comIe = Map<String, dynamic>.from(detailJson())
        ..['identinscestad'] = '10.222.495-1';

      await tester.pumpWidget(MaterialApp(
        home: CustomerFormPage(customer: B2bCustomer.fromJson(comIe)),
      ));
      await tester.pumpAndSettle();

      expect(find.text('10.222.495-1'), findsOneWidget);
      final checkbox = tester.widget<Checkbox>(find.byType(Checkbox));
      expect(checkbox.value, isFalse);
    });

    testWidgets('cliente ISENTO abre com a caixa marcada', (tester) async {
      useTallViewport(tester);
      register(FakeRestClient());

      final isento = Map<String, dynamic>.from(detailJson())
        ..['identinscestad'] = 'ISENTO';

      await tester.pumpWidget(MaterialApp(
        home: CustomerFormPage(customer: B2bCustomer.fromJson(isento)),
      ));
      await tester.pumpAndSettle();

      final checkbox = tester.widget<Checkbox>(find.byType(Checkbox));
      expect(checkbox.value, isTrue);
    });
  });

  group('formulario de cadastro', () {
    testWidgets('mostra os campos principais', (tester) async {
      useTallViewport(tester);
      register(FakeRestClient());

      await tester.pumpWidget(const MaterialApp(
        home: CustomerFormPage(sellerId: 49),
      ));
      await tester.pumpAndSettle();

      expect(find.text('Novo cliente'), findsOneWidget);
      expect(find.text('CNPJ'), findsOneWidget);
      expect(find.text('Nome fantasia'), findsOneWidget);
      expect(find.text('Razão social'), findsOneWidget);
      expect(find.text('E-mail'), findsOneWidget);
      expect(find.text('Telefone'), findsOneWidget);
      expect(find.text('CEP'), findsOneWidget);

      expect(find.text('Número'), findsOneWidget);
      expect(find.text('Complemento'), findsOneWidget);
      expect(find.text('Cadastrar cliente'), findsOneWidget);
      expect(tester.takeException(), isNull);
    });

    testWidgets('trocar para Fisica muda o rotulo para CPF', (tester) async {
      register(FakeRestClient());

      await tester.pumpWidget(const MaterialApp(
        home: CustomerFormPage(sellerId: 49),
      ));
      await tester.pumpAndSettle();

      await tester.tap(find.text('Física'));
      await tester.pumpAndSettle();

      expect(find.text('CPF'), findsOneWidget);
      expect(find.text('CNPJ'), findsNothing);
    });

    testWidgets('CEP completo dispara consulta e mostra o endereco',
        (tester) async {
      useTallViewport(tester);
      final client = FakeRestClient(getResponses: {
        '/customers/cep/75813000': {
          'cep': '75813000',
          'codend': 433095,
          'codbai': 19067,
          'codcid': 56,
          'logradouro': 'ILDEFONSO CARNEIRO',
          'bairro': 'LOTEAMENTO MUNICIPAL',
          'cidade': 'Cacu',
          'uf': 'GO',
        },
      });
      register(client);

      await tester.pumpWidget(const MaterialApp(
        home: CustomerFormPage(sellerId: 49),
      ));
      await tester.pumpAndSettle();

      await tester.enterText(find.widgetWithText(TextFormField, 'CEP'), '75813000');
      await tester.pumpAndSettle();

      expect(client.calls.any((c) => c.contains('/customers/cep/75813000')), isTrue);
      expect(find.textContaining('ILDEFONSO CARNEIRO'), findsOneWidget);
      expect(find.textContaining('Cacu/GO'), findsOneWidget);
    });

    testWidgets('nao salva sem CEP consultado', (tester) async {
      useTallViewport(tester);
      final client = FakeRestClient();
      register(client);

      await tester.pumpWidget(const MaterialApp(
        home: CustomerFormPage(sellerId: 49),
      ));
      await tester.pumpAndSettle();

      await tester.tap(find.text('Cadastrar cliente'));
      await tester.pumpAndSettle();

      // Validacao barra antes de qualquer POST.
      expect(client.calls.where((c) => c.startsWith('POST')), isEmpty);
      expect(find.text('Informe o CNPJ'), findsOneWidget);
    });

    testWidgets('valida CNPJ incompleto', (tester) async {
      useTallViewport(tester);
      register(FakeRestClient());

      await tester.pumpWidget(const MaterialApp(
        home: CustomerFormPage(sellerId: 49),
      ));
      await tester.pumpAndSettle();

      await tester.enterText(find.widgetWithText(TextFormField, 'CNPJ'), '123');
      await tester.tap(find.text('Cadastrar cliente'));
      await tester.pumpAndSettle();

      expect(find.text('CNPJ incompleto'), findsOneWidget);
    });

    testWidgets('sem overflow em 360x640', (tester) async {
      tester.view.physicalSize = const Size(360, 640);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.reset);
      register(FakeRestClient());

      await tester.pumpWidget(const MaterialApp(
        home: CustomerFormPage(sellerId: 49),
      ));
      await tester.pumpAndSettle();

      expect(tester.takeException(), isNull);
    });
  });
}
