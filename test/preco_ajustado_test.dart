import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:app_jspecas/core/errors/exceptions.dart';
import 'package:app_jspecas/modules/sales/data/datasources/cart_session.dart';
import 'package:app_jspecas/modules/sales/data/datasources/draft_local_datasource.dart';
import 'package:app_jspecas/modules/sales/data/datasources/sales_datasource.dart';
import 'package:app_jspecas/modules/sales/presentation/pages/draft_order_page.dart';
import 'package:app_jspecas/modules/stock/data/datasources/catalog_local_datasource.dart';

import 'customers_page_test.dart' show FakeRestClient;
import 'unidade_venda_test.dart' show lampada;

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

/// Negociação 343 da homologação: juro 3% no preço, desconto até 3,05%.
class _CatalogoFake extends CatalogLocalDatasource {
  @override
  Future<List<Map<String, Object?>>> negociacoes() async => [
        {
          'codtipvenda': 343,
          'descricao': 'VENDA - 28/42',
          'do_vendedor': 1,
          'pix': 0,
          'juro_no_preco': 3.0,
          'desconto_maximo': 3.05,
          'valor_maximo': null,
        },
      ];

  @override
  Future<Map<String, Object?>?> clientePorCodigo(int codparc) async => null;
}

/// Produto 414 no PC: catálogo 5,0584, ERP 5,2102 na 343.
DraftItem lampadaNoCarrinho({double? precoAjustado}) => DraftItem(
      codprod: 414,
      descricao: 'LAMPADA PAINEL',
      quantidade: 20,
      valorUnitario: 5.0584,
      agrupamentoMinimo: 10,
      codvol: 'PC',
      precoAjustado: precoAjustado,
    );

DraftOrder rascunho(List<DraftItem> itens) => DraftOrder(
      uuid: 'r1',
      codparc: 30000,
      nomeparc: 'CLIENTE',
      codtipvenda: 343,
      pagamento: 'VENDA - 28/42',
      codemp: 1,
      codvend: 49,
      atualizadoEm: DateTime(2026, 11, 3),
      itens: itens,
    );

void main() {
  group('envio', () {
    test('preco_ajustado vai no corpo só no item que tem', () async {
      final client = FakeRestClient(postResponse: {'nunota': 1, 'itens': []});
      final api = SalesDatasource(restClient: client);
      try {
        await api.create(
          codparc: 30000,
          codvend: 49,
          codemp: 1,
          codtipvenda: 343,
          itens: [
            SaleItem(
                codprod: 414,
                descricao: 'LAMPADA',
                quantidade: 2,
                codvol: 'CX',
                precoAjustado: 50),
            SaleItem(codprod: 415, descricao: 'OUTRA', quantidade: 1),
          ],
        );
      } catch (_) {
        // A resposta fake não precisa virar SalesOrder: o que importa é o corpo.
      }
      expect(client.calls.last, contains('preco_ajustado: 50.0'));
      expect('preco_ajustado'.allMatches(client.calls.last).length, 1);
    });

    test('negociação lê juro, desconto máximo e valor máximo', () {
      final n = Negotiation.fromJson({
        'codtipvenda': 343,
        'descricao': 'VENDA',
        'juro_no_preco': 3,
        'desconto_maximo': 3.05,
        'valor_maximo': null,
      });
      expect(n.juroNoPreco, 3);
      expect(n.descontoMaximo, 3.05);
      expect(n.valorMaximo, isNull);
    });

    test('item do pedido lê preço base e desconto', () {
      final i = SalesOrderItem.fromJson({
        'codprod': 414,
        'descrprod': 'LAMPADA',
        'quantidade': 10,
        'valor_unitario': 5,
        'valor_total': 50,
        'preco_base': 5.21,
        'desconto_percentual': 4.03,
        'unidade': 'PC',
      });
      expect(i.precoBase, 5.21);
      expect(i.descontoPercentual, 4.03);
      expect(i.precoAlterado, isTrue);
    });
  });

  group('cálculo', () {
    test('preço do ERP soma o juro da negociação ao de tabela', () {
      expect(lampadaNoCarrinho().precoErp(3), closeTo(5.2102, 0.0001));
      expect(lampadaNoCarrinho().precoErp(0), 5.0584);
    });

    test('abaixo do ERP vira desconto %, acima vira excedente', () {
      final ref = lampadaNoCarrinho().precoErp(3);

      final abaixo = lampadaNoCarrinho(precoAjustado: 5).efeitoDoAjuste(ref);
      expect(abaixo.desconto, closeTo(4.03, 0.01));
      expect(abaixo.excedente, isNull);

      final acima = lampadaNoCarrinho(precoAjustado: 6).efeitoDoAjuste(ref);
      expect(acima.excedente, closeTo(0.7898, 0.0001));
      expect(acima.desconto, isNull);

      final igual = lampadaNoCarrinho(precoAjustado: 5.21).efeitoDoAjuste(ref);
      expect(igual.desconto, isNull);
      expect(igual.excedente, isNull);

      expect(lampadaNoCarrinho().efeitoDoAjuste(ref).desconto, isNull);
    });

    test('limite do desconto trunca em duas casas, como a API', () {
      expect(descontoPassaDoLimite(3.059, 3.05), isFalse);
      expect(descontoPassaDoLimite(3.06, 3.05), isTrue);
      expect(descontoPassaDoLimite(10, null), isFalse);
    });

    test('total do item usa o preço ajustado', () {
      expect(lampadaNoCarrinho(precoAjustado: 6).total, 120);
      expect(lampadaNoCarrinho().total, closeTo(101.168, 0.0001));
    });
  });

  group('carrinho', () {
    late _RascunhosFake local;

    setUp(() {
      local = _RascunhosFake(null);
      CartSession.instance
        ..local = local
        ..anexar(rascunho([lampadaNoCarrinho(precoAjustado: 5.5)]));
    });

    test('mudar a quantidade na mesma unidade mantém o ajuste', () async {
      await CartSession.instance
          .setQty(produto: lampada(), quantidade: 30, codemp: 1, codvend: 49);

      final item = local.rascunho!.itens.single;
      expect(item.quantidade, 30);
      expect(item.precoAjustado, 5.5);
    });

    test('trocar de unidade limpa o preço ajustado', () async {
      await CartSession.instance.trocarUnidade(
          produto: lampada(), codvol: 'CX', codemp: 1, codvend: 49);

      final item = local.rascunho!.itens.single;
      expect(item.codvol, 'CX');
      expect(item.quantidade, 2);
      expect(item.precoAjustado, isNull);
    });

    test('mexer no carrinho mantém entrega e pedido principal do rascunho',
        () async {
      final r = rascunho([lampadaNoCarrinho()]);
      CartSession.instance.anexar(DraftOrder(
        uuid: r.uuid,
        codparc: r.codparc,
        nomeparc: r.nomeparc,
        codtipvenda: r.codtipvenda,
        pagamento: r.pagamento,
        codemp: r.codemp,
        codvend: r.codvend,
        codcontatoEntrega: 2,
        enderecoEntrega: 'RUA B, 10',
        codcidEntrega: 4589,
        cidadeEntrega: 'UBERLANDIA - MG',
        nunotaPrincipal: 3369076,
        aguardaComplemento: false,
        atualizadoEm: r.atualizadoEm,
        itens: r.itens,
      ));

      await CartSession.instance
          .setQty(produto: lampada(), quantidade: 30, codemp: 1, codvend: 49);

      final gravado = local.rascunho!;
      expect(gravado.codcontatoEntrega, 2);
      expect(gravado.enderecoEntrega, 'RUA B, 10');
      expect(gravado.codcidEntrega, 4589);
      expect(gravado.cidadeEntrega, 'UBERLANDIA - MG');
      expect(gravado.nunotaPrincipal, 3369076);
    });
  });

  testWidgets('vendedor ajusta o preço, vê o aviso de limite e o envio leva',
      (tester) async {
    tester.view
      ..physicalSize = const Size(780, 1688)
      ..devicePixelRatio = 2;
    addTearDown(tester.view.reset);

    final client = FakeRestClient(
      throwOnPost: const ServerException(
          statusCode: 400, title: 'Erro', message: 'recusado'),
    );
    final local = _RascunhosFake(rascunho([lampadaNoCarrinho()]));

    await tester.pumpWidget(MaterialApp(
      home: DraftOrderPage(
        uuid: 'r1',
        datasource: SalesDatasource(restClient: client),
        local: local,
        catalogo: _CatalogoFake(),
      ),
    ));
    await tester.pumpAndSettle();

    await tester.tap(find.text('Ajustar preço'));
    await tester.pumpAndSettle();
    expect(find.textContaining('Preço do ERP:'), findsOneWidget);
    expect(find.textContaining('5,21/PC'), findsOneWidget);

    await tester.enterText(find.byType(TextField).last, '4,50');
    await tester.pump();
    expect(find.textContaining('passa do limite (3,05%)'), findsOneWidget);

    await tester.tap(find.text('Aplicar'));
    await tester.pumpAndSettle();

    expect(local.rascunho!.itens.single.precoAjustado, 4.5);
    expect(find.textContaining('vai para liberação no ERP'), findsOneWidget);

    await tester.tap(find.text('Enviar pedido'));
    await tester.pumpAndSettle();
    expect(client.calls.last, contains('preco_ajustado: 4.5'));
  });
}
