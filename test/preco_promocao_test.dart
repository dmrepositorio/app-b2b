import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:app_jspecas/modules/stock/data/datasources/stock_datasource.dart';
import 'package:app_jspecas/modules/stock/presentation/widgets/product_order_row.dart';

import 'customers_page_test.dart' show FakeRestClient;

void main() {
  test('promocoes devolve preço promocional e de tabela por produto', () async {
    final rest = FakeRestClient(getResponses: {
      '/products/promocoes': {
        'produtos': [
          {'codprod': 3877, 'preco': 42.61, 'preco_original': 56.9048},
        ],
      },
    });

    final r = await StockDatasource(restClient: rest)
        .promocoes(codprods: [3877, 240], codemp: 1, codparc: 16988);

    expect(r[3877]?.preco, 42.61);
    expect(r[3877]?.original, 56.9048);
    expect(r.containsKey(240), isFalse);
    expect(rest.calls.single, contains('codprods: 3877,240'));
  });

  test('promocoes sem internet devolve vazio', () async {
    final rest = FakeRestClient(throwOnGet: Exception('offline'));
    final r = await StockDatasource(restClient: rest)
        .promocoes(codprods: [3877], codemp: 1);
    expect(r, isEmpty);
  });

  test('aba Ofertas pede só os produtos em promoção', () async {
    final rest = FakeRestClient(getResponses: {
      '/products': {
        'produtos': [
          {'codprod': 250, 'disponivel': 1, 'preco': 146.67, 'preco_original': 193.3204},
        ],
        'proximo': null,
      },
    });
    final api = StockDatasource(restClient: rest);

    final pagina = await api.search(codemp: 1, promocao: true);
    await api.search(codemp: 1);

    expect(rest.calls.first, contains('promocao: true'));
    expect(rest.calls.last, isNot(contains('promocao')));
    expect(pagina.produtos.single.precoOriginal, 193.3204);
  });

  testWidgets('em promoção mostra o preço de tabela riscado', (tester) async {
    const produto = StockProduct(
      codprod: 3877,
      disponivel: 1,
      preco: 42.61,
      precoOriginal: 56.9048,
    );
    await tester.pumpWidget(
      const MaterialApp(home: Scaffold(body: PrecoProduto(produto: produto))),
    );

    final rico = tester.widget<Text>(find.byType(Text)).textSpan! as TextSpan;
    final partes = rico.children!.cast<TextSpan>();
    expect(partes.first.text, contains('56,90'));
    expect(partes.first.style?.decoration, TextDecoration.lineThrough);
    expect(partes.last.text, contains('42,61'));
  });

  testWidgets('fora de promoção mostra só o preço', (tester) async {
    const produto = StockProduct(codprod: 240, disponivel: 1, preco: 80.04);
    await tester.pumpWidget(
      const MaterialApp(home: Scaffold(body: PrecoProduto(produto: produto))),
    );

    final rico = tester.widget<Text>(find.byType(Text)).textSpan! as TextSpan;
    expect(rico.children, hasLength(1));
    expect((rico.children!.single as TextSpan).text, contains('80,04'));
  });
}
