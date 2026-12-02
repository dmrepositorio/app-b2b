import 'package:flutter/material.dart';
import 'package:gap/gap.dart';
import 'package:intl/intl.dart';

import 'package:app_jspecas/modules/stock/data/datasources/stock_datasource.dart';
import 'package:app_jspecas/core/ui/social_ui.dart';

final _moeda = NumberFormat.simpleCurrency(locale: 'pt_BR');

/// Preço do produto; na promoção, o de tabela vem riscado antes.
class PrecoProduto extends StatelessWidget {
  final StockProduct produto;
  final TextStyle? style;

  const PrecoProduto({super.key, required this.produto, this.style});

  @override
  Widget build(BuildContext context) {
    final preco = produto.preco;
    final original = produto.precoOriginal;

    return Text.rich(
      TextSpan(
        children: [
          if (preco != null && original != null && original > preco)
            TextSpan(
              text: '${_moeda.format(original)}  ',
              style: TextStyle(
                fontSize: (style?.fontSize ?? 14) * 0.8,
                fontWeight: FontWeight.w500,
                color: SoColor.muted,
                decoration: TextDecoration.lineThrough,
              ),
            ),
          TextSpan(text: preco == null ? 'Sem preço' : _moeda.format(preco)),
        ],
      ),
      style: style,
    );
  }
}

/// Linha de produto no estilo do pedido concorrente: unidade, desconto,
/// stepper, preços, saldo e similares.
class ProductOrderRow extends StatelessWidget {
  final StockProduct produto;
  final int quantidade;
  final bool expandido;
  final bool carregandoSimilares;
  final List<StockProduct> similares;
  final Map<int, int> qtySimilares;
  final VoidCallback onAbrir;
  final ValueChanged<StockProduct>? onAbrirSimilar;
  final VoidCallback onToggleSimilares;
  final ValueChanged<int> onQuantidade;
  final void Function(StockProduct produto, int quantidade) onSimilarQty;

  /// Troca a unidade de venda (PC, CX...). Só aparece com mais de uma.
  final ValueChanged<String>? onUnidade;

  const ProductOrderRow({
    super.key,
    required this.produto,
    required this.quantidade,
    required this.expandido,
    this.carregandoSimilares = false,
    this.similares = const [],
    this.qtySimilares = const {},
    required this.onAbrir,
    this.onAbrirSimilar,
    required this.onToggleSimilares,
    required this.onQuantidade,
    required this.onSimilarQty,
    this.onUnidade,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final passo = produto.agrupamentoMinimo ?? 1;
    final temSaldo = produto.disponivel > 0;
    final unitario = produto.preco;
    final total = unitario == null ? null : unitario * (quantidade == 0 ? 1 : quantidade);
    final desc = _desconto(produto);

    return Material(
      color: SoColor.card,
      child: Column(
        children: [
          InkWell(
            onTap: onAbrir,
            child: Padding(
              padding: const EdgeInsets.fromLTRB(10, 10, 10, 8),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  ClipRRect(
                    borderRadius: BorderRadius.circular(8),
                    child: SizedBox(
                      width: 56,
                      height: 56,
                      child: Image.network(
                        stockProductImageUrl(produto.codprod),
                        fit: BoxFit.cover,
                        errorBuilder: (_, __, ___) => const ColoredBox(
                          color: SoColor.offWhite,
                          child: Icon(Icons.image_outlined, color: SoColor.muted),
                        ),
                      ),
                    ),
                  ),
                  const Gap(8),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        // "referência - nome", com a marca no fim, dentro do
                        // parêntese da aplicação; código do produto à direita.
                        Row(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Expanded(
                              child: Text(
                                tituloProduto(produto),
                                maxLines: 3,
                                overflow: TextOverflow.ellipsis,
                                style: theme.textTheme.bodySmall?.copyWith(
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                            ),
                            const Gap(8),
                            Text(
                              '${produto.codprod}',
                              style: theme.textTheme.bodySmall?.copyWith(
                                fontWeight: FontWeight.w700,
                                color: SoColor.primary,
                              ),
                            ),
                          ],
                        ),
                        const Gap(6),
                        Wrap(
                          spacing: 6,
                          runSpacing: 6,
                          crossAxisAlignment: WrapCrossAlignment.center,
                          children: [
                            SeletorUnidade(
                              produto: produto,
                              onUnidade: onUnidade,
                            ),
                            _chip(desc == null ? '0%' : '${desc.toStringAsFixed(0)}%'),
                            _stepper(
                              quantidade: quantidade,
                              passo: passo,
                              onMenos: () => onQuantidade(
                                quantidade <= passo ? 0 : quantidade - passo,
                              ),
                              onMais: () => onQuantidade(
                                quantidade == 0 ? passo : quantidade + passo,
                              ),
                            ),
                          ],
                        ),
                        const Gap(6),
                        Row(
                          children: [
                            Expanded(
                              child: PrecoProduto(
                                produto: produto,
                                style: theme.textTheme.bodySmall?.copyWith(
                                  fontWeight: FontWeight.w700,
                                ),
                              ),
                            ),
                            Text(
                              total == null ? '—' : _moeda.format(total),
                              style: theme.textTheme.bodySmall?.copyWith(
                                fontWeight: FontWeight.w700,
                                color: SoColor.primary,
                              ),
                            ),
                          ],
                        ),
                        Text(
                          temSaldo
                              ? 'Estoque ${produto.disponivel.toStringAsFixed(0)}'
                              : 'Sem estoque',
                          style: theme.textTheme.labelSmall?.copyWith(
                            color: temSaldo ? Colors.green.shade800 : theme.disabledColor,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
          InkWell(
            onTap: onToggleSimilares,
            child: Padding(
              padding: const EdgeInsets.fromLTRB(10, 0, 10, 10),
              child: Row(
                children: [
                  Icon(
                    expandido ? Icons.expand_less : Icons.expand_more,
                    size: 18,
                    color: SoColor.primary,
                  ),
                  const Gap(4),
                  Text(
                    expandido ? 'Ocultar similares' : 'Ver similares',
                    style: theme.textTheme.labelMedium?.copyWith(
                      color: SoColor.primary,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ],
              ),
            ),
          ),
          if (expandido)
            SimilarProductsStrip(
              carregando: carregandoSimilares,
              produtos: similares,
              quantidades: qtySimilares,
              onQuantidade: onSimilarQty,
              onAbrirProduto: onAbrirSimilar,
            ),
          Divider(height: 1, color: Colors.grey.shade300),
        ],
      ),
    );
  }

  static double? _desconto(StockProduct p) {
    final base = p.precoBase;
    final atual = p.preco;
    if (base == null || atual == null || base <= 0 || atual >= base) return null;
    return ((base - atual) / base) * 100;
  }
}

class SimilarProductsStrip extends StatelessWidget {
  final bool carregando;
  final List<StockProduct> produtos;
  final Map<int, int> quantidades;
  final void Function(StockProduct produto, int quantidade) onQuantidade;
  final VoidCallback? onAbrir;
  final void Function(StockProduct produto)? onAbrirProduto;

  const SimilarProductsStrip({
    super.key,
    required this.carregando,
    required this.produtos,
    required this.quantidades,
    required this.onQuantidade,
    this.onAbrir,
    this.onAbrirProduto,
  });

  @override
  Widget build(BuildContext context) {
    if (carregando) {
      return const Padding(
        padding: EdgeInsets.only(bottom: 12),
        child: Center(
          child: SizedBox(
            width: 20,
            height: 20,
            child: CircularProgressIndicator(strokeWidth: 2),
          ),
        ),
      );
    }
    if (produtos.isEmpty) {
      return const Padding(
        padding: EdgeInsets.fromLTRB(12, 0, 12, 12),
        child: Align(
          alignment: Alignment.centerLeft,
          child: Text('Nenhum similar cadastrado.'),
        ),
      );
    }

    // Foto + código + descrição em 2 linhas + preço + estoque + seletor. Com
    // 196 o card estourava 27px — com a linha de estoque e fonte maior no
    // aparelho, 260 mantém todos os cards na mesma altura sem overflow.
    return SizedBox(
      height: 260,
      child: ListView.separated(
        padding: const EdgeInsets.fromLTRB(10, 0, 10, 12),
        scrollDirection: Axis.horizontal,
        itemCount: produtos.length,
        separatorBuilder: (_, __) => const Gap(8),
        itemBuilder: (_, i) => SimilarProductCard(
          produto: produtos[i],
          quantidade: quantidades[produtos[i].codprod] ?? 0,
          onQuantidade: (q) => onQuantidade(produtos[i], q),
          onTap: () => (onAbrirProduto ?? (_) => onAbrir?.call())(produtos[i]),
        ),
      ),
    );
  }
}

class SimilarProductCard extends StatelessWidget {
  final StockProduct produto;
  final int quantidade;
  final ValueChanged<int> onQuantidade;
  final VoidCallback? onTap;

  const SimilarProductCard({
    super.key,
    required this.produto,
    required this.quantidade,
    required this.onQuantidade,
    this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final passo = produto.agrupamentoMinimo ?? 1;
    final temSaldo = produto.disponivel > 0;
    final unidade = produto.unidade?.trim() ?? '';
    final textoEstoque = temSaldo
        ? 'Estoque ${produto.disponivel.toStringAsFixed(0)}${unidade.isEmpty ? '' : ' $unidade'}'
        : 'Sem estoque';

    return InkWell(
      onTap: onTap,
      child: Container(
        width: 148,
        decoration: BoxDecoration(
          border: Border.all(color: SoColor.border),
          borderRadius: BorderRadius.circular(12),
          color: SoColor.card,
        ),
        padding: const EdgeInsets.all(8),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            ClipRRect(
              borderRadius: BorderRadius.circular(8),
              child: AspectRatio(
                aspectRatio: 1.8,
                child: Image.network(
                  stockProductImageUrl(produto.codprod),
                  fit: BoxFit.cover,
                  errorBuilder: (_, __, ___) => const ColoredBox(
                    color: SoColor.offWhite,
                    child: Icon(Icons.image_outlined, color: SoColor.muted),
                  ),
                ),
              ),
            ),
            const Gap(6),
            Text.rich(
              TextSpan(
                text: '${produto.codprod}',
                children: [
                  if (produto.marca?.trim().isNotEmpty ?? false)
                    TextSpan(
                      text: ' · ${produto.marca!.trim()}',
                      style: const TextStyle(
                        color: SoColor.muted,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                ],
              ),
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: theme.textTheme.labelSmall?.copyWith(
                color: SoColor.primary,
                fontWeight: FontWeight.w700,
              ),
            ),
            Text(
              produto.descrprod ?? '',
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
              style: theme.textTheme.labelSmall,
            ),
            PrecoProduto(
              produto: produto,
              style: theme.textTheme.labelMedium?.copyWith(
                fontWeight: FontWeight.w700,
              ),
            ),
            if (produto.estoqueInformado) ...[
              const Gap(2),
              Text(
                textoEstoque,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: theme.textTheme.labelSmall?.copyWith(
                  color: temSaldo ? Colors.green.shade800 : theme.disabledColor,
                ),
              ),
            ],
            const Spacer(),
            _stepper(
              quantidade: quantidade,
              passo: passo,
              onMenos: () => onQuantidade(quantidade <= passo ? 0 : quantidade - passo),
              onMais: () => onQuantidade(quantidade == 0 ? passo : quantidade + passo),
            ),
          ],
        ),
      ),
    );
  }
}

/// Etiqueta da unidade ("PC", "CX c/ 10"). Com mais de uma unidade e
/// `onUnidade`, abre a lista para trocar.
class SeletorUnidade extends StatelessWidget {
  final StockProduct produto;
  final ValueChanged<String>? onUnidade;

  const SeletorUnidade({super.key, required this.produto, this.onUnidade});

  @override
  Widget build(BuildContext context) {
    final rotulo = produto.unidadeAtual?.rotulo ?? produto.unidade ?? 'UN';
    if (produto.unidades.length < 2 || onUnidade == null) return _chip(rotulo);

    return PopupMenuButton<String>(
      tooltip: 'Unidade de venda',
      onSelected: onUnidade,
      itemBuilder: (_) => [
        for (final u in produto.unidades)
          CheckedPopupMenuItem(
            value: u.codvol,
            checked: u.codvol == produto.unidade,
            child: Text(
              u.padrao
                  ? '${u.codvol}${u.descricao == null ? '' : ' · ${u.descricao}'}'
                  : '${u.codvol} c/ ${u.fator} ${_padrao(produto)}',
            ),
          ),
      ],
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
        decoration: BoxDecoration(
          color: SoColor.offWhite,
          border: Border.all(color: SoColor.primary),
          borderRadius: BorderRadius.circular(6),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              rotulo,
              style: const TextStyle(fontSize: 11, fontWeight: FontWeight.w600),
            ),
            const Icon(Icons.arrow_drop_down, size: 16),
          ],
        ),
      ),
    );
  }

  static String _padrao(StockProduct p) {
    for (final u in p.unidades) {
      if (u.padrao) return u.codvol;
    }
    return '';
  }
}

Widget _chip(String texto) {
  return Container(
    padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
    decoration: BoxDecoration(
      color: SoColor.offWhite,
      borderRadius: BorderRadius.circular(6),
    ),
    child: Text(
      texto,
      style: const TextStyle(fontSize: 11, fontWeight: FontWeight.w600),
    ),
  );
}

Widget _stepper({
  required int quantidade,
  required int passo,
  required VoidCallback onMenos,
  required VoidCallback onMais,
}) {
  return Container(
    decoration: BoxDecoration(
      border: Border.all(color: Colors.grey.shade400),
      borderRadius: BorderRadius.circular(8),
    ),
    child: Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        InkWell(
          onTap: quantidade <= 0 ? null : onMenos,
          child: const SizedBox(
            width: 28,
            height: 28,
            child: Icon(Icons.remove, size: 16),
          ),
        ),
        SizedBox(
          width: 28,
          child: Text(
            '$quantidade',
            textAlign: TextAlign.center,
            style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 13),
          ),
        ),
        InkWell(
          onTap: onMais,
          child: const SizedBox(
            width: 28,
            height: 28,
            child: Icon(Icons.add, size: 16),
          ),
        ),
      ],
    ),
  );
}

/// `ZM501 - AUTOMATICO MOTOR PARTIDA WAPSA (MF/VW/CARGO/IK7061/90881001/ZM)`.
/// Nome terminado em parêntese recebe a marca lá dentro (`/ZM)`); sem
/// parêntese, ela entra no fim como `(ZM)`.
String tituloProduto(StockProduct p) {
  final ref = p.referencia?.trim() ?? '';
  var nome = (p.descrprod ?? '').trim();
  final marca = p.marca?.trim() ?? '';
  if (marca.isNotEmpty) {
    nome = nome.endsWith(')')
        ? '${nome.substring(0, nome.length - 1)}/$marca)'
        : nome.isEmpty
            ? marca
            : '$nome ($marca)';
  }
  return [ref, nome].where((e) => e.isNotEmpty).join(' - ');
}
