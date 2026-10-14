// Flutter imports:
import 'package:flutter/material.dart';

// Package imports:
import 'package:gap/gap.dart';
import 'package:intl/intl.dart';

// Project imports:
import 'package:app_jspecas/core/config/dependecy_injection.dart';
import 'package:app_jspecas/core/data/datasources/rest_client.dart';
import 'package:app_jspecas/modules/menu/presentation/bloc/menu_cubit.dart';
import 'package:app_jspecas/modules/sales/data/datasources/draft_local_datasource.dart';
import 'package:app_jspecas/modules/sales/data/datasources/sales_datasource.dart';
import 'package:app_jspecas/modules/dashboard/presentation/widgets/seller_flow_ui.dart';
import 'package:app_jspecas/modules/sales/presentation/pages/draft_order_page.dart';
import 'package:app_jspecas/core/ui/social_ui.dart';

/// Passo 2: peças do veículo, com o que temos em estoque.
///
/// A lista é de *candidatos*: o casamento com o estoque é por sufixo do código
/// de fabricante e erra em parte dos casos. Nada entra no pedido sozinho.
class SalePartsPage extends StatefulWidget {
  final int sellerId;
  final Vehicle veiculo;
  final SalesDatasource? datasource;

  const SalePartsPage({
    super.key,
    required this.sellerId,
    required this.veiculo,
    this.datasource,
  });

  @override
  State<SalePartsPage> createState() => _SalePartsPageState();
}

class _SalePartsPageState extends State<SalePartsPage> {
  List<CatalogPart>? _pecas;
  String? _erro;
  final _selecionados = <int, SaleItem>{};

  SalesDatasource get _api =>
      widget.datasource ?? SalesDatasource(restClient: getIt<RestClient>());

  /// Empresa da sessão. Isolado do try do carregamento de propósito: sem essa
  /// guarda, uma falha aqui vira "não foi possível buscar as peças" e esconde
  /// que o problema é a sessão, não o catálogo.
  int get _codemp {
    try {
      return getIt<MenuCubit>().user?.company?.id.toInt() ?? 1;
    } catch (_) {
      return 1;
    }
  }

  @override
  void initState() {
    super.initState();
    _carregar();
  }

  Future<void> _carregar() async {
    setState(() => _erro = null);

    try {
      final pecas = await _api.parts(
        marca: widget.veiculo.marca!,
        modelo: widget.veiculo.modelo!,
        ano: widget.veiculo.ano,
        codemp: _codemp,
      );

      if (!mounted) return;
      setState(() => _pecas = pecas);
    } catch (e) {
      if (!mounted) return;
      setState(() => _erro = 'Não foi possível buscar as peças.');
    }
  }

  void _alternar(StockMatch produto, double? precoSugerido) {
    setState(() {
      if (_selecionados.containsKey(produto.codprod)) {
        _selecionados.remove(produto.codprod);
      } else {
        _selecionados[produto.codprod] = SaleItem(
          codprod: produto.codprod,
          descricao: produto.descricao,
          referencia: produto.referencia,
          valorUnitario: precoSugerido ?? 0,
        );
      }
    });
  }

  /// As peças escolhidas viram um rascunho no aparelho. Daí em diante é tudo
  /// local — o vendedor ainda acrescenta produto, troca pagamento e frete
  /// antes de enviar.
  Future<void> _avancar() async {
    final rascunho = await DraftLocalDatasource().criar(
      codemp: _codemp,
      codvend: widget.sellerId,
      itens: _selecionados.values
          .map((i) => DraftItem(
                codprod: i.codprod,
                descricao: i.descricao,
                referencia: i.referencia,
                quantidade: i.quantidade,
                valorUnitario: i.valorUnitario,
              ))
          .toList(),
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
  Widget build(BuildContext context) {
    final total = _selecionados.length;

    final subtitle = 'Placa ${widget.veiculo.placa}'
        '${widget.veiculo.modeloOrigem != null ? ' · ${widget.veiculo.modeloOrigem}' : ''}';

    return SellerFlowScaffold(
      title: widget.veiculo.descricao,
      subtitle: subtitle,
      bottomBar: total == 0
          ? null
          : SellerFlowBottomBar(
              child: SoButton(
                label: 'Continuar com $total ${total == 1 ? 'item' : 'itens'}',
                onPressed: _avancar,
              ),
            ),
      body: RefreshIndicator(
        onRefresh: _carregar,
        color: SoColor.primary,
        child: _corpo(),
      ),
    );
  }

  Widget _corpo() {
    if (_pecas == null && _erro == null) {
      return const Center(child: CircularProgressIndicator());
    }

    // Rolável mesmo com pouco conteúdo: é na tela de erro e na vazia que o
    // gesto de puxar mais serve, e sem isso não haveria o que arrastar.
    if (_erro != null || _pecas!.isEmpty) {
      return ListView(
        physics: const AlwaysScrollableScrollPhysics(),
        padding: const EdgeInsets.fromLTRB(20, 8, 20, 24),
        children: [
          SizedBox(height: MediaQuery.of(context).size.height * 0.2),
          SellerFlowEmptyState(
            message: _erro ?? 'Nenhuma peça encontrada para este veículo.',
            icon: Icons.build_circle_outlined,
          ),
        ],
      );
    }

    return ListView.builder(
      physics: const AlwaysScrollableScrollPhysics(),
      padding: const EdgeInsets.fromLTRB(20, 8, 20, 24),
      itemCount: _pecas!.length,
      itemBuilder: (_, i) => _PecaCard(
        peca: _pecas![i],
        selecionados: _selecionados,
        onAlternar: _alternar,
      ),
    );
  }
}

class _PecaCard extends StatelessWidget {
  final CatalogPart peca;
  final Map<int, SaleItem> selecionados;
  final void Function(StockMatch, double?) onAlternar;

  const _PecaCard({
    required this.peca,
    required this.selecionados,
    required this.onAlternar,
  });

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    final colors = Theme.of(context).colorScheme;

    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: SoCard(
      child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              peca.nome,
              style: textTheme.titleSmall?.copyWith(fontWeight: FontWeight.w600),
            ),
            if (peca.precoReferencia != null) ...[
              const Gap(2),
              Text(
                'Referência de mercado: ${_moeda(peca.precoReferencia!)}',
                style: textTheme.bodySmall
                    ?.copyWith(color: colors.onSurfaceVariant),
              ),
            ],
            const Gap(8),
            if (peca.produtos.isEmpty)
              Text(
                'Não temos essa peça no estoque.',
                style: textTheme.bodySmall
                    ?.copyWith(color: colors.onSurfaceVariant),
              )
            else
              ...peca.produtos.map(
                (produto) => CheckboxListTile(
                  contentPadding: EdgeInsets.zero,
                  dense: true,
                  activeColor: SoColor.primary,
                  value: selecionados.containsKey(produto.codprod),
                  onChanged: (_) => onAlternar(produto, peca.precoReferencia),
                  title: Text(produto.descricao, style: textTheme.bodyMedium),
                  subtitle: Text(
                    '${produto.referencia ?? produto.codprod}  ·  '
                    '${produto.disponivel > 0 ? '${produto.disponivel} em estoque' : 'sem estoque'}',
                    style: textTheme.bodySmall?.copyWith(
                      color: produto.disponivel > 0
                          ? colors.onSurfaceVariant
                          : colors.error,
                    ),
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }
}

String _moeda(num valor) => NumberFormat.currency(
      locale: 'pt_BR',
      symbol: 'R\$',
      decimalDigits: 2,
    ).format(valor);
