// TEMPORARIO — verificacao do fluxo de pedido por placa. Pode apagar.
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:app_jspecas/core/config/dependecy_injection.dart';
import 'package:app_jspecas/core/data/datasources/rest_client.dart';
import 'package:app_jspecas/modules/sales/data/datasources/draft_local_datasource.dart';
import 'package:app_jspecas/modules/sales/data/datasources/sales_datasource.dart';
import 'package:app_jspecas/modules/sales/presentation/pages/new_sale_page.dart';
import 'package:app_jspecas/modules/sales/presentation/pages/sale_parts_page.dart';
import 'package:app_jspecas/modules/sales/presentation/pages/sales_orders_page.dart';
// ignore: unused_import
import 'package:app_jspecas/modules/sales/presentation/pages/sale_detail_page.dart';

import 'customers_page_test.dart' show FakeRestClient;
import 'flow_shot.dart';

void register(FakeRestClient client) {
  if (getIt.isRegistered<RestClient>()) getIt.unregister<RestClient>();
  getIt.registerSingleton<RestClient>(client);
}

/// Resposta real medida em `GET /catalog/parts`.
Map<String, dynamic> partJson({
  String nome = 'BOMBA COMBUSTIVEL',
  List<Map<String, dynamic>>? produtos,
}) =>
    {
      'catalogo': {
        'codigo': '003903',
        'nome': nome,
        'categoria': '0021 / MULTI',
        'preco_referencia': 236.99,
      },
      'codigos_fabricante': ['BI5001'],
      'produtos': produtos ??
          [
            {
              'codprod': 3981,
              'descrprod': 'BICO INJETOR (GOL/PAR/SAV)',
              'referencia': 'GAGI9500',
              'unidade': 'PC',
              'disponivel': 4,
            },
          ],
    };

/// Rascunhos em memória: o SQLite não existe no teste.
class _RascunhosFake extends DraftLocalDatasource {
  final List<DraftOrder> lista;
  _RascunhosFake(this.lista);

  @override
  Future<List<DraftOrder>> listar() async => lista;
}

void main() {
  tearDown(() {
    if (getIt.isRegistered<RestClient>()) getIt.unregister<RestClient>();
  });

  group('lista de pedidos', () {
    testWidgets('mostra os pedidos do vendedor', (tester) async {
      final client = FakeRestClient(getResponses: {
        '/orders': [
          {
            'nunota': 3368355,
            'numnota': null,
            'dtneg': '2026-07-21',
            'codparc': 23639,
            'nomeparc': 'AUTO ELETRICA POPULAR',
            'valor': 119.52,
            'status': 'A',
            'status_desc': 'Aberto',
          },
        ],
      });
      register(client);

      await tester.pumpWidget(
        const MaterialApp(home: SalesOrdersPage(sellerId: 49)),
      );
      await tester.pumpAndSettle();

      expect(client.calls.first, contains('seller_id: 49'));
      expect(find.text('AUTO ELETRICA POPULAR'), findsOneWidget);
      expect(find.textContaining('119,52'), findsOneWidget);
      // Data formatada: crua o Sankhya manda "21072026 00:00:00".
      expect(find.textContaining('21/07/2026'), findsOneWidget);
      expect(tester.takeException(), isNull);
      await saveFlowShot(tester, 'pedidos');
    });

    testWidgets('tocar no pedido abre os itens', (tester) async {
      register(FakeRestClient(getResponses: {
        '/orders': [
          {
            'nunota': 3368352,
            'dtneg': '2026-07-21',
            'codparc': 23639,
            'nomeparc': 'AUTO ELETRICA POPULAR',
            'valor': 236.88,
            'status_desc': 'Aberto',
          },
        ],
        '/orders/3368352': {
          'nunota': 3368352,
          'dtneg': '2026-07-21',
          'codparc': 23639,
          'nomeparc': 'AUTO ELETRICA POPULAR',
          'valor': 236.88,
          'status_desc': 'Aberto',
          'itens': [
            {
              'codprod': 142469,
              'descrprod': 'AUTOMATICO MOTOR PARTIDA BOSCH',
              'quantidade': 2,
              'valor_total': 218.74,
            },
          ],
        },
      }));

      await tester.pumpWidget(
        const MaterialApp(home: SalesOrdersPage(sellerId: 49)),
      );
      await tester.pumpAndSettle();

      await tester.tap(find.text('AUTO ELETRICA POPULAR'));
      await tester.pumpAndSettle();

      expect(find.text('Pedido 3368352'), findsOneWidget);
      expect(find.text('AUTOMATICO MOTOR PARTIDA BOSCH'), findsOneWidget);
      expect(find.textContaining('2 × cód. 142469'), findsOneWidget);
      expect(find.text('Total do pedido'), findsOneWidget);
    });

    testWidgets('rascunho salvo no aparelho aparece na lista', (tester) async {
      register(FakeRestClient(getResponses: {'/orders': []}));

      await tester.pumpWidget(
        MaterialApp(
          home: SalesOrdersPage(
            sellerId: 49,
            local: _RascunhosFake([
              DraftOrder(
                uuid: 'salvo',
                codparc: 23639,
                nomeparc: 'AUTO ELETRICA POPULAR',
                codemp: 1,
                codvend: 49,
                atualizadoEm: DateTime(2026, 11, 23),
                itens: const [
                  DraftItem(
                    codprod: 3981,
                    descricao: 'BICO INJETOR',
                    quantidade: 2,
                    valorUnitario: 50,
                  ),
                ],
              ),
              // Vazio (Nova venda sem nada montado) e de outro vendedor: fora.
              DraftOrder(
                uuid: 'vazio',
                codemp: 1,
                codvend: 49,
                atualizadoEm: DateTime(2026, 11, 23),
              ),
              DraftOrder(
                uuid: 'outro',
                codparc: 1,
                nomeparc: 'DE OUTRO VENDEDOR',
                codemp: 1,
                codvend: 50,
                atualizadoEm: DateTime(2026, 11, 23),
              ),
            ]),
          ),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.text('AUTO ELETRICA POPULAR'), findsOneWidget);
      expect(find.text('Rascunho'), findsOneWidget);
      expect(find.textContaining('100,00'), findsOneWidget);
      expect(find.text('Sem cliente'), findsNothing);
      expect(find.text('DE OUTRO VENDEDOR'), findsNothing);
      expect(find.text('Nenhum pedido ainda.'), findsNothing);
    });

    testWidgets('sem pedidos mostra mensagem', (tester) async {
      register(FakeRestClient(getResponses: {'/orders': []}));

      await tester.pumpWidget(
        const MaterialApp(home: SalesOrdersPage(sellerId: 49)),
      );
      await tester.pumpAndSettle();

      expect(find.text('Nenhum pedido ainda.'), findsOneWidget);
    });
  });

  group('busca por placa', () {
    testWidgets('placa curta nao consulta a API', (tester) async {
      final client = FakeRestClient(getResponses: {});
      register(client);

      await tester.pumpWidget(
        const MaterialApp(home: NewSalePage(sellerId: 49)),
      );

      await tester.enterText(find.byType(TextField).first, 'ABC12');
      await tester.tap(find.text('Buscar veículo'));
      await tester.pump();

      // Cada consulta custa saldo real: nao pode sair com placa invalida.
      expect(client.calls, isEmpty);
      expect(find.textContaining('7 caracteres'), findsOneWidget);
    });

    testWidgets('veiculo sem marca nao avanca', (tester) async {
      register(FakeRestClient(getResponses: {
        '/plate/ABC1234': {
          'placa': 'ABC1234',
          'marca': null,
          'modelo': null,
          'ano': null,
          'cache': false,
        },
      }));

      await tester.pumpWidget(
        const MaterialApp(home: NewSalePage(sellerId: 49)),
      );

      await tester.enterText(find.byType(TextField).first, 'ABC1234');
      await tester.tap(find.text('Buscar veículo'));
      await tester.pumpAndSettle();

      // Sem marca/modelo a busca de pecas voltaria vazia sem explicacao.
      expect(find.textContaining('sem marca e modelo'), findsOneWidget);
      expect(find.byType(SalePartsPage), findsNothing);
    });
  });

  group('pecas do veiculo', () {
    const veiculo = Vehicle(
      placa: 'ABC1234',
      marca: 'Volkswagen',
      modelo: 'Santana',
      ano: '1986',
      modeloOrigem: 'Santana CS/CD/CG',
    );

    testWidgets('lista peca com estoque e deixa selecionar', (tester) async {
      register(FakeRestClient(getResponses: {
        '/catalog/parts': [partJson()],
      }));

      await tester.pumpWidget(const MaterialApp(
        home: SalePartsPage(sellerId: 49, veiculo: veiculo),
      ));
      await tester.pumpAndSettle();

      expect(find.text('BOMBA COMBUSTIVEL'), findsOneWidget);
      expect(find.textContaining('4 em estoque'), findsOneWidget);
      // O texto cru da APIBrasil fica visivel para conferencia.
      expect(find.textContaining('Santana CS/CD/CG'), findsOneWidget);

      // Nada entra sozinho: o botao so aparece apos escolher.
      expect(find.textContaining('Continuar com'), findsNothing);

      await tester.tap(find.byType(Checkbox).first);
      await tester.pumpAndSettle();

      expect(find.text('Continuar com 1 item'), findsOneWidget);
    });

    testWidgets('peca sem produto avisa que nao temos', (tester) async {
      register(FakeRestClient(getResponses: {
        '/catalog/parts': [partJson(produtos: [])],
      }));

      await tester.pumpWidget(const MaterialApp(
        home: SalePartsPage(sellerId: 49, veiculo: veiculo),
      ));
      await tester.pumpAndSettle();

      expect(find.text('Não temos essa peça no estoque.'), findsOneWidget);
      expect(find.byType(Checkbox), findsNothing);
    });
  });

  group('modelos', () {
    test('CatalogPart le o formato real da API', () {
      final peca = CatalogPart.fromJson(partJson());

      expect(peca.nome, 'BOMBA COMBUSTIVEL');
      expect(peca.precoReferencia, 236.99);
      expect(peca.produtos.single.codprod, 3981);
      expect(peca.temEstoque, isTrue);
    });

    test('SalesOrder expoe aviso e bloqueio do ERP', () {
      final pedido = SalesOrder.fromJson(const {
        'nunota': 3368352,
        'codparc': 23639,
        'valor': 236.88,
        'status_desc': 'Aberto',
        'bloqueado': true,
        'avisos': ['Cliente em atraso desde o dia 07/11/2025.'],
        'itens': [],
      });

      // Pedido gravado mas retido nao pode passar por venda concluida.
      expect(pedido.bloqueado, isTrue);
      expect(pedido.avisos.single, contains('atraso'));
    });
  });
}
