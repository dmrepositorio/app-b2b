// Flutter imports:
import 'package:flutter/material.dart';

// Project imports:

import 'package:jslabs_theme/widgets/primitives/base_list_tile_text_info.dart';
import 'package:app_jspecas/modules/product/domain/entities/product.dart';
import 'package:jslabs_theme/widgets/bottom_sheet/base_modal_bottom_sheet.dart';

class ProductTraitsModal extends StatefulWidget {
  final Product product;

  const ProductTraitsModal({
    super.key,
    required this.product,
  });

  @override
  State<ProductTraitsModal> createState() => _ProductTraitsModalState();

  static Future<void> show(
    BuildContext context, {
    required Product product,
  }) async {
    await showModalBottomSheet(
      context: context,
      showDragHandle: true,
      isScrollControlled: true,
      builder: (context) => ProductTraitsModal(
        product: product,
      ),
    );
  }
}

class _ProductTraitsModalState extends State<ProductTraitsModal> {
  Product get product => widget.product;

  @override
  Widget build(BuildContext context) {
    return BaseModalBottomSheet(
      icon: Icons.description_outlined,
      title: 'Características',
      child: SizedBox(
        height: MediaQuery.of(context).size.height * 0.5,
        child: SingleChildScrollView(
          child: Column(
            children: [
              BaseListTileTextInfo(
                field: 'Código Histórico Part Number',
                value: product.pnHistory,
              ),
              const Divider(),
              BaseListTileTextInfo(
                field: 'Aplicações',
                value: product.applications,
              ),
              const Divider(),
              BaseListTileTextInfo(
                field: 'Características',
                value: product.characteristics,
              ),
              const Divider(),
              BaseListTileTextInfo(
                field: 'Benefícios',
                value: product.benefits,
              ),
              const Divider(),
              BaseListTileTextInfo(
                field: 'Complemento',
                value: product.complementaryDescription,
              ),
              const Divider(),
              BaseListTileTextInfo(
                field: 'Marca',
                value: product.brand?.description,
              ),
              const Divider(),
              BaseListTileTextInfo(
                field: 'Peso Bruto',
                value:
                    '${product.physicalCharacteristics?.grossWeight.toString()} ${product.physicalCharacteristics?.weightUnit}',
              ),
              const Divider(),
              BaseListTileTextInfo(
                field: '% Desconto Máximo',
                value: product.maxDiscount.toString(),
              ),
              const Divider(),
              BaseListTileTextInfo(
                field: 'Referência do Fornecedor',
                value: product.supplierReference,
              ),
              const Divider(),
              BaseListTileTextInfo(
                field: 'Grupo Desconto',
                value: product.productDiscountGroup,
              ),
              const Divider(),
              BaseListTileTextInfo(
                field: 'Código de Barras',
                value: product.barcode,
              ),
              const Divider(),
              BaseListTileTextInfo(
                field: 'Código Item NBS',
                value: product.nbsCode,
              ),
              const Divider(),
              BaseListTileTextInfo(
                field: 'Referência Fabricante 2',
                value: product.auxiliaryReference,
              ),
              const Divider(),
              BaseListTileTextInfo(
                field: 'NCM',
                value: product.ncm,
              ),
              Column(
                children: (product.productSpecificationsFraga ?? []).map(
                  (specification) {
                    return Column(
                      children: [
                        const Divider(),
                        BaseListTileTextInfo(
                          field: specification.description ?? '',
                          value: specification.value,
                        ),
                      ],
                    );
                  },
                ).toList(),
              )
            ],
          ),
        ),
      ),
    );
  }
}
