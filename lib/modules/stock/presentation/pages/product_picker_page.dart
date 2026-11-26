// Dart imports:
import 'dart:async';

// Flutter imports:
import 'package:flutter/material.dart';

// Project imports:
import 'package:app_jspecas/core/config/dependecy_injection.dart';
import 'package:app_jspecas/core/data/datasources/rest_client.dart';
import 'package:app_jspecas/core/errors/exceptions.dart';
import 'package:app_jspecas/modules/dashboard/presentation/widgets/seller_flow_ui.dart';
import 'package:app_jspecas/modules/menu/presentation/bloc/menu_cubit.dart';
import 'package:app_jspecas/modules/sales/data/datasources/cart_session.dart';
import 'package:app_jspecas/modules/sales/presentation/confirmar_item_duplicado.dart';
import 'package:app_jspecas/modules/stock/data/datasources/catalog_local_datasource.dart';
import 'package:app_jspecas/modules/stock/data/datasources/catalog_sync.dart';
import 'package:app_jspecas/modules/stock/data/datasources/stock_datasource.dart';
import 'package:app_jspecas/modules/stock/presentation/widgets/product_order_row.dart';
import 'package:app_jspecas/core/ui/social_ui.dart';

/// Escolha de produtos para o pedido, lendo do catálogo baixado.
///
/// Se o SQLite ainda estiver vazio, a tela dispara a carga paginada da API e
/// vai salvando em background — o vendedor não precisa ir na aba Produtos antes.
///
/// Devolve os escolhidos por `Navigator.pop`. O preço vai junto só para a tela
/// somar — quem define o valor do pedido é o ERP na hora de gravar.
class ProductPickerPage extends StatefulWidget {
  /// Percentual da tabela do cliente, quando já escolhido. Nulo usa o preço
  /// da tabela base.
  final double? percentualTabela;

  /// Produtos já no pedido: o ERP recusa o pedido inteiro se o mesmo código
  /// aparecer duas vezes, então eles ficam marcados e não entram de novo.
  final Set<int> jaNoPedido;

  const ProductPickerPage({
    super.key,
    this.percentualTabela,
    this.jaNoPedido = const {},
  });

  @override
  State<ProductPickerPage> createState() => _ProductPickerPageState();
}

class _ProductPickerPageState extends State<ProductPickerPage> {
  final _local = CatalogLocalDatasource();
  final _controller = TextEditingController();
  final _scroll = ScrollController();

  final List<StockProduct> _produtos = [];
  final CartSession _carrinho = CartSession.instance;
  final Set<int> _similaresAbertos = {};
  final Set<int> _similaresCarregando = {};
  final Map<int, List<StockProduct>> _similares = {};
  StockDatasource get _api => StockDatasource(restClient: getIt<RestClient>());

  Timer? _debounce;
  Timer? _syncRefresh;
  int? _proximo;
  bool _carregando = false;
  bool _acabou = false;
  bool _sincronizando = false;
  String? _erroSync;
  SyncProgress? _progresso;
  String _termo = '';

  CatalogSync get _sync =>
      CatalogSync(restClient: getIt<RestClient>(), local: _local);

  int get _codemp {
    try {
      return getIt<MenuCubit>().user?.company?.id.toInt() ?? 1;
    } catch (_) {
      return 1;
    }
  }

  int? get _codvend {
    try {
      return getIt<MenuCubit>().user?.sellerId?.toInt();
    } catch (_) {
      return null;
    }
  }

  @override
  void initState() {
    super.initState();
    _scroll.addListener(_aoRolar);
    _iniciar();
  }

  @override
  void dispose() {
    _debounce?.cancel();
    _syncRefresh?.cancel();
    _scroll.removeListener(_aoRolar);
    _scroll.dispose();
    _controller.dispose();
    super.dispose();
  }

  Future<void> _iniciar() async {
    final vend = _codvend;
    if (vend != null) {
      await _carrinho.garantir(codemp: _codemp, codvend: vend);
    }
    final salvos = await _local.contarProdutos();

    if (!mounted) return;
    if (salvos > 0) {
      unawaited(_sync.estoqueDoDia(codemp: _codemp));
      await _carregar(reiniciar: true);
      return;
    }

    setState(() {
      _sincronizando = true;
      _progresso = const SyncProgress('Preparando', 0);
    });
    unawaited(_garantirCatalogo());
  }

  Future<void> _garantirCatalogo() async {
    void aoProgredir(SyncProgress p) {
      if (mounted) setState(() => _progresso = p);
    }

    try {
      await _sync.cargaInicialSeVazio(
        codemp: _codemp,
        codvend: _codvend,
        aoProgredir: aoProgredir,
        aoPaginaProdutos: _aoPaginaSalva,
      );

      if (!mounted) return;
      await _carregar(reiniciar: true);
    } on ServerException catch (e) {
      if (mounted) setState(() => _erroSync = e.message);
    } catch (_) {
      if (mounted) {
        setState(() => _erroSync = 'Não foi possível baixar o catálogo.');
      }
    } finally {
      if (mounted) {
        setState(() {
          _sincronizando = false;
          _progresso = null;
        });
      }
    }
  }

  /// Atualiza a vitrine conforme as páginas vão caindo no SQLite.
  void _aoPaginaSalva() {
    if (_termo.isNotEmpty) return;
    _syncRefresh?.cancel();
    _syncRefresh = Timer(const Duration(milliseconds: 400), () {
      if (!mounted || _carregando) return;
      _carregar(reiniciar: true);
    });
  }

  void _aoRolar() {
    if (!_scroll.hasClients || _carregando || _acabou) return;
    final faltam = _scroll.position.maxScrollExtent - _scroll.position.pixels;
    if (faltam < 400) _carregar();
  }

  void _aoDigitar(String termo) {
    _debounce?.cancel();
    _debounce = Timer(const Duration(milliseconds: 300), () {
      final limpo = termo.trim();
      _termo = limpo.length >= 2 ? limpo : '';
      _carregar(reiniciar: true);
    });
  }

  Future<void> _carregar({bool reiniciar = false}) async {
    if (_carregando) return;

    setState(() {
      _carregando = true;
      if (reiniciar) {
        _produtos.clear();
        _proximo = null;
        _acabou = false;
      }
    });

    final cursor = reiniciar ? null : _proximo;
    final online = await _buscarCodigoOnline(cursor);
    final itens = online?.itens ??
        await _local.buscar(
          termo: _termo.isEmpty ? null : _termo,
          depoisDe: cursor,
          percentual: widget.percentualTabela,
        );

    if (!mounted) return;
    setState(() {
      _produtos.addAll(itens);
      if (online != null) {
        _proximo = online.proximo;
        _acabou = online.proximo == null;
      } else {
        _proximo = itens.isEmpty ? null : itens.last.codprod;
        _acabou = itens.length < 40;
      }
      _carregando = false;
    });
    unawaited(_aplicarPromocoes(itens));
    unawaited(_hidratarSaldos(itens));
  }

  /// O estoque do aparelho pode ser de outro dia; com internet, o saldo de
  /// cada item da página vem da API, como na tela Produtos.
  Future<void> _hidratarSaldos(List<StockProduct> pagina) async {
    final ids = pagina.map((p) => p.codprod).toList();
    const lote = 8;
    for (var i = 0; i < ids.length; i += lote) {
      final fatia = ids.sublist(
        i,
        i + lote > ids.length ? ids.length : i + lote,
      );
      final pares = await Future.wait(fatia.map((id) async {
        try {
          final d = await _api.byCode(codprod: id, codemp: _codemp);
          final soma = d.locais.fold<double>(0, (a, l) => a + l.disponivel);
          return MapEntry(id, soma > 0 ? soma : d.disponivel);
        } catch (_) {
          return null; // sem rede: fica o saldo do aparelho
        }
      }));
      if (!mounted) return;
      setState(() {
        for (final e in pares.whereType<MapEntry<int, double>>()) {
          final ix = _produtos.indexWhere((p) => p.codprod == e.key);
          if (ix < 0) continue;
          _produtos[ix] = _produtos[ix].copyWith(disponivel: e.value);
        }
      });
    }
  }

  /// O catálogo do aparelho não sabe de promoção; a API diz quais da página
  /// estão em promoção para o cliente do pedido. Sem internet fica como está.
  Future<void> _aplicarPromocoes(List<StockProduct> pagina) async {
    final promocoes = await _api.promocoes(
      codprods: pagina.map((p) => p.codprod).toList(),
      codemp: _codemp,
      codparc: _carrinho.atual?.codparc,
    );
    if (promocoes.isEmpty || !mounted) return;
    setState(() {
      for (var i = 0; i < _produtos.length; i++) {
        final promo = promocoes[_produtos[i].codprod];
        if (promo == null) continue;
        _produtos[i] = _produtos[i].copyWith(
          preco: promo.preco,
          precoOriginal: promo.original,
        );
      }
    });
  }

  /// Busca com número vai à API: lá ela traz também os similares (TGFPAL),
  /// como o ERP — "f000zs0210" acha 12 bobinas, e o aparelho não tem os
  /// similares para achar sozinho. A API só diz quais produtos; o preço
  /// continua o do catálogo baixado, com o percentual do cliente. Sem
  /// internet devolve nulo e a busca fica no aparelho.
  Future<({List<StockProduct> itens, int? proximo})?> _buscarCodigoOnline(
    int? cursor,
  ) async {
    if (!RegExp(r'\d').hasMatch(_termo)) return null;
    try {
      final pagina = await _api.search(
        termo: _termo,
        codemp: _codemp,
        depoisDe: cursor,
      );
      final locais = await _local.porCodigos(
        pagina.produtos.map((p) => p.codprod).toList(),
        percentual: widget.percentualTabela,
      );
      final doAparelho = {for (final p in locais) p.codprod: p};
      return (
        // Produto que ainda não caiu no catálogo baixado vem como a API mandou.
        itens: [for (final p in pagina.produtos) doAparelho[p.codprod] ?? p],
        proximo: pagina.proximo,
      );
    } catch (_) {
      return null;
    }
  }

  /// Respeita o agrupamento mínimo: o ERP recusa quantidade que não seja
  /// múltipla, e o vendedor só descobriria no envio.
  Future<void> _setQty(
    StockProduct p,
    int quantidade, {
    int? similarDe,
  }) async {
    final vend = _codvend;
    if (vend == null) return;
    if (quantidade > 0 && _carrinho.qtyOf(p.codprod) == 0) {
      final conhecidos = <int>{
        for (final s in _similares[p.codprod] ?? const <StockProduct>[])
          s.codprod,
        if (similarDe != null) ...[
          similarDe,
          for (final s in _similares[similarDe] ?? const <StockProduct>[])
            s.codprod,
        ],
      };
      final confirmado = await confirmarItemDuplicado(
        context,
        codprod: p.codprod,
        itensNoCarrinho: _carrinho.atual?.itens ?? const [],
        api: _api,
        similaresConhecidos: conhecidos,
      );
      if (!confirmado || !mounted) return;
    }
    await _carrinho.setQty(
      produto: _carrinho.naUnidade(p),
      quantidade: quantidade,
      codemp: _codemp,
      codvend: vend,
    );
  }

  /// Troca a unidade de venda do produto (PC, CX...); no carrinho, converte
  /// a quantidade.
  Future<void> _trocarUnidade(StockProduct produto, String codvol) async {
    final vend = _codvend;
    if (vend == null) return;
    await _carrinho.trocarUnidade(
      produto: produto,
      codvol: codvol,
      codemp: _codemp,
      codvend: vend,
    );
    if (mounted) setState(() {});
  }

  Future<void> _toggleSimilares(StockProduct produto) async {
    final ja = _similaresAbertos.contains(produto.codprod);
    setState(() {
      if (ja) {
        _similaresAbertos.remove(produto.codprod);
      } else {
        _similaresAbertos.add(produto.codprod);
      }
    });
    if (ja || _similares.containsKey(produto.codprod)) return;
    setState(() => _similaresCarregando.add(produto.codprod));
    var lista = await _api.similares(
      codprod: produto.codprod,
      codemp: _codemp,
      codparc: _carrinho.atual?.codparc,
    );
    if (lista.isEmpty && (produto.marca ?? '').isNotEmpty) {
      lista = (await _local.buscar(marca: produto.marca, limit: 8))
          .where((p) => p.codprod != produto.codprod)
          .toList();
    }
    if (!mounted) return;
    setState(() {
      _similaresCarregando.remove(produto.codprod);
      _similares[produto.codprod] = lista;
    });
  }

  void _confirmar() {
    Navigator.of(context).pop(true);
  }

  @override
  Widget build(BuildContext context) {
    final subtitulo = _sincronizando
        ? 'Baixando catálogo para o aparelho…'
        : 'Busca no catálogo baixado no aparelho';

    return SellerFlowScaffold(
      title: 'Adicionar produtos',
      subtitle: subtitulo,
      bottomBar: SellerFlowBottomBar(
              child: ValueListenableBuilder<int>(
                valueListenable: _carrinho.tick,
                builder: (_, __, ___) => SoButton(
                  label: _carrinho.pecas == 0
                      ? 'Voltar ao carrinho'
                      : 'Carrinho · ${_carrinho.pecas} peças',
                  onPressed: _confirmar,
                ),
              ),
            ),
      body: _conteudo(),
    );
  }

  Widget _barraDeProgresso() {
    final p = _progresso!;
    return SellerFlowSyncProgressBar(
      etapa: p.etapa,
      feitos: p.feitos,
      total: p.total,
      fracao: p.fracao,
    );
  }

  Widget _bannerErro() {
    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 8, 20, 0),
      child: Material(
        color: SoColor.warningTint,
        borderRadius: BorderRadius.circular(8),
        child: Padding(
          padding: const EdgeInsets.all(12),
          child: Row(
            children: [
              Expanded(
                child: Text(
                  _erroSync!,
                  style: Theme.of(context).textTheme.bodySmall?.copyWith(
                        color: SoColor.warning,
                      ),
                ),
              ),
              TextButton(
                onPressed: () {
                  setState(() {
                    _erroSync = null;
                    _sincronizando = true;
                    _progresso = const SyncProgress('Preparando', 0);
                  });
                  unawaited(_garantirCatalogo());
                },
                child: const Text('Tentar de novo'),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _conteudo() {
    return Column(
      children: [
        if (_progresso != null) _barraDeProgresso(),
        if (_erroSync != null) _bannerErro(),
        Padding(
          padding: const EdgeInsets.fromLTRB(20, 8, 20, 12),
          child: TextField(
            controller: _controller,
            autofocus: true,
            onChanged: _aoDigitar,
            textInputAction: TextInputAction.search,
            decoration: soInputDecoration(
              hint: 'Código, referência, descrição ou marca',
            ).copyWith(prefixIcon: const Icon(Icons.search_rounded)),
          ),
        ),
        Expanded(
          child: _produtos.isEmpty && !_carregando && !_sincronizando
              ? SellerFlowEmptyState(
                  message: _erroSync != null
                      ? 'Nenhum produto no aparelho ainda.'
                      : 'Nenhum produto encontrado.',
                  icon: Icons.inventory_2_outlined,
                )
              : ValueListenableBuilder<int>(
            valueListenable: _carrinho.tick,
            builder: (_, __, ___) => ListView.builder(
            controller: _scroll,
            padding: const EdgeInsets.fromLTRB(0, 0, 0, 16),
            itemCount: _produtos.length + (_acabou ? 0 : 1),
            itemBuilder: (_, i) {
              if (i >= _produtos.length) {
                return const Padding(
                  padding: EdgeInsets.all(16),
                  child: Center(
                    child: CircularProgressIndicator(
                      color: SoColor.primary,
                    ),
                  ),
                );
              }
              final p = _produtos[i];
              return ProductOrderRow(
                produto: _carrinho.naUnidade(p),
                quantidade: _carrinho.qtyOf(p.codprod),
                expandido: _similaresAbertos.contains(p.codprod),
                carregandoSimilares: _similaresCarregando.contains(p.codprod),
                similares: (_similares[p.codprod] ?? const <StockProduct>[])
                    .map(_carrinho.naUnidade)
                    .toList(),
                onUnidade: (u) => _trocarUnidade(p, u),
                qtySimilares: {
                  for (final s in _similares[p.codprod] ?? const <StockProduct>[])
                    s.codprod: _carrinho.qtyOf(s.codprod),
                },
                onAbrir: () {},
                onToggleSimilares: () => _toggleSimilares(p),
                onQuantidade: (q) => _setQty(p, q),
                onSimilarQty: (s, q) => _setQty(s, q, similarDe: p.codprod),
              );
            },
          ),
          ),
        ),
      ],
    );
  }

}

/// O que o seletor devolve. Deliberadamente independente do `SaleItem` para o
/// módulo de estoque não depender do de vendas.
class PickedProduct {
  final int codprod;
  final String descricao;
  final String? referencia;
  final int quantidade;
  final double valorUnitario;

  /// Preço da tabela base. O pedido guarda os dois para recalcular o valor do
  /// cliente se a tabela dele mudar.
  final double precoBase;

  /// Múltiplo de venda: vai junto para o pedido continuar respeitando o passo
  /// depois que o produto sai desta tela.
  final int agrupamentoMinimo;

  const PickedProduct({
    required this.codprod,
    required this.descricao,
    this.referencia,
    required this.quantidade,
    required this.valorUnitario,
    this.precoBase = 0,
    this.agrupamentoMinimo = 1,
  });
}
