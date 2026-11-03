import 'package:flutter_test/flutter_test.dart';
import 'package:app_jspecas/modules/sales/data/datasources/sales_datasource.dart';
import 'package:app_jspecas/modules/stock/data/datasources/stock_datasource.dart';

import 'customers_page_test.dart' show FakeRestClient;

/// Produto 414 da homologação: PC com AGRUPMIN 10 e CX de 10.
StockProduct lampada() => StockProduct.fromJson({
      'codprod': 414,
      'descrprod': 'LAMPADA PAINEL',
      'unidade': 'PC',
      'disponivel': 414,
      'preco': 5.0584,
      'preco_original': null,
      'agrupamento_minimo': 10,
      'unidades': [
        {'codvol': 'PC', 'descricao': 'PEÇA', 'fator': 1, 'multiplicador': 1, 'passo': 10, 'padrao': true},
        {'codvol': 'CX', 'descricao': 'CAIXA', 'fator': 10, 'multiplicador': 0.95, 'passo': 1, 'padrao': false},
      ],
    });

void main() {
  test('produto na CX: preço × fator × multiplicador, saldo e passo convertidos', () {
    final cx = lampada().naUnidade('CX');

    expect(cx.unidade, 'CX');
    expect(cx.preco, 48.05); // 5,0584 × 10 × 0,95
    expect(cx.disponivel, 41);
    expect(cx.agrupamentoMinimo, isNull); // passo 1
    expect(cx.unidadeAtual?.rotulo, 'CX c/ 10');
  });

  test('converter de novo para a mesma unidade não multiplica duas vezes', () {
    final cx = lampada().naUnidade('CX');
    expect(cx.naUnidade('CX').preco, cx.preco);
  });

  test('padrão e unidade desconhecida devolvem o próprio produto', () {
    final p = lampada();
    expect(p.naUnidade('PC').agrupamentoMinimo, 10);
    expect(identical(p.naUnidade('XX'), p), isTrue);
    expect(identical(p.naUnidade(null), p), isTrue);
  });

  test('envio leva codvol do item quando houver', () async {
    final client = FakeRestClient(postResponse: {'nunota': 1, 'itens': []});
    final api = SalesDatasource(restClient: client);
    try {
      await api.create(
        codparc: 30000,
        codvend: 49,
        codemp: 1,
        codtipvenda: 343,
        itens: [
          SaleItem(codprod: 414, descricao: 'LAMPADA', quantidade: 2, codvol: 'CX'),
          SaleItem(codprod: 415, descricao: 'OUTRA', quantidade: 1),
        ],
      );
    } catch (_) {
      // A resposta fake não precisa virar SalesOrder: o que importa é o corpo.
    }
    expect(client.calls.last, contains('codvol: CX'));
    expect('codvol'.allMatches(client.calls.last).length, 1);
  });
}
