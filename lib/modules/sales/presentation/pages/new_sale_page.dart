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
import 'package:app_jspecas/core/presentation/widgets/search_bar/license_plate.dart';
import 'package:app_jspecas/modules/menu/presentation/bloc/menu_cubit.dart';
import 'package:app_jspecas/modules/sales/data/datasources/draft_local_datasource.dart';
import 'package:app_jspecas/modules/sales/data/datasources/plate_history_local_datasource.dart';
import 'package:app_jspecas/modules/sales/data/datasources/sales_datasource.dart';
import 'package:app_jspecas/modules/dashboard/presentation/widgets/seller_flow_ui.dart';
import 'package:app_jspecas/modules/sales/presentation/pages/draft_order_page.dart';
import 'package:app_jspecas/modules/sales/presentation/pages/sale_parts_page.dart';
import 'package:jslabs_theme/themes/theme.dart';
import 'package:app_jspecas/core/ui/social_ui.dart';

/// Passo 1: identificar o veículo pela placa, ou seguir sem ela.
///
/// Cada consulta consome saldo real na APIBrasil, então a busca só dispara no
/// toque do botão — nunca a cada tecla.
///
/// A placa depende de internet (APIBrasil e catálogo de peças). O caminho sem
/// placa existe para a rua: com o catálogo baixado, o vendedor monta o pedido
/// escolhendo os produtos direto, sem rede.
class NewSalePage extends StatefulWidget {
  final int sellerId;

  /// Pré-preenche a placa (ex.: busca da home).
  final String? initialPlaca;

  /// Dispara a consulta assim que a tela abre — só com [initialPlaca] válida.
  final bool buscarAoAbrir;

  /// Só para teste: injeta um datasource no lugar do que vem do getIt.
  final SalesDatasource? datasource;

  /// Histórico local (testes podem injetar mock).
  final PlateHistoryLocalDatasource? historyDatasource;

  const NewSalePage({
    super.key,
    required this.sellerId,
    this.initialPlaca,
    this.buscarAoAbrir = false,
    this.datasource,
    this.historyDatasource,
  });

  @override
  State<NewSalePage> createState() => _NewSalePageState();
}

class _NewSalePageState extends State<NewSalePage> {
  final _controller = TextEditingController();
  final _historicoFmt = DateFormat('dd/MM HH:mm');
  bool _buscando = false;
  String? _erro;
  List<PlateHistoryEntry> _historico = [];

  SalesDatasource get _api =>
      widget.datasource ?? SalesDatasource(restClient: getIt<RestClient>());

  PlateHistoryLocalDatasource get _historicoLocal =>
      widget.historyDatasource ?? PlateHistoryLocalDatasource();

  @override
  void initState() {
    super.initState();
    final placa = widget.initialPlaca
        ?.replaceAll(RegExp(r'[^A-Za-z0-9]'), '')
        .toUpperCase();
    if (placa != null && placa.isNotEmpty) {
      _controller.text = placa;
    }
    unawaited(_carregarHistorico());
    if (widget.buscarAoAbrir && placa != null && placa.length == 7) {
      WidgetsBinding.instance.addPostFrameCallback((_) => _buscar());
    }
  }

  Future<void> _carregarHistorico() async {
    try {
      final itens = await _historicoLocal.listar();
      if (!mounted) return;
      setState(() => _historico = itens);
    } catch (_) {
      if (!mounted) return;
      setState(() => _historico = const []);
    }
  }

  Future<void> _limparHistorico() async {
    await _historicoLocal.limpar();
    if (!mounted) return;
    setState(() => _historico = []);
  }

  /// Empresa da sessão, do mesmo jeito que a tela de peças resolve.
  int get _codemp {
    try {
      return getIt<MenuCubit>().user?.company?.id.toInt() ?? 1;
    } catch (_) {
      return 1;
    }
  }

  Future<void> _abrirPecas(Vehicle veiculo) async {
    final criado = await Navigator.of(context).push<bool>(
      MaterialPageRoute(
        builder: (_) => SalePartsPage(
          sellerId: widget.sellerId,
          veiculo: veiculo,
          datasource: widget.datasource,
        ),
      ),
    );

    if (criado == true && mounted) Navigator.of(context).pop(true);
  }

  Future<void> _usarHistorico(PlateHistoryEntry entrada) async {
    if (_buscando) return;

    setState(() {
      _controller.text = entrada.placa;
      _erro = null;
    });

    if (entrada.identificado) {
      await _abrirPecas(entrada.toVehicle());
      return;
    }

    setState(() {
      _erro = 'Consulta anterior sem marca e modelo. Tente buscar de novo.';
    });
  }

  Future<void> _registrarHistorico(Vehicle veiculo) async {
    await _historicoLocal.registrar(veiculo);
    await _carregarHistorico();
  }

  /// Abre um rascunho vazio no aparelho: cliente, produtos do catálogo,
  /// pagamento e frete são escolhidos lá dentro, sem rede.
  Future<void> _semPlaca() async {
    final rascunho = await DraftLocalDatasource().criar(
      codemp: _codemp,
      codvend: widget.sellerId,
    );

    if (!mounted) return;

    final mudou = await Navigator.of(context).push<bool>(
      MaterialPageRoute(
        builder: (_) => DraftOrderPage(
          uuid: rascunho.uuid,
          datasource: widget.datasource,
        ),
      ),
    );

    if (mudou == true && mounted) Navigator.of(context).pop(true);
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  Future<void> _buscar() async {
    final placa = _controller.text.replaceAll(RegExp(r'[^A-Za-z0-9]'), '');

    if (placa.length != 7) {
      setState(() => _erro = 'A placa precisa ter 7 caracteres.');
      return;
    }

    setState(() {
      _buscando = true;
      _erro = null;
    });

    try {
      final veiculo = await _api.plate(placa);

      if (!mounted) return;

      try {
        await _registrarHistorico(veiculo);
      } catch (_) {}

      // Sem marca/modelo não dá para buscar peça: a consulta já foi paga, mas
      // seguir adiante só levaria a uma lista vazia sem explicação.
      if (!veiculo.identificado) {
        setState(() {
          _buscando = false;
          _erro = 'A placa foi encontrada, mas sem marca e modelo.';
        });
        return;
      }

      setState(() => _buscando = false);
      await _abrirPecas(veiculo);
    } catch (e) {
      if (!mounted) return;
      final msg = e is ServerException && e.statusCode == 401
          ? 'Chave da API inválida. Peça um novo APK ou confira o servidor.'
          : e is ServerException && e.message.isNotEmpty
              ? e.message
              : 'Não foi possível consultar a placa.';
      setState(() {
        _buscando = false;
        _erro = msg;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;

    return SellerFlowScaffold(
      title: 'Novo pedido',
      subtitle: 'Consulte a placa ou monte o pedido pelo catálogo',
      body: ListView(
        padding: const EdgeInsets.fromLTRB(20, 8, 20, 24),
        children: [
          SoCard(
            child: Column(
              children: [
                Text(
                  'Informe a placa do veículo',
                  style: textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.w700,
                    color: MaterialTheme.ink,
                  ),
                  textAlign: TextAlign.center,
                ),
                const Gap(4),
                Text(
                  'As peças compatíveis entram no pedido automaticamente.',
                  style: textTheme.bodySmall?.copyWith(
                    color: MaterialTheme.neutral600,
                  ),
                  textAlign: TextAlign.center,
                ),
                const Gap(20),
                Center(
                  child: LicensePlate(
                    width: 280,
                    controller: _controller,
                    onSubmitted: (_) => _buscar(),
                  ),
                ),
                const Gap(20),
                if (_erro != null) ...[
                  Text(
                    _erro!,
                    style: TextStyle(
                      color: Theme.of(context).colorScheme.error,
                    ),
                    textAlign: TextAlign.center,
                  ),
                  const Gap(12),
                ],
                SoButton(
                  label: _buscando ? 'Consultando...' : 'Buscar veículo',
                  loading: _buscando,
                  onPressed: _buscando ? null : _buscar,
                ),
              ],
            ),
          ),
          if (_historico.isNotEmpty) ...[
            const Gap(20),
            Row(
              children: [
                Text(
                  'Consultas recentes',
                  style: textTheme.titleSmall?.copyWith(
                    fontWeight: FontWeight.w700,
                    color: MaterialTheme.ink,
                  ),
                ),
                const Spacer(),
                TextButton(
                  onPressed: _buscando ? null : _limparHistorico,
                  child: const Text('Limpar'),
                ),
              ],
            ),
            const Gap(8),
            SoCard(
              child: Column(
                children: [
                  for (var i = 0; i < _historico.length; i++) ...[
                    if (i > 0)
                      const Divider(height: 1, color: MaterialTheme.neutral200),
                    _linhaHistorico(_historico[i]),
                  ],
                ],
              ),
            ),
          ],
          const Gap(20),
          Row(
            children: [
              Expanded(child: Divider(color: MaterialTheme.neutral400)),
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 12),
                child: Text(
                  'ou',
                  style: textTheme.bodySmall?.copyWith(
                    color: MaterialTheme.neutral600,
                  ),
                ),
              ),
              Expanded(child: Divider(color: MaterialTheme.neutral400)),
            ],
          ),
          const Gap(16),
          SoButton(
            label: 'Pedido sem placa',
            variant: SoButtonVariant.outline,
            onPressed: _buscando ? null : _semPlaca,
          ),
          const Gap(10),
          Text(
            'Escolha o cliente e os produtos direto do catálogo. '
            'Funciona sem internet, se o catálogo estiver baixado.',
            style: textTheme.bodySmall?.copyWith(color: MaterialTheme.neutral600),
            textAlign: TextAlign.center,
          ),
        ],
      ),
    );
  }

  Widget _linhaHistorico(PlateHistoryEntry entrada) {
    final theme = Theme.of(context);
    final titulo = entrada.identificado
        ? [entrada.marca, entrada.modelo, entrada.ano]
            .where((v) => v != null && v.isNotEmpty)
            .join(' ')
        : 'Placa sem identificação';

    return InkWell(
      onTap: _buscando ? null : () => _usarHistorico(entrada),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
        child: Row(
          children: [
            const Icon(
              Icons.history_rounded,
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
                    style: theme.textTheme.bodyMedium?.copyWith(
                      fontWeight: FontWeight.w700,
                      color: MaterialTheme.ink,
                    ),
                  ),
                  const Gap(2),
                  Text(
                    titulo,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: theme.textTheme.bodySmall?.copyWith(
                      color: MaterialTheme.neutral600,
                    ),
                  ),
                ],
              ),
            ),
            const Gap(8),
            Text(
              _historicoFmt.format(entrada.consultadoEm),
              style: theme.textTheme.bodySmall?.copyWith(
                color: MaterialTheme.neutral600,
              ),
            ),
            const Gap(4),
            const Icon(
              Icons.chevron_right_rounded,
              color: MaterialTheme.neutral400,
            ),
          ],
        ),
      ),
    );
  }
}
