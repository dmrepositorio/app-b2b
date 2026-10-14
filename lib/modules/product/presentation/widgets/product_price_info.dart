// Flutter imports:
import 'package:app_jspecas/modules/product/domain/entities/product_price.dart';
import 'package:app_jspecas/modules/product/presentation/widgets/product_card/product_discount_info.dart';
import 'package:flutter/material.dart';

// Package imports:
import 'package:brasil_fields/brasil_fields.dart';

// Project imports:
import 'package:jslabs_theme/themes/theme.dart';

class ProductPriceInfo extends StatelessWidget {
  final num? price;
  final bool isProductCard;
  final bool hasPromotion;
  final ProductPrice? productPrice;

  const ProductPriceInfo({
    super.key,
    this.price,
    this.productPrice,
    this.hasPromotion = false,
    this.isProductCard = false,
  });

  @override
  Widget build(BuildContext context) {
    if (isProductCard) {
      return Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisAlignment: MainAxisAlignment.start,
        children: [
          if (productPrice != null && productPrice!.hasDiscount && hasPromotion)
            ProductDiscountInfo(
              productPrice: productPrice!,
            ),
          RichText(
            text: TextSpan(
              children: [
                if (price != null) ...[
                  TextSpan(
                    text: 'R\$ ',
                    style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                          fontSize: 20,
                          fontWeight: FontWeight.w600,
                          color: const Color(0xFF84CC16),
                        ),
                  ),
                  TextSpan(
                    text: UtilBrasilFields.obterReal(price!.toDouble(),
                        moeda: false),
                    style: Theme.of(context).textTheme.headlineMedium?.copyWith(
                          fontSize: 22,
                          fontWeight: FontWeight.w600,
                          color: MaterialTheme.lime500.value,
                        ),
                  ),
                ] else ...[
                  TextSpan(
                    text: 'R\$ ',
                    style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                          fontSize: 20,
                          fontWeight: FontWeight.w600,
                          color: const Color(0xFF84CC16),
                        ),
                  ),
                  TextSpan(
                    text: UtilBrasilFields.obterReal(0, moeda: false),
                    style: Theme.of(context).textTheme.headlineMedium?.copyWith(
                          fontSize: 22,
                          fontWeight: FontWeight.w600,
                          color: MaterialTheme.lime500.value,
                        ),
                  ),
                ],
              ],
            ),
          ),
        ],
      );
    }
    if (price == null) {
      return Text(
        'R\$ 0,00',
        style: Theme.of(context)
            .textTheme
            .headlineMedium
            ?.copyWith(
              fontWeight: FontWeight.w600,
            )
            .copyWith(
              fontSize: 18,
              fontWeight: FontWeight.w600,
              color: MaterialTheme.lime500.value,
            ),
      );
    }
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        if (productPrice != null && productPrice!.hasDiscount && hasPromotion)
          ProductDiscountInfo(
            productPrice: productPrice!,
          ),
        Text(
          UtilBrasilFields.obterReal(
            price!.toDouble(),
          ),
          style: Theme.of(context)
              .textTheme
              .headlineMedium
              ?.copyWith(
                fontWeight: FontWeight.w600,
              )
              .copyWith(
                fontSize: 26,
                fontWeight: FontWeight.w600,
                color: MaterialTheme.lime500.value,
              ),
        ),
      ],
    );
  }
}
