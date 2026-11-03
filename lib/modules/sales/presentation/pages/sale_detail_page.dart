// Flutter imports:
import 'package:flutter/material.dart';

// Package imports:
import 'package:gap/gap.dart';
import 'package:intl/intl.dart';

// Project imports:
import 'package:app_jspecas/core/config/dependecy_injection.dart';
import 'package:app_jspecas/core/data/datasources/rest_client.dart';
import 'package:app_jspecas/core/ui/social_ui.dart';
import 'package:app_jspecas/modules/sales/data/datasources/sales_datasource.dart';

/// Pedido completo: cabeçalho e itens.
class SaleDetailPage extends StatefulWidget {
  final int nunota;
  final SalesDatasource? datasource;

  const SaleDetailPage({super.key, required this.nunota, this.datasource});

  @override
  State<SaleDetailPage> createState() => _SaleDetailPageState();
}

class _SaleDetailPageState extends State<SaleDetailPage> {
  SalesOrder? _pedido;
  String? _erro;

  SalesDatasource get _api =>
      widget.datasource ?? SalesDatasource(restClient: getIt<RestClient>());

  @override
  void initState() {
    super.initState();
    _carregar();
  }

  Future<void> _carregar() async {
    try {
      final pedido = await _api.order(widget.nunota);
      if (!mounted) return;
      setState(() => _pedido = pedido);
    } catch (e) {
      if (!mounted) return;
      setState(() => _erro = 'Não foi possível abrir o pedido.');
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: SoColor.background,
      appBar: SoHeader(title: 'Pedido ${widget.nunota}', showBack: true),
      body: RefreshIndicator(
        onRefresh: _carregar,
        color: SoColor.primary,
        child: _corpo(),
      ),
    );
  }

  Widget _corpo() {
    if (_erro != null) {
      // ListView e não Center: o RefreshIndicator precisa de algo rolável, e
      // é aqui que puxar para tentar de novo mais serve.
      return ListView(
        physics: const AlwaysScrollableScrollPhysics(),
        children: [
          SizedBox(height: MediaQuery.of(context).size.height * 0.25),
          Padding(
            padding: const EdgeInsets.all(32),
            child: Text(
              _erro!,
              textAlign: TextAlign.center,
              style: _estilo(14, cor: SoColor.muted),
            ),
          ),
        ],
      );
    }

    if (_pedido == null) {
      return const Center(child: CircularProgressIndicator());
    }

    final pedido = _pedido!;

    return ListView(
      physics: const AlwaysScrollableScrollPhysics(),
      padding: const EdgeInsets.all(16),
      children: [
        SoCard(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const SoSectionLabel('Cliente'),
              const Gap(8),
              Text(
                pedido.nomeparc ?? 'Cliente ${pedido.codparc}',
                style: _estilo(18, peso: FontWeight.w700),
              ),
              const Gap(4),
              Text(
                [
                  'Cód. ${pedido.codparc}',
                  if (pedido.dtneg != null) _dia(pedido.dtneg!),
                  if (pedido.numnota != null) 'NF ${pedido.numnota}',
                ].join('  ·  '),
                style: _estilo(12, cor: SoColor.muted),
              ),
              const Gap(10),
              SoBadge.accent(label: pedido.statusDescricao),
            ],
          ),
        ),
        const Gap(16),
        SoCard(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const SoSectionLabel('Itens'),
              const Gap(12),
              if (pedido.itens.isEmpty)
                Text(
                  'Este pedido não tem itens.',
                  style: _estilo(12, cor: SoColor.muted),
                )
              else
                ...pedido.itens.map(
                  (item) => Padding(
                    padding: const EdgeInsets.only(bottom: 12),
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(item.descricao,
                                  style: _estilo(14, peso: FontWeight.w600)),
                              Text(
                                '${item.quantidade}${item.unidade == null ? '' : ' ${item.unidade}'} × cód. ${item.codprod}',
                                style: _estilo(12, cor: SoColor.muted),
                              ),
                              // Preço combinado pelo vendedor: o do ERP
                              // riscado ao lado do que foi cobrado.
                              if (item.precoAlterado)
                                Text.rich(
                                  TextSpan(children: [
                                    TextSpan(
                                      text: _moeda(item.precoBase!),
                                      style: const TextStyle(
                                          decoration:
                                              TextDecoration.lineThrough),
                                    ),
                                    TextSpan(
                                      text: '  ${_moeda(item.valorUnitario!)}'
                                          '${item.unidade == null ? '' : '/${item.unidade}'}'
                                          '${item.descontoPercentual > 0 ? '  ·  -${item.descontoPercentual.toStringAsFixed(2).replaceAll('.', ',')}%' : ''}',
                                    ),
                                  ]),
                                  style: _estilo(12, cor: SoColor.muted),
                                ),
                            ],
                          ),
                        ),
                        const Gap(12),
                        Text(_moeda(item.valorTotal), style: _estilo(14)),
                      ],
                    ),
                  ),
                ),
              const Divider(height: 24, color: SoColor.border),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text('Total do pedido',
                      style: _estilo(15, peso: FontWeight.w600)),
                  Text(
                    _moeda(pedido.valor),
                    style: _estilo(16,
                        peso: FontWeight.w700, cor: SoColor.primary),
                  ),
                ],
              ),
            ],
          ),
        ),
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

String _dia(DateTime data) {
  final dia = data.day.toString().padLeft(2, '0');
  final mes = data.month.toString().padLeft(2, '0');
  return '$dia/$mes/${data.year}';
}
