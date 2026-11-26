import 'package:app_jspecas/core/config/dependecy_injection.dart';
import 'package:app_jspecas/core/data/datasources/rest_client.dart';
import 'package:app_jspecas/core/errors/exceptions.dart';
import 'package:app_jspecas/core/ui/social_ui.dart';
import 'package:app_jspecas/modules/dashboard/presentation/widgets/seller_flow_ui.dart';
import 'package:app_jspecas/modules/stock/data/datasources/catalog_local_datasource.dart';
import 'package:app_jspecas/modules/stock/data/datasources/catalog_sync.dart';
import 'package:flutter/material.dart';
import 'package:gap/gap.dart';
import 'package:intl/intl.dart';

/// "Atualizar estoque/clientes" na aba Perfil. É a mesma carga de Produtos →
/// Filtros → Catálogo offline, que ficava escondida demais.
class AtualizarCarga extends StatefulWidget {
  final int codemp;
  final int? codvend;
  final CatalogSync? sync;

  const AtualizarCarga({
    super.key,
    required this.codemp,
    required this.codvend,
    this.sync,
  });

  @override
  State<AtualizarCarga> createState() => _AtualizarCargaState();
}

class _AtualizarCargaState extends State<AtualizarCarga> {
  late final CatalogSync _sync = widget.sync ??
      CatalogSync(
        restClient: getIt<RestClient>(),
        local: CatalogLocalDatasource(),
      );

  DateTime? _ultimaCarga;
  SyncProgress? _progresso;

  @override
  void initState() {
    super.initState();
    _lerUltimaCarga();
  }

  Future<void> _lerUltimaCarga() async {
    try {
      final quando = await _sync.ultimaCarga();
      if (mounted) setState(() => _ultimaCarga = quando);
    } catch (_) {}
  }

  Future<void> _atualizar({required bool completa}) async {
    setState(() => _progresso = const SyncProgress('Iniciando', 0));

    void aoProgredir(SyncProgress p) {
      if (mounted) setState(() => _progresso = p);
    }

    try {
      if (completa) {
        await _sync.completa(
          codemp: widget.codemp,
          codvend: widget.codvend,
          aoProgredir: aoProgredir,
        );
      } else {
        await _sync.complementar(
          codemp: widget.codemp,
          codvend: widget.codvend,
          aoProgredir: aoProgredir,
        );
      }
      await _lerUltimaCarga();
      _avisar('Estoque e clientes atualizados.');
    } on ServerException catch (e) {
      _avisar(e.message);
    } catch (_) {
      _avisar('Não foi possível atualizar. Confira a internet.');
    } finally {
      if (mounted) setState(() => _progresso = null);
    }
  }

  void _avisar(String texto) {
    if (!mounted) return;
    ScaffoldMessenger.of(context)
      ..clearSnackBars()
      ..showSnackBar(SnackBar(content: Text(texto)));
  }

  @override
  Widget build(BuildContext context) {
    final p = _progresso;
    final quando = _ultimaCarga;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      mainAxisSize: MainAxisSize.min,
      children: [
        const SoSectionLabel('Atualizar estoque/clientes'),
        const Gap(8),
        Text(
          quando == null
              ? 'Nada baixado ainda. Sem a carga, o pedido não funciona sem '
                  'internet.'
              : 'Última atualização: '
                  '${DateFormat("dd/MM/yyyy 'às' HH:mm").format(quando)}',
          style: const TextStyle(color: SoColor.muted, fontSize: 13),
        ),
        const Gap(12),
        if (p != null)
          SellerFlowSyncProgressBar(
            etapa: p.etapa,
            feitos: p.feitos,
            total: p.total,
            fracao: p.fracao,
            padding: EdgeInsets.zero,
          )
        else ...[
          SoButton(
            label: quando == null ? 'Baixar tudo' : 'Atualizar o que mudou',
            height: 44,
            onPressed: () => _atualizar(completa: quando == null),
          ),
          if (quando != null) ...[
            const Gap(8),
            SoButton(
              label: 'Baixar tudo de novo (no wi-fi, ~1 min)',
              variant: SoButtonVariant.outline,
              height: 44,
              onPressed: () => _atualizar(completa: true),
            ),
          ],
        ],
      ],
    );
  }
}
