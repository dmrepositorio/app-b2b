// Flutter imports:
import 'package:flutter/material.dart';

// Package imports:
import 'package:gap/gap.dart';
import 'package:intl/intl.dart';
import 'package:app_jspecas/core/ui/social_ui.dart';

// Project imports:
import 'package:app_jspecas/core/config/dependecy_injection.dart';
import 'package:app_jspecas/core/data/datasources/rest_client.dart';
import 'package:app_jspecas/core/errors/exceptions.dart';
import 'package:app_jspecas/modules/dashboard/data/datasources/dashboard_datasource.dart';
import 'package:app_jspecas/modules/dashboard/presentation/widgets/seller_flow_ui.dart';
import 'package:app_jspecas/modules/sales/data/datasources/plate_history_local_datasource.dart';
import 'package:jslabs_theme/themes/theme.dart';

/// Relatórios do vendedor — meta, vendas e consultas de placa recentes.
class SellerReportsPage extends StatefulWidget {
  final int sellerId;

  const SellerReportsPage({super.key, required this.sellerId});

  @override
  State<SellerReportsPage> createState() => _SellerReportsPageState();
}

class _SellerReportsPageState extends State<SellerReportsPage> {
  final _moeda = NumberFormat.simpleCurrency(locale: 'pt_BR');
  final _dataFmt = DateFormat('dd/MM/yyyy HH:mm');
  final _historico = PlateHistoryLocalDatasource();

  SellerDashboard? _dashboard;
  List<PlateHistoryEntry> _placas = [];
  bool _carregando = true;
  String? _erro;

  DashboardDatasource get _api =>
      DashboardDatasource(restClient: getIt<RestClient>());

  @override
  void initState() {
    super.initState();
    _carregar();
  }

  Future<void> _carregar() async {
    setState(() {
      _carregando = true;
      _erro = null;
    });

    try {
      final dados = await _api.bySeller(widget.sellerId);
      final placas = await _historico.listar(limite: 10);

      if (!mounted) return;
      setState(() {
        _dashboard = dados;
        _placas = placas;
        _carregando = false;
      });
    } on ServerException catch (e) {
      if (!mounted) return;
      setState(() {
        _erro = e.message;
        _carregando = false;
      });
    } catch (_) {
      if (!mounted) return;
      setState(() {
        _erro = 'Não foi possível carregar os relatórios.';
        _carregando = false;
      });
    }
  }

  String _formatarMoeda(double valor) => _moeda.format(valor);

  @override
  Widget build(BuildContext context) {
    return SellerFlowScaffold(
      title: 'Relatórios',
      kind: SoPageKind.sub,
      subtitle: 'Desempenho e consultas recentes',
      body: _carregando
          ? const Center(
              child: CircularProgressIndicator(color: MaterialTheme.brandOrange),
            )
          : RefreshIndicator(
              color: MaterialTheme.brandOrange,
              onRefresh: _carregar,
              child: ListView(
                padding: const EdgeInsets.fromLTRB(20, 8, 20, 24),
                children: [
                  if (_erro != null) ...[
                    SellerFlowCard(
                      child: Text(
                        _erro!,
                        style: TextStyle(
                          color: Theme.of(context).colorScheme.error,
                        ),
                      ),
                    ),
                    const Gap(16),
                  ],
                  _cardMeta(),
                  const Gap(16),
                  _cardDetalhes(),
                  if (_placas.isNotEmpty) ...[
                    const Gap(24),
                    const SellerFlowSectionLabel('Consultas de placa'),
                    SellerFlowCard(
                      padding: EdgeInsets.zero,
                      child: Column(
                        children: [
                          for (var i = 0; i < _placas.length; i++) ...[
                            if (i > 0)
                              const Divider(
                                height: 1,
                                color: MaterialTheme.neutral200,
                              ),
                            _linhaPlaca(_placas[i]),
                          ],
                        ],
                      ),
                    ),
                  ],
                ],
              ),
            ),
    );
  }

  Widget _cardMeta() {
    final meta = _dashboard?.meta;
    final visitas = _dashboard?.visitasAgendadas ?? 0;
    final theme = Theme.of(context);

    if (meta == null || !meta.temMeta) {
      return SellerFlowCard(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Meta do mês',
              style: theme.textTheme.titleSmall?.copyWith(
                fontWeight: FontWeight.w700,
              ),
            ),
            const Gap(8),
            Text(
              meta == null
                  ? 'Sem dados de meta para este vendedor.'
                  : 'Vendedor sem meta cadastrada no ERP.',
              style: theme.textTheme.bodyMedium?.copyWith(
                color: MaterialTheme.neutral600,
              ),
            ),
            const Gap(12),
            _chip('Visitas agendadas', '$visitas'),
          ],
        ),
      );
    }

    final pct = meta.percentual ?? (meta.progresso * 100);

    return SellerFlowCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Meta do mês',
            style: theme.textTheme.titleSmall?.copyWith(
              fontWeight: FontWeight.w700,
            ),
          ),
          const Gap(12),
          Text(
            _formatarMoeda(meta.realizado),
            style: theme.textTheme.headlineSmall?.copyWith(
              fontWeight: FontWeight.w800,
              color: MaterialTheme.brandOrange,
            ),
          ),
          Text(
            'de ${_formatarMoeda(meta.meta)} · ${pct.toStringAsFixed(1)}%',
            style: theme.textTheme.bodySmall?.copyWith(
              color: MaterialTheme.neutral600,
            ),
          ),
          const Gap(12),
          ClipRRect(
            borderRadius: BorderRadius.circular(4),
            child: LinearProgressIndicator(
              minHeight: 8,
              value: meta.progresso,
              color: MaterialTheme.brandOrange,
              backgroundColor: MaterialTheme.brandOrangeTint,
            ),
          ),
          if (meta.falta != null && meta.falta! > 0) ...[
            const Gap(8),
            Text(
              'Faltam ${_formatarMoeda(meta.falta!)}',
              style: theme.textTheme.bodySmall?.copyWith(
                color: MaterialTheme.neutral600,
              ),
            ),
          ],
          const Gap(12),
          _chip('Visitas agendadas', '$visitas'),
        ],
      ),
    );
  }

  Widget _cardDetalhes() {
    final meta = _dashboard?.meta;
    final theme = Theme.of(context);

    return SellerFlowCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Detalhamento',
            style: theme.textTheme.titleSmall?.copyWith(
              fontWeight: FontWeight.w700,
            ),
          ),
          const Gap(12),
          _linhaDetalhe(
            'Pedidos hoje',
            meta == null
                ? '—'
                : '${meta.pedidosHoje} · ${_formatarMoeda(meta.pedidosHojeValor)}',
          ),
          _linhaDetalhe(
            'Pedidos no mês',
            meta == null
                ? '—'
                : '${meta.pedidosMes} · ${_formatarMoeda(meta.pedidosMesValor)}',
          ),
          _linhaDetalhe(
            'Venda hoje (faturada)',
            meta == null ? '—' : _formatarMoeda(meta.vendaDia),
          ),
          _linhaDetalhe(
            'Meta do dia',
            meta == null ? '—' : _formatarMoeda(meta.metaDia),
          ),
          _linhaDetalhe(
            'Venda no mês (faturada)',
            meta == null ? '—' : _formatarMoeda(meta.vendaMes),
          ),
          _linhaDetalhe(
            'A faturar (liberados)',
            meta == null ? '—' : _formatarMoeda(meta.pedidosFaturar),
          ),
          _linhaDetalhe(
            'Devoluções no mês',
            meta == null ? '—' : _formatarMoeda(meta.devolucaoMes),
          ),
          _linhaDetalhe(
            'Donos MC',
            meta == null ? '—' : _formatarMoeda(meta.excedenteMes),
          ),
          if (meta?.diasRestantes != null && meta!.diasRestantes > 0)
            _linhaDetalhe('Dias úteis restantes', '${meta.diasRestantes}'),
          if (meta?.datamov != null)
            _linhaDetalhe(
              'Carga ERP',
              DateFormat('dd/MM/yyyy').format(meta!.datamov!),
            ),
        ],
      ),
    );
  }

  Widget _linhaDetalhe(String rotulo, String valor) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 6),
      child: Row(
        children: [
          Expanded(
            child: Text(
              rotulo,
              style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                    color: MaterialTheme.neutral600,
                  ),
            ),
          ),
          Text(
            valor,
            style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                  fontWeight: FontWeight.w700,
                  color: MaterialTheme.ink,
                ),
          ),
        ],
      ),
    );
  }

  Widget _chip(String rotulo, String valor) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
      decoration: BoxDecoration(
        color: MaterialTheme.brandOrangeTint,
        borderRadius: BorderRadius.circular(12),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(
            '$rotulo: ',
            style: Theme.of(context).textTheme.bodySmall?.copyWith(
                  color: MaterialTheme.neutral600,
                ),
          ),
          Text(
            valor,
            style: Theme.of(context).textTheme.bodySmall?.copyWith(
                  fontWeight: FontWeight.w700,
                  color: MaterialTheme.brandOrange,
                ),
          ),
        ],
      ),
    );
  }

  Widget _linhaPlaca(PlateHistoryEntry entrada) {
    final titulo = entrada.identificado
        ? [entrada.marca, entrada.modelo, entrada.ano]
            .where((v) => v != null && v.isNotEmpty)
            .join(' ')
        : 'Sem identificação';

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
      child: Row(
        children: [
          const Icon(
            Icons.directions_car_filled_outlined,
            size: 20,
            color: MaterialTheme.brandOrange,
          ),
          const Gap(12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  entrada.placa,
                  style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                        fontWeight: FontWeight.w700,
                      ),
                ),
                Text(
                  titulo,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: Theme.of(context).textTheme.bodySmall?.copyWith(
                        color: MaterialTheme.neutral600,
                      ),
                ),
              ],
            ),
          ),
          Text(
            _dataFmt.format(entrada.consultadoEm),
            style: Theme.of(context).textTheme.bodySmall?.copyWith(
                  color: MaterialTheme.neutral600,
                ),
          ),
        ],
      ),
    );
  }
}
