// Flutter imports:
import 'package:flutter/material.dart';

// Package imports:
import 'package:gap/gap.dart';
import 'package:intl/intl.dart';

// Project imports:
import 'package:app_jspecas/core/config/dependecy_injection.dart';
import 'package:app_jspecas/core/data/datasources/rest_client.dart';
import 'package:app_jspecas/core/routes/app_routes.dart';
import 'package:app_jspecas/core/routes/so_route_chrome.dart';
import 'package:app_jspecas/core/ui/social_ui.dart';
import 'package:app_jspecas/modules/company/data/datasources/company_datasource.dart';
import 'package:app_jspecas/modules/menu/presentation/bloc/menu_cubit.dart';
import 'package:app_jspecas/modules/sales/presentation/pages/sale_detail_page.dart';
import 'package:app_jspecas/modules/sales/presentation/pages/sales_orders_page.dart';
import 'package:app_jspecas/modules/stock/presentation/pages/stock_page.dart';

/// Painel da empresa (B2B).
class CompanyDashboardPage extends StatefulWidget {
  /// Quando nulo, sai do usuário logado. Explícito só nos testes.
  final int? customerId;
  final String? companyName;

  const CompanyDashboardPage({super.key, this.customerId, this.companyName});

  @override
  State<CompanyDashboardPage> createState() => _CompanyDashboardPageState();
}

class _CompanyDashboardPageState extends State<CompanyDashboardPage> {
  CompanySummary? _resumo;
  String? _erro;

  @override
  void initState() {
    super.initState();
    _carregar();
  }

  /// Isolado do try do carregamento: falha de sessão precisa dizer que é
  /// sessão, e não virar "não foi possível carregar".
  int? get _customerId {
    if (widget.customerId != null) return widget.customerId;
    try {
      return getIt<MenuCubit>().user?.customer?.id.toInt();
    } catch (_) {
      return null;
    }
  }

  Future<void> _carregar() async {
    setState(() => _erro = null);

    final customerId = _customerId;
    if (customerId == null) {
      setState(() => _erro = 'Sessão sem empresa. Entre novamente.');
      return;
    }

    try {
      final resumo = await CompanyDatasource(restClient: getIt<RestClient>())
          .summary(customerId);
      if (!mounted) return;
      setState(() => _resumo = resumo);
    } catch (e) {
      if (!mounted) return;
      setState(() => _erro = 'Não foi possível carregar o painel.');
    }
  }

  void _abrirPedidos() {
    final customerId = _customerId;
    if (customerId == null) return;

    Navigator.of(context).push(
      MaterialPageRoute(
        builder: (_) => SalesOrdersPage(customerId: customerId),
      ),
    );
  }

  void _abrirOfertas() {
    Navigator.of(context).push(
      MaterialPageRoute(builder: (_) => const StockPage(ofertas: true)),
    );
  }

  @override
  Widget build(BuildContext context) {
    final spec = soChromeFor(name: AppRoutes.companyHome.name);

    return Scaffold(
      backgroundColor: SoColor.background,
      appBar: SoHeader(
        title: widget.companyName ?? spec.title,
        kind: spec.kind,
        showBack: spec.showBack,
      ),
      body: RefreshIndicator(
        color: SoColor.primary,
        onRefresh: _carregar,
        child: _corpo(),
      ),
    );
  }

  Widget _corpo() {
    if (_erro != null) {
      return ListView(
        padding: const EdgeInsets.all(24),
        children: [
          const Gap(80),
          SoNotice(icon: Icons.error_outline_rounded, text: _erro!),
          const Gap(16),
          SoButton(
            label: 'Tentar de novo',
            variant: SoButtonVariant.secondary,
            onPressed: _carregar,
          ),
        ],
      );
    }

    if (_resumo == null) {
      return const Center(
        child: CircularProgressIndicator(color: SoColor.primary),
      );
    }

    final r = _resumo!;

    return ListView(
      padding: const EdgeInsets.fromLTRB(16, 16, 16, 32),
      children: [
        _CardDestaque(
          titulo: 'Comprado no mês',
          valor: _moeda(r.compradoMes),
          rodape: '${r.pedidosMes} ${r.pedidosMes == 1 ? 'pedido' : 'pedidos'}',
        ),
        const Gap(12),
        IntrinsicHeight(
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Expanded(
                child: _Card(
                  icone: Icons.receipt_long_outlined,
                  titulo: 'Em aberto',
                  valor: '${r.pedidosAbertos}',
                  rodape: _moeda(r.valorAberto),
                  onTap: _abrirPedidos,
                ),
              ),
              const Gap(12),
              Expanded(
                child: _Card(
                  icone: Icons.account_balance_outlined,
                  titulo: 'Limite de crédito',
                  // Zero quase sempre é "não avaliado", não "sem crédito".
                  valor: r.temLimite ? _moeda(r.limiteCredito) : '—',
                  rodape: r.temLimite ? 'disponível' : 'não avaliado',
                ),
              ),
            ],
          ),
        ),
        const Gap(24),
        const SoSectionLabel('Atalhos'),
        const Gap(8),
        SoCard(
          onTap: _abrirOfertas,
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
          child: const Row(
            children: [
              SoIconBubble(Icons.local_offer_outlined),
              Gap(12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Ofertas',
                      style: TextStyle(
                        fontSize: 15,
                        fontWeight: FontWeight.w700,
                        color: SoColor.ink,
                      ),
                    ),
                    Text(
                      'Produtos em promoção para a sua empresa',
                      style: TextStyle(fontSize: 12, color: SoColor.muted),
                    ),
                  ],
                ),
              ),
              Icon(Icons.chevron_right_rounded, color: SoColor.muted),
            ],
          ),
        ),
        const Gap(24),
        SoSectionLabel(
          'Últimos pedidos',
          trailing: SoButton(
            label: 'Ver todos',
            variant: SoButtonVariant.ghost,
            height: 36,
            onPressed: _abrirPedidos,
          ),
        ),
        const Gap(8),
        if (r.ultimosPedidos.isEmpty)
          const Padding(
            padding: EdgeInsets.symmetric(vertical: 16),
            child: Text(
              'Nenhum pedido ainda.',
              style: TextStyle(fontSize: 13, color: SoColor.muted),
            ),
          )
        else
          ...r.ultimosPedidos.map(
            (pedido) => Padding(
              padding: const EdgeInsets.only(bottom: 8),
              child: SoCard(
                padding:
                    const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
                onTap: () => Navigator.of(context).push(
                  MaterialPageRoute(
                    builder: (_) => SaleDetailPage(nunota: pedido.nunota),
                  ),
                ),
                child: Row(
                  children: [
                    const SoIconBubble(Icons.receipt_long_outlined),
                    const Gap(12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'Nº ${pedido.nunota}',
                            style: const TextStyle(
                              fontSize: 15,
                              fontWeight: FontWeight.w700,
                              color: SoColor.ink,
                            ),
                          ),
                          Text(
                            pedido.dtneg != null ? _dia(pedido.dtneg!) : '—',
                            style: const TextStyle(
                              fontSize: 12,
                              color: SoColor.muted,
                            ),
                          ),
                        ],
                      ),
                    ),
                    Text(
                      _moeda(pedido.valor),
                      style: const TextStyle(
                        fontWeight: FontWeight.w700,
                        color: SoColor.ink,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
      ],
    );
  }
}

/// Destaque do mês: card escuro, como o topo das telas de aba.
class _CardDestaque extends StatelessWidget {
  final String titulo;
  final String valor;
  final String rodape;

  const _CardDestaque({
    required this.titulo,
    required this.valor,
    required this.rodape,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: SoColor.dark,
        borderRadius: BorderRadius.circular(SoRadius.md),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            titulo,
            style: const TextStyle(
              fontSize: 13,
              fontWeight: FontWeight.w600,
              color: SoColor.neutral400,
            ),
          ),
          const Gap(8),
          // FittedBox: valor de seis dígitos quebrava no meio do centavo.
          FittedBox(
            fit: BoxFit.scaleDown,
            alignment: Alignment.centerLeft,
            child: Text(
              valor,
              maxLines: 1,
              softWrap: false,
              style: const TextStyle(
                fontSize: 28,
                fontWeight: FontWeight.w700,
                letterSpacing: -.3,
                color: SoColor.onPrimary,
              ),
            ),
          ),
          const Gap(4),
          Text(
            rodape,
            style: const TextStyle(fontSize: 12, color: SoColor.primarySoft),
          ),
        ],
      ),
    );
  }
}

class _Card extends StatelessWidget {
  final IconData icone;
  final String titulo;
  final String valor;
  final String rodape;
  final VoidCallback? onTap;

  const _Card({
    required this.icone,
    required this.titulo,
    required this.valor,
    required this.rodape,
    this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return SoCard(
      onTap: onTap,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SoIconBubble(icone, size: 32),
          const Gap(12),
          Text(
            titulo,
            style: const TextStyle(
              fontSize: 13,
              fontWeight: FontWeight.w600,
              color: SoColor.muted,
            ),
          ),
          const Gap(4),
          FittedBox(
            fit: BoxFit.scaleDown,
            alignment: Alignment.centerLeft,
            child: Text(
              valor,
              maxLines: 1,
              softWrap: false,
              style: const TextStyle(
                fontSize: 20,
                fontWeight: FontWeight.w700,
                color: SoColor.ink,
              ),
            ),
          ),
          const Gap(4),
          Text(
            rodape,
            style: const TextStyle(fontSize: 12, color: SoColor.muted),
          ),
        ],
      ),
    );
  }
}

String _moeda(num valor) => NumberFormat.currency(
      locale: 'pt_BR',
      symbol: 'R\$',
      decimalDigits: 2,
    ).format(valor);

String _dia(DateTime data) {
  final dia = data.day.toString().padLeft(2, '0');
  final mes = data.month.toString().padLeft(2, '0');
  return '$dia/$mes/${data.year}';
}
