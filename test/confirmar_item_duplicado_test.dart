import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:app_jspecas/core/data/datasources/rest_client.dart';
import 'package:app_jspecas/modules/sales/data/datasources/draft_local_datasource.dart';
import 'package:app_jspecas/modules/sales/presentation/confirmar_item_duplicado.dart';
import 'package:app_jspecas/modules/stock/data/datasources/stock_datasource.dart';

class _FakeRestClient implements RestClient {
  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

class _FakeStockDatasource extends StockDatasource {
  final Map<int, Set<int>> mapa;
  _FakeStockDatasource(this.mapa) : super(restClient: _FakeRestClient());

  @override
  Future<Set<int>> codigosSimilares(int codprod) async =>
      mapa[codprod] ?? const {};
}

DraftItem _item(int codprod, String descricao, {int qtd = 1}) => DraftItem(
      codprod: codprod,
      descricao: descricao,
      quantidade: qtd,
      valorUnitario: 10,
      precoBase: 10,
      codvol: 'PC',
    );

void main() {
  testWidgets('avisa quando o carrinho ja possui um item semelhante e respeita Cancelar/OK', (tester) async {
    final api = _FakeStockDatasource({
      2002: {1001},
    });
    final itens = [_item(1001, 'LAMPADA H7 24V OSRAM', qtd: 2)];

    bool? resultado;
    await tester.pumpWidget(
      MaterialApp(
        home: Builder(
          builder: (ctx) => Scaffold(
            body: ElevatedButton(
              onPressed: () async {
                resultado = await confirmarItemDuplicado(
                  ctx,
                  codprod: 2002,
                  itensNoCarrinho: itens,
                  api: api,
                );
              },
              child: const Text('Add'),
            ),
          ),
        ),
      ),
    );

    // 1) Toca em Add -> abre modal -> Cancelar -> false
    await tester.tap(find.text('Add'));
    await tester.pumpAndSettle();

    expect(find.text('Confirmação'), findsOneWidget);
    expect(find.text('O carrinho já possui um item semelhante.'), findsOneWidget);
    expect(find.textContaining('#1001'), findsOneWidget);
    expect(find.text('Deseja continuar e adicionar o item?'), findsOneWidget);

    await tester.tap(find.text('Cancelar'));
    await tester.pumpAndSettle();
    expect(resultado, isFalse);

    // 2) Toca em Add de novo -> OK -> true (usa cache em memória)
    await tester.tap(find.text('Add'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('OK'));
    await tester.pumpAndSettle();
    expect(resultado, isTrue);
  });

  testWidgets('nao abre dialogo quando nao ha item semelhante no carrinho', (tester) async {
    final api = _FakeStockDatasource({
      3003: {9999},
    });
    final itens = [_item(1001, 'LAMPADA H7 24V OSRAM')];

    bool? resultado;
    await tester.pumpWidget(
      MaterialApp(
        home: Builder(
          builder: (ctx) => Scaffold(
            body: ElevatedButton(
              onPressed: () async {
                resultado = await confirmarItemDuplicado(
                  ctx,
                  codprod: 3003,
                  itensNoCarrinho: itens,
                  api: api,
                );
              },
              child: const Text('Add'),
            ),
          ),
        ),
      ),
    );

    await tester.tap(find.text('Add'));
    await tester.pumpAndSettle();

    expect(find.text('Confirmação'), findsNothing);
    expect(resultado, isTrue);
  });

  testWidgets('detecta semelhante offline usando similaresConhecidos', (tester) async {
    final api = _FakeStockDatasource(const {});
    final itens = [_item(4001, 'BOBINA BOSCH')];

    bool? resultado;
    await tester.pumpWidget(
      MaterialApp(
        home: Builder(
          builder: (ctx) => Scaffold(
            body: ElevatedButton(
              onPressed: () async {
                resultado = await confirmarItemDuplicado(
                  ctx,
                  codprod: 4002,
                  itensNoCarrinho: itens,
                  api: api,
                  similaresConhecidos: const [4001],
                );
              },
              child: const Text('Add'),
            ),
          ),
        ),
      ),
    );

    await tester.tap(find.text('Add'));
    await tester.pumpAndSettle();

    expect(find.text('O carrinho já possui um item semelhante.'), findsOneWidget);
    await tester.tap(find.text('OK'));
    await tester.pumpAndSettle();
    expect(resultado, isTrue);
  });

  testWidgets('confirmarItensRepetidosEmLote avisa quando lote contem item ja no carrinho', (tester) async {
    final itens = [_item(5001, 'FILTRO OLEO', qtd: 3)];

    bool? resultado;
    await tester.pumpWidget(
      MaterialApp(
        home: Builder(
          builder: (ctx) => Scaffold(
            body: ElevatedButton(
              onPressed: () async {
                resultado = await confirmarItensRepetidosEmLote(
                  ctx,
                  codprodsNovos: const [5001, 5002],
                  itensNoCarrinho: itens,
                );
              },
              child: const Text('Importar'),
            ),
          ),
        ),
      ),
    );

    await tester.tap(find.text('Importar'));
    await tester.pumpAndSettle();

    expect(find.text('O carrinho já possui este item.'), findsOneWidget);
    await tester.tap(find.text('Cancelar'));
    await tester.pumpAndSettle();
    expect(resultado, isFalse);
  });
}
