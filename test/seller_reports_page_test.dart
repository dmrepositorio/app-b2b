import 'dart:async';

import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:app_jspecas/core/data/datasources/rest_client.dart';
import 'package:app_jspecas/core/errors/exceptions.dart';
import 'package:app_jspecas/modules/dashboard/data/datasources/dashboard_datasource.dart';
import 'package:app_jspecas/modules/dashboard/data/datasources/goal_datasource.dart';
import 'package:app_jspecas/modules/dashboard/presentation/pages/seller_reports_page.dart';
import 'package:app_jspecas/modules/sales/data/datasources/plate_history_local_datasource.dart';

/// RestClient de teste que grava exatamente `path` e `queryParameters` de cada
/// GET e permite responder de forma síncrona ou controlada via Completer.
class _RecordingRestClient implements RestClient {
  final Future<dynamic> Function(
    String path,
    Map<String, dynamic>? queryParameters,
  ) onGet;

  final List<({String path, Map<String, dynamic>? queryParameters})>
      getCalls = [];

  _RecordingRestClient({required this.onGet});

  @override
  Future<dynamic> get(
    String path, {
    Map<String, dynamic>? queryParameters,
    Map<String, dynamic>? headers,
  }) {
    getCalls.add((
      path: path,
      queryParameters: queryParameters == null
          ? null
          : Map<String, dynamic>.from(queryParameters),
    ));
    return onGet(path, queryParameters);
  }

  @override
  Future<dynamic> post(
    String path, {
    Map<String, dynamic>? queryParameters,
    Map<String, dynamic>? headers,
    dynamic body,
  }) =>
      throw UnimplementedError();

  @override
  Future<dynamic> put(
    String path, {
    Map<String, dynamic>? queryParameters,
    Map<String, dynamic>? headers,
    dynamic body,
  }) =>
      throw UnimplementedError();

  @override
  Future<dynamic> patch(
    String path, {
    Map<String, dynamic>? queryParameters,
    Map<String, dynamic>? headers,
    dynamic body,
  }) =>
      throw UnimplementedError();

  @override
  Future<dynamic> delete(
    String path, {
    Map<String, dynamic>? queryParameters,
    Map<String, dynamic>? headers,
  }) =>
      throw UnimplementedError();

  @override
  Future<void> download(
    String path, {
    Map<String, dynamic>? queryParameters,
    Map<String, dynamic>? headers,
    required String savePath,
  }) =>
      throw UnimplementedError();

  @override
  Future<Response<List<int>>> downloadList(
    String path, {
    Map<String, dynamic>? queryParameters,
    Map<String, dynamic>? headers,
  }) =>
      throw UnimplementedError();
}

Map<String, dynamic> _payloadMesAtual({
  double realizado = 48250.0,
  double meta = 75000.0,
  int visitas = 6,
  int? pedidosHoje = 3,
  double? pedidosHojeValor = 4120.5,
  int? pedidosMes = 28,
  double? pedidosMesValor = 52300.0,
}) =>
    {
      'visitas_agendadas': visitas,
      'meta': {
        'tem_meta': true,
        'meta_mes': meta,
        'realizado_mes': realizado,
        'percentual': 64.3,
        'falta': meta - realizado,
        'meta_dia': 3500.0,
        'venda_dia': 2100.0,
        'dias_restantes': 12,
        'venda_mes': realizado,
        'pedidos_faturar': 8900.0,
        'devolucao_mes': 450.0,
        'excedente_mes': 1200.0,
        'pedidos_hoje': pedidosHoje,
        'pedidos_hoje_valor': pedidosHojeValor,
        'pedidos_mes': pedidosMes,
        'pedidos_mes_valor': pedidosMesValor,
        'datamov': '2026-12-02',
      },
      'checkups_pendentes': const <dynamic>[],
      'followups_pendentes': const <dynamic>[],
    };

Map<String, dynamic> _payloadMesFechadoComCincoZeros({
  double realizado = 91500.0,
  double meta = 80000.0,
  int visitas = 14,
  int? pedidosMes = 42,
  double? pedidosMesValor = 95400.0,
}) =>
    {
      'visitas_agendadas': visitas,
      'meta': {
        'tem_meta': true,
        'meta_mes': meta,
        'realizado_mes': realizado,
        'percentual': 114.4,
        'falta': 0,
        // Os 5 zeros literais que a API devolve em mês fechado:
        'venda_dia': 0,
        'meta_dia': 0,
        'pedidos_faturar': 0,
        'pedidos_hoje': 0,
        'pedidos_hoje_valor': 0,
        'dias_restantes': 0,
        'venda_mes': realizado,
        'devolucao_mes': 1100.0,
        'excedente_mes': 3200.0,
        'pedidos_mes': pedidosMes,
        'pedidos_mes_valor': pedidosMesValor,
        // Último dia do mês devolvido pela API em mês fechado:
        'datamov': '2026-11-30',
      },
      'checkups_pendentes': const <dynamic>[],
      'followups_pendentes': const <dynamic>[],
    };

void main() {
  final dez2026 = DateTime(2026, 12, 2, 10, 0);

  group('DashboardDatasource.bySeller', () {
    test('sem mes e com o mes corrente nao envia parametro mes', () async {
      final client = _RecordingRestClient(
        onGet: (_, __) async => _payloadMesAtual(),
      );
      final ds = DashboardDatasource(
        restClient: client,
        agora: () => dez2026,
      );

      await ds.bySeller(414);
      await ds.bySeller(414, mes: DateTime(2026, 12, 1));
      await ds.bySeller(414, mes: DateTime(2026, 12, 28));

      expect(client.getCalls, hasLength(3));
      for (final call in client.getCalls) {
        expect(call.path, '/dashboard/seller');
        expect(call.queryParameters, {'seller_id': 414});
        expect(call.queryParameters!.containsKey('mes'), isFalse);
      }
    });

    test('com mes passado envia mes no formato AAAA-MM com zero a esquerda',
        () async {
      final client = _RecordingRestClient(
        onGet: (_, __) async => _payloadMesFechadoComCincoZeros(),
      );
      final ds = DashboardDatasource(
        restClient: client,
        agora: () => dez2026,
      );

      await ds.bySeller(414, mes: DateTime(2026, 11, 1));
      await ds.bySeller(414, mes: DateTime(2026, 3, 1));

      expect(client.getCalls, hasLength(2));
      expect(
        client.getCalls[0].queryParameters,
        {'seller_id': 414, 'mes': '2026-11'},
      );
      expect(
        client.getCalls[1].queryParameters,
        {'seller_id': 414, 'mes': '2026-03'},
      );
    });

    test(
        'decide mes corrente por Brasilia (UTC-3): 01/jan 02:30 UTC ainda e dezembro',
        () async {
      final client = _RecordingRestClient(
        onGet: (_, __) async => _payloadMesAtual(),
      );
      // 31/dez/2026 23:30 em Brasília = 01/jan/2027 02:30 UTC
      final dsAntesMeiaNoite = DashboardDatasource(
        restClient: client,
        agora: () => DateTime.utc(2027, 1, 1, 2, 30),
      );

      await dsAntesMeiaNoite.bySeller(414, mes: DateTime(2026, 12, 1));
      await dsAntesMeiaNoite.bySeller(414, mes: DateTime(2026, 11, 1));

      expect(client.getCalls, hasLength(2));
      expect(client.getCalls[0].queryParameters, {'seller_id': 414});
      expect(
        client.getCalls[1].queryParameters,
        {'seller_id': 414, 'mes': '2026-11'},
      );

      // 01/jan/2027 00:00 em Brasília = 01/jan/2027 03:00 UTC
      final dsVirada = DashboardDatasource(
        restClient: client,
        agora: () => DateTime.utc(2027, 1, 1, 3, 0),
      );

      await dsVirada.bySeller(414, mes: DateTime(2027, 1, 1));
      await dsVirada.bySeller(414, mes: DateTime(2026, 12, 1));

      expect(client.getCalls, hasLength(4));
      expect(client.getCalls[2].queryParameters, {'seller_id': 414});
      expect(
        client.getCalls[3].queryParameters,
        {'seller_id': 414, 'mes': '2026-12'},
      );
    });
  });

  group('SalesGoal.fromJson semLinha', () {
    test('marca semLinha quando meta_mes e realizado_mes sao ambos nulos', () {
      final goal = SalesGoal.fromJson(const {
        'tem_meta': false,
        'meta_mes': null,
        'realizado_mes': null,
      });

      expect(goal.temMeta, isFalse);
      expect(goal.semLinha, isTrue);
      expect(goal.meta, 0);
      expect(goal.realizado, 0);
    });

    test('tem_meta=false com meta_mes e realizado_mes numericos nao e semLinha',
        () {
      final goal = SalesGoal.fromJson(const {
        'tem_meta': false,
        'meta_mes': 0,
        'realizado_mes': 1500.5,
        'venda_mes': 1500.5,
        'pedidos_mes': 3,
        'pedidos_mes_valor': 1500.5,
      });

      expect(goal.temMeta, isFalse);
      expect(goal.semLinha, isFalse);
      expect(goal.meta, 0);
      expect(goal.realizado, 1500.5);
      expect(goal.vendaMes, 1500.5);
      expect(goal.pedidosMes, 3);
      expect(goal.pedidosMesValor, 1500.5);
    });
  });

  group('SellerReportsPage helpers de mes', () {
    test('gera 12 meses com o corrente primeiro mesmo no dia 31 e virada de ano',
        () {
      final meses = SellerReportsPage.ultimosDozeMeses(DateTime(2026, 3, 31));

      expect(meses, hasLength(12));
      expect(meses.first, DateTime(2026, 3, 1));
      expect(meses[1], DateTime(2026, 2, 1));
      expect(meses[2], DateTime(2026, 1, 1));
      expect(meses[3], DateTime(2025, 12, 1));
      expect(meses.last, DateTime(2025, 4, 1));
    });

    test('formata mes por extenso em portugues', () {
      expect(
        SellerReportsPage.formatarMesExtenso(DateTime(2026, 12, 1)),
        'dezembro de 2026',
      );
      expect(
        SellerReportsPage.formatarMesExtenso(DateTime(2026, 3, 1)),
        'março de 2026',
      );
      expect(
        SellerReportsPage.formatarMesExtenso(DateTime(2026, 1, 1)),
        'janeiro de 2026',
      );
    });
  });

  group('SellerReportsPage widget', () {
    Widget montarTela({
      required RestClient client,
      DateTime Function()? agora,
      Future<List<PlateHistoryEntry>> Function()? carregarPlacas,
    }) {
      return MaterialApp(
        home: SellerReportsPage(
          sellerId: 414,
          restClient: client,
          agora: agora ?? () => dez2026,
          carregarPlacas: carregarPlacas ?? () async => const [],
        ),
      );
    }

    testWidgets(
        'abre no mes corrente sem mandar mes, lista 12 meses no seletor e mostra todas as linhas',
        (tester) async {
      tester.view.physicalSize = const Size(1000, 2000);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.reset);

      final client = _RecordingRestClient(
        onGet: (_, __) async => _payloadMesAtual(),
      );

      await tester.pumpWidget(montarTela(client: client));
      await tester.pumpAndSettle();

      // Mes corrente selecionado e visivel, chamada identica a atual (sem mes).
      expect(find.text('dezembro de 2026'), findsOneWidget);
      expect(client.getCalls, hasLength(1));
      expect(client.getCalls.single.queryParameters, {'seller_id': 414});

      // Cards e linhas do mes corrente.
      expect(find.text('Meta do mês'), findsOneWidget);
      expect(find.text('Visitas agendadas: '), findsOneWidget);
      expect(find.text('Pedidos hoje'), findsOneWidget);
      expect(find.text('Pedidos no mês'), findsOneWidget);
      expect(find.text('Venda hoje (faturada)'), findsOneWidget);
      expect(find.text('Meta do dia'), findsOneWidget);
      expect(find.text('Venda no mês (faturada)'), findsOneWidget);
      expect(find.text('A faturar (liberados)'), findsOneWidget);
      expect(find.text('Devoluções no mês'), findsOneWidget);
      expect(find.text('Donos MC'), findsOneWidget);
      expect(find.text('Dias úteis restantes'), findsOneWidget);
      expect(find.text('Carga ERP'), findsOneWidget);
      expect(find.text('02/12/2026'), findsOneWidget);
      expect(find.text('Mês fechado'), findsNothing);

      // Abre o seletor e verifica os 12 meses (corrente primeiro, jan/2026 ultimo).
      await tester.tap(find.byKey(const Key('seletor_mes_relatorio')));
      await tester.pumpAndSettle();

      expect(find.text('Selecionar mês'), findsOneWidget);
      expect(find.text('Atual'), findsOneWidget);
      expect(find.byType(ListTile), findsNWidgets(12));
      expect(find.text('novembro de 2026'), findsOneWidget);
      expect(find.text('janeiro de 2026'), findsOneWidget);
    });

    testWidgets(
        'mes fechado com os 5 zeros esconde linhas diarias e Carga ERP, mostra Mes fechado e Visitas no mes',
        (tester) async {
      tester.view.physicalSize = const Size(1000, 2000);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.reset);

      final client = _RecordingRestClient(
        onGet: (_, query) async {
          if (query?['mes'] == '2026-11') {
            return _payloadMesFechadoComCincoZeros();
          }
          return _payloadMesAtual();
        },
      );

      await tester.pumpWidget(montarTela(client: client));
      await tester.pumpAndSettle();

      // Troca para novembro de 2026.
      await tester.tap(find.byKey(const Key('seletor_mes_relatorio')));
      await tester.pumpAndSettle();
      await tester.tap(find.text('novembro de 2026'));
      await tester.pumpAndSettle();

      expect(client.getCalls, hasLength(2));
      expect(
        client.getCalls[1].queryParameters,
        {'seller_id': 414, 'mes': '2026-11'},
      );

      // Linhas proibidas em mes fechado NAO aparecem (os 5 zeros + Carga ERP).
      expect(find.text('Pedidos hoje'), findsNothing);
      expect(find.text('Venda hoje (faturada)'), findsNothing);
      expect(find.text('Meta do dia'), findsNothing);
      expect(find.text('A faturar (liberados)'), findsNothing);
      expect(find.text('Carga ERP'), findsNothing);
      expect(find.text('30/11/2026'), findsNothing);
      expect(find.text('Dias úteis restantes'), findsNothing);
      expect(find.text('Visitas agendadas: '), findsNothing);

      // Rótulos e valores corretos de mes fechado.
      expect(find.text('Meta de novembro de 2026'), findsOneWidget);
      expect(find.text('Visitas no mês: '), findsOneWidget);
      expect(find.text('14'), findsOneWidget);
      expect(find.text('Mês fechado'), findsOneWidget);
      expect(find.text('Pedidos no mês'), findsOneWidget);
      expect(find.textContaining('42 ·'), findsOneWidget);
      expect(find.textContaining('95.400,00'), findsOneWidget);
      expect(find.text('Venda no mês (faturada)'), findsOneWidget);
      expect(find.textContaining('91.500,00'), findsWidgets);
      expect(find.text('Devoluções no mês'), findsOneWidget);
      expect(find.text('Donos MC'), findsOneWidget);
    });

    testWidgets('pedidos com quantidade ou valor null mostram traco e nunca 0',
        (tester) async {
      tester.view.physicalSize = const Size(1000, 2000);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.reset);

      final client = _RecordingRestClient(
        onGet: (_, query) async {
          if (query?['mes'] == '2026-11') {
            return _payloadMesFechadoComCincoZeros(
              pedidosMes: null,
              pedidosMesValor: null,
            );
          }
          return _payloadMesAtual(
            pedidosHoje: null,
            pedidosHojeValor: 1500.0,
            pedidosMes: 7,
            pedidosMesValor: null,
          );
        },
      );

      await tester.pumpWidget(montarTela(client: client));
      await tester.pumpAndSettle();

      // pedidos_hoje null + valor 1500 => "— · R$ 1.500,00" (nunca "0 · R$ ...")
      expect(find.textContaining('— ·'), findsOneWidget);
      expect(find.textContaining('1.500,00'), findsOneWidget);
      expect(
        find.byWidgetPredicate(
          (w) => w is Text && (w.data?.startsWith('0 ·') ?? false),
        ),
        findsNothing,
      );

      // pedidos_mes 7 + valor null => "7 · —" (nunca "7 · R$ 0,00")
      expect(find.text('7 · —'), findsOneWidget);

      // Troca para mes fechado com ambos null => "—"
      await tester.tap(find.byKey(const Key('seletor_mes_relatorio')));
      await tester.pumpAndSettle();
      await tester.tap(find.text('novembro de 2026'));
      await tester.pumpAndSettle();

      expect(find.text('—'), findsOneWidget);
      expect(
        find.byWidgetPredicate(
          (w) => w is Text && (w.data?.startsWith('0 ·') ?? false),
        ),
        findsNothing,
      );
    });

    testWidgets('mes sem dados mostra estado vazio sem erro', (tester) async {
      final client = _RecordingRestClient(
        onGet: (_, query) async {
          if (query?['mes'] == '2026-11') {
            return {
              'visitas_agendadas': 0,
              'meta': null,
              'checkups_pendentes': const <dynamic>[],
              'followups_pendentes': const <dynamic>[],
            };
          }
          if (query?['mes'] == '2026-10') {
            return {
              'visitas_agendadas': 0,
              'meta': {
                'tem_meta': false,
                'meta_mes': null,
                'realizado_mes': null,
              },
              'checkups_pendentes': const <dynamic>[],
              'followups_pendentes': const <dynamic>[],
            };
          }
          return _payloadMesAtual();
        },
      );

      await tester.pumpWidget(montarTela(client: client));
      await tester.pumpAndSettle();

      // Caso 1: meta ausente (null)
      await tester.tap(find.byKey(const Key('seletor_mes_relatorio')));
      await tester.pumpAndSettle();
      await tester.tap(find.text('novembro de 2026'));
      await tester.pumpAndSettle();

      expect(find.text('Sem dados para novembro de 2026'), findsOneWidget);
      expect(find.text('Detalhamento'), findsNothing);
      expect(find.textContaining('Não foi possível'), findsNothing);

      // Caso 2: meta presente sem linha (tem_meta=false, meta_mes=null, realizado_mes=null)
      await tester.tap(find.byKey(const Key('seletor_mes_relatorio')));
      await tester.pumpAndSettle();
      await tester.tap(find.text('outubro de 2026'));
      await tester.pumpAndSettle();

      expect(find.text('Sem dados para outubro de 2026'), findsOneWidget);
      expect(find.text('Detalhamento'), findsNothing);
      expect(find.textContaining('Não foi possível'), findsNothing);
    });

    testWidgets(
        'tem_meta=false com numeros mostra aviso de sem meta e Detalhamento no mes corrente e no fechado',
        (tester) async {
      tester.view.physicalSize = const Size(1000, 2000);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.reset);

      Map<String, dynamic> payloadSemMetaComVendas({required int visitas}) => {
            'visitas_agendadas': visitas,
            'meta': {
              'tem_meta': false,
              'meta_mes': 0,
              'realizado_mes': 1500.5,
              'venda_mes': 1500.5,
              'pedidos_mes': 3,
              'pedidos_mes_valor': 1500.5,
            },
            'checkups_pendentes': const <dynamic>[],
            'followups_pendentes': const <dynamic>[],
          };

      final client = _RecordingRestClient(
        onGet: (_, query) async {
          if (query?['mes'] == '2026-11') {
            return payloadSemMetaComVendas(visitas: 4);
          }
          return payloadSemMetaComVendas(visitas: 2);
        },
      );

      await tester.pumpWidget(montarTela(client: client));
      await tester.pumpAndSettle();

      // Mês corrente: aviso de sem meta (como na base) + Detalhamento + números.
      expect(find.text('Meta do mês'), findsOneWidget);
      expect(
        find.text('Vendedor sem meta cadastrada no ERP.'),
        findsOneWidget,
      );
      expect(find.text('Visitas agendadas: '), findsOneWidget);
      expect(find.text('Detalhamento'), findsOneWidget);
      expect(find.text('Pedidos hoje'), findsOneWidget);
      expect(find.text('Venda hoje (faturada)'), findsOneWidget);
      expect(find.text('Meta do dia'), findsOneWidget);
      expect(find.text('A faturar (liberados)'), findsOneWidget);
      expect(find.text('Pedidos no mês'), findsOneWidget);
      expect(find.textContaining('3 ·'), findsOneWidget);
      expect(find.text('Venda no mês (faturada)'), findsOneWidget);
      expect(find.textContaining('1.500,50'), findsNWidgets(2));
      expect(find.textContaining('Sem dados'), findsNothing);
      expect(find.text('Mês fechado'), findsNothing);

      // Troca para mês fechado (novembro de 2026).
      await tester.tap(find.byKey(const Key('seletor_mes_relatorio')));
      await tester.pumpAndSettle();
      await tester.tap(find.text('novembro de 2026'));
      await tester.pumpAndSettle();

      // Mês fechado: aviso de sem meta + Detalhamento + números, escondendo linhas diárias.
      expect(find.text('Meta de novembro de 2026'), findsOneWidget);
      expect(
        find.text('Vendedor sem meta cadastrada no ERP.'),
        findsOneWidget,
      );
      expect(find.text('Visitas no mês: '), findsOneWidget);
      expect(find.text('Detalhamento'), findsOneWidget);
      expect(find.text('Pedidos no mês'), findsOneWidget);
      expect(find.textContaining('3 ·'), findsOneWidget);
      expect(find.text('Venda no mês (faturada)'), findsOneWidget);
      expect(find.textContaining('1.500,50'), findsNWidgets(2));
      expect(find.text('Mês fechado'), findsOneWidget);
      expect(find.textContaining('Sem dados'), findsNothing);
      expect(find.text('Pedidos hoje'), findsNothing);
      expect(find.text('Venda hoje (faturada)'), findsNothing);
      expect(find.text('Meta do dia'), findsNothing);
      expect(find.text('A faturar (liberados)'), findsNothing);
      expect(find.text('Dias úteis restantes'), findsNothing);
      expect(find.text('Carga ERP'), findsNothing);
    });

    testWidgets(
        'usa Brasilia (UTC-3) na tela: 01/jan 02:30 UTC abre em dezembro e monta 12 meses a partir de dezembro',
        (tester) async {
      tester.view.physicalSize = const Size(1000, 2000);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.reset);

      final client = _RecordingRestClient(
        onGet: (_, __) async => _payloadMesAtual(),
      );

      await tester.pumpWidget(
        montarTela(
          client: client,
          // 31/dez/2026 23:30 em Brasília = 01/jan/2027 02:30 UTC
          agora: () => DateTime.utc(2027, 1, 1, 2, 30),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.text('dezembro de 2026'), findsOneWidget);
      expect(client.getCalls, hasLength(1));
      expect(client.getCalls.single.queryParameters, {'seller_id': 414});

      await tester.tap(find.byKey(const Key('seletor_mes_relatorio')));
      await tester.pumpAndSettle();

      expect(find.text('janeiro de 2027'), findsNothing);
      expect(find.text('dezembro de 2026'), findsWidgets);
      expect(find.text('janeiro de 2026'), findsOneWidget);
    });

    testWidgets('resposta velha nao sobrescreve a resposta do ultimo mes pedido',
        (tester) async {
      tester.view.physicalSize = const Size(1000, 2000);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.reset);

      final dezCompleter = Completer<Map<String, dynamic>>();
      final novCompleter = Completer<Map<String, dynamic>>();

      final client = _RecordingRestClient(
        onGet: (_, query) {
          if (query?['mes'] == '2026-11') return novCompleter.future;
          return dezCompleter.future;
        },
      );

      await tester.pumpWidget(montarTela(client: client));
      await tester.pump();

      // Primeira requisicao (dezembro) ainda pendente (spinner ativo);
      // troca rapido para novembro sem pumpAndSettle (spinner e' infinito).
      await tester.tap(find.byKey(const Key('seletor_mes_relatorio')));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 400));
      await tester.tap(find.text('novembro de 2026'));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 400));

      // Resposta de novembro chega primeiro.
      novCompleter.complete(
        _payloadMesFechadoComCincoZeros(realizado: 77777.0, meta: 80000.0),
      );
      await tester.pumpAndSettle();

      expect(find.text('Meta de novembro de 2026'), findsOneWidget);
      expect(find.textContaining('77.777,00'), findsWidgets);

      // Agora a resposta atrasada de dezembro chega: NAO pode sobrescrever.
      dezCompleter.complete(
        _payloadMesAtual(realizado: 11111.0, meta: 50000.0),
      );
      await tester.pumpAndSettle();

      expect(find.text('Meta de novembro de 2026'), findsOneWidget);
      expect(find.textContaining('77.777,00'), findsWidgets);
      expect(find.textContaining('11.111,00'), findsNothing);
      expect(find.text('Pedidos hoje'), findsNothing);
    });

    testWidgets('falha de rede ou API segue o tratamento de erro existente',
        (tester) async {
      final client = _RecordingRestClient(
        onGet: (_, __) async => throw const ServerException(
          statusCode: 500,
          title: 'Erro',
          message: 'Serviço temporariamente indisponível',
        ),
      );

      await tester.pumpWidget(montarTela(client: client));
      await tester.pumpAndSettle();

      expect(
        find.text('Serviço temporariamente indisponível'),
        findsOneWidget,
      );
      expect(find.textContaining('Sem dados para'), findsNothing);
    });

    testWidgets('mantem consultas de placa locais e nao estoura em 360x640',
        (tester) async {
      tester.view.physicalSize = const Size(360, 640);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.reset);

      final client = _RecordingRestClient(
        onGet: (_, query) async {
          if (query?['mes'] == '2026-11') {
            return _payloadMesFechadoComCincoZeros();
          }
          return _payloadMesAtual();
        },
      );

      await tester.pumpWidget(
        montarTela(
          client: client,
          carregarPlacas: () async => [
            PlateHistoryEntry(
              placa: 'ABC1D23',
              marca: 'VW',
              modelo: 'GOL',
              ano: '2022',
              consultadoEm: DateTime(2026, 12, 1, 14, 30),
            ),
          ],
        ),
      );
      await tester.pumpAndSettle();

      expect(tester.takeException(), isNull);

      await tester.tap(find.byKey(const Key('seletor_mes_relatorio')));
      await tester.pumpAndSettle();
      await tester.tap(find.text('novembro de 2026'));
      await tester.pumpAndSettle();

      await tester.scrollUntilVisible(
        find.text('ABC1D23'),
        200,
        scrollable: find.byType(Scrollable).first,
      );
      expect(find.text('Consultas de placa'), findsOneWidget);
      expect(find.text('ABC1D23'), findsOneWidget);
      expect(tester.takeException(), isNull);
    });
  });
}
