// TEMPORARIO — verificacao do fluxo da empresa (B2B). Pode apagar.
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:app_jspecas/core/config/dependecy_injection.dart';
import 'package:app_jspecas/core/data/datasources/rest_client.dart';
import 'package:app_jspecas/core/routes/app_routes.dart';
import 'package:app_jspecas/modules/company/data/datasources/company_datasource.dart';
import 'package:app_jspecas/modules/company/presentation/pages/company_dashboard_page.dart';
import 'package:app_jspecas/modules/sales/presentation/pages/sales_orders_page.dart';

import 'customers_page_test.dart' show FakeRestClient;
import 'flow_shot.dart';

void register(FakeRestClient client) {
  if (getIt.isRegistered<RestClient>()) getIt.unregister<RestClient>();
  getIt.registerSingleton<RestClient>(client);
}

/// Resposta real medida em `GET /dashboard/company`.
Map<String, dynamic> resumoJson({
  num limite = 66000,
  bool temLimite = true,
  List<Map<String, dynamic>>? ultimos,
}) =>
    {
      'comprado_mes': 595.44,
      'pedidos_mes': 8,
      'pedidos_abertos': 36,
      'valor_aberto': 61891.58,
      'limite_credito': limite,
      'tem_limite': temLimite,
      'ultima_compra': '2026-07-21',
      'ultimos_pedidos': ultimos ??
          [
            {
              'nunota': 3368355,
              'dtneg': '2026-07-21',
              'valor': 119.52,
              'status': 'A',
            },
          ],
    };

void main() {
  tearDown(() {
    if (getIt.isRegistered<RestClient>()) getIt.unregister<RestClient>();
  });

  group('painel da empresa', () {
    testWidgets('mostra os cards com os numeros do ERP', (tester) async {
      final client =
          FakeRestClient(getResponses: {'/dashboard/company': resumoJson()});
      register(client);

      await tester.pumpWidget(
        const MaterialApp(home: CompanyDashboardPage(customerId: 23639)),
      );
      await tester.pumpAndSettle();

      expect(client.calls.first, contains('customer_id: 23639'));
      expect(find.text('Comprado no mês'), findsOneWidget);
      expect(find.textContaining('595,44'), findsOneWidget);
      expect(find.text('8 pedidos'), findsOneWidget);

      expect(find.text('Em aberto'), findsOneWidget);
      expect(find.text('36'), findsOneWidget);

      expect(find.text('Limite de crédito'), findsOneWidget);
      expect(find.textContaining('66.000,00'), findsOneWidget);

      expect(find.text('ÚLTIMOS PEDIDOS'), findsOneWidget);
      expect(find.text('Nº 3368355'), findsOneWidget);
      expect(tester.takeException(), isNull);
      await saveFlowShot(tester, 'empresa');
    });

    testWidgets('sem limite avaliado mostra travessao, nao R\$ 0,00',
        (tester) async {
      register(FakeRestClient(getResponses: {
        '/dashboard/company': resumoJson(limite: 0, temLimite: false),
      }));

      await tester.pumpWidget(
        const MaterialApp(home: CompanyDashboardPage(customerId: 23639)),
      );
      await tester.pumpAndSettle();

      // "R$ 0,00" leria como "sem crédito"; o certo e' "nao avaliado".
      expect(find.text('—'), findsOneWidget);
      expect(find.text('não avaliado'), findsOneWidget);
    });

    testWidgets('empresa sem pedidos nao quebra', (tester) async {
      register(FakeRestClient(getResponses: {
        '/dashboard/company': resumoJson(ultimos: []),
      }));

      await tester.pumpWidget(
        const MaterialApp(home: CompanyDashboardPage(customerId: 23639)),
      );
      await tester.pumpAndSettle();

      expect(find.text('Nenhum pedido ainda.'), findsOneWidget);
      expect(tester.takeException(), isNull);
    });
  });

  group('pedidos da empresa', () {
    testWidgets('lista por cliente e nao oferece novo pedido', (tester) async {
      final client = FakeRestClient(getResponses: {
        '/orders': [
          {
            'nunota': 3368355,
            'dtneg': '2026-07-21',
            'codparc': 23639,
            'nomeparc': 'AUTO ELETRICA POPULAR',
            'valor': 119.52,
            'status_desc': 'Aberto',
          },
        ],
      });
      register(client);

      await tester.pumpWidget(
        const MaterialApp(home: SalesOrdersPage(customerId: 23639)),
      );
      await tester.pumpAndSettle();

      expect(client.calls.first, contains('customer_id: 23639'));
      expect(find.text('AUTO ELETRICA POPULAR'), findsOneWidget);

      // No B2B a empresa ainda nao compra sozinha.
      expect(find.text('Novo pedido'), findsNothing);
    });
  });

  group('rotas', () {
    test('pedidos do fluxo novo nao colidem com o modulo antigo', () {
      // Dois GoRoute com o mesmo path se atropelam no go_router.
      expect(AppRoutes.salesOrders.path, isNot(AppRoutes.orders.path));
      expect(AppRoutes.companyHome.path, isNot(AppRoutes.orders.path));
    });
  });

  group('modelos', () {
    test('CompanySummary le o retorno real', () {
      final resumo = CompanySummary.fromJson(resumoJson());

      expect(resumo.compradoMes, 595.44);
      expect(resumo.pedidosAbertos, 36);
      expect(resumo.temLimite, isTrue);
      expect(resumo.ultimaCompra, DateTime(2026, 7, 21));
      expect(resumo.ultimosPedidos.single.nunota, 3368355);
    });
  });
}
