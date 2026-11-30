// TEMPORARIO — verificacao da agenda de visitas. Pode apagar.
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:app_jspecas/core/config/dependecy_injection.dart';
import 'package:app_jspecas/core/data/datasources/rest_client.dart';
import 'package:app_jspecas/core/errors/exceptions.dart';
import 'package:app_jspecas/modules/visit/data/datasources/visit_datasource.dart';
import 'package:app_jspecas/modules/visit/presentation/pages/visit_form_page.dart';
import 'package:app_jspecas/modules/visit/presentation/pages/visits_page.dart';

import 'customers_page_test.dart' show FakeRestClient;
import 'flow_shot.dart';

Map<String, dynamic> visitJson({
  int id = 1,
  String nome = 'Auto Eletrica Centroeste',
  String status = 'scheduled',
  String scheduledAt = '2026-07-23T17:30:00.000Z',
  String? notes = 'Levar catalogo',
  int? codparc,
}) =>
    {
      'id': id,
      'seller_id': 49,
      'codparc': codparc,
      'customer_name': nome,
      'phone': '6436561409',
      'scheduled_at': scheduledAt,
      'status': status,
      'notes': notes,
    };

void register(FakeRestClient client) {
  if (getIt.isRegistered<RestClient>()) getIt.unregister<RestClient>();
  getIt.registerSingleton<RestClient>(client);
}

void main() {
  tearDown(() {
    if (getIt.isRegistered<RestClient>()) getIt.unregister<RestClient>();
  });

  group('agenda de visitas', () {
    testWidgets('lista as visitas do vendedor', (tester) async {
      final client = FakeRestClient(getResponses: {
        '/visits': [
          visitJson(),
          visitJson(id: 2, nome: 'Satelite Norte', status: 'done'),
        ],
      });
      register(client);

      await tester.pumpWidget(const MaterialApp(
        home: VisitsPage(sellerId: 49),
      ));
      await tester.pumpAndSettle();

      expect(client.calls.first, contains('seller_id: 49'));
      expect(find.text('Auto Eletrica Centroeste'), findsOneWidget);
      expect(find.text('Satelite Norte'), findsOneWidget);
      // Concluida ganha o chip de situacao.
      expect(find.text('Realizada'), findsOneWidget);
      expect(tester.takeException(), isNull);
      await saveFlowShot(tester, 'visitas');
    });

    testWidgets('agenda vazia mostra mensagem', (tester) async {
      register(FakeRestClient(getResponses: {'/visits': []}));

      await tester.pumpWidget(const MaterialApp(
        home: VisitsPage(sellerId: 49),
      ));
      await tester.pumpAndSettle();

      expect(find.text('Nenhuma visita agendada.'), findsOneWidget);
    });

    testWidgets('tem o botao + para agendar', (tester) async {
      register(FakeRestClient(getResponses: {'/visits': []}));

      await tester.pumpWidget(const MaterialApp(
        home: VisitsPage(sellerId: 49),
      ));
      await tester.pumpAndSettle();

      expect(find.byType(FloatingActionButton), findsOneWidget);
      expect(find.byIcon(Icons.add_rounded), findsWidgets);
    });

    testWidgets('erro da API vira mensagem na tela', (tester) async {
      register(FakeRestClient(
        throwOnGet: const ServerException(
            statusCode: 500, title: 'Erro', message: 'Falha no servidor'),
      ));

      await tester.pumpWidget(const MaterialApp(
        home: VisitsPage(sellerId: 49),
      ));
      await tester.pumpAndSettle();

      expect(find.text('Falha no servidor'), findsOneWidget);
      expect(tester.takeException(), isNull);
    });

    testWidgets('concluir manda PUT com status done', (tester) async {
      final client = FakeRestClient(
        getResponses: {
          '/visits': [visitJson()],
        },
        putResponse: visitJson(status: 'done'),
      );
      register(client);

      await tester.pumpWidget(const MaterialApp(
        home: VisitsPage(sellerId: 49),
      ));
      await tester.pumpAndSettle();

      await tester.tap(find.byType(PopupMenuButton<String>));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Marcar como realizada'));
      await tester.pumpAndSettle();

      expect(client.putBodies['/visits/1'], {'status': 'done'});
    });

    testWidgets('excluir pede confirmacao antes', (tester) async {
      final client = FakeRestClient(getResponses: {
        '/visits': [visitJson()],
      });
      register(client);

      await tester.pumpWidget(const MaterialApp(
        home: VisitsPage(sellerId: 49),
      ));
      await tester.pumpAndSettle();

      await tester.tap(find.byType(PopupMenuButton<String>));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Excluir'));
      await tester.pumpAndSettle();

      expect(find.text('Excluir visita'), findsOneWidget);

      await tester.tap(find.text('Cancelar'));
      await tester.pumpAndSettle();

      // Desistiu: nada foi apagado.
      expect(client.calls.any((c) => c.startsWith('DELETE')), isFalse);
    });
  });

  group('formulario de visita', () {
    testWidgets('exige cliente, data e hora', (tester) async {
      register(FakeRestClient());

      await tester.pumpWidget(const MaterialApp(
        home: VisitFormPage(sellerId: 49),
      ));
      await tester.pumpAndSettle();

      await tester.tap(find.text('Agendar visita').last);
      await tester.pumpAndSettle();

      expect(find.text('Informe o cliente'), findsOneWidget);
    });

    testWidgets('novo agendamento segue o design e atalho preenche a data',
        (tester) async {
      register(FakeRestClient());
      tester.view
        ..physicalSize = const Size(780, 1688)
        ..devicePixelRatio = 2;
      addTearDown(tester.view.reset);

      await tester.pumpWidget(const MaterialApp(
        home: VisitFormPage(sellerId: 49),
      ));
      await tester.pumpAndSettle();

      expect(find.text('Selecionar da carteira'), findsOneWidget);
      expect(find.text('Prospect sem cadastro — digitar nome'), findsOneWidget);
      expect(find.text('Selecionar'), findsNWidgets(2));
      expect(find.text('Próx. semana'), findsOneWidget);
      expect(tester.takeException(), isNull);
      await saveFlowShot(tester, 'agendar_visita');

      await tester.tap(find.text('Amanhã'));
      await tester.pumpAndSettle();

      final amanha = DateTime.now().add(const Duration(days: 1));
      final esperado = '${amanha.day.toString().padLeft(2, '0')}/'
          '${amanha.month.toString().padLeft(2, '0')}/${amanha.year}';
      expect(find.text(esperado), findsOneWidget);
    });

    testWidgets('edicao abre preenchida', (tester) async {
      register(FakeRestClient());

      await tester.pumpWidget(MaterialApp(
        home: VisitFormPage(
          sellerId: 49,
          visit: Visit.fromJson(visitJson()),
        ),
      ));
      await tester.pumpAndSettle();

      expect(find.text('Editar visita'), findsOneWidget);
      expect(find.text('Auto Eletrica Centroeste'), findsOneWidget);
      expect(find.text('Levar catalogo'), findsOneWidget);
      expect(find.text('23/07/2026'), findsOneWidget);
    });
  });

  group('vinculo com cliente', () {
    testWidgets('prospect oferece cadastrar como cliente', (tester) async {
      register(FakeRestClient(getResponses: {
        '/visits': [visitJson()],
      }));

      await tester.pumpWidget(const MaterialApp(
        home: VisitsPage(sellerId: 49),
      ));
      await tester.pumpAndSettle();

      await tester.tap(find.byType(PopupMenuButton<String>));
      await tester.pumpAndSettle();

      expect(find.text('Cadastrar como cliente'), findsOneWidget);
    });

    testWidgets('quem ja e cliente nao oferece cadastro', (tester) async {
      register(FakeRestClient(getResponses: {
        '/visits': [visitJson(codparc: 21270)],
      }));

      await tester.pumpWidget(const MaterialApp(
        home: VisitsPage(sellerId: 49),
      ));
      await tester.pumpAndSettle();

      // Mostra o codigo do cliente na linha.
      expect(find.textContaining('#21270'), findsOneWidget);

      await tester.tap(find.byType(PopupMenuButton<String>));
      await tester.pumpAndSettle();

      expect(find.text('Cadastrar como cliente'), findsNothing);
    });

    testWidgets('buscar cliente preenche nome, telefone e vincula',
        (tester) async {
      final client = FakeRestClient(getResponses: {
        '/customers/lista': {
          'items': [
            {
              'codparc': 21270,
              'nomeparc': 'Auto Eletrica Centroeste',
              'razaosocial': 'GARUZI E GARUZI LTDA - ME',
              'cgc_cpf': '00194945000191',
              'telefone': '6436561409',
              'endereco': {'cep': '75813000'},
            },
          ],
          'total': 1,
          'pagina': 1,
          'limit': 50,
          'total_paginas': 1,
        },
      });
      register(client);
      // Tamanho de celular: no design o telefone fica no card Detalhes, abaixo
      // de Quando, e não aparece na janela padrão do teste (800x600).
      tester.view
        ..physicalSize = const Size(780, 1688)
        ..devicePixelRatio = 2;
      addTearDown(tester.view.reset);

      await tester.pumpWidget(const MaterialApp(
        home: VisitFormPage(sellerId: 49),
      ));
      await tester.pumpAndSettle();

      await tester.tap(find.byIcon(Icons.person_search_outlined));
      await tester.pumpAndSettle();

      await tester.tap(find.text('Auto Eletrica Centroeste').last);
      await tester.pumpAndSettle();

      expect(find.text('Auto Eletrica Centroeste'), findsOneWidget);
      expect(find.text('6436561409'), findsOneWidget);
      // Chip mostra o vinculo.
      expect(find.text('Cliente #21270'), findsOneWidget);
    });

    testWidgets('desfazer o vinculo mantem os dados digitados', (tester) async {
      register(FakeRestClient(
        getResponses: {
          '/customers/lista': {
            'items': [],
            'total': 0,
            'pagina': 1,
            'limit': 50,
            'total_paginas': 1,
          },
        },
      ));

      await tester.pumpWidget(MaterialApp(
        home: VisitFormPage(
          sellerId: 49,
          visit: Visit.fromJson(visitJson(codparc: 21270)),
        ),
      ));
      await tester.pumpAndSettle();

      expect(find.text('Cliente #21270'), findsOneWidget);

      await tester.tap(find.descendant(
        of: find.byType(InputChip),
        matching: find.byIcon(Icons.close),
      ));
      await tester.pumpAndSettle();

      expect(find.text('Cliente #21270'), findsNothing);
      // O nome continua ali: desligou do cadastro, nao apagou a visita.
      expect(find.text('Auto Eletrica Centroeste'), findsOneWidget);
    });
  });

  group('fuso horario', () {
    test('UTC da API vira hora local no app', () {
      final visit = Visit.fromJson(
        visitJson(scheduledAt: '2026-07-23T17:30:00.000Z'),
      );

      // A API guarda em UTC; a tela mostra local. O instante e' o mesmo.
      expect(visit.scheduledAt.isUtc, isFalse);
      expect(
        visit.scheduledAt.toUtc(),
        DateTime.utc(2026, 7, 23, 17, 30),
      );
    });

    test('status desconhecido nao quebra', () {
      final visit = Visit.fromJson({
        ...visitJson(),
        'status': 'sei-la',
      });

      expect(visit.status, VisitStatus.scheduled);
    });
  });
}
