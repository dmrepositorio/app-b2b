// Dart imports:
import 'dart:async';

// Flutter imports:
import 'package:flutter/material.dart';

// Package imports:
import 'package:gap/gap.dart';
import 'package:intl/intl.dart';

// Project imports:
import 'package:app_jspecas/core/config/dependecy_injection.dart';
import 'package:app_jspecas/core/data/datasources/rest_client.dart';
import 'package:app_jspecas/core/errors/exceptions.dart';
import 'package:app_jspecas/core/utils/helpers.dart';
import 'package:app_jspecas/modules/dashboard/presentation/widgets/seller_flow_ui.dart';
import 'package:app_jspecas/modules/menu/presentation/bloc/menu_cubit.dart';
import 'package:app_jspecas/modules/sales/data/datasources/cart_session.dart';
import 'package:app_jspecas/modules/sales/presentation/confirmar_item_duplicado.dart';
import 'package:app_jspecas/modules/sales/presentation/pages/draft_order_page.dart';
import 'package:app_jspecas/modules/stock/data/datasources/catalog_local_datasource.dart';
import 'package:app_jspecas/modules/stock/data/datasources/catalog_sync.dart';
import 'package:app_jspecas/modules/stock/data/datasources/stock_datasource.dart';
import 'package:app_jspecas/modules/stock/presentation/pages/stock_details_page.dart';
import 'package:app_jspecas/modules/stock/presentation/widgets/product_order_row.dart';
import 'package:app_jspecas/core/ui/social_ui.dart';

/// Vitrine de produtos com rolagem infinita.
///
/// Abre já listando: com 172 mil produtos, obrigar a busca antes de mostrar
/// qualquer coisa esconde o catálogo de quem não sabe o que procurar. A busca
/// filtra a mesma lista.
class StockPage extends StatefulWidget {
  final StockDatasource? datasource;

  /// Termo inicial (ex.: busca da home).
  final String? initialTerm;

  /// Abre na aba Ofertas (atalho da home).
  final bool ofertas;

  const StockPage({
    super.key,
    this.datasource,
    this.initialTerm,
    this.ofertas = false,
  });

  @override
  State<StockPage> createState() => _StockPageState();
}

class _StockPageState extends State<StockPage> {
  final _controller = TextEditingController();
  final _scroll = ScrollController();
  final _moeda = NumberFormat.simpleCurrency(locale: 'pt_BR');

  final List<StockProduct> _produtos = [];
  final _local = CatalogLocalDatasource();

  Timer? _debounce;
  int? _proximo;
  bool _carregando = false;
  bool _acabou = false;
  String? _mensagem;
  String _termo = '';

  /// Aba Ofertas: só os produtos em promoção vigente.
  late bool _ofertas = widget.ofertas;

  /// Ligado quando os resultados saíram do SQLite, e não da API. Importa
  /// dizer: o saldo é o da carga, não o do ERP agora.
  bool _doAparelho = false;
  int _produtosSalvos = 0;
  DateTime? _ultimaCarga;
  SyncProgress? _progresso;
  String _marcaFiltro = '';
  String _refFiltro = '';
  String _unidadeFiltro = '';
  /// 0 todos · 1 só com saldo · 2 só sem saldo
  int _saldoFiltro = 0;
  bool _soComPreco = false;
  final Set<int> _similaresAbertos = {};
  final Set<int> _similaresCarregando = {};
  final Map<int, List<StockProduct>> _similares = {};
  final CartSession _carrinho = CartSession.instance;

  StockDatasource get _api =>
      widget.datasource ?? StockDatasource(restClient: getIt<RestClient>());

  CatalogSync get _sync =>
      CatalogSync(restClient: getIt<RestClient>(), local: _local);

  int get _codemp {
    try {
      return getIt<MenuCubit>().user?.company?.id.toInt() ?? 1;
    } catch (_) {
      return 1;
    }
  }

  /// Vendedor da sessão. Nulo em sessão de empresa — aí a carga não traz
  /// carteira nem formas de pagamento.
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
    final termo = widget.initialTerm?.trim();
    if (termo != null && termo.isNotEmpty) {
      _controller.text = termo;
      if (termo.length >= 2) _termo = termo;
    }
    _scroll.addListener(_aoRolar);
    _iniciar();
  }

  /// Conta o catálogo ANTES da primeira busca: sem isso `_produtosSalvos`
  /// ainda seria 0 quando `_carregar` decide entre local e rede, e a tela
  /// iria à rede mesmo tendo carga no aparelho.
  Future<void> _iniciar() async {
    await _estadoDaCarga();
    final vend = _codvend;
    if (vend != null) {
      await _carrinho.garantir(codemp: _codemp, codvend: vend);
    }
    if (!mounted) return;
    unawaited(_sync.estoqueDoDia(codemp: _codemp));
    await _carregar(reiniciar: true);
  }

  Future<void> _estadoDaCarga() async {
    final salvos = await _local.contarProdutos();
    final quando = await _sync.ultimaCarga();

    if (!mounted) return;
    setState(() {
      _produtosSalvos = salvos;
      _ultimaCarga = quando;
    });
  }

  /// Puxa o catálogo para o aparelho. É o que faz a aba e o pedido
  /// funcionarem sem sinal.
  Future<void> _puxarCatalogo({required bool completa}) async {
    setState(() => _progresso = const SyncProgress('Iniciando', 0));

    void aoProgredir(SyncProgress p) {
      if (mounted) setState(() => _progresso = p);
    }

    try {
      if (completa) {
        await _sync.completa(
          codemp: _codemp,
          codvend: _codvend,
          aoProgredir: aoProgredir,
        );
      } else {
        await _sync.complementar(
          codemp: _codemp,
          codvend: _codvend,
          aoProgredir: aoProgredir,
        );
      }

      if (!mounted) return;
      await _estadoDaCarga();
      if (!mounted) return;
      _avisar('Catálogo atualizado.');
      await _carregar(reiniciar: true);
    } on ServerException catch (e) {
      if (mounted) _avisar(e.message);
    } catch (_) {
      if (mounted) _avisar('Não foi possível baixar o catálogo.');
    } finally {
      if (mounted) setState(() => _progresso = null);
    }
  }

  void _avisar(String texto) {
    ScaffoldMessenger.of(context)
      ..clearSnackBars()
      ..showSnackBar(SnackBar(content: Text(texto)));
  }

  @override
  void dispose() {
    _debounce?.cancel();
    _scroll.removeListener(_aoRolar);
    _scroll.dispose();
    _controller.dispose();
    super.dispose();
  }

  /// Pede a próxima página antes de o usuário chegar no fim, para a rolagem
  /// não travar esperando a resposta.
  void _aoRolar() {
    if (!_scroll.hasClients || _carregando || _acabou) return;

    final faltam = _scroll.position.maxScrollExtent - _scroll.position.pixels;
    if (faltam < 600) _carregar();
  }

  /// A busca varre 172 mil produtos. Sem o intervalo, cada tecla dispara uma
  /// consulta e as respostas chegam fora de ordem.
  void _aoDigitar(String termo) {
    _debounce?.cancel();
    _debounce = Timer(const Duration(milliseconds: 500), () {
      final limpo = termo.trim();
      // 1 caractere não filtra nada útil e o servidor recusa; abaixo disso
      // volta para a vitrine completa.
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
        _mensagem = null;
      }
    });

    final cursor = reiniciar ? null : _proximo;
    // Trocar de aba no meio da resposta: a página que chega é da outra aba.
    final ofertas = _ofertas;

    try {
      final pagina = await _api.search(
        termo: _termo.isEmpty ? null : _termo,
        codemp: _codemp,
        depoisDe: cursor,
        promocao: ofertas,
      );

      if (!mounted || ofertas != _ofertas) return;
      final base = pagina.produtos.where(_passaFiltroFicha).toList();
      setState(() {
        _doAparelho = false;
        _produtos.addAll(base);
        _proximo = pagina.proximo;
        _acabou = pagina.proximo == null;
        _mensagem = _produtos.isEmpty
            ? (_ofertas
                ? 'Nenhum produto em promoção agora.'
                : 'Nenhum produto encontrado.')
            : null;
      });
      unawaited(_hidratarSaldos(base));
    } catch (erro) {
      // O catálogo do aparelho não sabe de promoção — ela muda todo dia.
      // Cair nele aqui mostraria o catálogo inteiro como se fosse oferta.
      if (_produtosSalvos > 0 && !ofertas) {
        await _carregarLocal(cursor: cursor);
        return;
      }
      if (!mounted) return;
      setState(() {
        _acabou = true;
        if (_produtos.isEmpty) {
          _mensagem = erro is ServerException
              ? erro.message
              : _ofertas
                  ? 'Sem conexão. As ofertas precisam de internet.'
                  : 'Sem conexão e sem catálogo no aparelho.\n'
                      'Baixe o catálogo enquanto tem internet.';
        }
      });
    } finally {
      if (mounted) {
        setState(() => _carregando = false);
        if (ofertas != _ofertas) unawaited(_carregar(reiniciar: true));
      }
    }
  }

  Future<void> _carregarLocal({int? cursor}) async {
    final percentual = await _percentualDoCliente();

    final itens = await _local.buscar(
      termo: _termo.isEmpty ? null : _termo,
      depoisDe: cursor,
      percentual: percentual,
      marca: _marcaFiltro,
      referencia: _refFiltro,
      unidade: _unidadeFiltro,
    );

    if (!mounted) return;
    final base = itens.where(_passaFiltroFicha).toList();
    setState(() {
      _doAparelho = true;
      _carregando = false;
      _produtos.addAll(base);
      _proximo = itens.isEmpty ? null : itens.last.codprod;
      _acabou = itens.length < 40;
      _mensagem = _produtos.isEmpty ? 'Nenhum produto encontrado.' : null;
    });
    unawaited(_hidratarSaldos(base));
  }

  /// O estoque do aparelho pode ser de outro dia; com internet, o saldo de
  /// cada item da página vem da API (soma de todos os locais, como o detalhe).
  Future<void> _hidratarSaldos(List<StockProduct> pagina) async {
    final ids = pagina.map((p) => p.codprod).toList();
    if (ids.isEmpty) return;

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
        if (_saldoFiltro != 0 || _soComPreco) {
          _produtos.removeWhere((p) => !_passaFiltroSaldo(p));
        }
      });
    }
  }

  bool get _filtroAtivo =>
      _marcaFiltro.trim().isNotEmpty ||
      _refFiltro.trim().isNotEmpty ||
      _unidadeFiltro.trim().isNotEmpty ||
      _saldoFiltro != 0 ||
      _soComPreco;

  bool _passaFiltroSaldo(StockProduct p) {
    if (_saldoFiltro == 1 && p.disponivel <= 0) return false;
    if (_saldoFiltro == 2 && p.disponivel > 0) return false;
    if (_soComPreco && p.preco == null) return false;
    return true;
  }

  bool _passaFiltroFicha(StockProduct p) {
    final marca = _marcaFiltro.trim().toLowerCase();
    if (marca.isNotEmpty && !(p.marca ?? '').toLowerCase().contains(marca)) {
      return false;
    }
    final ref = _refFiltro.trim().toLowerCase();
    if (ref.isNotEmpty &&
        !(p.referencia ?? '').toLowerCase().contains(ref)) {
      return false;
    }
    final un = _unidadeFiltro.trim().toLowerCase();
    if (un.isNotEmpty && (p.unidade ?? '').toLowerCase() != un) {
      return false;
    }
    return true;
  }

  /// Sem cliente escolhido, o preço mostrado é o da tabela base — o mesmo
  /// critério do servidor quando não recebe `codparc`.
  Future<double?> _percentualDoCliente() async => null;

  void _abrirDetalhe(StockProduct produto) {
    Navigator.of(context)
        .push(
      MaterialPageRoute(
        builder: (_) => StockDetailsPage(
          codprod: produto.codprod,
          descricao: produto.descrprod,
        ),
      ),
    )
        .then((_) => _carrinho.recarregar());
  }

  Future<void> _setQty(
    StockProduct produto,
    int quantidade, {
    int? similarDe,
  }) async {
    final vend = _codvend;
    if (vend == null) {
      if (!mounted) return;
      ScaffoldMessenger.of(context)
        ..hideCurrentSnackBar()
        ..showSnackBar(const SnackBar(content: Text('Faça login como vendedor.')));
      return;
    }
    if (quantidade > 0 && _carrinho.qtyOf(produto.codprod) == 0) {
      final conhecidos = <int>{
        for (final s in _similares[produto.codprod] ?? const <StockProduct>[])
          s.codprod,
        if (similarDe != null) ...[
          similarDe,
          for (final s in _similares[similarDe] ?? const <StockProduct>[])
            s.codprod,
        ],
      };
      final confirmado = await confirmarItemDuplicado(
        context,
        codprod: produto.codprod,
        itensNoCarrinho: _carrinho.atual?.itens ?? const [],
        api: _api,
        similaresConhecidos: conhecidos,
      );
      if (!confirmado || !mounted) return;
    }
    await _carrinho.setQty(
      produto: _carrinho.naUnidade(produto),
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

  Future<void> _abrirCarrinho() async {
    final r = _carrinho.atual;
    if (r == null) return;
    await Navigator.of(context).push(
      MaterialPageRoute(builder: (_) => DraftOrderPage(uuid: r.uuid)),
    );
    await _carrinho.recarregar();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: SoColor.background,
      appBar: SoHeader(
        title: 'Produtos',
        kind: SoPageKind.sub,
        showBack: true,
        // Logo na altura do botão voltar: a 72px estourava o topo.
        mark: soSocialMark(height: 40),
      ),
      body: Column(
        children: [
          if (_progresso != null) _barraDeProgresso(),
          _statusDoCatalogo(),
          SoAppear(
            child: Padding(
            padding: const EdgeInsets.fromLTRB(16, 8, 16, 8),
            child: Row(
              children: [
                Expanded(
                  child: TextField(
                    controller: _controller,
                    onChanged: _aoDigitar,
                    textInputAction: TextInputAction.search,
                    decoration: soInputDecoration(
                      hint: 'Buscar produtos',
                    ).copyWith(
                      prefixIcon: const Icon(Icons.search),
                      suffixIcon: _controller.text.isEmpty
                          ? null
                          : IconButton(
                              icon: const Icon(Icons.clear),
                              onPressed: () {
                                _controller.clear();
                                _debounce?.cancel();
                                _termo = '';
                                _carregar(reiniciar: true);
                              },
                            ),
                    ),
                  ),
                ),
                const Gap(8),
                IconButton.filledTonal(
                  tooltip: 'Filtros',
                  onPressed: _abrirFiltros,
                  icon: Badge(
                    isLabelVisible: _filtroAtivo,
                    child: const Icon(Icons.tune_rounded),
                  ),
                ),
              ],
            ),
          ),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 0, 16, 8),
            child: Align(
              alignment: Alignment.centerLeft,
              child: SoPills(
                tabs: const ['Todos', 'Ofertas'],
                activeIndex: _ofertas ? 1 : 0,
                onSelect: (i) {
                  if ((i == 1) == _ofertas) return;
                  setState(() => _ofertas = i == 1);
                  _carregar(reiniciar: true);
                },
              ),
            ),
          ),
          Expanded(
            child: SoSwitch(
              child: KeyedSubtree(
                key: ValueKey(_mensagem != null ? 'msg' : 'list'),
                child: _corpo(),
              ),
            ),
          ),
          _barraCarrinho(),
        ],
      ),
    );
  }

  Widget _barraCarrinho() {
    return ValueListenableBuilder<int>(
      valueListenable: _carrinho.tick,
      builder: (_, __, ___) {
        return Material(
          color: SoColor.primary,
          child: InkWell(
            onTap: _carrinho.atual == null ? null : _abrirCarrinho,
            child: SafeArea(
              top: false,
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                child: Row(
                  children: [
                    const Icon(Icons.shopping_cart_outlined, color: SoColor.onPrimary),
                    const Gap(10),
                    Expanded(
                      child: Text(
                        _carrinho.pecas == 0
                            ? 'Carrinho vazio'
                            : '${_carrinho.pecas} peças no carrinho',
                        style: const TextStyle(
                          color: SoColor.onPrimary,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                    Text(
                      _carrinho.pecas == 0 ? 'Abrir' : _moeda.format(_carrinho.total),
                      style: const TextStyle(
                        color: SoColor.onPrimary,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        );
      },
    );
  }

  void _abrirFiltros() {
    final marcaCtrl = TextEditingController(text: _marcaFiltro);
    final refCtrl = TextEditingController(text: _refFiltro);
    final unCtrl = TextEditingController(text: _unidadeFiltro);
    var saldo = _saldoFiltro;
    var comPreco = _soComPreco;
    showSoDrawer<void>(
      context: context,
      title: 'Filtros',
      heightFactor: 0.5,
      footer: Builder(
        builder: (sheetCtx) => Row(
          children: [
            Expanded(
              child: SoButton(
                label: 'Limpar',
                variant: SoButtonVariant.outline,
                onPressed: () {
                  setState(() {
                    _marcaFiltro = '';
                    _refFiltro = '';
                    _unidadeFiltro = '';
                    _saldoFiltro = 0;
                    _soComPreco = false;
                  });
                  Navigator.pop(sheetCtx);
                  _carregar(reiniciar: true);
                },
              ),
            ),
            const Gap(8),
            Expanded(
              child: SoButton(
                label: 'Aplicar',
                onPressed: () {
                  setState(() {
                    _marcaFiltro = marcaCtrl.text;
                    _refFiltro = refCtrl.text;
                    _unidadeFiltro = unCtrl.text;
                    _saldoFiltro = saldo;
                    _soComPreco = comPreco;
                  });
                  Navigator.pop(sheetCtx);
                  _carregar(reiniciar: true);
                },
              ),
            ),
          ],
        ),
      ),
      builder: (sheet) => StatefulBuilder(
        builder: (ctx, setSheet) => ListView(
          children: [
            TextField(
              controller: marcaCtrl,
              decoration: soInputDecoration(hint: 'Marca', label: 'Marca'),
            ),
            const Gap(8),
            TextField(
              controller: refCtrl,
              decoration:
                  soInputDecoration(hint: 'Referência', label: 'Referência'),
            ),
            const Gap(8),
            TextField(
              controller: unCtrl,
              decoration:
                  soInputDecoration(hint: 'UN, PC, CX…', label: 'Unidade'),
            ),
            const Gap(8),
            Text('Saldo', style: Theme.of(ctx).textTheme.labelMedium),
            const Gap(4),
            SegmentedButton<int>(
              segments: const [
                ButtonSegment(value: 0, label: Text('Todos')),
                ButtonSegment(value: 1, label: Text('Com')),
                ButtonSegment(value: 2, label: Text('Sem')),
              ],
              selected: {saldo},
              onSelectionChanged: (s) => setSheet(() => saldo = s.first),
            ),
            SwitchListTile(
              contentPadding: EdgeInsets.zero,
              title: const Text('Só com preço'),
              value: comPreco,
              onChanged: (v) => setSheet(() => comPreco = v),
            ),
            const Divider(),
            ListTile(
              contentPadding: EdgeInsets.zero,
              leading: const Icon(Icons.cloud_download_outlined),
              title: const Text('Catálogo offline'),
              subtitle: const Text('Baixar ou atualizar no aparelho'),
              onTap: () {
                Navigator.of(sheet).pop();
                _menuDeCarga();
              },
            ),
          ],
        ),
      ),
    );
  }

  void _menuDeCarga() {
    showSoDrawer<void>(
      context: context,
      title: 'Catálogo',
      builder: (sheet) => ListView(
        children: [
          ListTile(
            leading: const Icon(Icons.cloud_download_outlined),
            title: const Text('Baixar catálogo completo'),
            subtitle: const Text(
              'Produtos, preços e estoque. Cerca de 1 minuto — faça no wi-fi.',
            ),
            onTap: () {
              Navigator.of(sheet).pop();
              _puxarCatalogo(completa: true);
            },
          ),
          ListTile(
            leading: const Icon(Icons.sync),
            title: const Text('Atualizar o que mudou'),
            subtitle: Text(
              _produtosSalvos > 0
                  ? 'Bem mais rápido. Use durante o dia, quando pegar sinal.'
                  : 'Sem carga anterior, baixa o catálogo completo.',
            ),
            onTap: () {
              Navigator.of(sheet).pop();
              _puxarCatalogo(completa: false);
            },
          ),
          const Divider(height: 1),
          ListTile(
            leading: const Icon(Icons.delete_outline),
            title: const Text('Apagar dados do aparelho'),
            subtitle: const Text(
              'Volta ao estado de quem nunca baixou. Sem internet, o app '
              'fica sem produtos e sem clientes.',
            ),
            onTap: () {
              Navigator.of(sheet).pop();
              _apagarCatalogo();
            },
          ),
        ],
      ),
    );
  }

  /// Apagar deixa o vendedor sem catálogo na rua, e refazer custa uma carga
  /// inteira — por isso confirma antes.
  Future<void> _apagarCatalogo() async {
    final confirmou = await showDialog<bool>(
      context: context,
      builder: (dialog) => AlertDialog(
        title: const Text('Apagar dados do aparelho?'),
        content: const Text(
          'Produtos, estoque, clientes e formas de pagamento saem do celular. '
          'Para usar sem internet de novo será preciso baixar tudo outra vez.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(dialog).pop(false),
            child: const Text('Cancelar'),
          ),
          FilledButton(
            onPressed: () => Navigator.of(dialog).pop(true),
            child: const Text('Apagar'),
          ),
        ],
      ),
    );

    if (confirmou != true) return;

    await _local.limparTudo();

    if (!mounted) return;
    await _estadoDaCarga();
    if (!mounted) return;
    _avisar('Dados apagados.');
    await _carregar(reiniciar: true);
  }

  Widget _barraDeProgresso() {
    final p = _progresso!;
    return SellerFlowSyncProgressBar(
      etapa: p.etapa,
      feitos: p.feitos,
      total: p.total,
      fracao: p.fracao,
      padding: const EdgeInsets.fromLTRB(16, 12, 16, 4),
    );
  }

  Widget _statusDoCatalogo() {
    if (_progresso != null) return const SizedBox.shrink();

    final theme = Theme.of(context);

    if (_produtosSalvos == 0) {
      return Container(
        width: double.infinity,
        color: SoColor.warningTint,
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
        child: Text(
          'Catálogo não baixado. Sem internet, esta tela e o pedido ficam vazios.',
          style: theme.textTheme.bodySmall?.copyWith(
            color: SoColor.warning,
          ),
        ),
      );
    }

    final quando = _ultimaCarga;
    final texto = quando == null
        ? '$_produtosSalvos produtos no aparelho'
        : '$_produtosSalvos produtos · baixado ${DateFormat('dd/MM HH:mm').format(quando)}';

    return Container(
      width: double.infinity,
      color: _doAparelho ? SoColor.warningTint : theme.colorScheme.surface,
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
      child: Row(
        children: [
          Icon(
            _doAparelho ? Icons.offline_pin_outlined : Icons.cloud_outlined,
            size: 14,
            color: _doAparelho ? SoColor.warning : theme.disabledColor,
          ),
          const Gap(6),
          Expanded(
            child: Text(
              // Dizer de onde veio importa: no aparelho o saldo é o da
              // carga, e pode ter mudado no ERP desde então.
              _doAparelho ? 'Do aparelho · $texto' : texto,
              style: theme.textTheme.bodySmall?.copyWith(
                color: _doAparelho ? SoColor.warning : theme.disabledColor,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _corpo() {
    if (_mensagem != null) {
      // Rolável mesmo com pouco conteúdo (`AlwaysScrollable`), senão não há o
      // que arrastar e o puxar-para-atualizar não funciona justamente na tela
      // de erro, que é onde ele mais serve.
      return RefreshIndicator(
        onRefresh: () => _carregar(reiniciar: true),
        child: ListView(
          physics: const AlwaysScrollableScrollPhysics(),
          children: [
            SizedBox(height: MediaQuery.of(context).size.height * 0.25),
            Padding(
              padding: const EdgeInsets.all(32),
              child: Text(_mensagem!, textAlign: TextAlign.center),
            ),
          ],
        ),
      );
    }

    if (_produtos.isEmpty && _carregando) {
      return const Center(child: CircularProgressIndicator());
    }

    return RefreshIndicator(
      onRefresh: () => _carregar(reiniciar: true),
      child: _linhas(),
    );
  }

  Widget _linhas() {
    return ValueListenableBuilder<int>(
      valueListenable: _carrinho.tick,
      builder: (_, __, ___) {
        return ListView.builder(
          controller: _scroll,
          padding: EdgeInsets.only(
            bottom: SellerShellInsets.of(context).contentBottomPadding(hasFab: false),
          ),
          physics: const AlwaysScrollableScrollPhysics(),
          itemCount: _produtos.length + (_acabou ? 0 : 1),
          itemBuilder: (_, i) {
            if (i >= _produtos.length) {
              return const Padding(
                padding: EdgeInsets.all(16),
                child: Center(
                  child: SizedBox(
                    width: 22,
                    height: 22,
                    child: CircularProgressIndicator(strokeWidth: 2),
                  ),
                ),
              );
            }
            final p = _produtos[i];
            return SoAppear(
              index: i,
              child: ProductOrderRow(
                // Na unidade em uso: preço, saldo e passo convertidos.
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
                onAbrir: () => _abrirDetalhe(p),
                onAbrirSimilar: _abrirDetalhe,
                onToggleSimilares: () => _toggleSimilares(p),
                onQuantidade: (q) => _setQty(p, q),
                onSimilarQty: (s, q) => _setQty(s, q, similarDe: p.codprod),
              ),
            );
          },
        );
      },
    );
  }
}
