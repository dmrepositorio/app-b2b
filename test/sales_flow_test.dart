import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:app_jspecas/core/config/dependecy_injection.dart';
import 'package:app_jspecas/core/data/datasources/rest_client.dart';
import 'package:app_jspecas/modules/sales/data/datasources/draft_local_datasource.dart';
import 'package:app_jspecas/modules/sales/data/datasources/sales_datasource.dart';
import 'package:app_jspecas/modules/sales/presentation/pages/sales_orders_page.dart';
// ignore: unused_import
import 'package:app_jspecas/modules/sales/presentation/pages/sale_detail_page.dart';

import 'customers_page_test.dart' show FakeRestClient;
import 'flow_shot.dart';

void register(FakeRestClient client) {
  if (getIt.isRegistered<RestClient>()) getIt.unregister<RestClient>();
  getIt.registerSingleton<RestClient>(client);
}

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

  group('modelos', () {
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
