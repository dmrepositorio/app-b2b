import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:app_jspecas/modules/orcamento_agente/data/datasources/orcamento_agente_datasource.dart';
import 'package:app_jspecas/modules/orcamento_agente/presentation/pages/orcamento_agente_page.dart';

import 'customers_page_test.dart' show FakeRestClient;
import 'flow_shot.dart';

const _id = '8d2c4d4e-2f4b-4a8e-9f0e-6d1f0b6c1a11';

/// Resposta no formato de `GET /orcamento-agente/:id`.
Map<String, dynamic> trabalhoJson() => {
      'id': _id,
      'nome': 'Cotacao_de_JUNIOR_COMERCIO_2026-10-15 (1).xlsx',
      'codparc': null,
      'status': 'pronto',
      'erro': null,
      'total': 3,
      'feitos': 3,
      'itens': [
        {
          'linha': 2,
          'codigo': 'F000ZS0210',
          'descricao': null,
          'quantidade': 2,
          'situacao': 'encontrado',
          'produto': {
            'codprod': 425753,
            'descrprod': 'BOBINA IGNICAO (VOYAGE 1.6/FLEX)',
            'referencia': 'BOF000ZS0210',
            'marca': 'BOSCH',
            'disponivel': 4,
            'preco': 257.77,
            'preco_original': null,
          },
          'opcoes': [],
        },
        {
          'linha': 3,
          'codigo': null,
          'descricao': 'PASTILHA FREIO',
          'quantidade': 1,
          'situacao': 'duvida',
          'produto': null,
          'opcoes': [
            {'codprod': 136586, 'descrprod': 'PASTILHA FREIO A', 'disponivel': 1, 'preco': 50.0},
            {'codprod': 108017, 'descrprod': 'PASTILHA FREIO B', 'disponivel': 1, 'preco': 70.0},
          ],
        },
        {
          'linha': 5,
          'codigo': 'ZZZ999',
          'descricao': null,
          'quantidade': 1,
          'situacao': 'nao_encontrado',
          'produto': null,
          'opcoes': [],
          'nota': 'Existe inativo no cadastro: #111799 PERAMD3302.',
        },
      ],
    };

void main() {
  test('criar com texto manda JSON; com planilha manda multipart', () async {
    final rest = FakeRestClient(postResponse: {'id': _id});
    final api = OrcamentoAgenteDatasource(restClient: rest);

    expect(await api.criar(texto: '2 bobina', codemp: 1, codparc: 16988), _id);
    expect(rest.calls.last, contains('texto: 2 bobina'));
    expect(rest.calls.last, contains('codparc: 16988'));

    await api.criar(planilha: (nome: 'p.csv', bytes: [65, 66]), codemp: 1);
    expect(rest.calls.last, contains("Instance of '${FormData}'"));
  });

  test('consultar le itens, situacao e opcoes', () async {
    final rest = FakeRestClient(
      getResponses: {'/orcamento-agente/$_id': trabalhoJson()},
    );
    final t = await OrcamentoAgenteDatasource(restClient: rest).consultar(_id);

    expect(t.rodando, isFalse);
    expect(t.itens.map((i) => i.situacao), [
      SituacaoItem.encontrado,
      SituacaoItem.duvida,
      SituacaoItem.naoEncontrado,
    ]);
    expect(t.itens.first.produto?.preco, 257.77);
    expect(t.itens[1].opcoes, hasLength(2));
    expect(t.itens[2].nota, contains('inativo'));
  });

  testWidgets('mostra os grupos e soma a duvida escolhida no total',
      (tester) async {
    // Tela alta: a lista é preguiçosa e não monta o que fica fora dela.
    tester.view.physicalSize = const Size(1080, 4000);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    final rest = FakeRestClient(
      postResponse: {'id': _id},
      getResponses: {'/orcamento-agente/$_id': trabalhoJson()},
    );
    await tester.pumpWidget(MaterialApp(
      home: OrcamentoAgentePage(
        datasource: OrcamentoAgenteDatasource(restClient: rest),
      ),
    ));

    await tester.enterText(find.byType(TextField), '2 F000ZS0210');
    await tester.pump();
    await tester.tap(find.text('Montar orçamento'));
    await tester.pump();
    await tester.pump(const Duration(seconds: 2));
    await tester.pumpAndSettle();

    expect(find.text('ENCONTRADOS (1)'), findsOneWidget);
    expect(find.text('DÚVIDAS — ESCOLHA O PRODUTO (1)'), findsOneWidget);
    expect(find.text('NÃO ENCONTRADOS (1)'), findsOneWidget);
    // 2 × 257,77 sem a dúvida escolhida.
    expect(find.textContaining('515,54'), findsWidgets);

    await tester.tap(find.text('PASTILHA FREIO B'));
    await tester.pump();
    expect(find.textContaining('585,54'), findsOneWidget);
    await saveFlowShot(tester, 'agente_orcamento');
  });

  test('listar le nome do arquivo e contagens', () async {
    final rest = FakeRestClient(getResponses: {'/orcamento-agente': listaJson()});
    final lista = await OrcamentoAgenteDatasource(restClient: rest).listar();

    expect(lista.single.nome, 'Cotacao_de_JUNIOR_COMERCIO_2026-10-15 (1).xlsx');
    expect(lista.single.pronto, isTrue);
    expect(lista.single.itens, 3);
    expect(lista.single.encontrados, 1);
  });

  testWidgets('abre o orcamento salvo, procura, desmarca e muda quantidade',
      (tester) async {
    // Tela alta: a lista é preguiçosa e não monta o que fica fora dela.
    tester.view.physicalSize = const Size(1080, 4000);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    final rest = FakeRestClient(getResponses: {
      '/orcamento-agente': listaJson(),
      '/orcamento-agente/$_id': trabalhoJson(),
    });
    await tester.pumpWidget(MaterialApp(
      home: OrcamentoAgentePage(
        datasource: OrcamentoAgenteDatasource(restClient: rest),
      ),
    ));
    await tester.pumpAndSettle();

    // A lista aparece embaixo do formulário, pelo nome do arquivo.
    final nome = find.text('Cotacao_de_JUNIOR_COMERCIO_2026-10-15 (1).xlsx');
    await tester.scrollUntilVisible(nome, 200,
        scrollable: find.byType(Scrollable).first);
    expect(find.textContaining('3 itens · 1 encontrados'), findsOneWidget);
    await tester.tap(nome);
    await tester.pumpAndSettle();

    expect(find.textContaining(RegExp(r'^1 item · Total R\$\s515,54$')), findsOneWidget);
    expect(find.text('Unit. '), findsOneWidget);

    // Busca: só a pastilha fica.
    await tester.enterText(find.byType(TextField), 'pastilha');
    await tester.pumpAndSettle();
    expect(find.text('ENCONTRADOS (1)'), findsNothing);
    expect(find.text('DÚVIDAS — ESCOLHA O PRODUTO (1)'), findsOneWidget);

    await tester.enterText(find.byType(TextField), '');
    await tester.pumpAndSettle();

    // Mais uma bobina: 3 × 257,77.
    await tester.tap(find.byTooltip('Aumentar'));
    await tester.pumpAndSettle();
    expect(find.textContaining(RegExp(r'^1 item · Total R\$\s773,31$')), findsOneWidget);

    // Desmarcada, sai do total.
    await tester.tap(find.byType(Checkbox));
    await tester.pumpAndSettle();
    expect(find.textContaining(RegExp(r'^0 itens · Total R\$\s0,00$')), findsOneWidget);
    await saveFlowShot(tester, 'agente_orcamento_lista');
  });
}

/// Resposta no formato de `GET /orcamento-agente`.
List<Map<String, dynamic>> listaJson() => [
      {
        'id': _id,
        'nome': 'Cotacao_de_JUNIOR_COMERCIO_2026-10-15 (1).xlsx',
        'codparc': null,
        'status': 'pronto',
        'criado_em': '2026-10-20T19:45:48.000Z',
        'itens': 3,
        'encontrados': 1,
      },
    ];
