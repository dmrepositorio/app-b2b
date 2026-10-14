// Dart imports:
import 'dart:async';

// Flutter imports:
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

// Package imports:
import 'package:gap/gap.dart';
import 'package:intl/intl.dart';
import 'package:qr_flutter/qr_flutter.dart';

// Project imports:
import 'package:app_jspecas/core/ui/social_ui.dart';
import 'package:app_jspecas/modules/sales/data/datasources/sales_datasource.dart';

/// QR e copia-e-cola do Pix de um pedido já confirmado.
///
/// Consulta a API a cada 5s enquanto a cobrança está aguardando: o cliente
/// paga no celular dele, na frente do vendedor, e a tela precisa virar
/// "recebido" sozinha — sem isso o vendedor fica pedindo comprovante.
class PixPage extends StatefulWidget {
  final PixCharge inicial;
  final SalesDatasource api;

  const PixPage({super.key, required this.inicial, required this.api});

  @override
  State<PixPage> createState() => _PixPageState();
}

class _PixPageState extends State<PixPage> {
  late PixCharge _pix = widget.inicial;
  Timer? _timer;
  bool _consultando = false;

  @override
  void initState() {
    super.initState();
    if (_pix.aguardando) {
      _timer = Timer.periodic(const Duration(seconds: 5), (_) => _consultar());
    }
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  Future<void> _consultar() async {
    // Rede lenta pode passar dos 5s; sem a trava as consultas empilham.
    if (_consultando) return;
    _consultando = true;

    try {
      final atual = await widget.api.pix(_pix.nunota);
      if (!mounted) return;
      setState(() => _pix = atual);
      if (!atual.aguardando) _timer?.cancel();
    } catch (_) {
      // Falha de rede não muda a cobrança: tenta de novo no próximo ciclo.
    } finally {
      _consultando = false;
    }
  }

  Future<void> _copiar() async {
    await Clipboard.setData(ClipboardData(text: _pix.copiaECola ?? ''));
    if (!mounted) return;
    ScaffoldMessenger.of(context)
      ..clearSnackBars()
      ..showSnackBar(
        const SnackBar(content: Text('Código Pix copiado.')),
      );
  }

  @override
  Widget build(BuildContext context) {
    final codigo = _pix.copiaECola ?? '';

    return Scaffold(
      backgroundColor: SoColor.background,
      appBar: SoHeader(
        title: 'Pix do pedido ${_pix.nunota}',
        showBack: true,
      ),
      bottomNavigationBar: SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(16, 8, 16, 16),
          child: SoButton(
            label: 'Concluir',
            onPressed: () => Navigator.of(context).pop(),
          ),
        ),
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          SoCard(
            child: Column(
              children: [
                Text(
                  _moeda(_pix.valor),
                  textAlign: TextAlign.center,
                  style: _estilo(24, peso: FontWeight.w700),
                ),
                const Gap(12),
                _situacao(),
              ],
            ),
          ),
          if (_pix.aguardando && codigo.isNotEmpty) ...[
            const Gap(16),
            SoCard(
              child: Column(
                children: [
                  Center(
                    child: QrImageView(
                      data: codigo,
                      size: 240,
                      backgroundColor: Colors.white,
                    ),
                  ),
                  if (_pix.expiraEm != null) ...[
                    const Gap(8),
                    Text(
                      'Válido até '
                      '${DateFormat('dd/MM/yyyy HH:mm').format(_pix.expiraEm!)}',
                      textAlign: TextAlign.center,
                      style: _estilo(12, cor: SoColor.muted),
                    ),
                  ],
                ],
              ),
            ),
            const Gap(16),
            const SoSectionLabel('Pix copia e cola'),
            const Gap(8),
            SelectableText(codigo, style: _estilo(12, cor: SoColor.inkSoft)),
            const Gap(12),
            SoButton(
              label: 'Copiar código Pix',
              icon: Icons.copy,
              variant: SoButtonVariant.outline,
              onPressed: _copiar,
            ),
          ],
        ],
      ),
    );
  }

  Widget _situacao() {
    final (texto, cor, icone) = switch (_pix.situacao) {
      'pago' => ('Pix recebido', SoColor.success, Icons.check_circle),
      'expirado' => ('Pix expirado', SoColor.danger, Icons.timer_off),
      _ => ('Aguardando pagamento', SoColor.warning, Icons.schedule),
    };

    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        Icon(icone, color: cor),
        const Gap(8),
        Text(texto, style: _estilo(16, peso: FontWeight.w600, cor: cor)),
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
