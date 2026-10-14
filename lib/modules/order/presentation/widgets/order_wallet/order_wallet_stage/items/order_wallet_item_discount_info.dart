// Flutter imports:
import 'package:flutter/material.dart';

// Project imports:
import 'package:app_jspecas/modules/order/domain/entities/order_item.dart';

class OrderWalletItemDiscountInfo extends StatelessWidget {
  final double fontSize;
  final OrderItem item;
  final CrossAxisAlignment crossAxisAlignment;
  const OrderWalletItemDiscountInfo({
    super.key,
    required this.item,
    this.crossAxisAlignment = CrossAxisAlignment.start,
    this.fontSize = 22,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: crossAxisAlignment,
      children: [
        SelectableText(
          'Desconto',
          style: Theme.of(context).textTheme.bodySmall?.copyWith(
                fontSize: 16,
                color: Theme.of(context).colorScheme.secondaryContainer,
              ),
        ),
        SelectableText(
          'R\$ ${item.discountValue.toStringAsFixed(2)} ',
          // ? 'R\$ ${item.discountValue.toStringAsFixed(2)} '
          // : '${item.discountPercentage.toString()}%',
          textAlign: crossAxisAlignment == CrossAxisAlignment.start
              ? TextAlign.start
              : TextAlign.end,
          style: Theme.of(context).textTheme.bodySmall?.copyWith(
                fontSize: fontSize,
                fontWeight: FontWeight.bold,
                color: Theme.of(context).colorScheme.primary,
              ),
        ),
      ],
    );
  }
}
