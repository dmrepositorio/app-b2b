// Flutter imports:
import 'package:flutter/material.dart';

// Package imports:
import 'package:gap/gap.dart';
import 'package:jslabs_theme/themes/theme.dart';

// Project imports:
import 'package:jslabs_theme/widgets/primitives/base_card.dart';
import 'package:jslabs_theme/widgets/primitives/base_image_display.dart';
import 'package:app_jspecas/modules/order/domain/entities/order_item.dart';
import 'package:app_jspecas/modules/order/presentation/widgets/order_wallet/order_wallet_stage/items/order_wallet_item_discount_info.dart';

enum OrderWalletItemCardType {
  vertical,
  horizontal,
}

class OrderWalletItemCard extends StatelessWidget {
  final OrderItem orderItem;
  final VoidCallback? onTap;
  final OrderWalletItemCardType type;

  const OrderWalletItemCard({
    super.key,
    required this.orderItem,
    this.onTap,
    this.type = OrderWalletItemCardType.horizontal,
  });

  double get _width {
    // if (type == OrderWalletItemCardType.vertical) {
    //   if ((orderItem.discountPercentage != 0 || orderItem.discountValue != 0)) {
    //     return 250;
    //   } else {
    //     return 250;
    //   }
    // }

    return 230;
  }

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      child: BaseCard(
        width: type == OrderWalletItemCardType.vertical ? _width : null,
        child: type == OrderWalletItemCardType.vertical
            ? _buildHorizontalCard(context)
            : Column(
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.start,
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      BaseImageDisplay(
                        imageUrl: orderItem.product.images?.firstOrNull?.url,
                        height: 100,
                        width: 100,
                      ),
                      const Gap(16),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              orderItem.product.name.toString(),
                              maxLines: 2,
                              overflow: TextOverflow.ellipsis,
                              style: Theme.of(context)
                                  .textTheme
                                  .bodySmall
                                  ?.copyWith(
                                    fontSize: 18,
                                    fontWeight: FontWeight.w500,
                                  ),
                            ),
                            const Gap(4),
                            SelectableText.rich(
                              TextSpan(
                                children: [
                                  TextSpan(
                                    text: 'Marca: ',
                                    style: Theme.of(context)
                                        .textTheme
                                        .bodySmall
                                        ?.copyWith(
                                          fontSize: 13,
                                          color: Theme.of(context)
                                              .colorScheme
                                              .secondaryContainer,
                                        ),
                                  ),
                                  TextSpan(
                                    text: orderItem.product.brand?.description
                                        .toString(),
                                    style: Theme.of(context)
                                        .textTheme
                                        .bodySmall
                                        ?.copyWith(
                                          fontSize: 13,
                                          color: Theme.of(context)
                                              .colorScheme
                                              .onSurface,
                                        ),
                                  ),
                                ],
                              ),
                            ),
                            const Gap(4),
                            SelectableText.rich(
                              TextSpan(
                                children: [
                                  TextSpan(
                                    text: 'Part Number: ',
                                    style: Theme.of(context)
                                        .textTheme
                                        .bodySmall
                                        ?.copyWith(
                                          fontSize: 13,
                                          color: Theme.of(context)
                                              .colorScheme
                                              .secondaryContainer,
                                        ),
                                  ),
                                  TextSpan(
                                    text:
                                        orderItem.product.partNumber.toString(),
                                    style: Theme.of(context)
                                        .textTheme
                                        .bodySmall
                                        ?.copyWith(
                                          fontSize: 12,
                                          color: Theme.of(context)
                                              .colorScheme
                                              .onSurface,
                                        ),
                                  ),
                                ],
                              ),
                            ),
                            if (orderItem.profitMargin != null) ...[
                              const Gap(4),
                              SelectableText.rich(
                                TextSpan(
                                  children: [
                                    TextSpan(
                                      text: 'Margem Bruta: ',
                                      style: Theme.of(context)
                                          .textTheme
                                          .bodySmall
                                          ?.copyWith(
                                            fontSize: 13,
                                            color: Theme.of(context)
                                                .colorScheme
                                                .secondaryContainer,
                                          ),
                                    ),
                                    TextSpan(
                                      text:
                                          '${orderItem.profitMargin.toString().replaceAll('.', ',')}%',
                                      style: Theme.of(context)
                                          .textTheme
                                          .bodySmall
                                          ?.copyWith(
                                            fontSize: 12,
                                            color: Theme.of(context)
                                                .colorScheme
                                                .onSurface,
                                          ),
                                    ),
                                  ],
                                ),
                              ),
                            ],
                          ],
                        ),
                      ),
                    ],
                  ),
                  const Gap(8),
                  Divider(
                    color: Theme.of(context).colorScheme.outline,
                    thickness: 1,
                  ),
                  const Gap(8),
                  SizedBox(
                    width: double.infinity,
                    child: Wrap(
                      // crossAxisAlignment: CrossAxisAlignment.end,
                      crossAxisAlignment: WrapCrossAlignment.end,
                      alignment: WrapAlignment.spaceBetween,
                      children: [
                        Container(
                          padding: const EdgeInsets.all(14),
                          decoration: BoxDecoration(
                            color: Theme.of(context).colorScheme.surface,
                            borderRadius: BorderRadius.circular(14),
                            border: Border.all(
                              color: Theme.of(context).colorScheme.outline,
                            ),
                          ),
                          child: SelectableText.rich(
                            TextSpan(
                              children: [
                                TextSpan(
                                  text: 'Qtde: ',
                                  style: Theme.of(context)
                                      .textTheme
                                      .bodySmall
                                      ?.copyWith(
                                        fontSize: 16,
                                        color: Theme.of(context)
                                            .colorScheme
                                            .secondaryContainer,
                                      ),
                                ),
                                TextSpan(
                                  text: orderItem.quantity.toString(),
                                  style: Theme.of(context)
                                      .textTheme
                                      .bodySmall
                                      ?.copyWith(
                                        fontSize: 16,
                                        color: Theme.of(context)
                                            .colorScheme
                                            .onSurface,
                                      ),
                                ),
                              ],
                            ),
                          ),
                        ),
                        if (orderItem.discountPercentage != 0 ||
                            orderItem.discountValue != 0) ...[
                          OrderWalletItemDiscountInfo(
                            item: orderItem,
                            crossAxisAlignment: CrossAxisAlignment.end,
                          ),
                          Align(
                            alignment: Alignment.centerRight,
                            child: _subtotalInfo(context),
                          )
                        ] else
                          _subtotalInfo(context),
                        // const Spacer(),
                      ],
                    ),
                  ),
                ],
              ),
      ),
    );
  }

  Widget _buildHorizontalCard(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        BaseImageDisplay(
          imageUrls: orderItem.product.images?.map((e) => e.url!).toList(),
          height: 120,
          width: _width,
        ),
        const Gap(16),
        SelectableText(
          orderItem.product.name.toString(),
          maxLines: 2,
          // overflow: TextOverflow.ellipsis,
          style: Theme.of(context).textTheme.bodySmall?.copyWith(
                fontSize: 18,
                fontWeight: FontWeight.w500,
              ),
        ),
        const Gap(4),
        Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const Gap(4),
                  SelectableText.rich(
                    TextSpan(
                      children: [
                        TextSpan(
                          text: 'Marca: ',
                          style:
                              Theme.of(context).textTheme.bodySmall?.copyWith(
                                    fontSize: 13,
                                    color: Theme.of(context)
                                        .colorScheme
                                        .secondaryContainer,
                                  ),
                        ),
                        TextSpan(
                          text: orderItem.product.brand?.description.toString(),
                          style: Theme.of(context)
                              .textTheme
                              .bodySmall
                              ?.copyWith(
                                fontSize: 13,
                                color: Theme.of(context).colorScheme.onSurface,
                              ),
                        ),
                      ],
                    ),
                  ),
                  const Gap(4),
                  SelectableText.rich(
                    TextSpan(
                      children: [
                        TextSpan(
                          text: 'Part Number: ',
                          style:
                              Theme.of(context).textTheme.bodySmall?.copyWith(
                                    fontSize: 13,
                                    color: Theme.of(context)
                                        .colorScheme
                                        .secondaryContainer,
                                  ),
                        ),
                        TextSpan(
                          text: orderItem.product.partNumber.toString(),
                          style: Theme.of(context)
                              .textTheme
                              .bodySmall
                              ?.copyWith(
                                fontSize: 12,
                                color: Theme.of(context).colorScheme.onSurface,
                              ),
                        ),
                      ],
                    ),
                  ),
                  const Gap(4),
                  SelectableText.rich(
                    TextSpan(
                      children: [
                        TextSpan(
                          text: 'Qtde: ',
                          style:
                              Theme.of(context).textTheme.bodySmall?.copyWith(
                                    fontSize: 13,
                                    color: Theme.of(context)
                                        .colorScheme
                                        .secondaryContainer,
                                  ),
                        ),
                        TextSpan(
                          text: orderItem.quantity.toString(),
                          style: Theme.of(context)
                              .textTheme
                              .bodySmall
                              ?.copyWith(
                                fontSize: 12,
                                color: Theme.of(context).colorScheme.onSurface,
                              ),
                        ),
                      ],
                    ),
                  ),
                  if (orderItem.profitMargin != null) ...[
                    const Gap(4),
                    SelectableText.rich(
                      TextSpan(
                        children: [
                          TextSpan(
                            text: 'Margem: ',
                            style:
                                Theme.of(context).textTheme.bodySmall?.copyWith(
                                      fontSize: 13,
                                      color: Theme.of(context)
                                          .colorScheme
                                          .secondaryContainer,
                                    ),
                          ),
                          TextSpan(
                            text:
                                '${orderItem.profitMargin.toString().replaceAll('.', ',')}%',
                            style: Theme.of(context)
                                .textTheme
                                .bodySmall
                                ?.copyWith(
                                  fontSize: 12,
                                  color:
                                      Theme.of(context).colorScheme.onSurface,
                                ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ],
              ),
            ),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.end,
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  if (orderItem.discountPercentage != 0 ||
                      orderItem.discountValue != 0)
                    OrderWalletItemDiscountInfo(
                      item: orderItem,
                      crossAxisAlignment: CrossAxisAlignment.end,
                      fontSize: 18,
                    ),
                  SelectableText(
                    'Subtotal',
                    style: Theme.of(context).textTheme.bodySmall?.copyWith(
                          fontSize: 16,
                          color:
                              Theme.of(context).colorScheme.secondaryContainer,
                        ),
                  ),

                  // if (orderItem.discountPercentage != 0 ||
                  //     orderItem.discountValue != 0)
                  // Text(
                  //   'R\$ ${orderItem.price.toStringAsFixed(2)}',
                  //   style: Theme.of(context).textTheme.bodySmall?.copyWith(
                  //     fontSize: 18,
                  //     fontWeight: FontWeight.bold,
                  //     color: Theme.of(context).colorScheme.secondaryContainer,
                  //     decoration: TextDecoration.lineThrough,
                  //     decorationThickness: 1,
                  //     decorationColor: Theme.of(context).colorScheme.secondaryContainer,
                  //   ),
                  // ),
                  SelectableText(
                    'R\$ ${orderItem.totalDiscount.toStringAsFixed(2)}',
                    style: Theme.of(context).textTheme.bodySmall?.copyWith(
                          fontSize: 18,
                          fontWeight: FontWeight.bold,
                          color: MaterialTheme.lime500.value,
                        ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ],
    );
  }

  Widget _subtotalInfo(BuildContext context) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.end,
      children: [
        SelectableText(
          'Subtotal',
          style: Theme.of(context).textTheme.bodySmall?.copyWith(
                fontSize: 16,
                color: Theme.of(context).colorScheme.secondaryContainer,
              ),
        ),
        if (orderItem.discountPercentage != 0 || orderItem.discountValue != 0)
          SelectableText(
            'R\$ ${(orderItem.price * orderItem.quantity).toStringAsFixed(2)}',
            style: Theme.of(context).textTheme.bodySmall?.copyWith(
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                  color: Theme.of(context).colorScheme.secondaryContainer,
                  decoration: TextDecoration.lineThrough,
                  decorationThickness: 1,
                  decorationColor:
                      Theme.of(context).colorScheme.secondaryContainer,
                ),
          ),
        SelectableText(
          'R\$ ${orderItem.totalDiscount.toStringAsFixed(2)}',
          style: Theme.of(context).textTheme.bodySmall?.copyWith(
                fontSize: 24,
                fontWeight: FontWeight.bold,
                color: MaterialTheme.lime500.value,
              ),
        ),
      ],
    );
  }
}
