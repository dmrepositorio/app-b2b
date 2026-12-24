import 'package:app_jspecas/modules/product/data/models/product_search_history_model.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('histórico salvo pela versão com placa e veículo abre sem erro', () {
    final salvo = [
      {
        'product': 'FILTRO',
        'createdAt': '2026-12-01T10:00:00',
        'searchType': 0
      },
      {
        'product': 'ABC-1D23',
        'createdAt': '2026-12-01T10:00:00',
        'searchType': 1
      },
      {
        'product': 'VW GOL 2010',
        'createdAt': '2026-12-01T10:00:00',
        'searchType': 2
      },
      {'product': 'GARFO', 'createdAt': '2026-12-01T10:00:00'},
    ];

    final lidos = salvo
        .where(ProductSearchHistoryModel.ehBuscaDeProduto)
        .map((e) => ProductSearchHistoryModel.fromJson(json: e).product);

    expect(lidos, ['FILTRO', 'GARFO']);
  });
}
