// Dart imports:
import 'dart:async';

// Package imports:
import 'package:flutter_test/flutter_test.dart';

// Project imports:
import 'package:app_jspecas/modules/stock/data/datasources/saldo_ao_vivo.dart';
import 'package:app_jspecas/modules/stock/data/datasources/stock_datasource.dart';

List<StockProduct> _pagina(Iterable<int> ids, {double saldo = 0}) =>
    [for (final id in ids) StockProduct(codprod: id, disponivel: saldo)];

void main() {
  late DateTime agora;
  late SaldoAoVivo saldos;
  late List<int> pedidos;

  setUp(() {
    agora = DateTime(2026, 11, 28, 10);
    saldos = SaldoAoVivo(agora: () => agora);
    pedidos = [];
  });

  Future<double> buscar(int id) async {
    pedidos.add(id);
    return id * 10.0;
  }

  Future<Map<int, double>> hidratar(
    List<StockProduct> pagina, {
    bool online = false,
    Future<double> Function(int)? com,
    bool Function()? ativo,
  }) async {
    final aplicados = <int, double>{};
    await saldos.hidratar(
      pagina: pagina,
      codemp: 1,
      jaVeioComSaldo: online,
      buscar: com ?? buscar,
      ativo: ativo ?? () => true,
      aplicar: aplicados.addAll,
    );
    return aplicados;
  }

  test('página do aparelho: um pedido por item, em lotes de 8', () async {
    final aplicados = await hidratar(_pagina(List.generate(40, (i) => i + 1)));

    expect(pedidos, hasLength(40));
    expect(aplicados[7], 70);
  });

  test('página da API online já com saldo não dispara byCode', () async {
    final aplicados =
        await hidratar(_pagina([1, 2, 3], saldo: 5), online: true);

    expect(pedidos, isEmpty);
    expect(aplicados, {1: 5, 2: 5, 3: 5});
  });

  test('saldo vindo da API online vale como cache para a outra tela',
      () async {
    await hidratar(_pagina([1, 2], saldo: 5), online: true);
    final aplicados = await hidratar(_pagina([1, 2, 3]));

    expect(pedidos, [3]);
    expect(aplicados, {1: 5, 2: 5, 3: 30});
  });

  test('dentro da validade, rolar de novo não repete o pedido', () async {
    await hidratar(_pagina([1, 2, 3]));
    agora = agora.add(SaldoAoVivo.validadePadrao - const Duration(seconds: 1));
    final aplicados = await hidratar(_pagina([1, 2, 3]));

    expect(pedidos, [1, 2, 3]);
    expect(aplicados, {1: 10, 2: 20, 3: 30});
  });

  test('vencida a validade, busca de novo', () async {
    await hidratar(_pagina([1, 2]));
    agora = agora.add(SaldoAoVivo.validadePadrao);
    await hidratar(_pagina([1, 2]));

    expect(pedidos, [1, 2, 1, 2]);
  });

  test('o cache é por empresa', () async {
    await hidratar(_pagina([1]));
    await saldos.hidratar(
      pagina: _pagina([1]),
      codemp: 2,
      jaVeioComSaldo: false,
      buscar: buscar,
      ativo: () => true,
      aplicar: (_) {},
    );

    expect(pedidos, [1, 1]);
  });

  test('duas solicitações simultâneas do mesmo codprod: uma requisição',
      () async {
    final resposta = Completer<double>();
    var chamadas = 0;
    Future<double> lento(int id) {
      chamadas++;
      return resposta.future;
    }

    final a = hidratar(_pagina([1]), com: lento);
    final b = hidratar(_pagina([1]), com: lento);
    resposta.complete(42);
    final r = await Future.wait([a, b]);

    expect(chamadas, 1);
    expect(r[0], {1: 42});
    expect(r[1], {1: 42});
  });

  test('ao sair da tela, os lotes que faltam não são enviados', () async {
    var ativo = true;
    Future<double> saiNoPrimeiroLote(int id) async {
      pedidos.add(id);
      ativo = false;
      return 1;
    }

    final aplicados = await hidratar(
      _pagina(List.generate(40, (i) => i + 1)),
      com: saiNoPrimeiroLote,
      ativo: () => ativo,
    );

    expect(pedidos, hasLength(8));
    expect(aplicados, isEmpty);
  });

  test('tela que já saiu não envia nada', () async {
    await hidratar(_pagina([1, 2]), ativo: () => false);
    expect(pedidos, isEmpty);
  });

  test('sem rede fica o saldo do aparelho e tenta de novo depois', () async {
    Future<double> semRede(int id) async => throw Exception('offline');

    final aplicados = await hidratar(_pagina([1, 2], saldo: 3), com: semRede);
    expect(aplicados, isEmpty);

    await hidratar(_pagina([1, 2]));
    expect(pedidos, [1, 2]);
  });
}
