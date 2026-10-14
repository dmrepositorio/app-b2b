// Flutter imports:
import 'package:flutter/material.dart';

// Package imports:
import 'package:gap/gap.dart';

// Project imports:
import 'package:jslabs_theme/widgets/primitives/base_expandable_section.dart';
import 'package:jslabs_theme/widgets/primitives/base_form_field.dart';
import 'package:jslabs_theme/widgets/responsive/responsive_flexible.dart';
import 'package:jslabs_theme/themes/theme.dart';
import 'package:app_jspecas/modules/order/domain/entities/order.dart';

class OrderShippingSection extends StatelessWidget {
  final Order? order;

  const OrderShippingSection({super.key, required this.order});

  @override
  Widget build(BuildContext context) {
    return BaseExpandableSection(
      title: 'Frete',
      initiallyExpanded: true,
      child: Column(
        children: [
          Flex(
            direction:
                MaterialTheme.getScreenSize(context) == ScreenSize.compact
                    ? Axis.vertical
                    : Axis.horizontal,
            children: [
              if (order?.orderHeader.orderShipping?.shippingCompany
                      ?.corporateName !=
                  null) ...[
                ResponsiveFlexible(
                  child: BaseFormField(
                    labelText: 'Transportadora',
                    initialValue:
                        '${order?.orderHeader.orderShipping?.shippingCompany?.id} - ${order?.orderHeader.orderShipping?.shippingCompany?.corporateName}',
                  ),
                ),
                const Gap(16),
              ],
              if (order?.orderHeader.orderShipping?.shippingOption != null) ...[
                ResponsiveFlexible(
                  child: BaseFormField(
                    labelText: 'CIF / FOB',
                    initialValue:
                        order?.orderHeader.orderShipping?.shippingOption?.name,
                  ),
                ),
              ],
            ],
          ),
          const Gap(16),
          Row(
            children: [
              if (order?.orderHeader.orderShipping?.shippingType != null) ...[
                Expanded(
                  child: BaseFormField(
                    labelText: 'Tipo de Frete',
                    initialValue:
                        order?.orderHeader.orderShipping?.shippingType?.name,
                  ),
                ),
              ],
              if (order?.orderHeader.orderShipping?.price != null) ...[
                const Gap(16),
                Expanded(
                  child: BaseFormField(
                    labelText: 'Valor do Frete',
                    initialValue: order?.orderHeader.orderShipping?.price
                        ?.toStringAsFixed(2),
                  ),
                ),
              ],
            ],
          ),
          const Gap(16),
        ],
      ),
    );
  }
}
