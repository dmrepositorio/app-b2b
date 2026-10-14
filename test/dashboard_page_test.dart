// TEMPORARIO — verificacao do dashboard. Pode apagar.
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:app_jspecas/core/auth/app_permissions.dart';
import 'package:app_jspecas/modules/dashboard/data/datasources/dashboard_datasource.dart';
import 'package:app_jspecas/modules/dashboard/data/datasources/goal_datasource.dart';
import 'package:app_jspecas/modules/dashboard/presentation/pages/dashboard_page.dart';

import 'flow_shot.dart';

const _permissoes = [
  AppPermissions.catalogoVer,
  AppPermissions.clientesVer,
  AppPermissions.pedidosVer,
  AppPermissions.agendaVer,
  AppPermissions.dashboardVer,
];

void main() {
  Widget boot() => const MaterialApp(
        debugShowCheckedModeBanner: false,
        home: DashboardPage(
          userName: 'Gilliard Damaceno',
          permissions: _permissoes,
          summary: DashboardSummary(
            realizado: 48250.00,
            meta: 75000.00,
            visitasAgendadas: 6,
          ),
        ),
      );

  testWidgets('mostra os tres cards com os valores', (tester) async {
    await tester.pumpWidget(boot());

    expect(find.text('Gilliard Damaceno'), findsOneWidget);

    expect(find.text('Realizado no mês'), findsOneWidget);
    expect(find.textContaining('48.250,00'), findsOneWidget);
    expect(find.text('64% da meta'), findsOneWidget);

    expect(find.text('Meta do mês'), findsOneWidget);
    expect(find.textContaining('75.000,00'), findsOneWidget);
    expect(find.textContaining('Faltam'), findsOneWidget);

    expect(find.text('Próximas visitas'), findsOneWidget);
    expect(find.text('6 agendadas'), findsOneWidget);
    await saveFlowShot(tester, 'home');
  });

  testWidgets('rodape tem Inicio, Clientes, Visitas, Pedidos e Perfil',
      (tester) async {
    await tester.pumpWidget(boot());

    expect(find.text('Início'), findsOneWidget);
    expect(find.text('Clientes'), findsOneWidget);
    expect(find.text('Visitas'), findsWidgets);
    expect(find.text('Pedidos'), findsOneWidget);
    expect(find.text('Perfil'), findsOneWidget);

    // Pedidos agora abre a tela do fluxo novo, nao mais o aviso de "em breve".
    await tester.tap(find.text('Pedidos'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 400));

    expect(find.byTooltip('Novo pedido'), findsOneWidget);
    expect(find.textContaining('ainda não está disponível'), findsNothing);
  });

  testWidgets('rodape cabe em 360x640 sem estourar', (tester) async {
    tester.view.physicalSize = const Size(360, 640);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.reset);

    await tester.pumpWidget(boot());
    await tester.pumpAndSettle();

    // Tres botoes num rodape estreito e' onde overflow costuma aparecer.
    expect(find.text('Visitas'), findsWidgets);
    expect(tester.takeException(), isNull);
  });

  testWidgets('barra de pesquisa visivel e permite digitar', (tester) async {
    await tester.pumpWidget(boot());

    expect(find.byType(TextField), findsOneWidget);
    expect(find.text('Buscar clientes, pedidos, peças…'), findsOneWidget);

    await tester.enterText(find.byType(TextField), 'parafuso');
    await tester.pump();
    expect(find.text('parafuso'), findsOneWidget);
  });

  Widget bootComSummary(DashboardSummary summary) => MaterialApp(
        debugShowCheckedModeBanner: false,
        home: DashboardPage(
          userName: 'Gilliard',
          permissions: _permissoes,
          summary: summary,
        ),
      );

  group('meta do mes', () {
    testWidgets('vendedor sem meta nao mostra percentual nem barra',
        (tester) async {
      await tester.pumpWidget(bootComSummary(const DashboardSummary(
        realizado: 26930.13,
        meta: 0,
        visitasAgendadas: 0,
        temMeta: false,
      )));

      // Meta zerada nao pode virar "0% da meta" nem "Meta atingida".
      expect(find.text('Sem meta definida para este mês'), findsOneWidget);
      expect(find.text('—'), findsOneWidget);
      expect(find.textContaining('% da meta'), findsNothing);
      expect(find.textContaining('Meta atingida'), findsNothing);
      expect(find.byType(LinearProgressIndicator), findsNothing);

      // O realizado continua valendo: so a meta que nao existe.
      expect(find.textContaining('26.930,13'), findsOneWidget);
    });

    testWidgets('meta superada passa de 100% sem estourar a barra',
        (tester) async {
      await tester.pumpWidget(bootComSummary(const DashboardSummary(
        realizado: 274305.43,
        meta: 260000.00,
        visitasAgendadas: 0,
      )));

      expect(find.text('106% da meta'), findsOneWidget);
      expect(find.text('Meta atingida'), findsOneWidget);

      // A barra satura em 1.0; o percentual no texto e' que passa de 100.
      final barra = tester.widget<LinearProgressIndicator>(
        find.byType(LinearProgressIndicator),
      );
      expect(barra.value, 1.0);
    });

    testWidgets('meta alta nao quebra em duas linhas num celular estreito',
        (tester) async {
      tester.view.physicalSize = const Size(360, 640);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.reset);

      await tester.pumpWidget(bootComSummary(const DashboardSummary(
        realizado: 274305.43,
        meta: 260000.00,
        visitasAgendadas: 0,
      )));
      await tester.pumpAndSettle();

      // O card ocupa meia tela. Quebrado, o valor viraria "R$ 260.000,0" e
      // "0" em linhas separadas — o dobro da altura de uma linha.
      final valor = find.textContaining('260.000,00');
      expect(valor, findsOneWidget);
      expect(tester.getSize(valor).height, lessThan(40));
    });

    testWidgets('carga atrasada avisa a data', (tester) async {
      await tester.pumpWidget(bootComSummary(DashboardSummary(
        realizado: 1000,
        meta: 2000,
        visitasAgendadas: 0,
        desatualizadoEm: DateTime(2025, 10, 31),
      )));

      // Ano diferente do corrente: precisa aparecer, senao "31/10" passa por
      // dado desta semana.
      expect(find.text('Atualizado em 31/10/2025'), findsOneWidget);
    });

    testWidgets('carga atrasada dentro do ano dispensa o ano', (tester) async {
      final esteAno = DateTime(DateTime.now().year, 1, 5);

      await tester.pumpWidget(bootComSummary(DashboardSummary(
        realizado: 1000,
        meta: 2000,
        visitasAgendadas: 0,
        desatualizadoEm: esteAno,
      )));

      expect(find.text('Atualizado em 05/01'), findsOneWidget);
    });

    testWidgets('carga de hoje nao polui o card com data', (tester) async {
      await tester.pumpWidget(bootComSummary(const DashboardSummary(
        realizado: 1000,
        meta: 2000,
        visitasAgendadas: 0,
      )));

      expect(find.textContaining('Atualizado em'), findsNothing);
    });
  });

  group('SalesGoal.fromJson', () {
    test('le o retorno da API', () {
      final goal = SalesGoal.fromJson(const {
        'tem_meta': true,
        'meta_mes': 260000,
        'realizado_mes': 274305.43,
        'datamov': '2025-10-31',
      });

      expect(goal.temMeta, isTrue);
      expect(goal.meta, 260000);
      expect(goal.realizado, 274305.43);
      expect(goal.datamov, DateTime(2025, 10, 31));
    });

    test('vendedor fora da carga vem sem numeros', () {
      final goal = SalesGoal.fromJson(const {
        'tem_meta': false,
        'meta_mes': null,
        'realizado_mes': null,
      });

      expect(goal.temMeta, isFalse);
      expect(goal.meta, 0);
      expect(goal.realizado, 0);
      expect(goal.datamov, isNull);
    });
  });

  group('pendencias', () {
    // Formato igual ao que /dashboard/seller devolve (title/subtitle prontos).
    const comPendencias = DashboardSummary(
      realizado: 48250.00,
      meta: 75000.00,
      visitasAgendadas: 2,
      checkups: [
        DashboardPendingItem(
          title: 'Auto Peças Centro',
          subtitle: 'Última visita há 12 dias',
          codparc: 10,
        ),
        DashboardPendingItem(
          title: 'Mecânica Sul',
          subtitle: 'Sem check-in registrado',
          codparc: 11,
        ),
        DashboardPendingItem(
          title: 'Distribuidora Norte',
          subtitle: 'Check-in recente',
          codparc: 12,
        ),
      ],
      followups: [
        DashboardPendingItem(
          title: 'Retífica Paulista',
          subtitle: 'Atrasada · há 2 dias',
          visitId: 7,
        ),
        DashboardPendingItem(
          title: 'Moto Peças Leste',
          subtitle: 'Hoje · 14:00',
          visitId: 8,
        ),
      ],
    );

    testWidgets('mostra checkups e follow-ups da API com contador',
        (tester) async {
      await tester.pumpWidget(bootComSummary(comPendencias));

      await tester.scrollUntilVisible(
        find.text('Auto Peças Centro'),
        200,
        scrollable: _lista,
      );
      expect(find.text('Check-ins pendentes'), findsOneWidget);
      expect(find.text('3'), findsOneWidget);

      await tester.scrollUntilVisible(
        find.text('Moto Peças Leste'),
        200,
        scrollable: _lista,
      );
      expect(find.text('Follow-ups pendentes'), findsOneWidget);
      expect(find.text('2'), findsOneWidget);
      expect(find.text('Atrasada · há 2 dias'), findsOneWidget);

      // Atrasado sai em vermelho, o resto no cinza.
      final atrasada = tester.widget<Text>(find.text('Atrasada · há 2 dias'));
      expect(atrasada.style?.color, isNot(tester
          .widget<Text>(find.text('Hoje · 14:00'))
          .style
          ?.color));

      await tester.drag(_lista, const Offset(0, 300));
      await tester.pumpAndSettle();
      await saveFlowShot(tester, 'home_pendencias');
    });

    testWidgets('sem pendencias mostra estado vazio, sem contador',
        (tester) async {
      await tester.pumpWidget(boot());

      await tester.scrollUntilVisible(
        find.text('Nenhum follow-up pendente.'),
        200,
        scrollable: _lista,
      );

      expect(find.text('Nenhum cliente sem check-in há mais de 30 dias.'), findsOneWidget);
      expect(find.text('0'), findsNothing);
      // O grafico "Evolucao semanal" do design nao tem fonte: nao aparece.
      expect(find.text('Evolução semanal'), findsNothing);
    });
  });

  testWidgets('FAB abre a gaveta de Acoes rapidas', (tester) async {
    await tester.pumpWidget(boot());

    await tester.tap(find.byTooltip('Ações rápidas'));
    await tester.pumpAndSettle();

    expect(find.text('Ações rápidas'), findsWidgets);
    expect(find.text('Novo pedido'), findsOneWidget);
    expect(find.text('Catálogo e tabela do cliente'), findsOneWidget);
    expect(find.text('Nova visita'), findsOneWidget);
    expect(find.text('Agendar na carteira'), findsOneWidget);
    expect(find.text('Novo cliente'), findsOneWidget);
    expect(find.text('Cadastro PJ do varejo'), findsOneWidget);
    await saveFlowShot(tester, 'acoes_rapidas');
  });

  testWidgets('carga de hoje mostra a hora da atualizacao', (tester) async {
    final agora = DateTime.now();
    final hoje = DateTime(agora.year, agora.month, agora.day, 13, 50);

    await tester.pumpWidget(bootComSummary(DashboardSummary(
      realizado: 1000,
      meta: 2000,
      visitasAgendadas: 0,
      atualizadoEm: hoje,
    )));

    expect(find.text('Atualizado hoje, 13:50'), findsOneWidget);
  });

  testWidgets('sem overflow em 360x640 com a busca visivel', (tester) async {
    tester.view.physicalSize = const Size(360, 640);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.reset);

    await tester.pumpWidget(boot());
    await tester.pumpAndSettle();

    expect(find.byType(TextField), findsOneWidget);
    expect(tester.takeException(), isNull);
  });
}

/// A lista da home (a busca do topo também tem um Scrollable, do TextField).
final _lista = find
    .descendant(
      of: find.byType(ListView).first,
      matching: find.byType(Scrollable),
    )
    .first;
