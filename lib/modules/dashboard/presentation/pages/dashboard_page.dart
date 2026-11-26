// Flutter imports:
import 'package:flutter/material.dart';

// Package imports:
import 'package:gap/gap.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';

// Project imports:
import 'package:app_jspecas/core/config/dependecy_injection.dart';
import 'package:app_jspecas/core/data/datasources/rest_client.dart';
import 'package:app_jspecas/core/routes/app_router.dart';
import 'package:app_jspecas/core/routes/app_routes.dart';
import 'package:app_jspecas/core/ui/social_ui.dart';
import 'package:app_jspecas/core/utils/helpers.dart';
import 'package:app_jspecas/modules/customer/data/datasources/customer_b2b_datasource.dart';
import 'package:app_jspecas/modules/customer/presentation/pages/customer_detail_page.dart';
import 'package:app_jspecas/modules/customer/presentation/pages/customer_form_page.dart';
import 'package:app_jspecas/modules/customer/presentation/pages/customers_list_page.dart';
import 'package:app_jspecas/modules/customer/presentation/widgets/checkin_sheet.dart';
import 'package:app_jspecas/modules/customer/presentation/widgets/checkout_sheet.dart';
import 'package:app_jspecas/modules/customer/presentation/pages/meus_checkins_page.dart';
import 'package:app_jspecas/modules/customer/presentation/pages/meus_checkouts_page.dart';
import 'package:app_jspecas/modules/sales/presentation/pedido_do_cliente.dart';
import 'package:app_jspecas/modules/customer/presentation/widgets/customer_picker.dart';
import 'package:app_jspecas/modules/dashboard/presentation/widgets/popup_app.dart';
import 'package:app_jspecas/modules/user/presentation/widgets/atualizar_carga.dart';
import 'package:app_jspecas/modules/dashboard/presentation/pages/seller_reports_page.dart';
import 'package:app_jspecas/modules/dashboard/presentation/widgets/seller_shell_bar.dart';
import 'package:app_jspecas/core/auth/app_permissions.dart';
import 'package:app_jspecas/modules/dashboard/data/datasources/dashboard_datasource.dart';
import 'package:app_jspecas/modules/menu/presentation/bloc/menu_cubit.dart';
import 'package:app_jspecas/modules/orcamento_agente/presentation/pages/orcamento_agente_page.dart';
import 'package:app_jspecas/modules/sales/presentation/pages/new_sale_page.dart';
import 'package:app_jspecas/modules/sales/presentation/pages/sales_orders_page.dart';
import 'package:app_jspecas/modules/stock/presentation/pages/stock_page.dart';
import 'package:app_jspecas/modules/visit/presentation/pages/visit_form_page.dart';
import 'package:app_jspecas/modules/visit/presentation/pages/visits_page.dart';
import 'package:jslabs_theme/themes/theme.dart';
import 'package:jslabs_theme/widgets/primitives/base_option_item_card.dart';

/// Números exibidos no dashboard, todos vindos de `GET /dashboard/seller`.
class DashboardSummary {
  final double realizado;
  final double meta;
  final int visitasAgendadas;

  /// Falso quando o vendedor não tem meta cadastrada no ERP.
  final bool temMeta;

  /// Dia da carga no ERP, quando é anterior a hoje.
  final DateTime? desatualizadoEm;

  /// Hora em que a carga do ERP foi gravada (DT_ATUALIZACAO).
  final DateTime? atualizadoEm;

  final List<DashboardPendingItem> checkups;
  final List<DashboardPendingItem> followups;

  const DashboardSummary({
    required this.realizado,
    required this.meta,
    required this.visitasAgendadas,
    this.temMeta = true,
    this.desatualizadoEm,
    this.atualizadoEm,
    this.checkups = const [],
    this.followups = const [],
  });

  factory DashboardSummary.fromSeller(SellerDashboard dados) {
    final meta = dados.meta;

    return DashboardSummary(
      realizado: meta?.realizado ?? 0,
      meta: meta?.meta ?? 0,
      temMeta: meta?.temMeta ?? false,
      visitasAgendadas: dados.visitasAgendadas,
      desatualizadoEm: _cargaAtrasada(meta?.datamov),
      atualizadoEm: meta?.atualizadoEm,
      checkups: dados.checkups,
      followups: dados.followups,
    );
  }

  double get progresso {
    if (meta <= 0) return 0;
    return (realizado / meta).clamp(0.0, 1.0);
  }

  double get falta => (meta - realizado).clamp(0.0, double.infinity);

  double get percentual => meta <= 0 ? 0 : (realizado / meta) * 100;
}

DateTime? _cargaAtrasada(DateTime? datamov) {
  if (datamov == null) return null;
  return _mesmoDia(datamov, DateTime.now()) ? null : datamov;
}

bool _mesmoDia(DateTime a, DateTime b) =>
    a.year == b.year && a.month == b.month && a.day == b.day;

class DashboardPage extends StatefulWidget {
  /// Dados já prontos (testes). Nulo = carrega da API, que é o caso do app.
  final DashboardSummary? summary;

  /// Quando nulo, o nome vem do usuário logado.
  final String? userName;

  /// Permissões que decidem quais abas aparecem. Nulo = as da sessão, que é o
  /// caso do app; a lista explícita existe para o teste montar a tela sem
  /// subir a injeção de dependência inteira.
  final List<String>? permissions;

  const DashboardPage({
    super.key,
    this.userName,
    this.permissions,
    this.summary,
  });

  @override
  State<DashboardPage> createState() => _DashboardPageState();
}

class _DashboardPageState extends State<DashboardPage> {
  final _searchController = TextEditingController();
  final _homeNavKey = GlobalKey<NavigatorState>();
  final _customersNavKey = GlobalKey<NavigatorState>();
  final _visitsNavKey = GlobalKey<NavigatorState>();
  final _ordersNavKey = GlobalKey<NavigatorState>();
  final _customersReload = ValueNotifier(0);
  final _visitsReload = ValueNotifier(0);
  final _ordersReload = ValueNotifier(0);
  final _tabIndex = ValueNotifier(SellerShellTab.home.index);
  final _builtTabs = <int>{SellerShellTab.home.index};

  late DashboardSummary? _painel = widget.summary;
  String? _erro;

  bool _showShellFabFor(int index) =>
      index != SellerShellTab.perfil.index;

  GlobalKey<NavigatorState>? _navKeyForTab(SellerShellTab tab) => switch (tab) {
        SellerShellTab.home => _homeNavKey,
        SellerShellTab.clientes => _customersNavKey,
        SellerShellTab.visitas => _visitsNavKey,
        SellerShellTab.pedidos => _ordersNavKey,
        SellerShellTab.perfil => null,
      };

  void _popSectionToRoot(SellerShellTab tab) {
    final nav = _navKeyForTab(tab)?.currentState;
    if (nav == null) return;
    while (nav.canPop()) {
      nav.pop();
    }
  }

  /// Fonte única de "pode ver". Sem `widget.permissions`, lê a sessão.
  bool _pode(String permissao) => widget.permissions == null
      ? userCan(permissao)
      : widget.permissions!.contains(permissao);

  /// Abas liberadas para esta conta. Início e Perfil ficam sempre: uma é a
  /// tela onde ele já está, a outra é por onde ele sai do app.
  Set<SellerShellTab> get _abasLiberadas => {
        SellerShellTab.home,
        if (_pode(AppPermissions.clientesVer)) SellerShellTab.clientes,
        if (_pode(AppPermissions.agendaVer)) SellerShellTab.visitas,
        if (_pode(AppPermissions.pedidosVer)) SellerShellTab.pedidos,
        SellerShellTab.perfil,
      };

  void _selectTab(int index) {
    if (index < 0 || index >= SellerShellTab.count) return;

    // Barra escondida é só metade: os cards da home também chamam _switchTab.
    // Sem esta guarda, o atalho levaria para a aba que o botão não mostra.
    if (!_abasLiberadas.contains(SellerShellTab.values[index])) return;

    _builtTabs.add(index);

    final current = _tabIndex.value;
    if (index == current) {
      if (index != SellerShellTab.perfil.index) {
        _popSectionToRoot(SellerShellTab.values[index]);
      }
      return;
    }

    _tabIndex.value = index;
    // Voltar ao Início refaz o resumo: visita agendada ou pedido enviado nas
    // outras abas não apareciam até reabrir o app.
    if (index == SellerShellTab.home.index) _carregarPainel();
  }

  void _switchTab(SellerShellTab tab) => _selectTab(tab.index);

  @override
  void initState() {
    super.initState();
    _carregarPainel();
    // Teste monta a tela com dados prontos e sem API: popup só no app de verdade.
    if (widget.summary == null) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted) PopupApp.abrirSeHouver(context);
      });
    }
  }

  Future<void> _abrirPedidos() async {
    _switchTab(SellerShellTab.pedidos);
    await _carregarPainel();
  }

  Future<void> _abrirVisitas() async {
    _switchTab(SellerShellTab.visitas);
    await _carregarPainel();
  }

  void _abrirClientes() => _switchTab(SellerShellTab.clientes);

  /// Consulta de produto e estoque, onde fica a carga do catálogo offline.
  void _abrirProdutos({String? term, bool ofertas = false}) {
    final q = term?.trim();
    final extra = {
      if (q != null && q.isNotEmpty) 'term': q,
      if (ofertas) 'ofertas': true,
    };
    final router = GoRouter.maybeOf(context);
    if (router != null) {
      router.pushRoute(AppRoutes.stock, extra: extra.isEmpty ? null : extra);
      return;
    }
    Navigator.of(context).push(
      MaterialPageRoute(
        builder: (_) => StockPage(initialTerm: q, ofertas: ofertas),
      ),
    );
  }

  /// Check-in (GPS + foto da fachada) do cliente. Sem cliente, pede para
  /// escolher na carteira antes. Era o atalho "Checkup", que só dizia
  /// "em breve" — o check-in já existia, só na tela do cliente.
  Future<void> _checkin({int? codparc, String? nome}) async {
    final codvend = getIt<MenuCubit>().user?.sellerId?.toInt();
    if (codvend == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Sessão sem código de vendedor para registrar visita.'),
        ),
      );
      return;
    }

    if (codparc == null) {
      final escolhido = await CustomerPicker.show(context, sellerId: codvend);
      if (escolhido == null || !mounted) return;
      codparc = escolhido.codparc;
      nome = escolhido.nome;
    }

    final ok = await CheckinSheet.mostrar(
      context,
      codparc: codparc,
      codvend: codvend,
      nomeCliente: nome ?? 'Cliente #$codparc',
    );
    if (ok != true || !mounted) return;

    // Visita registrada: já abre o pedido deste cliente, na aba da Home.
    await abrirPedidoDoCliente(
      context,
      codparc: codparc,
      nome: nome ?? 'Cliente #$codparc',
      codvend: codvend,
      navigator: _homeNavKey.currentState,
    );
    if (mounted) await _carregarPainel();
  }

  void _abrirCliente(int codparc) {
    _homeNavKey.currentState?.push(
      MaterialPageRoute(builder: (_) => CustomerDetailPage(codparc: codparc)),
    );
  }

  void _abrirMeusCheckins() {
    final codvend = getIt<MenuCubit>().user?.sellerId?.toInt();
    if (codvend == null) return;

    _homeNavKey.currentState?.push(
      MaterialPageRoute(builder: (_) => MeusCheckinsPage(codvend: codvend)),
    );
  }

  /// Check-out (saída do cliente): escolhe o cliente na carteira e registra
  /// data/hora e relato livre localmente no Postgres.
  Future<void> _checkout({int? codparc, String? nome, String? documento}) async {
    final codvend = getIt<MenuCubit>().user?.sellerId?.toInt();
    if (codvend == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Sessão sem código de vendedor para registrar check-out.'),
        ),
      );
      return;
    }

    String? cidade;
    if (codparc == null) {
      final escolhido = await CustomerPicker.show(context, sellerId: codvend);
      if (escolhido == null || !mounted) return;
      codparc = escolhido.codparc;
      nome = escolhido.nome;
      documento = escolhido.documento;
      final end = escolhido.endereco;
      if (end?.cidade != null) {
        cidade = end?.uf != null ? '${end!.cidade}/${end.uf}' : end!.cidade;
      }
    }

    await CheckoutSheet.mostrar(
      context,
      codparc: codparc,
      codvend: codvend,
      nomeCliente: nome ?? 'Cliente #$codparc',
      documentoCliente: documento,
      cidadeCliente: cidade,
    );
  }

  void _abrirMeusCheckouts() {
    final codvend = getIt<MenuCubit>().user?.sellerId?.toInt();
    if (codvend == null) return;

    _homeNavKey.currentState?.push(
      MaterialPageRoute(builder: (_) => MeusCheckoutsPage(codvend: codvend)),
    );
  }

  void _abrirAgente() {
    _homeNavKey.currentState?.push(
      MaterialPageRoute(builder: (_) => const OrcamentoAgentePage()),
    );
  }

  void _abrirRelatorio() {
    final sellerId = getIt<MenuCubit>().user?.sellerId?.toInt();
    if (sellerId == null) return;

    _homeNavKey.currentState?.push(
      MaterialPageRoute(builder: (_) => SellerReportsPage(sellerId: sellerId)),
    );
  }

  /// Meta, visitas, checkups e follow-ups numa chamada só. Se falhar e já
  /// houver números na tela, eles ficam: melhor um dado de minutos atrás do
  /// que um card vazio.
  Future<void> _carregarPainel() async {
    try {
      final sellerId = getIt<MenuCubit>().user?.sellerId?.toInt();
      if (sellerId == null) {
        throw StateError('Usuário sem vendedor vinculado.');
      }

      final dados = await DashboardDatasource(restClient: getIt<RestClient>())
          .bySeller(sellerId);
      if (!mounted) return;
      setState(() {
        _painel = DashboardSummary.fromSeller(dados);
        _erro = null;
      });
    } catch (_) {
      if (!mounted || _painel != null) return;
      setState(() => _erro = 'Não foi possível carregar o resumo do mês.');
    }
  }

  void _tentarDeNovo() {
    setState(() => _erro = null);
    _carregarPainel();
  }

  @override
  void dispose() {
    _searchController.dispose();
    _tabIndex.dispose();
    _customersReload.dispose();
    _visitsReload.dispose();
    _ordersReload.dispose();
    super.dispose();
  }

  void _onSubmitSearch(String term) {
    final q = term.trim();
    if (q.isEmpty) return;
    _abrirProdutos(term: q);
  }

  String _nomeDoUsuarioLogado() {
    final user = getIt<MenuCubit>().user;
    return user?.fullName ?? user?.name ?? '';
  }

  void _showEmBreve(String label) {
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          content: Text('$label ainda não está disponível nesta versão.'),
          behavior: SnackBarBehavior.floating,
        ),
      );
  }

  void _onTabTap(int index) => _selectTab(index);

  Widget _tabOrEmpty(int index, Widget child) {
    if (!_builtTabs.contains(index)) return const SizedBox.shrink();
    return child;
  }

  Widget _sectionShell({
    required GlobalKey<NavigatorState> navKey,
    required Widget Function() rootBuilder,
  }) {
    return Navigator(
      key: navKey,
      onGenerateRoute: (_) => MaterialPageRoute<void>(
        builder: (_) => rootBuilder(),
      ),
    );
  }

  /// Abas fora da home: mesmo recuo de antes (topo seguro) e uma faixa no pé
  /// para o FAB não cobrir o último item das listas, que não sabem dele.
  Widget _abaComFolga(SellerShellTab tab, Widget child) {
    return SafeArea(
      bottom: false,
      child: Padding(
        padding: EdgeInsets.only(
          bottom: _showShellFabFor(tab.index) ? _fabFolga : 0,
        ),
        child: child,
      ),
    );
  }

  static const double _fabFolga = 76;

  Widget _buildHome(String nome) {
    return Column(
      children: [
        _HomeHeader(
          nome: nome,
          searchController: _searchController,
          onSearch: _onSubmitSearch,
          onPerfil: () => _switchTab(SellerShellTab.perfil),
          onSair: _confirmSignOut,
        ),
        Expanded(child: _buildHomeScroll()),
      ],
    );
  }

  Widget _buildHomeScroll() {
    final painel = _painel;

    return ListView(
      // Folga no pé para o FAB, que flutua sobre a lista como no design.
      padding: const EdgeInsets.fromLTRB(20, 20, 20, _fabFolga + 20),
      children: [
        if (painel != null)
          _ResumoCard(summary: painel)
        else if (_erro != null)
          _ErroCard(mensagem: _erro!, onTentar: _tentarDeNovo)
        else
          const _CarregandoCard(),
        if (painel != null) ...[
          const Gap(14),
          IntrinsicHeight(
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Expanded(
                  child: _KpiCard(
                    icon: Icons.flag_outlined,
                    label: 'Meta do mês',
                    value:
                        painel.temMeta ? _formatCurrency(painel.meta) : '—',
                  ),
                ),
                const Gap(14),
                Expanded(
                  child: _KpiCard(
                    icon: Icons.event_available_outlined,
                    label: 'Próximas visitas',
                    value: painel.visitasAgendadas == 1
                        ? '1 agendada'
                        : '${painel.visitasAgendadas} agendadas',
                    onTap: _abrirVisitas,
                  ),
                ),
              ],
            ),
          ),
        ],
        const Gap(20),
        const _SectionTitle(title: 'Atalhos'),
        const Gap(14),
        _AtalhosRow(
          onPedido: _abrirPedidos,
          onVisita: _abrirVisitas,
          onCliente: _abrirClientes,
          onProdutos: _abrirProdutos,
          onOfertas: () => _abrirProdutos(ofertas: true),
          onCheckin: _checkin,
          onCheckout: _checkout,
          onMeusCheckins: _abrirMeusCheckins,
          onMeusCheckouts: _abrirMeusCheckouts,
        ),
        if (painel != null) ...[
          const Gap(20),
          _SectionTitle(
            title: 'Check-ins pendentes',
            count: painel.checkups.length,
          ),
          const Gap(14),
          _PendingList(
            items: painel.checkups,
            icon: Icons.where_to_vote_outlined,
            vazio: 'Nenhum cliente sem check-in há mais de 30 dias.',
            // A lista é dos clientes sem check-in há 30 dias: o toque já
            // abre o check-in dele.
            onTap: (item) {
              if (item.codparc != null) {
                _checkin(codparc: item.codparc, nome: item.title);
              }
            },
          ),
          const Gap(20),
          _SectionTitle(
            title: 'Follow-ups pendentes',
            count: painel.followups.length,
          ),
          const Gap(14),
          _PendingList(
            items: painel.followups,
            icon: Icons.phone_callback_outlined,
            vazio: 'Nenhum follow-up pendente.',
            onTap: (_) => _abrirVisitas(),
          ),
        ],
        const Gap(20),
        const _SectionTitle(title: 'Desempenho do mês'),
        const Gap(14),
        SoOptionTile(
          icon: Icons.insights_rounded,
          title: 'Relatório do mês',
          subtitle: 'Venda do dia, a faturar e devoluções',
          onTap: _abrirRelatorio,
        ),
      ],
    );
  }

  Future<void> _novoCliente() async {
    if (_tabIndex.value != SellerShellTab.clientes.index) {
      _tabIndex.value = SellerShellTab.clientes.index;
      await WidgetsBinding.instance.endOfFrame;
    }

    final created = await _customersNavKey.currentState?.push<B2bCustomer>(
      MaterialPageRoute(builder: (_) => const CustomerFormPage()),
    );
    if (created != null) _customersReload.value++;
  }

  Future<void> _novaVisita() async {
    final sellerId = getIt<MenuCubit>().user?.sellerId?.toInt();
    if (sellerId == null) return;

    final saved = await _visitsNavKey.currentState?.push<bool>(
      MaterialPageRoute(
        builder: (_) => VisitFormPage(sellerId: sellerId),
      ),
    );
    if (saved == true) {
      _visitsReload.value++;
      _carregarPainel();
    }
  }

  Future<void> _novoPedido() async {
    final sellerId = getIt<MenuCubit>().user?.sellerId?.toInt();
    if (sellerId == null) return;

    final criado = await _ordersNavKey.currentState?.push<bool>(
      MaterialPageRoute(builder: (_) => NewSalePage(sellerId: sellerId)),
    );
    if (criado == true) {
      _ordersReload.value++;
      _carregarPainel();
    }
  }

  Widget? _buildShellFabButton(SellerShellTab tab) {
    if (!_showShellFabFor(tab.index)) return null;

    final fab = switch (tab) {
      SellerShellTab.home => (
          tooltip: 'Ações rápidas',
          onPressed: _mostrarAcoesRapidas,
        ),
      SellerShellTab.clientes => (
          tooltip: 'Adicionar cliente',
          onPressed: _novoCliente,
        ),
      SellerShellTab.visitas => (
          tooltip: 'Agendar visita',
          onPressed: _novaVisita,
        ),
      SellerShellTab.pedidos => (
          tooltip: 'Novo pedido',
          onPressed: _novoPedido,
        ),
      SellerShellTab.perfil => null,
    };
    if (fab == null) return null;

    return SoFab(
      icon: Icons.add_rounded,
      tooltip: fab.tooltip,
      onPressed: fab.onPressed,
    );
  }

  void _mostrarAcoesRapidas() {
    showSoDrawer<void>(
      context: context,
      title: 'Ações rápidas',
      builder: (sheetContext) {
        void fecharE(VoidCallback acao) {
          Navigator.pop(sheetContext);
          acao();
        }

        return SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              SoOptionTile(
                icon: Icons.receipt_long_outlined,
                title: 'Novo pedido',
                subtitle: 'Catálogo e tabela do cliente',
                onTap: () => fecharE(_abrirPedidos),
              ),
              const Gap(10),
              SoOptionTile(
                icon: Icons.event_outlined,
                title: 'Nova visita',
                subtitle: 'Agendar na carteira',
                onTap: () => fecharE(_abrirVisitas),
              ),
              const Gap(10),
              SoOptionTile(
                icon: Icons.person_add_alt_outlined,
                title: 'Novo cliente',
                subtitle: 'Cadastro PJ do varejo',
                onTap: () => fecharE(_novoCliente),
              ),
              const Gap(16),
            ],
          ),
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final nome = widget.userName ?? _nomeDoUsuarioLogado();

    return ValueListenableBuilder<int>(
      valueListenable: _tabIndex,
      builder: (context, tabIndex, _) {
        final tab = SellerShellTab.values[tabIndex];
        final fab = _buildShellFabButton(tab);

        return Scaffold(
          backgroundColor: SoColor.background,
          bottomNavigationBar: SellerShellBar(
            selectedIndex: tabIndex,
            onSelect: _onTabTap,
            visibleTabs: _abasLiberadas,
          ),
          body: Stack(
            fit: StackFit.expand,
            children: [
              IndexedStack(
                index: tabIndex,
                children: [
                  _tabOrEmpty(
                    SellerShellTab.home.index,
                    _sectionShell(
                      navKey: _homeNavKey,
                      rootBuilder: () => _buildHome(nome),
                    ),
                  ),
                  _tabOrEmpty(
                    SellerShellTab.clientes.index,
                    _abaComFolga(
                      SellerShellTab.clientes,
                      _sectionShell(
                        navKey: _customersNavKey,
                        rootBuilder: () => CustomersListPage(
                          embeddedInSellerShell: true,
                          reloadSignal: _customersReload,
                        ),
                      ),
                    ),
                  ),
                  _tabOrEmpty(
                    SellerShellTab.visitas.index,
                    _abaComFolga(
                      SellerShellTab.visitas,
                      _sectionShell(
                        navKey: _visitsNavKey,
                        rootBuilder: () => VisitsPage(
                          embeddedInSellerShell: true,
                          reloadSignal: _visitsReload,
                        ),
                      ),
                    ),
                  ),
                  _tabOrEmpty(
                    SellerShellTab.pedidos.index,
                    _abaComFolga(
                      SellerShellTab.pedidos,
                      _sectionShell(
                        navKey: _ordersNavKey,
                        rootBuilder: () => SalesOrdersPage(
                          embeddedInSellerShell: true,
                          reloadSignal: _ordersReload,
                        ),
                      ),
                    ),
                  ),
                  _tabOrEmpty(
                    SellerShellTab.perfil.index,
                    _abaComFolga(
                      SellerShellTab.perfil,
                      _SellerProfileTab(
                        nome: nome,
                        onOpenProfileData: () => GoRouter.of(context)
                            .pushRoute(AppRoutes.profile),
                        onOpenOrders: _abrirPedidos,
                        onOpenPartners: () {
                          context.pushNamed(
                            AppRoutes.customerCreation.name,
                            extra: {'fromHome': true},
                          );
                        },
                        onChangePhoto: () =>
                            _showEmBreve('Alterar foto de perfil'),
                        onSignOut: () => _confirmSignOut(),
                      ),
                    ),
                  ),
                ],
              ),
              if (fab != null) Positioned(right: 20, bottom: 20, child: fab),
              // Agente de orçamento, logo acima do "+" da home.
              if (tab == SellerShellTab.home &&
                  _pode(AppPermissions.orcamentoAgenteUsar))
                Positioned(
                  right: 24,
                  bottom: 88,
                  child: FloatingActionButton.small(
                    heroTag: 'agente-orcamento',
                    tooltip: 'Agente de orçamento',
                    backgroundColor: SoColor.dark,
                    foregroundColor: SoColor.onPrimary,
                    onPressed: _abrirAgente,
                    child: const Icon(Icons.auto_awesome_rounded),
                  ),
                ),
            ],
          ),
        );
      },
    );
  }

  Future<void> _confirmSignOut() async {
    final cubit = getIt<MenuCubit>();
    final router = GoRouter.of(context);
    await showDialog<void>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Aviso'),
        content: const Text('Deseja sair do aplicativo?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(),
            child: const Text('Cancelar'),
          ),
          TextButton(
            onPressed: () async {
              Navigator.of(context).pop();
              await cubit.signOut();
              router.goNamed(AppRoutes.signIn.name);
            },
            child: const Text('Confirmar'),
          ),
        ],
      ),
    );
  }
}

/// Topo escuro da home: saudação, avatar com o menu da conta e a busca.
class _HomeHeader extends StatelessWidget {
  final String nome;
  final TextEditingController searchController;
  final ValueChanged<String> onSearch;
  final VoidCallback onPerfil;
  final VoidCallback onSair;

  const _HomeHeader({
    required this.nome,
    required this.searchController,
    required this.onSearch,
    required this.onPerfil,
    required this.onSair,
  });

  @override
  Widget build(BuildContext context) {
    final displayName = nome.trim().isEmpty ? 'Vendedor' : nome.trim();
    final initials = displayName[0].toUpperCase();

    return Container(
      color: SoColor.dark,
      padding: EdgeInsets.fromLTRB(
        20,
        MediaQuery.paddingOf(context).top + 8,
        20,
        24,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      'Olá,',
                      style: TextStyle(
                        fontFamily: soFontFamily,
                        fontSize: 13,
                        color: SoColor.neutral400,
                      ),
                    ),
                    const Gap(2),
                    Text(
                      displayName,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        fontFamily: soFontFamily,
                        fontSize: 22,
                        fontWeight: FontWeight.w700,
                        letterSpacing: -.3,
                        color: SoColor.onPrimary,
                      ),
                    ),
                  ],
                ),
              ),
              const Gap(10),
              PopupMenuButton<VoidCallback>(
                tooltip: 'Minha conta',
                onSelected: (acao) => acao(),
                itemBuilder: (_) => [
                  PopupMenuItem(
                    value: onPerfil,
                    child: const ListTile(
                      leading: Icon(Icons.person_outline_rounded),
                      title: Text('Meu perfil'),
                      contentPadding: EdgeInsets.zero,
                    ),
                  ),
                  PopupMenuItem(
                    value: onSair,
                    child: const ListTile(
                      leading: Icon(Icons.logout_rounded),
                      title: Text('Sair'),
                      contentPadding: EdgeInsets.zero,
                    ),
                  ),
                ],
                child: Container(
                  width: 40,
                  height: 40,
                  alignment: Alignment.center,
                  decoration: const BoxDecoration(
                    color: SoColor.primary,
                    shape: BoxShape.circle,
                  ),
                  child: Text(
                    initials,
                    style: const TextStyle(
                      fontFamily: soFontFamily,
                      fontSize: 15,
                      fontWeight: FontWeight.w700,
                      color: SoColor.onPrimary,
                    ),
                  ),
                ),
              ),
            ],
          ),
          const Gap(18),
          SoSearchField(
            controller: searchController,
            hint: 'Buscar clientes, pedidos, peças…',
            onSubmitted: onSearch,
          ),
        ],
      ),
    );
  }
}

class _SectionTitle extends StatelessWidget {
  final String title;

  /// Contador em pill laranja-clara à direita. Nulo ou zero = sem pill.
  final int? count;

  const _SectionTitle({required this.title, this.count});

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Expanded(
          child: Text(
            title,
            style: const TextStyle(
              fontFamily: soFontFamily,
              fontSize: 17,
              fontWeight: FontWeight.w700,
              letterSpacing: -.2,
              color: SoColor.ink,
            ),
          ),
        ),
        if (count != null && count! > 0)
          Container(
            constraints: const BoxConstraints(minWidth: 24),
            height: 24,
            padding: const EdgeInsets.symmetric(horizontal: 8),
            alignment: Alignment.center,
            decoration: BoxDecoration(
              color: SoColor.primaryTint,
              borderRadius: BorderRadius.circular(SoRadius.pill),
            ),
            child: Text(
              '$count',
              style: const TextStyle(
                fontFamily: soFontFamily,
                fontSize: 12,
                fontWeight: FontWeight.w700,
                color: SoColor.primary,
              ),
            ),
          ),
      ],
    );
  }
}

class _AtalhosRow extends StatelessWidget {
  final VoidCallback onPedido;
  final VoidCallback onVisita;
  final VoidCallback onCliente;
  final VoidCallback onProdutos;
  final VoidCallback onOfertas;
  final VoidCallback onCheckin;
  final VoidCallback onCheckout;
  final VoidCallback onMeusCheckins;
  final VoidCallback onMeusCheckouts;

  const _AtalhosRow({
    required this.onPedido,
    required this.onVisita,
    required this.onCliente,
    required this.onProdutos,
    required this.onOfertas,
    required this.onCheckin,
    required this.onCheckout,
    required this.onMeusCheckins,
    required this.onMeusCheckouts,
  });

  @override
  Widget build(BuildContext context) {
    final atalhos = [
      (Icons.receipt_long_outlined, 'Pedido', onPedido),
      (Icons.event_outlined, 'Visita', onVisita),
      (Icons.person_add_alt_outlined, 'Cliente', onCliente),
      (Icons.inventory_2_outlined, 'Produtos', onProdutos),
      (Icons.local_offer_outlined, 'Ofertas', onOfertas),
      (Icons.where_to_vote_outlined, 'Check-in', onCheckin),
      (Icons.logout_rounded, 'Check-out', onCheckout),
      (Icons.fact_check_outlined, 'Meus check-ins', onMeusCheckins),
      (Icons.assignment_turned_in_outlined, 'Meus check-outs', onMeusCheckouts),
    ];

    // Linhas de três: com seis numa linha só os rótulos cortavam. A última
    // linha completa com espaço vazio para os cards manterem a largura.
    Widget linha(int de) => Row(
          children: [
            for (var i = de; i < de + 3; i++) ...[
              if (i > de) const Gap(8),
              if (i >= atalhos.length)
                const Expanded(child: SizedBox())
              else
                Expanded(
                  child: SoCard(
                    onTap: atalhos[i].$3,
                    padding:
                        const EdgeInsets.symmetric(vertical: 14, horizontal: 4),
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        SoIconBubble(atalhos[i].$1, size: 40),
                        const Gap(8),
                        Text(
                          atalhos[i].$2,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(
                            fontFamily: soFontFamily,
                            fontSize: 12,
                            fontWeight: FontWeight.w600,
                            color: SoColor.ink,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
            ],
          ],
        );

    return Column(children: [
      for (var de = 0; de < atalhos.length; de += 3) ...[
        if (de > 0) const Gap(8),
        linha(de),
      ],
    ]);
  }
}

/// Lista de pendências num card só, linhas separadas por fio — como no design.
class _PendingList extends StatelessWidget {
  final List<DashboardPendingItem> items;
  final IconData icon;
  final String vazio;
  final ValueChanged<DashboardPendingItem> onTap;

  const _PendingList({
    required this.items,
    required this.icon,
    required this.vazio,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    if (items.isEmpty) {
      return SoCard(
        child: Text(
          vazio,
          style: const TextStyle(
            fontFamily: soFontFamily,
            fontSize: 13,
            color: SoColor.muted,
          ),
        ),
      );
    }

    return SoCard(
      padding: EdgeInsets.zero,
      child: Column(
        children: [
          for (var i = 0; i < items.length; i++) ...[
            if (i > 0) const Divider(height: 1, color: SoColor.offWhite),
            InkWell(
              onTap: () => onTap(items[i]),
              child: Padding(
                padding:
                    const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
                child: Row(
                  children: [
                    SoIconBubble(icon),
                    const Gap(12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            items[i].title,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: const TextStyle(
                              fontFamily: soFontFamily,
                              fontSize: 14,
                              fontWeight: FontWeight.w700,
                              color: SoColor.ink,
                            ),
                          ),
                          const Gap(2),
                          _Status(texto: items[i].subtitle),
                        ],
                      ),
                    ),
                    const Icon(
                      Icons.chevron_right_rounded,
                      size: 22,
                      color: SoColor.neutral400,
                    ),
                  ],
                ),
              ),
            ),
          ],
        ],
      ),
    );
  }
}

/// Subtítulo da pendência como a API manda. "Atrasada…" sai em vermelho,
/// que é o destaque do design para o que passou do prazo.
class _Status extends StatelessWidget {
  final String texto;

  const _Status({required this.texto});

  @override
  Widget build(BuildContext context) {
    final atrasado = texto.toLowerCase().startsWith('atrasad');

    return Text(
      texto,
      maxLines: 1,
      overflow: TextOverflow.ellipsis,
      style: TextStyle(
        fontFamily: soFontFamily,
        fontSize: 12,
        fontWeight: atrasado ? FontWeight.w600 : FontWeight.w400,
        color: atrasado ? SoColor.danger : SoColor.muted,
      ),
    );
  }
}

class _SellerProfileTab extends StatelessWidget {
  final String nome;
  final VoidCallback onOpenProfileData;
  final VoidCallback onOpenOrders;
  final VoidCallback onOpenPartners;
  final VoidCallback onChangePhoto;
  final VoidCallback onSignOut;

  const _SellerProfileTab({
    required this.nome,
    required this.onOpenProfileData,
    required this.onOpenOrders,
    required this.onOpenPartners,
    required this.onChangePhoto,
    required this.onSignOut,
  });

  @override
  Widget build(BuildContext context) {
    final user = getIt<MenuCubit>().user;
    final initials = (nome.trim().isEmpty ? 'V' : nome.trim()[0]).toUpperCase();

    return ListView(
      padding: EdgeInsets.fromLTRB(
        16,
        16,
        16,
        SellerShellInsets.contentBreathing,
      ),
      children: [
        Center(
          child: Column(
            children: [
              Stack(
                children: [
                  CircleAvatar(
                    radius: 44,
                    backgroundColor: MaterialTheme.brandOrangeTint,
                    child: Text(
                      initials,
                      style:
                          Theme.of(context).textTheme.headlineMedium?.copyWith(
                                color: MaterialTheme.brandOrange,
                                fontWeight: FontWeight.w700,
                              ),
                    ),
                  ),
                  Positioned(
                    right: 0,
                    bottom: 0,
                    child: Material(
                      color: MaterialTheme.brandOrange,
                      shape: const CircleBorder(),
                      child: InkWell(
                        customBorder: const CircleBorder(),
                        onTap: onChangePhoto,
                        child: const Padding(
                          padding: EdgeInsets.all(8),
                          child: Icon(
                            Icons.camera_alt_rounded,
                            size: 16,
                            color: Colors.white,
                          ),
                        ),
                      ),
                    ),
                  ),
                ],
              ),
              const Gap(12),
              Text(
                nome.isEmpty ? 'Vendedor' : nome,
                style: Theme.of(context).textTheme.titleMedium?.copyWith(
                      fontWeight: FontWeight.w700,
                    ),
              ),
              if (user?.email != null) ...[
                const Gap(4),
                Text(
                  user!.email!,
                  style: Theme.of(context).textTheme.bodySmall?.copyWith(
                        color: MaterialTheme.neutral600,
                      ),
                ),
              ],
            ],
          ),
        ),
        const Gap(24),
        Text(
          'Conta',
          style: Theme.of(context).textTheme.labelLarge?.copyWith(
                color: MaterialTheme.neutral600,
              ),
        ),
        const Gap(10),
        BaseOptionItemCard(
          icon: Icons.badge_outlined,
          title: 'Dados do perfil',
          onTap: onOpenProfileData,
        ),
        const Gap(12),
        BaseOptionItemCard(
          icon: Icons.photo_camera_outlined,
          title: 'Imagem de perfil',
          onTap: onChangePhoto,
        ),
        const Gap(12),
        BaseOptionItemCard(
          icon: Icons.list_alt_rounded,
          title: 'Histórico de pedidos',
          onTap: onOpenOrders,
        ),
        const Gap(12),
        BaseOptionItemCard(
          icon: Icons.person_add_alt_1_outlined,
          title: 'Cadastro de parceiros',
          onTap: onOpenPartners,
        ),
        const Gap(24),
        AtualizarCarga(
          codemp: user?.company?.id.toInt() ?? 1,
          codvend: user?.sellerId?.toInt(),
        ),
        const Gap(24),
        Text(
          'Sessão',
          style: Theme.of(context).textTheme.labelLarge?.copyWith(
                color: MaterialTheme.neutral600,
              ),
        ),
        const Gap(10),
        BaseOptionItemCard(
          icon: Icons.logout_rounded,
          title: 'Sair',
          onTap: onSignOut,
        ),
      ],
    );
  }
}

class _ResumoCard extends StatelessWidget {
  final DashboardSummary summary;

  const _ResumoCard({required this.summary});

  /// "Atualizado em 31/10" quando a carga é de outro dia (o número é velho);
  /// "Atualizado hoje, 13:50" quando é de hoje e a API mandou a hora.
  String? get _atualizacao {
    final atrasada = summary.desatualizadoEm;
    if (atrasada != null) return 'Atualizado em ${_formatDay(atrasada)}';

    final quando = summary.atualizadoEm;
    if (quando == null || !_mesmoDia(quando, DateTime.now())) return null;
    return 'Atualizado hoje, ${DateFormat('HH:mm').format(quando)}';
  }

  @override
  Widget build(BuildContext context) {
    const muted = TextStyle(
      fontFamily: soFontFamily,
      fontSize: 13,
      color: SoColor.muted,
    );
    final atualizacao = _atualizacao;

    return SoCard(
      padding: const EdgeInsets.all(20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              const SoSectionLabel('Resumo do mês'),
              if (atualizacao != null) ...[
                const Gap(12),
                Expanded(
                  child: Text(
                    atualizacao,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    textAlign: TextAlign.end,
                    style: muted.copyWith(fontSize: 12),
                  ),
                ),
              ],
            ],
          ),
          const Gap(14),
          Text('Realizado no mês', style: muted.copyWith(fontSize: 14)),
          const Gap(2),
          FittedBox(
            fit: BoxFit.scaleDown,
            alignment: Alignment.centerLeft,
            child: Text(
              _formatCurrency(summary.realizado),
              maxLines: 1,
              style: const TextStyle(
                fontFamily: soFontFamily,
                fontSize: 32,
                height: 1.1,
                fontWeight: FontWeight.w700,
                letterSpacing: -.8,
                color: SoColor.ink,
              ),
            ),
          ),
          const Gap(14),
          if (summary.temMeta) ...[
            ClipRRect(
              borderRadius: BorderRadius.circular(SoRadius.pill),
              child: LinearProgressIndicator(
                value: summary.progresso,
                minHeight: 8,
                backgroundColor: SoColor.offWhite,
                valueColor: const AlwaysStoppedAnimation(SoColor.primary),
              ),
            ),
            const Gap(10),
            Row(
              children: [
                Text(
                  '${summary.percentual.toStringAsFixed(0)}% da meta',
                  style: const TextStyle(
                    fontFamily: soFontFamily,
                    fontSize: 13,
                    fontWeight: FontWeight.w600,
                    color: SoColor.primary,
                  ),
                ),
                const Gap(12),
                Expanded(
                  child: Text(
                    summary.falta > 0
                        ? 'Faltam ${_formatCurrency(summary.falta)}'
                        : 'Meta atingida',
                    textAlign: TextAlign.end,
                    style: muted,
                  ),
                ),
              ],
            ),
          ] else
            // O "Definir" do design fica de fora: a meta vem da carga do ERP,
            // o app não tem onde gravá-la.
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
              decoration: BoxDecoration(
                color: SoColor.background,
                borderRadius: BorderRadius.circular(SoRadius.sm),
              ),
              child: const Text(
                'Sem meta definida para este mês',
                style: muted,
              ),
            ),
        ],
      ),
    );
  }
}

class _CarregandoCard extends StatelessWidget {
  const _CarregandoCard();

  @override
  Widget build(BuildContext context) {
    return const SoCard(
      padding: EdgeInsets.all(20),
      child: SizedBox(
        height: 120,
        child: Center(
          child: CircularProgressIndicator(color: SoColor.primary),
        ),
      ),
    );
  }
}

class _ErroCard extends StatelessWidget {
  final String mensagem;
  final VoidCallback onTentar;

  const _ErroCard({required this.mensagem, required this.onTentar});

  @override
  Widget build(BuildContext context) {
    return SoCard(
      padding: const EdgeInsets.all(20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          const SoSectionLabel('Resumo do mês'),
          const Gap(12),
          Text(
            mensagem,
            style: const TextStyle(
              fontFamily: soFontFamily,
              fontSize: 14,
              color: SoColor.muted,
            ),
          ),
          const Gap(12),
          SoButton(
            label: 'Tentar de novo',
            variant: SoButtonVariant.secondary,
            height: 44,
            onPressed: onTentar,
          ),
        ],
      ),
    );
  }
}

/// Card pequeno da dupla Meta do mês / Próximas visitas.
class _KpiCard extends StatelessWidget {
  final IconData icon;
  final String label;
  final String value;
  final VoidCallback? onTap;

  const _KpiCard({
    required this.icon,
    required this.label,
    required this.value,
    this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return SoCard(
      onTap: onTap,
      padding: const EdgeInsets.all(18),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisSize: MainAxisSize.min,
        children: [
          SoIconBubble(icon),
          const Gap(12),
          Text(
            label,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: const TextStyle(
              fontFamily: soFontFamily,
              fontSize: 13,
              color: SoColor.muted,
            ),
          ),
          const Gap(2),
          // Valor alto em meia tela encolhe em vez de quebrar a linha.
          FittedBox(
            fit: BoxFit.scaleDown,
            alignment: Alignment.centerLeft,
            child: Text(
              value,
              maxLines: 1,
              softWrap: false,
              style: const TextStyle(
                fontFamily: soFontFamily,
                fontSize: 18,
                fontWeight: FontWeight.w700,
                letterSpacing: -.3,
                color: SoColor.ink,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

String _formatDay(DateTime data) {
  final dia = data.day.toString().padLeft(2, '0');
  final mes = data.month.toString().padLeft(2, '0');

  if (data.year != DateTime.now().year) return '$dia/$mes/${data.year}';
  return '$dia/$mes';
}

String _formatCurrency(double value) {
  return NumberFormat.currency(
    locale: 'pt_BR',
    symbol: 'R\$',
    decimalDigits: 2,
  ).format(value);
}
