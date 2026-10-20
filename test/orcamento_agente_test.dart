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
  });

  testWidgets('mostra os grupos e soma a duvida escolhida no total',
      (tester) async {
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
}
