import 'package:app_jspecas/modules/product/domain/entities/product_price.dart';
import 'package:brasil_fields/brasil_fields.dart';
import 'package:flutter/material.dart';
import 'package:gap/gap.dart';
import 'package:jslabs_theme/themes/theme.dart';

class ProductDiscountInfo extends StatelessWidget {
  final ProductPrice productPrice;
  const ProductDiscountInfo({
    super.key,
    required this.productPrice,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Text(
          'DE: ${UtilBrasilFields.obterReal(
            productPrice.basePrice!.toDouble(),
            moeda: true,
          )}',
          style: Theme.of(context).textTheme.bodySmall?.copyWith(
                fontSize: 16,
                decoration: TextDecoration.lineThrough,
                fontWeight: FontWeight.w400,
                color: Theme.of(context).colorScheme.surfaceContainerHigh,
              ),
        ),
        const Gap(10),
        Chip(
          backgroundColor: MaterialTheme.lime500.value,
          side: const BorderSide(
            color: Colors.transparent,
          ),
          labelPadding: const EdgeInsets.fromLTRB(4, 0, 0, 0),
          avatar: Icon(
            Icons.arrow_downward_rounded,
            color: Theme.of(context).colorScheme.onPrimary,
          ),
          label: Text(
            '${productPrice.discountPercent}%',
            style: Theme.of(context).textTheme.bodySmall?.copyWith(
                  height: 1.2,
                  fontSize: 14,
                  fontWeight: FontWeight.w700,
                  color: Theme.of(context).colorScheme.onPrimary,
                ),
          ),
        )
      ],
    );
  }
}
