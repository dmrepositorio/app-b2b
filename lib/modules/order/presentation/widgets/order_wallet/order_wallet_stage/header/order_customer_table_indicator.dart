import 'package:app_jspecas/modules/customer/domain/entities/customer_indicator.dart';
import 'package:flutter/material.dart';
import 'package:gap/gap.dart';
import 'package:jslabs_theme/themes/theme.dart';
import 'package:jslabs_theme/widgets/primitives/base_list_tile_text_info.dart';

class OrderCustomerTableIndicator extends StatelessWidget {
  final CustomerGroupIndicators customerIndicator;
  const OrderCustomerTableIndicator({
    super.key,
    required this.customerIndicator,
  });

  @override
  Widget build(BuildContext context) {
    final List<CustomerIndicator> listIndicators = [
      ...customerIndicator.limits,
      ...customerIndicator.indicators,
      ...customerIndicator.paymentOptions,
    ];
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        SelectableText(
          'Indicadores',
          style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                fontSize: 20,
                fontWeight: FontWeight.w600,
              ),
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
            children: listIndicators.map(
              (indicator) {
                return Column(
                  children: [
                    BaseListTileTextInfo(
                      field: indicator.indicator,
                      value: indicator.value.toString(),
                      large: MaterialTheme.getScreenSize(context) ==
                              ScreenSize.compact
                          ? false
                          : true,
                    ),
                    if (listIndicators.last != indicator)
                      Divider(
                        color: Theme.of(context).colorScheme.outline,
                      ),
                  ],
                );
              },
            ).toList(),
          ),
        ),
      ],
    );
  }
}
