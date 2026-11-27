// Flutter imports:
import 'package:flutter/material.dart';

// Package imports:
import 'package:gap/gap.dart';
import 'package:intl/intl.dart';

// Project imports:
import 'package:app_jspecas/core/config/dependecy_injection.dart';
import 'package:app_jspecas/core/data/datasources/rest_client.dart';
import 'package:app_jspecas/core/ui/social_ui.dart';
import 'package:app_jspecas/modules/customer/data/datasources/checkout_service.dart';
import 'package:app_jspecas/modules/customer/utils/customer_format.dart';

/// Registrar o check-out ao sair do cliente: exibe os dados do cliente,
/// data/hora atual e um campo de texto livre de até 1.000 caracteres.
class CheckoutSheet extends StatefulWidget {
  final int codparc;
  final int codvend;
  final String nomeCliente;
  final String? documentoCliente;
  final String? cidadeCliente;
  final RestClient? restClient;

  const CheckoutSheet({
    super.key,
    required this.codparc,
    required this.codvend,
    required this.nomeCliente,
    this.documentoCliente,
    this.cidadeCliente,
    this.restClient,
  });

  /// Devolve true quando o check-out foi registrado.
  static Future<bool?> mostrar(
    BuildContext context, {
    required int codparc,
    required int codvend,
    required String nomeCliente,
    String? documentoCliente,
    String? cidadeCliente,
    RestClient? restClient,
  }) {
    return showSoDrawer<bool>(
      context: context,
      title: 'Registrar check-out',
      subtitle: nomeCliente,
      builder: (_) => CheckoutSheet(
        codparc: codparc,
        codvend: codvend,
        nomeCliente: nomeCliente,
        documentoCliente: documentoCliente,
        cidadeCliente: cidadeCliente,
        restClient: restClient,
      ),
    );
  }

  @override
  State<CheckoutSheet> createState() => _CheckoutSheetState();
}

class _CheckoutSheetState extends State<CheckoutSheet> {
  final _observacao = TextEditingController();
  late final DateTime _abertoEm = DateTime.now();

  bool _enviando = false;
  String? _erro;

  @override
  void dispose() {
    _observacao.dispose();
    super.dispose();
  }

  Future<void> _registrar() async {
    setState(() {
      _enviando = true;
      _erro = null;
    });

    final servico = CheckoutService(
      restClient: widget.restClient ?? getIt<RestClient>(),
    );

    final resultado = await servico.registrar(
      codparc: widget.codparc,
      codvend: widget.codvend,
      observacao: _observacao.text.trim(),
      registradoEm: DateTime.now(),
    );

    if (!mounted) return;

    if (!resultado.registrado) {
      setState(() {
        _enviando = false;
        _erro = resultado.erro;
      });
      return;
    }

    final messenger = ScaffoldMessenger.of(context);
    Navigator.of(context).pop(true);
    messenger
      ..clearSnackBars()
      ..showSnackBar(
        const SnackBar(
          content: Text('Check-out registrado.'),
        ),
      );
  }

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    final dataFormatada = DateFormat("dd/MM/yyyy 'às' HH:mm").format(_abertoEm);
    final docFormatado = formatDocument(widget.documentoCliente);

    return SingleChildScrollView(
      padding: EdgeInsets.only(bottom: MediaQuery.viewInsetsOf(context).bottom),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SoCard(
            padding: const EdgeInsets.all(12),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  widget.nomeCliente,
                  style: const TextStyle(
                    fontFamily: soFontFamily,
                    fontSize: 14,
                    fontWeight: FontWeight.w700,
                    color: SoColor.ink,
                  ),
                ),
                const Gap(4),
                Text(
                  [
                    'Cód. ${widget.codparc}',
                    if (docFormatado != null && docFormatado.isNotEmpty)
                      docFormatado,
                    if (widget.cidadeCliente?.trim().isNotEmpty ?? false)
                      widget.cidadeCliente!.trim(),
                  ].join('  ·  '),
                  style: const TextStyle(
                    fontFamily: soFontFamily,
                    fontSize: 12,
                    color: SoColor.muted,
                  ),
                ),
                const Gap(6),
                Row(
                  children: [
                    const Icon(
                      Icons.schedule_rounded,
                      size: 15,
                      color: SoColor.muted,
                    ),
                    const Gap(6),
                    Text(
                      dataFormatada,
                      style: const TextStyle(
                        fontFamily: soFontFamily,
                        fontSize: 12,
                        fontWeight: FontWeight.w600,
                        color: SoColor.inkSoft,
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
          const Gap(14),
          TextField(
            controller: _observacao,
            minLines: 4,
            maxLines: 6,
            maxLength: 1000,
            textCapitalization: TextCapitalization.sentences,
            decoration: soInputDecoration(
              label: 'Relato da visita / observação',
              hint: 'Descreva o que foi tratado na visita...',
            ),
            onChanged: (_) => setState(() {}),
          ),
          if (_erro != null) ...[
            const Gap(12),
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: SoColor.warningTint,
                borderRadius: BorderRadius.circular(8),
              ),
              child: Text(
                _erro!,
                style: textTheme.bodySmall?.copyWith(color: SoColor.warning),
              ),
            ),
          ],
          const Gap(16),
          SoButton(
            label: _enviando ? 'Enviando...' : 'Fazer check-out',
            loading: _enviando,
            onPressed: _enviando ? null : _registrar,
          ),
        ],
      ),
    );
  }
}
