// Dart imports:
import 'dart:io';

// Flutter imports:
import 'package:flutter/material.dart';

// Package imports:
import 'package:gap/gap.dart';
import 'package:image_picker/image_picker.dart';

// Project imports:
import 'package:app_jspecas/core/config/dependecy_injection.dart';
import 'package:app_jspecas/core/data/datasources/rest_client.dart';
import 'package:app_jspecas/modules/customer/data/datasources/checkin_service.dart';
import 'package:app_jspecas/core/ui/social_ui.dart';

/// Registrar a visita: lê o GPS, abre a câmera para a fachada e manda as duas
/// provas juntas para a API conferir.
///
/// Quem decide é o servidor. Ele resolve o endereço do cliente na hora, compara
/// com o GPS e confere o EXIF da foto — nada disso roda no aparelho, que é do
/// vendedor.
class CheckinSheet extends StatefulWidget {
  final int codparc;
  final int codvend;
  final String nomeCliente;

  const CheckinSheet({
    super.key,
    required this.codparc,
    required this.codvend,
    required this.nomeCliente,
  });

  /// Devolve true quando a visita foi registrada.
  static Future<bool?> mostrar(
    BuildContext context, {
    required int codparc,
    required int codvend,
    required String nomeCliente,
  }) {
    return showSoDrawer<bool>(
      context: context,
      title: 'Registrar visita',
      subtitle: nomeCliente,
      builder: (_) => CheckinSheet(
        codparc: codparc,
        codvend: codvend,
        nomeCliente: nomeCliente,
      ),
    );
  }

  @override
  State<CheckinSheet> createState() => _CheckinSheetState();
}

class _CheckinSheetState extends State<CheckinSheet> {
  final _justificativa = TextEditingController();

  bool _enviando = false;
  String? _erro;

  /// Ligado quando o GPS não bateu com o endereço. Só então o campo de motivo
  /// aparece — pedir justificativa antes de haver problema é ruído.
  bool _pedirJustificativa = false;

  /// A fachada já batida. Guardada para a repetição com justificativa não
  /// obrigar o vendedor a fotografar de novo.
  XFile? _foto;

  @override
  void dispose() {
    _justificativa.dispose();
    super.dispose();
  }

  Future<void> _registrar() async {
    setState(() {
      _enviando = true;
      _erro = null;
    });

    final servico = CheckinService(restClient: getIt<RestClient>());

    final resultado = await servico.registrar(
      codparc: widget.codparc,
      codvend: widget.codvend,
      justificativa:
          _pedirJustificativa ? _justificativa.text.trim() : null,
      foto: _foto,
    );

    if (!mounted) return;

    if (!resultado.registrado) {
      setState(() {
        _enviando = false;
        _erro = resultado.erro;
        _pedirJustificativa = resultado.podeJustificar;
        _foto = resultado.foto;
      });
      return;
    }

    final messenger = ScaffoldMessenger.of(context);
    Navigator.of(context).pop(true);
    messenger
      ..clearSnackBars()
      ..showSnackBar(
        SnackBar(
          content: Text(
            resultado.validado
                ? 'Visita registrada e confirmada pelo GPS.'
                : 'Visita registrada com justificativa.',
          ),
        ),
      );
  }

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;

    return SingleChildScrollView(
      padding: EdgeInsets.only(bottom: MediaQuery.viewInsetsOf(context).bottom),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'O aplicativo vai ler sua localização e abrir a câmera para você '
            'fotografar a fachada do cliente.',
            style: textTheme.bodySmall,
          ),
          if (_foto != null) ...[
            const Gap(12),
            ClipRRect(
              borderRadius: BorderRadius.circular(8),
              child: Image.file(
                File(_foto!.path),
                height: 120,
                width: double.infinity,
                fit: BoxFit.cover,
              ),
            ),
          ],
          if (_erro != null) ...[
            const Gap(16),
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
          if (_pedirJustificativa) ...[
            const Gap(12),
            TextField(
              controller: _justificativa,
              maxLines: 2,
              maxLength: 255,
              textCapitalization: TextCapitalization.sentences,
              decoration: soInputDecoration(
                label: 'Motivo',
                hint: 'Ex.: cliente mudou de endereço',
              ),
              onChanged: (_) => setState(() {}),
            ),
            Text(
              'A visita fica marcada como não confirmada pelo GPS.',
              style: textTheme.bodySmall,
            ),
          ],
          const Gap(16),
          SoButton(
            label: _enviando
                ? 'Enviando...'
                : _pedirJustificativa
                    ? 'Registrar com justificativa'
                    : 'Fazer check-in',
            loading: _enviando,
            onPressed: _podeRegistrar ? _registrar : null,
          ),
        ],
      ),
    );
  }

  bool get _podeRegistrar {
    if (_enviando) return false;
    // Com justificativa pedida, o botão só libera com o motivo escrito —
    // senão o vendedor tocaria de novo e levaria a mesma recusa.
    return !_pedirJustificativa || _justificativa.text.trim().isNotEmpty;
  }
}
