// Flutter imports:
import 'package:flutter/material.dart';

// Package imports:
import 'package:gap/gap.dart';

// Project imports:
import 'package:jslabs_theme/widgets/primitives/base_list_tile_text_info.dart';
import 'package:app_jspecas/modules/product/domain/entities/product.dart';

class ProductDetailsDesktopTraitsTable extends StatefulWidget {
  final Product product;

  const ProductDetailsDesktopTraitsTable({
    super.key,
    required this.product,
  });

  @override
  State<ProductDetailsDesktopTraitsTable> createState() =>
      _ProductDetailsDesktopTraitsTableState();
}

class _ProductDetailsDesktopTraitsTableState
    extends State<ProductDetailsDesktopTraitsTable> {
  bool _isExpanded = true;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        SelectableText(
          'Características do Produto',
          style: Theme.of(context).textTheme.headlineMedium,
        ),
        const Gap(16),
        Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: Theme.of(context).colorScheme.surface,
            borderRadius: BorderRadius.circular(16),
            border: Border.all(
              color: Theme.of(context).colorScheme.outline,
            ),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              BaseListTileTextInfo(
                field: 'Código Histórico Part Number',
                value: widget.product.pnHistory,
                large: true,
              ),
              Divider(
                color: Theme.of(context).colorScheme.outline,
              ),
              BaseListTileTextInfo(
                field: 'Aplicações',
                value: widget.product.applications,
                large: true,
              ),
              Divider(
                color: Theme.of(context).colorScheme.outline,
              ),
              BaseListTileTextInfo(
                field: 'Características',
                value: widget.product.characteristics,
                large: true,
              ),
              if (_isExpanded) ...[
                Divider(
                  color: Theme.of(context).colorScheme.outline,
                ),
                BaseListTileTextInfo(
                  field: 'Benefícios',
                  value: widget.product.benefits,
                  large: true,
                ),
                Divider(
                  color: Theme.of(context).colorScheme.outline,
                ),
                BaseListTileTextInfo(
                  field: 'Complemento',
                  value: widget.product.complementaryDescription,
                  large: true,
                ),
                Divider(
                  color: Theme.of(context).colorScheme.outline,
                ),
                BaseListTileTextInfo(
                  field: 'Marca',
                  value: widget.product.brand?.description,
                  large: true,
                ),
                Divider(
                  color: Theme.of(context).colorScheme.outline,
                ),
                BaseListTileTextInfo(
                  field: 'Peso Bruto',
                  value:
                      '${widget.product.physicalCharacteristics?.grossWeight.toString()} ${widget.product.physicalCharacteristics?.weightUnit}',
                  large: true,
                ),
                Divider(
                  color: Theme.of(context).colorScheme.outline,
                ),
                BaseListTileTextInfo(
                  field: '% Desconto Máximo',
                  value: widget.product.maxDiscount.toString(),
                  large: true,
                ),
                Divider(
                  color: Theme.of(context).colorScheme.outline,
                ),
                BaseListTileTextInfo(
                  field: 'Referência do Fornecedor',
                  value: widget.product.supplierReference,
                  large: true,
                ),
                Divider(
                  color: Theme.of(context).colorScheme.outline,
                ),
                BaseListTileTextInfo(
                  field: 'Grupo Desconto',
                  value: widget.product.productDiscountGroup,
                  large: true,
                ),
                Divider(
                  color: Theme.of(context).colorScheme.outline,
                ),
                BaseListTileTextInfo(
                  field: 'Código de Barras',
                  value: widget.product.barcode,
                  large: true,
                ),
                Divider(
                  color: Theme.of(context).colorScheme.outline,
                ),
                BaseListTileTextInfo(
                  field: 'Código Item NBS',
                  value: widget.product.nbsCode,
                  large: true,
                ),
                Divider(
                  color: Theme.of(context).colorScheme.outline,
                ),
                BaseListTileTextInfo(
                  field: 'Referência Fabricante 2',
                  value: widget.product.auxiliaryReference,
                  large: true,
                ),
                Divider(
                  color: Theme.of(context).colorScheme.outline,
                ),
                BaseListTileTextInfo(
                  field: 'NCM',
                  value: widget.product.ncm,
                  large: true,
                ),
                Column(
                  children:
                      (widget.product.productSpecificationsFraga ?? []).map(
                    (e) {
                      return Column(
                        children: [
                          Divider(
                            color: Theme.of(context).colorScheme.outline,
                          ),
                          BaseListTileTextInfo(
                            field: e.description ?? '',
                            value: e.value,
                            large: true,
                          ),
                        ],
                      );
                    },
                  ).toList(),
                ),
              ],
              Align(
                alignment: Alignment.center,
                child: Padding(
                  padding: const EdgeInsets.only(top: 6),
                  child: TextButton(
                    child: AnimatedSwitcher(
                      duration: const Duration(milliseconds: 300),
                      switchInCurve: Curves.linear,
                      switchOutCurve: Curves.linear,
                      transitionBuilder: (child, animation) {
                        return FadeTransition(
                          opacity: animation,
                          child: child,
                        );
                      },
                      child: Text(
                        key: ValueKey(_isExpanded),
                        _isExpanded ? 'Mostrar Menos' : 'Mostrar Mais',
                        style: Theme.of(context).textTheme.bodySmall?.copyWith(
                              color: Theme.of(context).colorScheme.primary,
                              fontWeight: FontWeight.w500,
                            ),
                      ),
                    ),
                    onPressed: () {
                      setState(() {
                        _isExpanded = !_isExpanded;
                      });
                    },
                  ),
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}
