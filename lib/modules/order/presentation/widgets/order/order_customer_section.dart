// Flutter imports:
import 'package:flutter/material.dart';

// Package imports:
import 'package:brasil_fields/brasil_fields.dart';
import 'package:gap/gap.dart';

// Project imports:
import 'package:jslabs_theme/widgets/primitives/base_expandable_section.dart';
import 'package:jslabs_theme/widgets/primitives/base_form_field.dart';
import 'package:jslabs_theme/widgets/responsive/responsive_flexible.dart';
import 'package:jslabs_theme/themes/theme.dart';
import 'package:app_jspecas/modules/order/domain/entities/order.dart';

class OrderCustomerSection extends StatelessWidget {
  final Order? order;

  const OrderCustomerSection({super.key, required this.order});

  @override
  Widget build(BuildContext context) {
    return BaseExpandableSection(
      title: 'Parceiro',
      initiallyExpanded: true,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Row(
            children: [
              Expanded(
                child: BaseFormField(
                  labelText: 'Código',
                  textAlign: TextAlign.start,
                  initialValue: order?.orderHeader.customer?.id.toString(),
                ),
              ),
              const Gap(16),
              Expanded(
                flex: (order!.orderHeader.customer!.name.length >= 6) ? 3 : 4,
                child: BaseFormField(
                  labelText: 'Nome',
                  initialValue: order?.orderHeader.customer?.name,
                ),
              ),
            ],
          ),
          const Gap(16),
          if (order?.orderHeader.customer?.personType != null &&
              order?.orderHeader.customer?.personType == 'J' &&
              order!.orderHeader.customer!.document!.length > 11) ...[
            BaseFormField(
              labelText: 'Razão Social',
              initialValue: order?.orderHeader.customer?.corporateName,
            ),
            const Gap(16),
          ],
          Flex(
            direction:
                MaterialTheme.getScreenSize(context) == ScreenSize.compact
                    ? Axis.vertical
                    : Axis.horizontal,
            children: [
              if (order?.orderHeader.customer?.document != null) ...[
                ResponsiveFlexible(
                  child: BaseFormField(
                    labelText: 'CPF/CNPJ',
                    initialValue:
                        order?.orderHeader.customer?.document?.length == 11
                            ? UtilBrasilFields.obterCpf(
                                order!.orderHeader.customer!.document!,
                              )
                            : UtilBrasilFields.obterCnpj(
                                order!.orderHeader.customer!.document!,
                              ),
                  ),
                ),
                const Gap(16),
              ],
              if (order?.orderHeader.customer?.email != null) ...[
                ResponsiveFlexible(
                  child: BaseFormField(
                    labelText: 'E-mail',
                    initialValue: order?.orderHeader.customer?.email,
                  ),
                ),
              ],
            ],
          ),
          const Gap(16),
          if (order?.orderHeader.customer?.address?.postalCode != null) ...[
            Row(
              children: [
                Expanded(
                  child: BaseFormField(
                    labelText: 'CEP',
                    initialValue: UtilBrasilFields.obterCep(
                      order!.orderHeader.customer!.address!.postalCode!,
                    ),
                  ),
                ),
                if (order?.orderHeader.customer?.address!.number != null) ...[
                  const Gap(16),
                  Expanded(
                    child: BaseFormField(
                      labelText: 'Número Endereço',
                      initialValue:
                          order?.orderHeader.customer?.address?.number,
                    ),
                  ),
                ],
              ],
            ),
            const Gap(16),
          ],
          if (order?.orderHeader.customer?.address?.complement != null) ...[
            BaseFormField(
              labelText: 'Complemento',
              initialValue: order?.orderHeader.customer?.address?.complement,
            ),
            const Gap(16),
          ],
        ],
      ),
    );
  }
}
