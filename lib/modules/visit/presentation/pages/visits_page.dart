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
import 'package:app_jspecas/core/utils/helpers.dart';
import 'package:app_jspecas/core/ui/social_ui.dart';
import 'package:app_jspecas/modules/customer/data/datasources/customer_b2b_datasource.dart';
import 'package:app_jspecas/modules/customer/presentation/pages/customer_form_page.dart';
import 'package:app_jspecas/modules/menu/presentation/bloc/menu_cubit.dart';
import 'package:app_jspecas/modules/visit/data/datasources/visit_datasource.dart';
import 'package:app_jspecas/modules/visit/presentation/pages/visit_form_page.dart';

class VisitsPage extends StatefulWidget {
  /// Quando nulo, vem do vendedor logado.
  final int? sellerId;

  /// Esconde o FAB interno — o shell do dashboard desenha o botão acima da navbar.
  final bool embeddedInSellerShell;

  /// Dispara recarga da agenda quando o shell cria/edita uma visita.
  final ValueListenable<int>? reloadSignal;

  const VisitsPage({
    super.key,
    this.sellerId,
    this.embeddedInSellerShell = false,
    this.reloadSignal,
  });

  @override
  State<VisitsPage> createState() => _VisitsPageState();
}

class _VisitsPageState extends State<VisitsPage> {
  late final VisitDatasource _datasource;

  List<Visit> _visits = [];
  bool _isLoading = true;
  String? _message;

  int? get _sellerId =>
      widget.sellerId ?? getIt<MenuCubit>().user?.sellerId?.toInt();

  @override
  void initState() {
    super.initState();
    _datasource = VisitDatasource(restClient: getIt<RestClient>());
    widget.reloadSignal?.addListener(_onExternalReload);
    WidgetsBinding.instance.addPostFrameCallback((_) => _load());
  }

  void _onExternalReload() {
    if (mounted) _load();
  }

  @override
  void dispose() {
    widget.reloadSignal?.removeListener(_onExternalReload);
    super.dispose();
  }

  Future<void> _load() async {
    final sellerId = _sellerId;
    if (sellerId == null) {
      setState(() {
        _isLoading = false;
        _message = 'Faça login novamente para ver sua agenda.';
      });
      return;
    }

    setState(() {
      _isLoading = true;
      _message = null;
    });

    try {
      final visits = await _datasource.bySeller(sellerId);
      if (!mounted) return;
      setState(() {
        _visits = visits;
        _message = visits.isEmpty ? 'Nenhuma visita agendada.' : null;
      });
    } on ServerException catch (e) {
      if (!mounted) return;
      setState(() {
        _visits = [];
        _message = e.message;
      });
    } catch (_) {
      if (!mounted) return;
      setState(() {
        _visits = [];
        _message = 'Não foi possível carregar a agenda.';
      });
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  Future<void> _openForm({Visit? visit}) async {
    final sellerId = _sellerId;
    if (sellerId == null) return;

    final saved = await Navigator.of(context).push<bool>(
      MaterialPageRoute(
        builder: (_) => VisitFormPage(sellerId: sellerId, visit: visit),
      ),
    );

    if (saved == true) await _load();
  }

  Future<void> _setStatus(Visit visit, VisitStatus status) async {
    try {
      await _datasource.update(id: visit.id, status: status);
      if (!mounted) return;
      await _load();
    } on ServerException catch (e) {
      if (!mounted) return;
      _toast(e.message);
    } catch (_) {
      if (!mounted) return;
      _toast('Não foi possível atualizar a visita.');
    }
  }

  /// O prospect virou cliente: cadastra no ERP com o que a agenda já tem e
  /// liga a visita ao CODPARC gerado.
  Future<void> _tornarCliente(Visit visit) async {
    final created = await Navigator.of(context).push<B2bCustomer>(
      MaterialPageRoute(
        builder: (_) => CustomerFormPage(
          sellerId: _sellerId,
          initialName: visit.customerName,
          initialPhone: visit.phone,
        ),
      ),
    );

    if (created == null) return;

    try {
      await _datasource.update(id: visit.id, codparc: created.codparc);
      if (!mounted) return;
      _toast('Visita ligada ao cliente ${created.codparc}.');
      await _load();
    } on ServerException catch (e) {
      if (!mounted) return;
      // O cliente foi criado; só o vínculo falhou.
      _toast('Cliente cadastrado, mas não foi possível ligar à visita: '
          '${e.message}');
    } catch (_) {
      if (!mounted) return;
      _toast('Cliente cadastrado, mas não foi possível ligar à visita.');
    }
  }

  Future<void> _remove(Visit visit) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Excluir visita'),
        content: Text('Excluir a visita de ${visit.customerName}?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(false),
            child: const Text('Cancelar'),
          ),
          FilledButton(
            onPressed: () => Navigator.of(context).pop(true),
            child: const Text('Excluir'),
          ),
        ],
      ),
    );

    if (confirmed != true) return;

    try {
      await _datasource.remove(visit.id);
      if (!mounted) return;
      await _load();
    } on ServerException catch (e) {
      if (!mounted) return;
      _toast(e.message);
    } catch (_) {
      if (!mounted) return;
      _toast('Não foi possível excluir a visita.');
    }
  }

  void _toast(String message) {
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(content: Text(message), behavior: SnackBarBehavior.floating),
      );
  }

  @override
  Widget build(BuildContext context) {
    final spec = soChromeFor(name: 'visits');
    final showBack = Navigator.canPop(context);

    return Scaffold(
      backgroundColor: SoColor.background,
      appBar: SoHeader(
        title: spec.title,
        kind: spec.kind,
        showBack: showBack,
        onBack: () => Navigator.of(context).pop(),
        // Sem voltar, a altura calculada (26 do título) estoura 3px quando a
        // fonte não é a InstrumentSans; com voltar os 48 do botão já sobram.
        height: showBack ? null : 56,
      ),
      floatingActionButtonLocation: FloatingActionButtonLocation.endFloat,
      floatingActionButton: widget.embeddedInSellerShell
          ? null
          : Padding(
              padding:
                  EdgeInsets.only(bottom: sellerNavFabBottomInset(context)),
              child: DecoratedBox(
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  boxShadow: [
                    BoxShadow(
                      color: SoColor.primary.withValues(alpha: .4),
                      blurRadius: 24,
                      offset: const Offset(0, 10),
                    ),
                  ],
                ),
                child: FloatingActionButton(
                  heroTag: 'visits-add',
                  backgroundColor: SoColor.primary,
                  foregroundColor: SoColor.onPrimary,
                  elevation: 0,
                  highlightElevation: 0,
                  shape: const CircleBorder(),
                  onPressed: () => _openForm(),
                  tooltip: 'Agendar visita',
                  child: const Icon(Icons.add_rounded, size: 28),
                ),
              ),
            ),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator())
          : _message != null
              ? _EmptyState(
                  message: _message!,
                  actionLabel: _message == 'Nenhuma visita agendada.'
                      ? 'Agendar visita'
                      : null,
                  onAction: _message == 'Nenhuma visita agendada.'
                      ? () => _openForm()
                      : null,
                )
              : RefreshIndicator(
                  onRefresh: _load,
                  child: ListView.separated(
                    padding: EdgeInsets.fromLTRB(
                      16,
                      12,
                      16,
                      widget.embeddedInSellerShell
                          ? SellerShellInsets.contentBreathing
                          : 96,
                    ),
                    itemCount: _visits.length,
                    separatorBuilder: (_, __) => const Gap(8),
                    itemBuilder: (context, index) => _VisitTile(
                      visit: _visits[index],
                      onEdit: () => _openForm(visit: _visits[index]),
                      onDelete: () => _remove(_visits[index]),
                      onStatus: (s) => _setStatus(_visits[index], s),
                      onTornarCliente: () => _tornarCliente(_visits[index]),
                    ),
                  ),
                ),
    );
  }
}

class _VisitTile extends StatelessWidget {
  final Visit visit;
  final VoidCallback onEdit;
  final VoidCallback onDelete;
  final ValueChanged<VisitStatus> onStatus;
  final VoidCallback onTornarCliente;

  const _VisitTile({
    required this.visit,
    required this.onEdit,
    required this.onDelete,
    required this.onStatus,
    required this.onTornarCliente,
  });

  @override
  Widget build(BuildContext context) {
    final isOpen = visit.status == VisitStatus.scheduled;
    const secondary = TextStyle(
      fontFamily: soFontFamily,
      fontSize: 12,
      color: SoColor.muted,
    );

    return SoCard(
      padding: const EdgeInsets.fromLTRB(14, 14, 4, 14),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _DateBadge(date: visit.scheduledAt, faded: !isOpen),
          const Gap(12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Flexible(
                      child: Text(
                        visit.customerName,
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(
                          fontFamily: soFontFamily,
                          fontSize: 15,
                          height: 1.3,
                          fontWeight: FontWeight.w700,
                          color: SoColor.ink,
                          decoration: visit.status == VisitStatus.canceled
                              ? TextDecoration.lineThrough
                              : null,
                        ),
                      ),
                    ),
                    // Distingue prospect de cliente sem precisar abrir.
                    if (visit.isCustomer) ...[
                      const Gap(6),
                      const Icon(Icons.link, size: 14, color: SoColor.primary),
                    ],
                  ],
                ),
                const Gap(4),
                Text(
                  visit.isCustomer
                      ? '${DateFormat("HH:mm 'h'").format(visit.scheduledAt)}'
                          ' • #${visit.codparc}'
                      : DateFormat("HH:mm 'h'").format(visit.scheduledAt),
                  style: secondary,
                ),
                if (visit.phone != null && visit.phone!.isNotEmpty) ...[
                  const Gap(2),
                  Text(visit.phone!, style: secondary),
                ],
                if (visit.notes != null && visit.notes!.isNotEmpty) ...[
                  const Gap(4),
                  Text(
                    visit.notes!,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: secondary.copyWith(fontStyle: FontStyle.italic),
                  ),
                ],
                if (!isOpen) ...[
                  const Gap(8),
                  SoBadge(label: visit.status.label),
                ],
              ],
            ),
          ),
          PopupMenuButton<String>(
            tooltip: 'Ações',
            onSelected: (value) {
              switch (value) {
                case 'done':
                  onStatus(VisitStatus.done);
                case 'canceled':
                  onStatus(VisitStatus.canceled);
                case 'reopen':
                  onStatus(VisitStatus.scheduled);
                case 'edit':
                  onEdit();
                case 'delete':
                  onDelete();
                case 'customer':
                  onTornarCliente();
              }
            },
            itemBuilder: (context) => [
              if (!visit.isCustomer)
                const PopupMenuItem(
                  value: 'customer',
                  child: Text('Cadastrar como cliente'),
                ),
              if (isOpen) ...[
                const PopupMenuItem(
                  value: 'done',
                  child: Text('Marcar como realizada'),
                ),
                const PopupMenuItem(value: 'canceled', child: Text('Cancelar')),
              ] else
                const PopupMenuItem(
                  value: 'reopen',
                  child: Text('Reabrir'),
                ),
              const PopupMenuItem(value: 'edit', child: Text('Editar')),
              const PopupMenuItem(value: 'delete', child: Text('Excluir')),
            ],
          ),
        ],
      ),
    );
  }
}

/// Lista fixa em vez de DateFormat com locale: o app nunca chama
/// initializeDateFormatting, então 'pt_BR' estoura em runtime.
const _meses = [
  'JAN',
  'FEV',
  'MAR',
  'ABR',
  'MAI',
  'JUN',
  'JUL',
  'AGO',
  'SET',
  'OUT',
  'NOV',
  'DEZ',
];

class _DateBadge extends StatelessWidget {
  final DateTime date;
  final bool faded;

  const _DateBadge({required this.date, required this.faded});

  @override
  Widget build(BuildContext context) {
    final cor = faded ? SoColor.muted : SoColor.primary;

    return Container(
      width: 52,
      padding: const EdgeInsets.symmetric(vertical: 8),
      decoration: BoxDecoration(
        color: faded ? SoColor.background : SoColor.primaryTint,
        borderRadius: BorderRadius.circular(SoRadius.sm),
      ),
      child: Column(
        children: [
          Text(
            DateFormat('dd').format(date),
            style: TextStyle(
              fontFamily: soFontFamily,
              fontSize: 18,
              fontWeight: FontWeight.w700,
              color: cor,
            ),
          ),
          Text(
            _meses[date.month - 1],
            style: TextStyle(
              fontFamily: soFontFamily,
              fontSize: 11,
              letterSpacing: 1,
              fontWeight: FontWeight.w600,
              color: cor,
            ),
          ),
        ],
      ),
    );
  }
}

class _EmptyState extends StatelessWidget {
  final String message;
  final String? actionLabel;
  final VoidCallback? onAction;

  const _EmptyState({
    required this.message,
    this.actionLabel,
    this.onAction,
  });

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.fromLTRB(32, 32, 32, 120),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const SoIconBubble(Icons.event_outlined, size: 64),
            const Gap(16),
            Text(
              message,
              textAlign: TextAlign.center,
              style: const TextStyle(
                fontFamily: soFontFamily,
                fontSize: 14,
                color: SoColor.muted,
              ),
            ),
            if (actionLabel != null && onAction != null) ...[
              const Gap(20),
              SoButton(
                label: actionLabel!,
                icon: Icons.add_rounded,
                onPressed: onAction,
              ),
            ],
          ],
        ),
      ),
    );
  }
}
