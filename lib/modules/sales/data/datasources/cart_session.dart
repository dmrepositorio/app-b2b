import 'package:flutter/foundation.dart';

import 'package:app_jspecas/modules/sales/data/datasources/draft_local_datasource.dart';
import 'package:app_jspecas/modules/stock/data/datasources/stock_datasource.dart';

/// Carrinho da sessão — um rascunho aberto, compartilhado entre lista,
/// detalhe, similares e a tela Carrinho.
class CartSession {
  CartSession._();
  static final CartSession instance = CartSession._();

  DraftLocalDatasource _local = DraftLocalDatasource();

  /// O teste troca o banco por um em memória.
  @visibleForTesting
  set local(DraftLocalDatasource local) => _local = local;
  final ValueNotifier<int> tick = ValueNotifier(0);

  DraftOrder? _atual;

  DraftOrder? get atual => _atual;

  int qtyOf(int codprod) {
    for (final item in _atual?.itens ?? const <DraftItem>[]) {
      if (item.codprod == codprod) return item.quantidade;
    }
    return 0;
  }

  /// Unidade escolhida antes de o produto entrar no carrinho; depois quem
  /// manda é a do item. Só em memória.
  final Map<int, String> _unidadeEscolhida = {};

  /// Unidade do produto no carrinho, ou a escolhida na tela; nula = padrão.
  String? codvolOf(int codprod) {
    for (final item in _atual?.itens ?? const <DraftItem>[]) {
      if (item.codprod == codprod && item.codvol != null) return item.codvol;
    }
    return _unidadeEscolhida[codprod];
  }

  /// O produto (na padrão) visto na unidade em uso para ele.
  StockProduct naUnidade(StockProduct produto) =>
      produto.naUnidade(codvolOf(produto.codprod));

  /// Troca a unidade do produto. No carrinho, a quantidade é convertida pela
  /// unidade padrão e arredondada para cima no passo da nova (3 CX de 10 →
  /// 30 PC; 25 PC → 3 CX). O preço ajustado, que era na unidade antiga, sai.
  Future<void> trocarUnidade({
    required StockProduct produto,
    required String codvol,
    required int codemp,
    required int codvend,
  }) async {
    final antes = naUnidade(produto);
    final qtd = qtyOf(produto.codprod);
    _unidadeEscolhida[produto.codprod] = codvol;
    final depois = produto.naUnidade(codvol);

    if (qtd == 0) {
      tick.value++;
      return;
    }

    final fatorAntes = antes.unidadeAtual?.fator ?? 1;
    final fatorDepois = depois.unidadeAtual?.fator ?? 1;
    final passo = depois.agrupamentoMinimo ?? 1;
    final nova = ((qtd * fatorAntes / fatorDepois) / passo).ceil() * passo;

    await setQty(
      produto: depois,
      quantidade: nova,
      codemp: codemp,
      codvend: codvend,
    );
  }

  int get pecas =>
      _atual?.itens.fold<int>(0, (s, i) => s + i.quantidade) ?? 0;

  double get total => _atual?.totalItens ?? 0;

  Future<DraftOrder> garantir({
    required int codemp,
    required int codvend,
  }) async {
    if (_atual != null) return _atual!;
    final lista = await _local.listar();
    _atual = lista.isEmpty
        ? await _local.criar(codemp: codemp, codvend: codvend)
        : lista.first;
    tick.value++;
    return _atual!;
  }

  void anexar(DraftOrder rascunho) {
    _atual = rascunho;
    tick.value++;
  }

  /// O rascunho foi enviado ou descartado: o carrinho não pode continuar
  /// nele, senão o próximo produto o regravaria no aparelho.
  void soltar(String uuid) {
    if (_atual?.uuid != uuid) return;
    _atual = null;
    tick.value++;
  }

  Future<void> recarregar() async {
    if (_atual == null) return;
    _atual = await _local.porUuid(_atual!.uuid);
    tick.value++;
  }

  Future<void> setQty({
    required StockProduct produto,
    required int quantidade,
    required int codemp,
    required int codvend,
  }) async {
    final r = await garantir(codemp: codemp, codvend: codvend);
    final itens = [...r.itens];
    _aplicar(itens, produto, quantidade);
    await _gravar(r, itens);
  }

  /// Soma vários produtos ao carrinho gravando uma vez só: o orçamento do
  /// agente manda centenas de itens de uma vez.
  Future<void> somar({
    required List<(StockProduct, int)> itens,
    required int codemp,
    required int codvend,
  }) async {
    final r = await garantir(codemp: codemp, codvend: codvend);
    final atuais = [...r.itens];
    for (final (produto, quantidade) in itens) {
      final ix = atuais.indexWhere((i) => i.codprod == produto.codprod);
      // Em outra unidade não dá para somar: a linha passa para a nova.
      final ja = ix >= 0 && (atuais[ix].codvol ?? produto.unidade) == produto.unidade
          ? atuais[ix].quantidade
          : 0;
      _aplicar(atuais, produto, ja + quantidade);
    }
    await _gravar(r, atuais);
  }

  /// Quantidade no múltiplo do agrupamento; 0 tira o item.
  void _aplicar(List<DraftItem> itens, StockProduct produto, int quantidade) {
    final passo = produto.agrupamentoMinimo ?? 1;
    var qtd = quantidade;
    if (qtd > 0 && qtd < passo) qtd = passo;
    if (qtd > 0 && qtd % passo != 0) {
      qtd = (qtd ~/ passo) * passo;
    }

    final ix = itens.indexWhere((i) => i.codprod == produto.codprod);
    if (qtd <= 0) {
      if (ix >= 0) itens.removeAt(ix);
    } else {
      // O preço combinado é por unidade: mudou a unidade, volta ao do ERP.
      final mesmaUnidade = ix >= 0 &&
          (itens[ix].codvol ?? produto.unidade) == produto.unidade;
      final item = DraftItem(
        codprod: produto.codprod,
        descricao: produto.descrprod ?? 'Produto ${produto.codprod}',
        referencia: produto.referencia,
        quantidade: qtd,
        valorUnitario: produto.preco ?? 0,
        precoBase: produto.precoBase ?? produto.preco ?? 0,
        agrupamentoMinimo: passo,
        codvol: produto.unidade,
        precoAjustado: mesmaUnidade ? itens[ix].precoAjustado : null,
      );
      if (ix >= 0) {
        itens[ix] = item;
      } else {
        itens.add(item);
      }
    }
  }

  Future<void> _gravar(DraftOrder r, List<DraftItem> itens) async {
    _atual = DraftOrder(
      uuid: r.uuid,
      codparc: r.codparc,
      nomeparc: r.nomeparc,
      codtipvenda: r.codtipvenda,
      pagamento: r.pagamento,
      frete: r.frete,
      codemp: r.codemp,
      codvend: r.codvend,
      codparctransp: r.codparctransp,
      nometransp: r.nometransp,
      ciffob: r.ciffob,
      codcontatoEntrega: r.codcontatoEntrega,
      enderecoEntrega: r.enderecoEntrega,
      codcidEntrega: r.codcidEntrega,
      cidadeEntrega: r.cidadeEntrega,
      nunotaPrincipal: r.nunotaPrincipal,
      aguardaComplemento: r.aguardaComplemento,
      observacao: r.observacao,
      revisao: r.revisao,
      atualizadoEm: DateTime.now(),
      itens: itens,
    );
    await _local.salvar(_atual!);
    tick.value++;
  }
}
