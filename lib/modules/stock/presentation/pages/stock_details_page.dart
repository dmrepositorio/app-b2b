// Flutter imports:
import 'package:flutter/material.dart';

// Package imports:
import 'package:gap/gap.dart';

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
import 'package:app_jspecas/modules/stock/data/datasources/stock_datasource.dart';
import 'package:app_jspecas/modules/stock/presentation/widgets/product_order_row.dart';
import 'package:app_jspecas/core/ui/social_ui.dart';

/// Detalhe do produto: foto MinIO, ficha e saldo por local.
class StockDetailsPage extends StatefulWidget {
  final int codprod;
  final String? descricao;
  final StockDatasource? datasource;

  const StockDetailsPage({
    super.key,
    required this.codprod,
    this.descricao,
    this.datasource,
  });

  @override
  State<StockDetailsPage> createState() => _StockDetailsPageState();
}

class _StockDetailsPageState extends State<StockDetailsPage> {

  StockProductDetail? _produto;
  String? _erro;
  List<StockProduct> _similares = [];
  bool _carregandoSimilares = false;
  int _pagina = 0;
  static const _porPagina = 10;
  final CartSession _carrinho = CartSession.instance;

  StockDatasource get _api =>
      widget.datasource ?? StockDatasource(restClient: getIt<RestClient>());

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
    _carregar();
    final vend = _codvend;
    if (vend != null) {
      _carrinho.garantir(codemp: _codemp, codvend: vend);
    }
  }

  Future<void> _carregar() async {
    setState(() => _erro = null);

    try {
      final produto = await _api.byCode(
        codprod: widget.codprod,
        codemp: _codemp,
      );

      if (!mounted) return;
      setState(() => _produto = produto);
      _carregarSimilares(produto);
    } on ServerException catch (e) {
      if (!mounted) return;
      setState(() => _erro = e.message);
    } catch (_) {
      if (!mounted) return;
      setState(() => _erro = 'Não foi possível carregar o produto.');
    }
  }

  @override
  Widget build(BuildContext context) {
    final p = _produto;
    return Scaffold(
      backgroundColor: SoColor.background,
      appBar: SoHeader(
        title: widget.descricao ?? 'Produto',
        kind: SoPageKind.sub,
        showBack: true,
        // Logo na altura do botão voltar: a 72px estourava o topo.
        mark: soSocialMark(height: 40),
      ),
      floatingActionButton: p == null
          ? null
          : FloatingActionButton.extended(
              backgroundColor: SoColor.primary,
              foregroundColor: SoColor.onPrimary,
              onPressed: _abrirCarrinho,
              icon: const Icon(Icons.shopping_cart_outlined),
              label: const Text('Ver carrinho'),
            ),
      body: _corpo(),
    );
  }

  Future<void> _carregarSimilares(StockProductDetail p) async {
    setState(() => _carregandoSimilares = true);
    var lista = await _api.similares(codprod: p.codprod, codemp: _codemp);
    if (lista.isEmpty && (p.marca ?? '').isNotEmpty) {
      lista = (await CatalogLocalDatasource().buscar(marca: p.marca, limit: 8))
          .where((s) => s.codprod != p.codprod)
          .toList();
    }
    if (!mounted) return;
    setState(() {
      _similares = lista;
      _carregandoSimilares = false;
    });
  }

  Future<void> _setQty(
    StockProduct produto,
    int quantidade, {
    int? similarDe,
  }) async {
    final vend = _codvend;
    if (vend == null) {
      ScaffoldMessenger.of(context)
        ..hideCurrentSnackBar()
        ..showSnackBar(const SnackBar(content: Text('Faça login como vendedor.')));
      return;
    }
    if (quantidade > 0 && _carrinho.qtyOf(produto.codprod) == 0) {
      final conhecidos = <int>{
        for (final s in _similares) s.codprod,
        if (similarDe != null) similarDe,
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

  /// Troca a unidade de venda; no carrinho, converte a quantidade.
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

  Future<void> _abrirCarrinho() async {
    final r = _carrinho.atual;
    if (r == null) return;
    await Navigator.of(context).push(
      MaterialPageRoute(builder: (_) => DraftOrderPage(uuid: r.uuid)),
    );
    await _carrinho.recarregar();
  }

  Widget _corpo() {
    if (_erro != null) {
      return Center(
        child: Padding(
          padding: const EdgeInsets.all(32),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(_erro!, textAlign: TextAlign.center),
              const Gap(16),
              FilledButton(onPressed: _carregar, child: const Text('Tentar de novo')),
            ],
          ),
        ),
      );
    }

    final p = _produto;
    if (p == null) return const Center(child: CircularProgressIndicator());

    return RefreshIndicator(
      onRefresh: _carregar,
      child: _detalhe(p),
    );
  }

  Widget _detalhe(StockProductDetail p) {
    final nome = p.descrprod ?? 'Produto ${p.codprod}';
    return ListView(
      padding: EdgeInsets.fromLTRB(
        16,
        8,
        16,
        SellerShellInsets.of(context).contentBottomPadding(
          hasFab: true,
          extendedFab: true,
        ),
      ),
      physics: const AlwaysScrollableScrollPhysics(),
      children: [
        SoAppear(
          index: 0,
          child: ClipRRect(
          borderRadius: BorderRadius.circular(20),
          child: AspectRatio(
            aspectRatio: 1.2,
            child: Image.network(
              stockProductImageUrl(p.codprod),
              fit: BoxFit.cover,
              errorBuilder: (_, __, ___) => const ColoredBox(
                color: SoColor.offWhite,
                child: Center(
                  child: Icon(Icons.image_outlined, size: 56, color: SoColor.muted),
                ),
              ),
            ),
          ),
        ),
        ),
        const Gap(16),
        SoAppear(
          index: 1,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                nome,
                style: const TextStyle(
                  fontSize: 22,
                  fontWeight: FontWeight.w700,
                  color: SoColor.ink,
                ),
              ),
              if (p.complemento != null && p.complemento!.isNotEmpty) ...[
                const Gap(4),
                Text(p.complemento!, style: const TextStyle(color: SoColor.muted)),
              ],
            ],
          ),
        ),
        const Gap(16),
        SoAppear(
          index: 2,
          child: Material(
            color: SoColor.card,
            borderRadius: BorderRadius.circular(16),
            clipBehavior: Clip.antiAlias,
            child: Column(
              children: [
                _cartaoPreco(_carrinho.naUnidade(p)),
                const Divider(height: 1),
                ValueListenableBuilder<int>(
                  valueListenable: _carrinho.tick,
                  builder: (_, __, ___) {
                    final qtd = _carrinho.qtyOf(p.codprod);
                    // Na unidade em uso (PC, CX...): passo e preço dela.
                    final pu = _carrinho.naUnidade(p);
                    final passo = pu.agrupamentoMinimo ?? 1;
                    return Padding(
                      padding: const EdgeInsets.fromLTRB(16, 12, 16, 12),
                      child: Row(
                        children: [
                          const Text('Quantidade'),
                          const Gap(8),
                          SeletorUnidade(
                            produto: pu,
                            onUnidade: (u) => _trocarUnidade(p, u),
                          ),
                          const Spacer(),
                          IconButton(
                            onPressed: () => _setQty(p, qtd <= passo ? 0 : qtd - passo),
                            icon: const Icon(Icons.remove_circle_outline),
                          ),
                          Text(
                            '$qtd',
                            style: const TextStyle(fontWeight: FontWeight.w700),
                          ),
                          IconButton(
                            onPressed: () => _setQty(p, qtd == 0 ? passo : qtd + passo),
                            icon: const Icon(Icons.add_circle_outline),
                          ),
                        ],
                      ),
                    );
                  },
                ),
                ExpansionTile(
                  title: const Text('Ficha técnica'),
                  children: [
                    Padding(
                      padding: const EdgeInsets.fromLTRB(16, 0, 16, 12),
                      child: _ficha(p),
                    ),
                  ],
                ),
                if (_aplicacoes(p) case final aplicacoes?) aplicacoes,
                ExpansionTile(
                  title: const Text('Saldo por local'),
                  children: [
                    if (p.locais.isEmpty)
                      const Padding(
                        padding: EdgeInsets.fromLTRB(16, 0, 16, 12),
                        child: Align(
                          alignment: Alignment.centerLeft,
                          child: Text('Sem saldo em nenhum local.'),
                        ),
                      )
                    else
                      ...p.locais.map(_linhaLocal),
                  ],
                ),
              ],
            ),
          ),
        ),
        const Gap(24),
        SoAppear(
          index: 3,
          child: const Text(
            'Produtos similares',
            style: TextStyle(fontWeight: FontWeight.w700, fontSize: 16),
          ),
        ),
        const Gap(8),
        ValueListenableBuilder<int>(
          valueListenable: _carrinho.tick,
          builder: (_, __, ___) => SimilarProductsStrip(
            carregando: _carregandoSimilares,
            produtos: _similares.map(_carrinho.naUnidade).toList(),
            quantidades: {
              for (final s in _similares) s.codprod: _carrinho.qtyOf(s.codprod),
            },
            onQuantidade: (s, q) => _setQty(s, q, similarDe: p.codprod),
            onAbrirProduto: (s) {
              Navigator.of(context).push(
                MaterialPageRoute(
                  builder: (_) => StockDetailsPage(
                    codprod: s.codprod,
                    descricao: s.descrprod,
                  ),
                ),
              );
            },
          ),
        ),
      ],
    );
  }

  Widget _cartaoPreco(StockProduct p) {
    final theme = Theme.of(context);

    return Padding(
      padding: const EdgeInsets.all(16),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('Preço', style: theme.textTheme.bodySmall),
                PrecoProduto(produto: p, style: theme.textTheme.titleLarge),
                // Sem cliente escolhido o preço vem da tabela genérica. Dizer
                // isso evita o vendedor citar um valor que não é o do cliente.
                Text(
                  'Tabela geral',
                  style: theme.textTheme.bodySmall?.copyWith(
                    color: theme.disabledColor,
                  ),
                ),
              ],
            ),
            Column(
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                Text('Disponível', style: theme.textTheme.bodySmall),
                Text(
                  '${p.disponivel.toStringAsFixed(0)} ${p.unidade ?? ''}'.trim(),
                  style: theme.textTheme.titleLarge?.copyWith(
                    color: p.disponivel > 0
                        ? Colors.green.shade700
                        : theme.disabledColor,
                  ),
                ),
              ],
            ),
          ],
        ),
    );
  }

  Widget _ficha(StockProductDetail p) {
    final linhas = <(String, String?)>[
      ('Código', p.codprod.toString()),
      ('Referência', p.referencia),
      ('Marca', p.marca),
      ('Unidade', p.unidade),
      ('Grupo', p.grupo),
      ('NCM', p.ncm),
      if (p.agrupamentoMinimo != null)
        (
          'Quantidade mínima',
          'Vendido de ${p.agrupamentoMinimo} em ${p.agrupamentoMinimo}',
        ),
    ];

    return Column(
      children: [
        for (final (rotulo, valor) in linhas)
          if (valor != null && valor.isNotEmpty)
            Padding(
              padding: const EdgeInsets.symmetric(vertical: 6),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  SizedBox(
                    width: 140,
                    child: Text(
                      rotulo,
                      style: Theme.of(context).textTheme.bodySmall,
                    ),
                  ),
                  Expanded(child: Text(valor)),
                ],
              ),
            ),
      ],
    );
  }

  /// Uma aplicação por linha de `CARACTERISTICAS`, como no site, de 10 em
  /// 10: produto com centenas de aplicações virava um bloco de texto sem fim.
  Widget? _aplicacoes(StockProductDetail p) {
    final linhas = (p.caracteristicas ?? '')
        .split(RegExp(r'\r\n|\r|\n'))
        .map((l) => l.replaceFirst(RegExp(r'\s*\*\s*$'), '').trim())
        .where((l) => l.isNotEmpty)
        .toList();
    if (linhas.isEmpty) return null;

    final theme = Theme.of(context);
    final paginas = (linhas.length / _porPagina).ceil();
    final pagina = _pagina.clamp(0, paginas - 1);
    final visiveis = linhas.skip(pagina * _porPagina).take(_porPagina);

    return ExpansionTile(
      title: Text('Aplicações (${linhas.length})'),
      childrenPadding: const EdgeInsets.fromLTRB(16, 0, 16, 12),
      children: [
        for (final l in visiveis)
          Padding(
            padding: const EdgeInsets.symmetric(vertical: 6),
            child: Align(
              alignment: Alignment.centerLeft,
              child: Text(l, style: theme.textTheme.bodySmall),
            ),
          ),
        if (paginas > 1)
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              TextButton(
                onPressed: pagina > 0
                    ? () => setState(() => _pagina = pagina - 1)
                    : null,
                child: const Text('Anterior'),
              ),
              Text('Página ${pagina + 1} de $paginas'),
              TextButton(
                onPressed: pagina < paginas - 1
                    ? () => setState(() => _pagina = pagina + 1)
                    : null,
                child: const Text('Próxima'),
              ),
            ],
          ),
      ],
    );
  }

  Widget _linhaLocal(StockLocation l) {
    final theme = Theme.of(context);

    return Card(
      margin: const EdgeInsets.only(bottom: 8),
      child: ListTile(
        title: Text(l.local ?? 'Local ${l.codlocal}'),
        subtitle: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            if (l.empresa != null) Text(l.empresa!),
            Text(
              'Estoque ${l.estoque.toStringAsFixed(0)} · '
              'Reservado ${l.reservado.toStringAsFixed(0)}',
              style: theme.textTheme.bodySmall,
            ),
            if (l.atualizadoEm != null)
              Text(
                'Atualizado em ${l.atualizadoEm}',
                style: theme.textTheme.bodySmall?.copyWith(
                  color: theme.disabledColor,
                ),
              ),
          ],
        ),
        trailing: Text(
          l.disponivel.toStringAsFixed(0),
          style: theme.textTheme.titleMedium?.copyWith(
            color: l.disponivel > 0 ? Colors.green.shade700 : theme.disabledColor,
          ),
        ),
      ),
    );
  }
}
