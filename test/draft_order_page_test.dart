import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:app_jspecas/modules/sales/data/datasources/draft_local_datasource.dart';
import 'package:app_jspecas/modules/sales/data/datasources/sales_datasource.dart';
import 'package:app_jspecas/modules/sales/presentation/pages/draft_order_page.dart';
import 'package:app_jspecas/modules/stock/data/datasources/catalog_local_datasource.dart';

import 'customers_page_test.dart' show FakeRestClient;
import 'flow_shot.dart';

/// Rascunho em memória: o SQLite não existe no teste.
class _RascunhosFake extends DraftLocalDatasource {
  DraftOrder? rascunho;

  _RascunhosFake(this.rascunho);

  @override
  Future<DraftOrder?> porUuid(String uuid) async => rascunho;

  @override
  Future<void> salvar(DraftOrder r) async => rascunho = r;

  @override
  Future<void> remover(String uuid) async => rascunho = null;
}

class _CatalogoFake extends CatalogLocalDatasource {
  @override
  Future<List<Map<String, Object?>>> negociacoes() async => [
        {
          'codtipvenda': 1,
          'descricao': 'PIX - A VISTA',
          'do_vendedor': 0,
          'pix': 1
        },
        {
          'codtipvenda': 2,
          'descricao': 'VENDA - 28',
          'do_vendedor': 1,
          'pix': 0
        },
      ];

  @override
  Future<Map<String, Object?>?> clientePorCodigo(int codparc) async => null;
}

DraftOrder rascunho({
  int? codparc,
  String? nomeparc,
  int? codtipvenda,
  String? pagamento,
  List<DraftItem> itens = const [],
}) =>
    DraftOrder(
      uuid: 'r1',
      codparc: codparc,
      nomeparc: nomeparc,
      codtipvenda: codtipvenda,
      pagamento: pagamento,
      codemp: 1,
      codvend: 49,
      atualizadoEm: DateTime(2026, 7, 21),
      itens: itens,
    );

/// Tamanho do aparelho do design (390x844): na tela padrão do teste
/// (800x600) a lista não chega a montar o card de pagamento.
void telaDoDesign(WidgetTester tester) {
  tester.view
    ..physicalSize = const Size(780, 1688)
    ..devicePixelRatio = 2;
  addTearDown(tester.view.reset);
}

Widget tela(
  DraftOrder r, {
  FakeRestClient? client,
  DraftLocalDatasource? local,
}) =>
    MaterialApp(
      home: DraftOrderPage(
        uuid: r.uuid,
        datasource: SalesDatasource(restClient: client ?? FakeRestClient()),
        local: local ?? _RascunhosFake(r),
        catalogo: _CatalogoFake(),
      ),
    );

/// Resposta real de `GET /carriers/opcoes` (cliente 17865, total 800).
const opcoesEntrega = [
  {
    'codparc': 1,
    'nome': 'Retirar na Social',
    'descricao': null,
    'tipo': 'RS',
    'vlrfrete': 0,
    'cif_fob': 'S',
    'minimo_cif': 0,
    'padrao': false,
  },
  {
    'codparc': 2,
    'nome': 'Social-Redespacho',
    'descricao': null,
    'tipo': 'FS',
    'vlrfrete': 0,
    'cif_fob': 'S',
    'minimo_cif': 0,
    'padrao': false,
  },
  {
    'codparc': 3,
    'nome': 'USE TRANSPORTE',
    'descricao': 'USE TRANSPORTE (G5)',
    'tipo': 'TE',
    'vlrfrete': 79.95,
    'cif_fob': 'F',
    'minimo_cif': 1500,
    'padrao': true,
  },
];

/// Cliente 17865 com R$ 800,00 em itens.
DraftOrder rascunhoComCliente() => rascunho(
      codparc: 17865,
      nomeparc: 'AUTO PECAS EXEMPLO',
      codtipvenda: 2,
      pagamento: 'VENDA - 28',
      itens: const [
        DraftItem(
          codprod: 3981,
          descricao: 'BICO INJETOR (GOL/PAR/SAV)',
          quantidade: 8,
          valorUnitario: 100,
        ),
      ],
    );

/// Rola até o campo de entrega e abre a gaveta.
Future<void> abrirEntrega(WidgetTester tester) async {
  await tester.scrollUntilVisible(
    find.text('Entrega'),
    200,
    scrollable: find
        .descendant(
            of: find.byType(ListView), matching: find.byType(Scrollable))
        .first,
  );
  // Encosta o campo no topo: na borda de baixo o rodapé fixo o cobre.
  await tester.ensureVisible(find.text('A do cadastro do cliente'));
  await tester.pumpAndSettle();
  await tester.tap(find.text('A do cadastro do cliente'));
  await tester.pumpAndSettle();
}

void main() {
  situacaoDoClienteTests();

  testWidgets('rascunho vazio segue o design e nao deixa enviar',
      (tester) async {
    telaDoDesign(tester);
    await tester.pumpWidget(tela(rascunho()));
    await tester.pumpAndSettle();

    expect(find.text('Novo pedido'), findsOneWidget);
    expect(find.text('RASCUNHO'), findsOneWidget);
    expect(find.text('Escolher cliente'), findsOneWidget);
    expect(find.text('0 itens'), findsOneWidget);
    expect(find.text('Nenhum item ainda.'), findsOneWidget);
    expect(find.text('Toque para escolher'), findsOneWidget);
    expect(find.text('Total do pedido'), findsOneWidget);

    // Sem cliente, pagamento e itens o envio fica travado.
    final enviar = find.ancestor(
      of: find.text('Enviar pedido'),
      matching: find.byType(InkWell),
    );
    expect(tester.widget<InkWell>(enviar.first).onTap, isNull);
    expect(tester.takeException(), isNull);

    await saveFlowShot(tester, 'pedido');
  });

  testWidgets('rascunho completo mostra itens, Pix e libera o envio',
      (tester) async {
    telaDoDesign(tester);
    await tester.pumpWidget(tela(rascunho(
      codparc: 23639,
      nomeparc: 'AUTO ELETRICA POPULAR',
      codtipvenda: 1,
      pagamento: 'PIX - A VISTA',
      itens: const [
        DraftItem(
          codprod: 3981,
          descricao: 'BICO INJETOR (GOL/PAR/SAV)',
          referencia: 'GAGI9500',
          quantidade: 2,
          valorUnitario: 59.76,
        ),
        DraftItem(
          codprod: 142469,
          descricao: 'AUTOMATICO MOTOR PARTIDA BOSCH',
          quantidade: 4,
          valorUnitario: 10,
          agrupamentoMinimo: 2,
        ),
      ],
    )));
    await tester.pumpAndSettle();

    expect(find.text('AUTO ELETRICA POPULAR'), findsOneWidget);
    expect(find.text('2 itens'), findsOneWidget);
    expect(find.text('BICO INJETOR (GOL/PAR/SAV)'), findsOneWidget);
    // 2 x 59,76 + 4 x 10,00, sem frete.
    expect(find.textContaining('159,52'), findsWidgets);

    final enviar = find.ancestor(
      of: find.text('Enviar pedido'),
      matching: find.byType(InkWell),
    );
    expect(tester.widget<InkWell>(enviar.first).onTap, isNotNull);
    expect(tester.takeException(), isNull);

    await saveFlowShot(tester, 'pedido_itens');

    // Negociação Pix ganha o selo no campo de pagamento.
    await tester.scrollUntilVisible(
      find.text('PIX - A VISTA'),
      200,
      scrollable: find
          .descendant(
              of: find.byType(ListView), matching: find.byType(Scrollable))
          .first,
    );
    expect(find.text('Pix'), findsOneWidget);
    expect(find.text('A do cadastro do cliente'), findsOneWidget);
    await saveFlowShot(tester, 'pedido_itens_pagamento');
  });

  testWidgets('quantidade aceita digitar e as setas, no multiplo do item',
      (tester) async {
    telaDoDesign(tester);
    final local = _RascunhosFake(rascunho(itens: const [
      DraftItem(
        codprod: 3981,
        descricao: 'BICO INJETOR (GOL/PAR/SAV)',
        quantidade: 2,
        valorUnitario: 10,
      ),
      DraftItem(
        codprod: 142469,
        descricao: 'AUTOMATICO MOTOR PARTIDA BOSCH',
        quantidade: 4,
        valorUnitario: 10,
        agrupamentoMinimo: 2,
      ),
    ]));
    await tester.pumpWidget(tela(local.rascunho!, local: local));
    await tester.pumpAndSettle();

    int qtd(int codprod) => local.rascunho!.itens
        .firstWhere((i) => i.codprod == codprod)
        .quantidade;

    // Digitado fora do múltiplo de 2 sobe para o próximo válido.
    await tester.enterText(find.widgetWithText(TextField, '4'), '7');
    await tester.testTextInput.receiveAction(TextInputAction.done);
    await tester.pumpAndSettle();
    expect(qtd(142469), 8);
    expect(find.widgetWithText(TextField, '8'), findsOneWidget);

    // Digitado livre no item sem agrupamento.
    await tester.enterText(find.widgetWithText(TextField, '2'), '15');
    await tester.testTextInput.receiveAction(TextInputAction.done);
    await tester.pumpAndSettle();
    expect(qtd(3981), 15);

    // ↑ e ↓ com o campo em foco andam um passo.
    await tester.tap(find.widgetWithText(TextField, '15'));
    await tester.sendKeyEvent(LogicalKeyboardKey.arrowUp);
    await tester.pumpAndSettle();
    expect(qtd(3981), 16);
    expect(find.widgetWithText(TextField, '16'), findsOneWidget);
    await tester.sendKeyEvent(LogicalKeyboardKey.arrowDown);
    await tester.pumpAndSettle();
    await tester.sendKeyEvent(LogicalKeyboardKey.arrowDown);
    await tester.pumpAndSettle();
    expect(qtd(3981), 14);
    expect(tester.takeException(), isNull);
  });

  testWidgets('entrega lista as opcoes do cliente e grava a escolhida',
      (tester) async {
    telaDoDesign(tester);
    final client =
        FakeRestClient(getResponses: {'/carriers/opcoes': opcoesEntrega});
    final local = _RascunhosFake(rascunhoComCliente());
    await tester
        .pumpWidget(tela(local.rascunho!, client: client, local: local));
    await tester.pumpAndSettle();

    // O campo solto de frete saiu: o valor vem da opção escolhida.
    expect(find.text('Valor do frete'), findsNothing);

    await abrirEntrega(tester);

    // Consulta pelo cliente do rascunho e o total atual do carrinho.
    expect(client.calls.last, contains('/carriers/opcoes'));
    expect(client.calls.last, contains('codparc: 17865'));
    expect(client.calls.last, contains('total: 800'));

    expect(find.text('Retirar na Social'), findsOneWidget);
    expect(find.text('Social-Redespacho'), findsOneWidget);
    expect(find.text('Sem frete'), findsNWidgets(2));
    expect(find.text('USE TRANSPORTE'), findsOneWidget);
    expect(find.text('FOB · você paga'), findsOneWidget);
    expect(find.text('Do cadastro'), findsOneWidget);
    expect(find.textContaining('CIF a partir de'), findsOneWidget);
    expect(find.textContaining('1.500,00'), findsOneWidget);
    expect(tester.takeException(), isNull);
    await saveFlowShot(tester, 'pedido_entrega');

    await tester.tap(find.text('USE TRANSPORTE'));
    await tester.pumpAndSettle();

    final r = local.rascunho!;
    expect(r.codparctransp, 3);
    expect(r.nometransp, 'USE TRANSPORTE');
    expect(r.frete, 79.95);
    expect(r.ciffob, 'F');

    // Campo e rodapé mostram a escolha; frete FOB (o cliente paga) soma no
    // total: 800,00 + 79,95.
    expect(find.textContaining('USE TRANSPORTE  ·  '), findsOneWidget);
    expect(find.text('Frete (estimado)'), findsOneWidget);
    expect(find.textContaining('por sua conta (FOB)'), findsOneWidget);
    // Campo, rodapé e o total (879,95 também contém 79,95).
    expect(find.textContaining('79,95'), findsNWidgets(3));
    expect(find.textContaining('879,95'), findsOneWidget);
    expect(tester.takeException(), isNull);
    await saveFlowShot(tester, 'pedido_entrega_escolhida');

    // O X volta para a do cadastro e tira o frete estimado.
    await tester.tap(find.byTooltip('Usar a do cadastro do cliente'));
    await tester.pumpAndSettle();
    expect(local.rascunho!.codparctransp, isNull);
    expect(local.rascunho!.frete, 0);
    expect(find.text('A do cadastro do cliente'), findsOneWidget);
    expect(find.text('Frete (estimado)'), findsNothing);
  });

  testWidgets('entrega sem internet explica que vale a do cadastro',
      (tester) async {
    telaDoDesign(tester);
    await tester.pumpWidget(tela(
      rascunhoComCliente(),
      client: FakeRestClient(throwOnGet: Exception('offline')),
    ));
    await tester.pumpAndSettle();

    await abrirEntrega(tester);

    expect(find.textContaining('precisam de internet'), findsOneWidget);
    expect(find.textContaining('vale a transportadora do cadastro'),
        findsOneWidget);
  });

  testWidgets('entrega sem cliente pede o cliente primeiro', (tester) async {
    telaDoDesign(tester);
    final client = FakeRestClient();
    await tester.pumpWidget(tela(rascunho(), client: client));
    await tester.pumpAndSettle();

    await abrirEntrega(tester);

    expect(find.textContaining('Escolha o cliente primeiro'), findsOneWidget);
    expect(client.calls.where((c) => c.contains('/carriers')), isEmpty);
  });
}

void situacaoDoClienteTests() {
  testWidgets('cliente bloqueado mostra alerta, credito e cidade, e o envio segue',
      (tester) async {
    telaDoDesign(tester);
    final client = FakeRestClient(getResponses: {
      '/customers/17865/situacao': {
        'codparc': 17865,
        'situacao': 'PROTESTADO',
        'bloqueado': true,
        'credito': 675.17,
        'cidade_uf': 'Goiania – GO',
      },
    });

    await tester.pumpWidget(tela(rascunhoComCliente(), client: client));
    await tester.pumpAndSettle();

    expect(find.text('PROTESTADO · cliente bloqueado'), findsOneWidget);
    expect(find.textContaining('675,17'), findsOneWidget);
    expect(find.text('Goiania – GO'), findsOneWidget);
    // Aviso não trava: o botão de enviar continua na tela.
    expect(find.textContaining('Enviar'), findsWidgets);
  });

  testWidgets('cliente NORMAL mostra a situacao sem alerta', (tester) async {
    telaDoDesign(tester);
    final client = FakeRestClient(getResponses: {
      '/customers/17865/situacao': {
        'situacao': 'NORMAL',
        'bloqueado': false,
        'credito': 0,
        'cidade_uf': 'POA – SP',
      },
    });

    await tester.pumpWidget(tela(rascunhoComCliente(), client: client));
    await tester.pumpAndSettle();

    expect(find.text('Situação: NORMAL'), findsOneWidget);
    expect(find.textContaining('cliente bloqueado'), findsNothing);
    expect(find.text('POA – SP'), findsOneWidget);
  });

  testWidgets('sem rede o rascunho abre sem o bloco de situacao', (tester) async {
    telaDoDesign(tester);
    await tester.pumpWidget(tela(rascunhoComCliente()));
    await tester.pumpAndSettle();

    expect(find.textContaining('Crédito:'), findsNothing);
    expect(find.text('AUTO PECAS EXEMPLO'), findsOneWidget);
  });
}
