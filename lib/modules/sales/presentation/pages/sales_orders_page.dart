// Dart imports:
import 'dart:async';

// Flutter imports:
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';

// Package imports:
import 'package:gap/gap.dart';
import 'package:intl/intl.dart';

// Project imports:
import 'package:app_jspecas/core/config/dependecy_injection.dart';
import 'package:app_jspecas/core/data/datasources/rest_client.dart';
import 'package:app_jspecas/core/errors/exceptions.dart';
import 'package:app_jspecas/core/routes/so_route_chrome.dart';
import 'package:app_jspecas/core/ui/social_ui.dart';
import 'package:app_jspecas/core/utils/helpers.dart';
import 'package:app_jspecas/modules/menu/presentation/bloc/menu_cubit.dart';
import 'package:app_jspecas/modules/sales/data/datasources/draft_local_datasource.dart';
import 'package:app_jspecas/modules/sales/data/datasources/orcamento_datasource.dart';
import 'package:app_jspecas/modules/sales/data/datasources/sales_datasource.dart';
import 'package:app_jspecas/modules/sales/presentation/orcamento_pdf_helper.dart';
import 'package:app_jspecas/modules/sales/presentation/pages/draft_order_page.dart';
import 'package:app_jspecas/modules/sales/presentation/pages/new_sale_page.dart';
import 'package:app_jspecas/modules/sales/presentation/pages/orcamento_detail_page.dart';
import 'package:app_jspecas/modules/sales/presentation/pages/sale_detail_page.dart';

class SalesOrdersPage extends StatefulWidget {
  /// Quando nulo, sai do usuário logado. Explícito só nos testes.
  final int? sellerId;

  /// CODPARC, quando a tela é a da empresa olhando os próprios pedidos.
  ///
  /// Preenchido, a lista passa a ser "os pedidos deste cliente" em vez de "os
  /// pedidos deste vendedor", e o botão de novo pedido some: no B2B a empresa
  /// ainda não compra sozinha, quem monta o pedido é o vendedor.
  final int? customerId;

  /// Esconde o FAB interno — o shell do dashboard desenha o botão acima da navbar.
  final bool embeddedInSellerShell;

  /// Dispara recarga da lista quando o shell cria um pedido.
  final ValueListenable<int>? reloadSignal;

  /// Rascunhos do aparelho. Explícito só nos testes.
  final DraftLocalDatasource? local;

  const SalesOrdersPage({
    super.key,
    this.sellerId,
    this.customerId,
    this.embeddedInSellerShell = false,
    this.reloadSignal,
    this.local,
  });

  @override
  State<SalesOrdersPage> createState() => _SalesOrdersPageState();
}

class _SalesOrdersPageState extends State<SalesOrdersPage> {
  List<SalesOrder>? _pedidos;

  /// Rascunhos guardados no aparelho, que o ERP ainda não conhece. Sem eles
  /// aqui, o "Salvar" fechava a tela e o pedido parecia ter sumido.
  List<DraftOrder> _rascunhos = [];
  String? _erro;

  /// 0 = Pedidos (rascunhos + ERP), 1 = Orçamentos salvos no Postgres.
  int _aba = 0;
  List<OrcamentoResumo>? _orcamentos;
  String? _erroOrcamentos;
  int? _compartilhandoOrcamentoId;
  final _buscaOrcamento = TextEditingController();
  Timer? _debounceBusca;

  @override
  void initState() {
    super.initState();
    widget.reloadSignal?.addListener(_onExternalReload);
    _carregar();
  }

  void _onExternalReload() {
    if (!mounted) return;
    if (_aba == 1) {
      _carregarOrcamentos();
    } else {
      _carregar();
    }
  }

  @override
  void dispose() {
    _debounceBusca?.cancel();
    _buscaOrcamento.dispose();
    widget.reloadSignal?.removeListener(_onExternalReload);
    super.dispose();
  }

  bool get _mostrarAbaOrcamentos => widget.customerId == null;

  Future<void> _carregarOrcamentos() async {
    setState(() => _erroOrcamentos = null);

    if (!getIt.isRegistered<RestClient>()) {
      if (mounted) {
        setState(() => _erroOrcamentos = 'Sessão indisponível.');
      }
      return;
    }

    try {
      final api = OrcamentoDatasource(restClient: getIt<RestClient>());
      final lista = await api.listar(busca: _buscaOrcamento.text);
      if (!mounted) return;
      setState(() => _orcamentos = lista);
    } on ServerException catch (e) {
      if (!mounted) return;
      setState(() => _erroOrcamentos = e.message);
    } catch (_) {
      if (!mounted) return;
      setState(() => _erroOrcamentos = 'Não foi possível carregar os orçamentos.');
    }
  }

  Future<void> _compartilharOrcamento(OrcamentoResumo o) async {
    if (_compartilhandoOrcamentoId != null) return;
    setState(() => _compartilhandoOrcamentoId = o.id);
    try {
      final api = OrcamentoDatasource(restClient: getIt<RestClient>());
      await compartilharOrcamentoPdf(
        api: api,
        id: o.id,
        clienteNome: o.nomeExibicao,
      );
    } on ServerException catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context)
          ..clearSnackBars()
          ..showSnackBar(SnackBar(content: Text(e.message)));
      }
    } catch (_) {
      if (mounted) {
        ScaffoldMessenger.of(context)
          ..clearSnackBars()
          ..showSnackBar(
            const SnackBar(content: Text('Não foi possível gerar o PDF.')),
          );
      }
    } finally {
      if (mounted) setState(() => _compartilhandoOrcamentoId = null);
    }
  }

  Future<void> _abrirOrcamento(OrcamentoResumo o) async {
    final mudou = await Navigator.of(context).push<bool>(
      MaterialPageRoute(builder: (_) => OrcamentoDetailPage(id: o.id)),
    );
    if (mudou == true && mounted) {
      await _carregarOrcamentos();
    }
  }

  void _trocarAba(int nova) {
    if (_aba == nova) return;
    setState(() => _aba = nova);
    if (nova == 1 && _orcamentos == null) {
      _carregarOrcamentos();
    }
  }

  /// O rodapé reserva espaço para o FAB; sem esta condição em um só lugar, a
  /// lista da empresa ficaria com um vão embaixo de um botão que não existe.
  bool get _temFab => !widget.embeddedInSellerShell && widget.customerId == null;

  int? get _sellerId {
    if (widget.sellerId != null) return widget.sellerId;
    if (!getIt.isRegistered<MenuCubit>()) return null;
    return getIt<MenuCubit>().user?.sellerId?.toInt();
  }

  Future<void> _carregar() async {
    setState(() => _erro = null);
    _carregarRascunhos();

    if (!getIt.isRegistered<RestClient>()) {
      if (mounted) {
        setState(() => _erro = 'Sessão indisponível.');
      }
      return;
    }

    try {
      final datasource = SalesDatasource(restClient: getIt<RestClient>());
      final customerId = widget.customerId;

      // A empresa não tem vendedor na sessão: exigir sellerId aqui daria
      // "Sessão sem vendedor" numa tela que nem depende dele.
      final List<SalesOrder> pedidos;

      if (customerId != null) {
        pedidos = await datasource.ordersByCustomer(customerId);
      } else {
        final sellerId = _sellerId;
        if (sellerId == null) {
          setState(() => _erro = 'Sessão sem vendedor. Entre novamente.');
          return;
        }

        pedidos = await datasource.orders(sellerId);
      }

      if (!mounted) return;
      setState(() => _pedidos = pedidos);
    } catch (e) {
      if (!mounted) return;
      setState(() => _erro = 'Não foi possível carregar os pedidos.');
    }
  }

  /// Só os do vendedor logado e com algo montado: "Nova venda" cria um
  /// rascunho vazio a cada toque, e listar esses seria só ruído.
  Future<void> _carregarRascunhos() async {
    final sellerId = _sellerId;
    if (widget.customerId != null || sellerId == null) return;

    List<DraftOrder> rascunhos;
    try {
      rascunhos = await (widget.local ?? DraftLocalDatasource()).listar();
    } catch (_) {
      return;
    }
    if (!mounted) return;
    setState(() {
      _rascunhos = rascunhos
          .where((r) =>
              r.codvend == sellerId &&
              (r.codparc != null || r.itens.isNotEmpty))
          .toList();
    });
  }

  Future<void> _abrirRascunho(DraftOrder r) async {
    await Navigator.of(context).push(
      MaterialPageRoute(builder: (_) => DraftOrderPage(uuid: r.uuid)),
    );
    if (mounted) await _carregar();
  }

  Future<void> _novaVenda() async {
    final sellerId = _sellerId;
    if (sellerId == null) return;

    final criado = await Navigator.of(context).push<bool>(
      MaterialPageRoute(builder: (_) => NewSalePage(sellerId: sellerId)),
    );

    if (criado == true) await _carregar();
  }

  @override
  Widget build(BuildContext context) {
    final spec = soChromeFor(name: 'salesOrders');

    return Scaffold(
      backgroundColor: SoColor.background,
      appBar: SoHeader(
        title: spec.title,
        kind: spec.kind,
        showBack: Navigator.canPop(context),
        onBack: () => Navigator.of(context).pop(),
      ),
      floatingActionButtonLocation: FloatingActionButtonLocation.centerFloat,
      // Sem FAB na visão da empresa: quem monta pedido é o vendedor.
      floatingActionButton: !_temFab
          ? null
          : Padding(
              padding: EdgeInsets.only(bottom: sellerNavFabBottomInset(context)),
              child: SoFab(
                icon: Icons.add_rounded,
                tooltip: 'Novo pedido',
                onPressed: _novaVenda,
              ),
            ),
      body: Column(
        children: [
          if (_mostrarAbaOrcamentos)
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 4, 20, 10),
              child: Row(
                children: [
                  Expanded(
                    child: _AbaPill(
                      label: 'Pedidos',
                      ativa: _aba == 0,
                      onTap: () => _trocarAba(0),
                    ),
                  ),
                  const Gap(8),
                  Expanded(
                    child: _AbaPill(
                      label: 'Orçamentos',
                      ativa: _aba == 1,
                      onTap: () => _trocarAba(1),
                    ),
                  ),
                ],
              ),
            ),
          if (_mostrarAbaOrcamentos && _aba == 1)
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 0, 20, 10),
              child: TextField(
                controller: _buscaOrcamento,
                textInputAction: TextInputAction.search,
                onChanged: (_) {
                  _debounceBusca?.cancel();
                  _debounceBusca = Timer(
                    const Duration(milliseconds: 350),
                    _carregarOrcamentos,
                  );
                },
                onSubmitted: (_) => _carregarOrcamentos(),
                decoration: InputDecoration(
                  hintText: 'Buscar por nº, cliente ou CNPJ',
                  prefixIcon: const Icon(Icons.search_rounded, size: 20),
                  suffixIcon: _buscaOrcamento.text.isNotEmpty
                      ? IconButton(
                          icon: const Icon(Icons.close_rounded, size: 18),
                          onPressed: () {
                            _buscaOrcamento.clear();
                            _carregarOrcamentos();
                          },
                        )
                      : null,
                  isDense: true,
                  filled: true,
                  fillColor: SoColor.card,
                  contentPadding: const EdgeInsets.symmetric(
                    horizontal: 14,
                    vertical: 10,
                  ),
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12),
                    borderSide: const BorderSide(color: SoColor.border),
                  ),
                  enabledBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12),
                    borderSide: const BorderSide(color: SoColor.border),
                  ),
                ),
              ),
            ),
          Expanded(
            child: RefreshIndicator(
              onRefresh: _aba == 1 ? _carregarOrcamentos : _carregar,
              color: SoColor.primary,
              child: _aba == 1
                  ? _corpoOrcamentos(context)
                  : _corpo(context),
            ),
          ),
        ],
      ),
    );
  }

  Widget _corpoOrcamentos(BuildContext context) {
    if (_erroOrcamentos != null) {
      return _Aviso(texto: _erroOrcamentos!, onTentar: _carregarOrcamentos);
    }
    if (_orcamentos == null) {
      return const Center(child: CircularProgressIndicator());
    }
    if (_orcamentos!.isEmpty) {
      return const _Aviso(
        texto: 'Nenhum orçamento salvo ainda.\nUse "Orçamento" na tela do pedido para gerar e salvar PDFs.',
      );
    }

    return ListView.separated(
      padding: EdgeInsets.fromLTRB(
        20,
        4,
        20,
        widget.embeddedInSellerShell
            ? SellerShellInsets.contentBreathing
            : SellerShellInsets.of(context).contentBottomPadding(
                hasFab: _temFab,
              ),
      ),
      itemCount: _orcamentos!.length,
      separatorBuilder: (_, __) => const Gap(10),
      itemBuilder: (_, i) {
        final o = _orcamentos![i];
        return SoAppear(
          index: i < 8 ? i : 8,
          child: _OrcamentoCard(
            orcamento: o,
            baixando: _compartilhandoOrcamentoId == o.id,
            onTap: () => _abrirOrcamento(o),
            onCompartilhar: () => _compartilharOrcamento(o),
          ),
        );
      },
    );
  }

  Widget _corpo(BuildContext context) {
    if (_erro != null) return _Aviso(texto: _erro!, onTentar: _carregar);
    if (_pedidos == null) {
      return const Center(child: CircularProgressIndicator());
    }
    if (_pedidos!.isEmpty && _rascunhos.isEmpty) {
      return const _Aviso(texto: 'Nenhum pedido ainda.');
    }

    final rascunhos = _rascunhos;

    return ListView.separated(
      padding: EdgeInsets.fromLTRB(
        20,
        8,
        20,
        widget.embeddedInSellerShell
            ? SellerShellInsets.contentBreathing
            : SellerShellInsets.of(context).contentBottomPadding(
                hasFab: _temFab,
              ),
      ),
      itemCount: rascunhos.length + _pedidos!.length,
      separatorBuilder: (_, __) => const Gap(10),
      itemBuilder: (_, i) {
        if (i < rascunhos.length) {
          return _RascunhoCard(
            rascunho: rascunhos[i],
            onTap: () => _abrirRascunho(rascunhos[i]),
          );
        }
        final pedido = _pedidos![i - rascunhos.length];
        return SoAppear(
          index: i < 8 ? i : 8,
          child: _PedidoCard(
            pedido: pedido,
            onTap: () => Navigator.of(context).push(
              MaterialPageRoute(
                builder: (_) => SaleDetailPage(nunota: pedido.nunota),
              ),
            ),
          ),
        );
      },
    );
  }
}

class _PedidoCard extends StatelessWidget {
  final SalesOrder pedido;
  final VoidCallback onTap;

  const _PedidoCard({required this.pedido, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return SoCard(
      onTap: onTap,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                child: Text(
                  pedido.nomeparc ?? 'Cliente ${pedido.codparc}',
                  style: _estilo(15, peso: FontWeight.w700),
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                ),
              ),
              const Gap(12),
              Text(
                _moeda(pedido.valor),
                style: _estilo(15, peso: FontWeight.w800, cor: SoColor.primary),
              ),
            ],
          ),
          const Gap(8),
          Row(
            children: [
              Expanded(
                child: Text(
                  [
                    'Nº ${pedido.nunota}',
                    if (pedido.dtneg != null) _dia(pedido.dtneg!),
                  ].join(' · '),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: _estilo(12, cor: SoColor.muted),
                ),
              ),
              const Gap(8),
              SoBadge(label: pedido.statusDescricao),
            ],
          ),
        ],
      ),
    );
  }
}

/// Rascunho do aparelho: ainda não foi para o ERP, então não tem número.
class _RascunhoCard extends StatelessWidget {
  final DraftOrder rascunho;
  final VoidCallback onTap;

  const _RascunhoCard({required this.rascunho, required this.onTap});

  @override
  Widget build(BuildContext context) {
    final r = rascunho;
    final itens = r.itens.length;

    return SoCard(
      onTap: onTap,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                child: Text(
                  r.nomeparc ??
                      (r.codparc != null
                          ? 'Cliente ${r.codparc}'
                          : 'Sem cliente'),
                  style: _estilo(15, peso: FontWeight.w700),
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                ),
              ),
              const Gap(12),
              Text(
                _moeda(r.totalItens),
                style: _estilo(15, peso: FontWeight.w800, cor: SoColor.primary),
              ),
            ],
          ),
          const Gap(8),
          Row(
            children: [
              Expanded(
                child: Text(
                  [
                    itens == 1 ? '1 item' : '$itens itens',
                    _dia(r.atualizadoEm),
                  ].join(' · '),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: _estilo(12, cor: SoColor.muted),
                ),
              ),
              const Gap(8),
              const SoBadge(label: 'Rascunho'),
            ],
          ),
        ],
      ),
    );
  }
}

class _AbaPill extends StatelessWidget {
  final String label;
  final bool ativa;
  final VoidCallback onTap;

  const _AbaPill({
    required this.label,
    required this.ativa,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Material(
      color: ativa ? SoColor.primary : SoColor.card,
      borderRadius: BorderRadius.circular(12),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(12),
        child: Container(
          padding: const EdgeInsets.symmetric(vertical: 10),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(12),
            border: Border.all(
              color: ativa ? SoColor.primary : SoColor.border,
            ),
          ),
          alignment: Alignment.center,
          child: Text(
            label,
            style: _estilo(
              13.5,
              peso: FontWeight.w700,
              cor: ativa ? SoColor.onPrimary : SoColor.ink,
            ),
          ),
        ),
      ),
    );
  }
}

class _OrcamentoCard extends StatelessWidget {
  final OrcamentoResumo orcamento;
  final bool baixando;
  final VoidCallback onTap;
  final VoidCallback onCompartilhar;

  const _OrcamentoCard({
    required this.orcamento,
    required this.baixando,
    required this.onTap,
    required this.onCompartilhar,
  });

  @override
  Widget build(BuildContext context) {
    final o = orcamento;
    return SoCard(
      onTap: onTap,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                child: Text(
                  o.nomeExibicao,
                  style: _estilo(15, peso: FontWeight.w700),
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                ),
              ),
              const Gap(12),
              Text(
                _moeda(o.valorTotal),
                style: _estilo(15, peso: FontWeight.w800, cor: SoColor.primary),
              ),
            ],
          ),
          const Gap(8),
          Row(
            children: [
              Expanded(
                child: Text(
                  [
                    'Orç. #${o.id}',
                    o.totalItens == 1 ? '1 item' : '${o.totalItens} itens',
                    _dia(o.createdAt),
                  ].join(' · '),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: _estilo(12, cor: SoColor.muted),
                ),
              ),
              const Gap(8),
              SizedBox(
                height: 32,
                child: OutlinedButton.icon(
                  onPressed: baixando ? null : onCompartilhar,
                  style: OutlinedButton.styleFrom(
                    padding: const EdgeInsets.symmetric(horizontal: 10),
                    side: const BorderSide(color: SoColor.primary),
                    foregroundColor: SoColor.primary,
                    visualDensity: VisualDensity.compact,
                  ),
                  icon: baixando
                      ? const SizedBox(
                          width: 14,
                          height: 14,
                          child: CircularProgressIndicator(strokeWidth: 2),
                        )
                      : const Icon(Icons.share_outlined, size: 15),
                  label: Text(
                    baixando ? 'PDF…' : 'PDF',
                    style: _estilo(12, peso: FontWeight.w700, cor: SoColor.primary),
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _Aviso extends StatelessWidget {
  final String texto;
  final VoidCallback? onTentar;

  const _Aviso({required this.texto, this.onTentar});

  @override
  Widget build(BuildContext context) {
    // ListView e não Column: o RefreshIndicator precisa de algo rolável.
    return ListView(
      padding: const EdgeInsets.all(32),
      children: [
        const Gap(80),
        Text(
          texto,
          textAlign: TextAlign.center,
          style: _estilo(14, cor: SoColor.muted),
        ),
        if (onTentar != null) ...[
          const Gap(16),
          Center(
            child: IntrinsicWidth(
              child: SoButton(
                label: 'Tentar de novo',
                variant: SoButtonVariant.secondary,
                onPressed: onTentar,
              ),
            ),
          ),
        ],
      ],
    );
  }
}

TextStyle _estilo(
  double tamanho, {
  FontWeight peso = FontWeight.w400,
  Color cor = SoColor.ink,
}) =>
    TextStyle(
      fontFamily: soFontFamily,
      fontSize: tamanho,
      fontWeight: peso,
      color: cor,
    );

String _moeda(num valor) => NumberFormat.currency(
      locale: 'pt_BR',
      symbol: 'R\$',
      decimalDigits: 2,
    ).format(valor);

/// Na mão: `DateFormat` com locale exige `initializeDateFormatting`, que o app
/// nunca chama.
String _dia(DateTime data) {
  final dia = data.day.toString().padLeft(2, '0');
  final mes = data.month.toString().padLeft(2, '0');
  return '$dia/$mes/${data.year}';
}
