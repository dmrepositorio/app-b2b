// Flutter imports:
import 'package:app_jspecas/core/config/dependecy_injection.dart';
import 'package:app_jspecas/modules/menu/presentation/bloc/menu_cubit.dart';
import 'package:flutter/material.dart';

// Package imports:
import 'package:brasil_fields/brasil_fields.dart';
import 'package:gap/gap.dart';

// Project imports:
import 'package:jslabs_theme/widgets/primitives/base_card.dart';
import 'package:jslabs_theme/themes/theme.dart';
import 'package:app_jspecas/modules/order/domain/entities/order.dart';

class OrderResultCard extends StatelessWidget {
  final Order? order;

  const OrderResultCard({super.key, required this.order});

  @override
  Widget build(BuildContext context) {
    if (order == null) {
      return BaseCard(
        child: Center(
          child: Text(
            'Nenhum pedido encontrado',
            style: Theme.of(context).textTheme.bodySmall?.copyWith(
                  fontSize: 18,
                  color: Theme.of(context).colorScheme.onSecondaryFixedVariant,
                ),
          ),
        ),
      );
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        SelectableText(
          'Resumo do Pedido',
          style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                color: Theme.of(context).colorScheme.onSurface,
                fontSize: 20,
              ),
          // style: Theme.of(context).textTheme.bodyMedium?.copyWith(
          //   fontSize: 20,
          // ),
        ),
        const Gap(16),
        BaseCard(
          child: Column(
            children: [
              if (order?.icmsValue != null && order?.stValue != 0)
                Row(
                  children: [
                    SelectableText(
                      'Valor ICMS',
                      style: Theme.of(context).textTheme.bodySmall?.copyWith(
                            fontSize: 18,
                            color: Theme.of(context)
                                .colorScheme
                                .onSecondaryFixedVariant,
                          ),
                    ),
                    const Spacer(),
                    SelectableText(
                      UtilBrasilFields.obterReal(
                        order?.icmsValue?.toDouble() ?? 0,
                      ),
                      style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                            fontSize: 20,
                            fontWeight: FontWeight.w600,
                            color: Theme.of(context)
                                .colorScheme
                                .onSecondaryFixedVariant,
                          ),
                    ),
                  ],
                ),
              if (order?.stValue != null && order?.stValue != 0)
                Row(
                  children: [
                    SelectableText(
                      'Valor ST',
                      style: Theme.of(context).textTheme.bodySmall?.copyWith(
                            fontSize: 18,
                            color: Theme.of(context)
                                .colorScheme
                                .onSecondaryFixedVariant,
                          ),
                    ),
                    const Spacer(),
                    SelectableText(
                      UtilBrasilFields.obterReal(
                        order?.stValue?.toDouble() ?? 0,
                      ),
                      style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                            fontSize: 20,
                            fontWeight: FontWeight.w600,
                            color: Theme.of(context)
                                .colorScheme
                                .onSecondaryFixedVariant,
                          ),
                    ),
                  ],
                ),
              if (order?.orderHeader.orderShipping?.price != null)
                Row(
                  children: [
                    SelectableText(
                      'Frete',
                      style: Theme.of(context).textTheme.bodySmall?.copyWith(
                            fontSize: 18,
                            color: Theme.of(context)
                                .colorScheme
                                .onSecondaryFixedVariant,
                          ),
                    ),
                    const Spacer(),
                    SelectableText(
                      UtilBrasilFields.obterReal(
                          (order?.orderHeader.orderShipping?.price ?? 0)
                              .toDouble()),
                      style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                            fontSize: 20,
                            fontWeight: FontWeight.w600,
                            color: Theme.of(context)
                                .colorScheme
                                .onSecondaryFixedVariant,
                          ),
                    ),
                  ],
                ),
              Row(
                children: [
                  SelectableText(
                    'Desconto Total',
                    style: Theme.of(context).textTheme.bodySmall?.copyWith(
                          fontSize: 18,
                          color: Theme.of(context)
                              .colorScheme
                              .onSecondaryFixedVariant,
                        ),
                  ),
                  const Spacer(),
                  SelectableText(
                    UtilBrasilFields.obterReal((order?.items ?? [])
                        .fold<double>(
                          0,
                          (previousValue, element) =>
                              previousValue + element.discountValue,
                        )
                        .toDouble()),
                    style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                          fontSize: 20,
                          fontWeight: FontWeight.w600,
                          color: Theme.of(context).colorScheme.primary,
                        ),
                  ),
                ],
              ),
              Row(
                children: [
                  SelectableText(
                    MaterialTheme.getScreenSize(context) == ScreenSize.expanded
                        ? 'Total S/ Desc'
                        : 'Total Sem Desconto',
                    style: Theme.of(context).textTheme.bodySmall?.copyWith(
                          fontSize: 18,
                          color: Theme.of(context)
                              .colorScheme
                              .onSecondaryFixedVariant,
                        ),
                  ),
                  const Spacer(),
                  SelectableText(
                    UtilBrasilFields.obterReal(
                      (order?.items ?? [])
                          .fold<double>(
                            0,
                            (previousValue, element) =>
                                previousValue +
                                (element.price * element.quantity),
                          )
                          .toDouble(),
                    ),
                    style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                          fontSize: 20,
                          fontWeight: FontWeight.w600,
                          color: Theme.of(context)
                              .colorScheme
                              .onSecondaryFixedVariant,
                        ),
                  ),
                ],
              ),
              Column(
                children: [
                  const Gap(6),
                  Divider(
                    color: Theme.of(context).colorScheme.outline,
                    thickness: 1,
                  ),
                  const Gap(6),
                  Row(
                    children: [
                      SelectableText(
                        'Total',
                        style: Theme.of(context).textTheme.bodySmall?.copyWith(
                              fontSize: 18,
                              color: Theme.of(context).colorScheme.onSurface,
                              fontWeight: FontWeight.w500,
                            ),
                      ),
                      const Spacer(),
                      SelectableText(
                        UtilBrasilFields.obterReal(
                            ((order?.totalPrice ?? 0)).toDouble(),
                            moeda: true),
                        style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                              fontSize: 22,
                              fontWeight: FontWeight.w600,
                              color: MaterialTheme.lime500.value,
                            ),
                      ),
                    ],
                  ),
                  if (order?.profitMargin != null &&
                      !(getIt<MenuCubit>().user?.profile?.isB2B ?? true)) ...[
                    Row(
                      children: [
                        SelectableText(
                          'Margem Bruta',
                          style:
                              Theme.of(context).textTheme.bodySmall?.copyWith(
                                    fontSize: 18,
                                    color: Theme.of(context)
                                        .colorScheme
                                        .onSecondaryFixedVariant,
                                  ),
                        ),
                        const Spacer(),
                        SelectableText(
                          '${order?.profitMargin?.toStringAsFixed(2).replaceAll('.', ',')}%',
                          style:
                              Theme.of(context).textTheme.bodyMedium?.copyWith(
                                    fontSize: 20,
                                    fontWeight: FontWeight.w600,
                                    color: MaterialTheme.lime500.value,
                                  ),
                        ),
                      ],
                    ),
                  ]
                ],
              ),
            ],
          ),
        ),
      ],
    );
  }
}
