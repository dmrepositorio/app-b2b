// Flutter imports:
import 'package:flutter/material.dart';

// Package imports:
import 'package:gap/gap.dart';

// Project imports:
import 'package:jslabs_theme/widgets/primitives/base_card.dart';
import 'package:app_jspecas/modules/product/domain/entities/product.dart';
import 'package:app_jspecas/modules/product/presentation/widgets/product_details/product_dimension_card.dart';

class ProductDetailsDesktopDimensionsCard extends StatelessWidget {
  final Product product;

  const ProductDetailsDesktopDimensionsCard({
    super.key,
    required this.product,
  });

  @override
  Widget build(BuildContext context) {
    return BaseCard(
      padding: const EdgeInsets.symmetric(
        vertical: 22,
        horizontal: 16,
      ),
      width: double.infinity,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SelectableText(
            'Dimensões',
            style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                  fontSize: 18,
                ),
          ),
          const Gap(12),
          Wrap(
            spacing: 16,
            runSpacing: 16,
            alignment: WrapAlignment.start,
            children: [
              ProductDimensionCard(
                dimensionType: ProductDimensionType.height,
                value: product.physicalCharacteristics?.height != null
                    ? '${product.physicalCharacteristics?.height} ${product.physicalCharacteristics?.dimensionUnit}'
                    : 'N/A',
              ),
              ProductDimensionCard(
                dimensionType: ProductDimensionType.width,
                value: product.physicalCharacteristics?.width != null
                    ? '${product.physicalCharacteristics?.width} ${product.physicalCharacteristics?.dimensionUnit}'
                    : 'N/A',
              ),
              ProductDimensionCard(
                dimensionType: ProductDimensionType.thickness,
                value: product.physicalCharacteristics?.thickness != null
                    ? '${product.physicalCharacteristics?.thickness} ${product.physicalCharacteristics?.dimensionUnit}'
                    : 'N/A',
              ),
              ProductDimensionCard(
                dimensionType: ProductDimensionType.grossWeight,
                value: product.physicalCharacteristics?.grossWeight != null
                    ? '${product.physicalCharacteristics?.grossWeight} ${product.physicalCharacteristics?.weightUnit}'
                    : 'N/A',
              ),
              ProductDimensionCard(
                dimensionType: ProductDimensionType.netWeight,
                value: product.physicalCharacteristics?.netWeight != null
                    ? '${product.physicalCharacteristics?.netWeight} ${product.physicalCharacteristics?.weightUnit}'
                    : 'N/A',
              ),
              ProductDimensionCard(
                dimensionType: ProductDimensionType.packageQuantity,
                value: product.physicalCharacteristics?.packageQuantity != null
                    ? '${product.physicalCharacteristics?.packageQuantity} ${product.physicalCharacteristics?.unit}'
                    : 'N/A',
              ),
            ],
          )
        ],
      ),
    );
  }
}
