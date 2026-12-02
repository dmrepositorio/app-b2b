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
import 'package:app_jspecas/modules/dashboard/data/datasources/goal_datasource.dart';
import 'package:app_jspecas/modules/dashboard/presentation/widgets/seller_flow_ui.dart';
import 'package:app_jspecas/modules/sales/data/datasources/plate_history_local_datasource.dart';
import 'package:jslabs_theme/themes/theme.dart';

/// Relatórios do vendedor — meta, vendas e consultas de placa recentes.
class SellerReportsPage extends StatefulWidget {
  final int sellerId;
  final RestClient? restClient;
  final DateTime Function()? agora;
  final Future<List<PlateHistoryEntry>> Function()? carregarPlacas;

  const SellerReportsPage({
    super.key,
    required this.sellerId,
    this.restClient,
    this.agora,
    this.carregarPlacas,
  });

  static const _mesesPtBr = <String>[
    'janeiro',
    'fevereiro',
    'março',
    'abril',
    'maio',
    'junho',
    'julho',
    'agosto',
    'setembro',
    'outubro',
    'novembro',
    'dezembro',
  ];

  /// Retorna os 12 meses disponíveis: mês corrente primeiro e os 11 anteriores.
  static List<DateTime> ultimosDozeMeses(DateTime referencia) {
    return List<DateTime>.generate(
      12,
      (i) => DateTime(referencia.year, referencia.month - i, 1),
      growable: false,
    );
  }

  /// Formata mês/ano por extenso em português (ex.: `dezembro de 2026`).
  static String formatarMesExtenso(DateTime mes) =>
      '${_mesesPtBr[mes.month - 1]} de ${mes.year}';

  @override
  State<SellerReportsPage> createState() => _SellerReportsPageState();
}

class _SellerReportsPageState extends State<SellerReportsPage> {
  final _moeda = NumberFormat.simpleCurrency(locale: 'pt_BR');
  final _dataFmt = DateFormat('dd/MM/yyyy HH:mm');
  final _historico = PlateHistoryLocalDatasource();

  late final DashboardDatasource _api = DashboardDatasource(
    restClient: widget.restClient ?? getIt<RestClient>(),
    agora: widget.agora,
  );
  late final DateTime _mesAtual;
  late final List<DateTime> _meses;
  late DateTime _mesSelecionado;

  SellerDashboard? _dashboard;
  List<PlateHistoryEntry> _placas = [];
  bool _carregando = true;
  String? _erro;
  int _requisicaoId = 0;

  bool get _mesEhAtual =>
      DashboardDatasource.mesmoMes(_mesSelecionado, _mesAtual);

  String get _mesSelecionadoExtenso =>
      SellerReportsPage.formatarMesExtenso(_mesSelecionado);

  @override
  void initState() {
    super.initState();
    final ref = DashboardDatasource.emBrasilia(
      (widget.agora ?? DateTime.now)(),
    );
    _mesAtual = DateTime(ref.year, ref.month, 1);
    _meses = SellerReportsPage.ultimosDozeMeses(_mesAtual);
    _mesSelecionado = _meses.first;
    _carregar();
  }

  Future<List<PlateHistoryEntry>> _carregarPlacasSeguras() async {
    try {
      if (widget.carregarPlacas != null) {
        return await widget.carregarPlacas!();
      }
      return await _historico.listar(limite: 10);
    } catch (_) {
      return _placas;
    }
  }

  Future<void> _carregar() async {
    final reqId = ++_requisicaoId;
    final mesPedido = _mesSelecionado;

    setState(() {
      _carregando = true;
      _erro = null;
    });

    try {
      final dados = await _api.bySeller(widget.sellerId, mes: mesPedido);
      final placas = await _carregarPlacasSeguras();

      if (!mounted || reqId != _requisicaoId) return;
      setState(() {
        _dashboard = dados;
        _placas = placas;
        _carregando = false;
      });
    } on ServerException catch (e) {
      if (!mounted || reqId != _requisicaoId) return;
      setState(() {
        _dashboard = null;
        _erro = e.message;
        _carregando = false;
      });
    } catch (_) {
      if (!mounted || reqId != _requisicaoId) return;
      setState(() {
        _dashboard = null;
        _erro = 'Não foi possível carregar os relatórios.';
        _carregando = false;
      });
    }
  }

  Future<void> _abrirSeletorMes() async {
    final escolhido = await showSoDrawer<DateTime>(
      context: context,
      title: 'Selecionar mês',
      subtitle: 'Últimos 12 meses',
      heightFactor: 0.72,
      builder: (sheetContext) {
        return ListView.separated(
          shrinkWrap: true,
          itemCount: _meses.length,
          separatorBuilder: (_, __) =>
              const Divider(height: 1, color: MaterialTheme.neutral200),
          itemBuilder: (ctx, index) {
            final mes = _meses[index];
            final selecionado =
                DashboardDatasource.mesmoMes(mes, _mesSelecionado);
            final ehAtual = DashboardDatasource.mesmoMes(mes, _mesAtual);
            final rotulo = SellerReportsPage.formatarMesExtenso(mes);

            return ListTile(
              contentPadding: const EdgeInsets.symmetric(horizontal: 4),
              title: Row(
                children: [
                  Expanded(
                    child: Text(
                      rotulo,
                      style: Theme.of(ctx).textTheme.bodyMedium?.copyWith(
                            fontWeight:
                                selecionado ? FontWeight.w700 : FontWeight.w500,
                            color: selecionado
                                ? MaterialTheme.brandOrange
                                : MaterialTheme.ink,
                          ),
                    ),
                  ),
                  if (ehAtual) const SoBadge.accent(label: 'Atual'),
                ],
              ),
              trailing: selecionado
                  ? const Icon(
                      Icons.check_rounded,
                      color: MaterialTheme.brandOrange,
                    )
                  : null,
              onTap: () => Navigator.of(sheetContext).pop(mes),
            );
          },
        );
      },
    );

    if (escolhido == null ||
        DashboardDatasource.mesmoMes(escolhido, _mesSelecionado)) {
      return;
    }

    setState(() {
      _mesSelecionado = escolhido;
      _dashboard = null;
    });
    await _carregar();
  }

  String _formatarMoeda(double valor) => _moeda.format(valor);

  String _formatarPedidos(int? quantidade, double? valor) {
    if (quantidade == null && valor == null) return '—';
    final qtdTxt = quantidade == null ? '—' : '$quantidade';
    final valorTxt = valor == null ? '—' : _formatarMoeda(valor);
    return '$qtdTxt · $valorTxt';
  }

  @override
  Widget build(BuildContext context) {
    final meta = _dashboard?.meta;
    final temDados = meta != null && !meta.semLinha;

    return SellerFlowScaffold(
      title: 'Relatórios',
      kind: SoPageKind.sub,
      subtitle: 'Desempenho e consultas recentes',
      body: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(20, 8, 20, 8),
            child: _seletorMes(),
          ),
          Expanded(
            child: _carregando
                ? const Center(
                    child: CircularProgressIndicator(
                      color: MaterialTheme.brandOrange,
                    ),
                  )
                : RefreshIndicator(
                    color: MaterialTheme.brandOrange,
                    onRefresh: _carregar,
                    child: ListView(
                      physics: const AlwaysScrollableScrollPhysics(),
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
                        ] else if (!temDados) ...[
                          _cardSemDados(),
                        ] else ...[
                          _cardMeta(meta),
                          const Gap(16),
                          _cardDetalhes(meta),
                        ],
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
          ),
        ],
      ),
    );
  }

  Widget _seletorMes() {
    final theme = Theme.of(context);

    return SellerFlowCard(
      padding: EdgeInsets.zero,
      child: InkWell(
        key: const Key('seletor_mes_relatorio'),
        borderRadius: BorderRadius.circular(20),
        onTap: _abrirSeletorMes,
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
          child: Row(
            children: [
              Container(
                width: 36,
                height: 36,
                decoration: BoxDecoration(
                  color: MaterialTheme.brandOrangeTint,
                  borderRadius: BorderRadius.circular(10),
                ),
                child: const Icon(
                  Icons.calendar_month_outlined,
                  size: 20,
                  color: MaterialTheme.brandOrange,
                ),
              ),
              const Gap(12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Período',
                      style: theme.textTheme.labelSmall?.copyWith(
                        color: MaterialTheme.neutral600,
                      ),
                    ),
                    const Gap(2),
                    Text(
                      _mesSelecionadoExtenso,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: theme.textTheme.titleSmall?.copyWith(
                        fontWeight: FontWeight.w700,
                        color: MaterialTheme.ink,
                      ),
                    ),
                  ],
                ),
              ),
              const Icon(
                Icons.keyboard_arrow_down_rounded,
                color: MaterialTheme.neutral600,
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _cardSemDados() {
    final theme = Theme.of(context);
    final visitas = _dashboard?.visitasAgendadas ?? 0;

    return SellerFlowCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const Icon(
                Icons.insights_outlined,
                size: 20,
                color: MaterialTheme.neutral600,
              ),
              const Gap(8),
              Expanded(
                child: Text(
                  'Sem dados para $_mesSelecionadoExtenso',
                  style: theme.textTheme.titleSmall?.copyWith(
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
            ],
          ),
          const Gap(8),
          Text(
            'Não há registros de vendas ou meta para este mês.',
            style: theme.textTheme.bodyMedium?.copyWith(
              color: MaterialTheme.neutral600,
            ),
          ),
          if (visitas > 0) ...[
            const Gap(12),
            _chip(
              _mesEhAtual ? 'Visitas agendadas' : 'Visitas no mês',
              '$visitas',
            ),
          ],
        ],
      ),
    );
  }

  Widget _cardMeta(SalesGoal meta) {
    final visitas = _dashboard?.visitasAgendadas ?? 0;
    final theme = Theme.of(context);
    final titulo = _mesEhAtual ? 'Meta do mês' : 'Meta de $_mesSelecionadoExtenso';
    final rotuloVisitas = _mesEhAtual ? 'Visitas agendadas' : 'Visitas no mês';

    if (!meta.temMeta) {
      return SellerFlowCard(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              titulo,
              style: theme.textTheme.titleSmall?.copyWith(
                fontWeight: FontWeight.w700,
              ),
            ),
            const Gap(8),
            Text(
              'Vendedor sem meta cadastrada no ERP.',
              style: theme.textTheme.bodyMedium?.copyWith(
                color: MaterialTheme.neutral600,
              ),
            ),
            const Gap(12),
            _chip(rotuloVisitas, '$visitas'),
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
            titulo,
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
          _chip(rotuloVisitas, '$visitas'),
        ],
      ),
    );
  }

  Widget _cardDetalhes(SalesGoal meta) {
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
          if (_mesEhAtual)
            _linhaDetalhe(
              'Pedidos hoje',
              _formatarPedidos(meta.pedidosHoje, meta.pedidosHojeValor),
            ),
          _linhaDetalhe(
            'Pedidos no mês',
            _formatarPedidos(meta.pedidosMes, meta.pedidosMesValor),
          ),
          if (_mesEhAtual) ...[
            _linhaDetalhe(
              'Venda hoje (faturada)',
              _formatarMoeda(meta.vendaDia),
            ),
            _linhaDetalhe(
              'Meta do dia',
              _formatarMoeda(meta.metaDia),
            ),
          ],
          _linhaDetalhe(
            'Venda no mês (faturada)',
            _formatarMoeda(meta.vendaMes),
          ),
          if (_mesEhAtual)
            _linhaDetalhe(
              'A faturar (liberados)',
              _formatarMoeda(meta.pedidosFaturar),
            ),
          _linhaDetalhe(
            'Devoluções no mês',
            _formatarMoeda(meta.devolucaoMes),
          ),
          _linhaDetalhe(
            'Donos MC',
            _formatarMoeda(meta.excedenteMes),
          ),
          if (_mesEhAtual && meta.diasRestantes > 0)
            _linhaDetalhe('Dias úteis restantes', '${meta.diasRestantes}'),
          if (_mesEhAtual) ...[
            if (meta.datamov != null)
              _linhaDetalhe(
                'Carga ERP',
                DateFormat('dd/MM/yyyy').format(meta.datamov!),
              ),
          ] else
            _linhaDetalhe('Situação', 'Mês fechado'),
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
